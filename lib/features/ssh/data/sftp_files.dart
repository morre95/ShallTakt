import 'dart:async';
import 'dart:typed_data';

import 'package:dartssh2/dartssh2.dart';
import 'package:path/path.dart' as p;

import '../domain/remote_files.dart';
import '../domain/shell_transport.dart';

/// [RemoteFiles] over SFTP, on the connection that the shell already uses. The
/// host key has been checked and the user has signed in.
class SftpFiles implements RemoteFiles {
  SftpFiles._(this._client);

  static const _openTimeout = Duration(seconds: 8);
  static const _maxEntries = 5000;
  static const _readSize = 64 * 1024;
  static const _permissionBits = 0x1ff;

  static Future<SftpFiles> open(SSHClient connection) => _translate(() async {
    final client = await connection.sftp();
    try {
      // A server without SFTP refuses or answers with something else.
      await client.handshake.timeout(_openTimeout);
    } on SftpAbortError {
      rethrow;
    } catch (_) {
      client.close().ignore();
      throw const FilesFailure(FilesError.unsupported);
    }
    return SftpFiles._(client);
  });

  final SftpClient _client;

  @override
  Future<String> home() => _translate(() => _client.absolute('.'));

  @override
  Future<RemoteFolder> list(String path) => _translate(path: path, () async {
    final names = <SftpName>[];
    var isComplete = true;
    await for (final batch in _client.readdir(path)) {
      names.addAll(batch.where((n) => _isEntry(n.filename)));
      if (names.length < _maxEntries) continue;
      isComplete = false;
      break;
    }
    return RemoteFolder(
      path: path,
      files: await Future.wait(
        names.take(_maxEntries).map((n) => _describe(path, n.filename, n.attr)),
      ),
      isComplete: isComplete,
    );
  });

  /// A slash would let the server point outside of the folder.
  static bool _isEntry(String name) =>
      name.isNotEmpty && name != '.' && name != '..' && !name.contains('/');

  Future<RemoteFile> _describe(
    String folder,
    String name,
    SftpFileAttrs own,
  ) async {
    final target = own.isSymbolicLink
        ? await _follow(p.posix.join(folder, name)) ?? own
        : own;
    final modified = target.modifyTime;
    return RemoteFile(
      folder: folder,
      name: name,
      kind: switch (target.type) {
        SftpFileType.directory => RemoteFileKind.folder,
        SftpFileType.regularFile || null => RemoteFileKind.file,
        _ => RemoteFileKind.special,
      },
      isLink: own.isSymbolicLink,
      size: target.isDirectory ? null : target.size,
      modified: modified == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(modified * 1000),
      permissions: switch (target.mode?.value) {
        final mode? => mode & _permissionBits,
        null => null,
      },
    );
  }

  /// Null when a link leads nowhere, or somewhere closed to the user.
  Future<SftpFileAttrs?> _follow(String path) async {
    try {
      return await _client.stat(path);
    } on SftpStatusError {
      return null;
    }
  }

  @override
  Future<bool> exists(String path) =>
      _translate(() async => await _find(path, followLink: false) != null);

  Future<SftpFileAttrs?> _find(String path, {bool followLink = true}) async {
    try {
      return await _client.stat(path, followLink: followLink);
    } on SftpStatusError catch (error) {
      if (error.code == SftpStatusCode.noSuchFile) return null;
      rethrow;
    }
  }

  @override
  Stream<Uint8List> read(String path) async* {
    final file = await _translate(path: path, () => _client.open(path));
    try {
      yield* file
          .read(chunkSize: _readSize)
          .handleError((Object error) => throw _failure(error));
    } finally {
      file.close().ignore();
    }
  }

  @override
  Future<void> write(
    String path,
    Stream<Uint8List> data, {
    required void Function(int bytes) onProgress,
    required void Function() onOverwrite,
    required CancelSignal cancel,
  }) => _translate(path: path, () async {
    final replaced = await _find(path);
    if (replaced?.isDirectory ?? false) {
      throw const FilesFailure(FilesError.exists);
    }
    // Writing through a link changes the file it leads to, not the link.
    final target = replaced == null ? path : await _client.absolute(path);
    final part = _beside(target, 'part');
    try {
      final file = await _createPart(part, replaced);
      if (file != null) {
        await _send(file, data, onProgress, cancel);
        return await _takePlace(part, target, isTaken: replaced != null);
      }
    } catch (_) {
      _client.remove(part).ignore();
      rethrow;
    }
    // Opened twice, so that nothing is lost when the server refuses, and so that
    // a transfer that was cancelled in time has not touched the file.
    await (await _client.open(target, mode: SftpFileOpenMode.write)).close();
    if (cancel.isCancelled) throw const FilesFailure(FilesError.cancelled);
    onOverwrite();
    final file = await _client.open(
      target,
      mode: SftpFileOpenMode.write | SftpFileOpenMode.truncate,
    );
    await _send(file, data, onProgress, cancel);
  });

  /// The path of a hidden file in the same folder as [path].
  static String _beside(String path, String extension) => p.posix.join(
    p.posix.dirname(path),
    '.${p.posix.basename(path)}.shelltakt.$extension',
  );

  /// Creates a file that can take the place of [replaced]. Null when the server
  /// does not allow that: the old file belongs to someone else, or its folder
  /// takes no new files.
  Future<SftpFile?> _createPart(String part, SftpFileAttrs? replaced) async {
    SftpFile? file;
    try {
      await _removeIfThere(part);
      // Exclusive, so that nobody can place a link there for us to write to.
      file = await _client.open(
        part,
        mode:
            SftpFileOpenMode.write |
            SftpFileOpenMode.create |
            SftpFileOpenMode.exclusive,
      );
      // Before any contents, which may be more secret than a new file is.
      if (replaced != null) await _copyAccess(file, replaced);
      return file;
    } on SftpStatusError catch (error) {
      await file?.close();
      // Any other reason, such as a full disk, would ruin the old file too.
      if (replaced == null || error.code != SftpStatusCode.permissionDenied) {
        rethrow;
      }
      if (file != null) await _client.remove(part);
      return null;
    }
  }

  /// Fills [file] with [data] and closes it.
  Future<void> _send(
    SftpFile file,
    Stream<Uint8List> data,
    void Function(int bytes) onProgress,
    CancelSignal cancel,
  ) async {
    try {
      final writer = file.write(data, onProgress: onProgress);
      unawaited(cancel.whenCancelled.then((_) => writer.abort()));
      await writer.done;
      if (cancel.isCancelled) throw const FilesFailure(FilesError.cancelled);
    } finally {
      await file.close();
    }
  }

  /// Moves [part] to [target]. Not every server can replace a file in one step,
  /// so the old one may have to step aside first.
  Future<void> _takePlace(
    String part,
    String target, {
    required bool isTaken,
  }) async {
    try {
      return await _client.rename(part, target);
    } on SftpStatusError {
      if (!isTaken) rethrow;
    }
    final old = _beside(target, 'old');
    await _removeIfThere(old);
    await _client.rename(target, old);
    try {
      await _client.rename(part, target);
    } catch (_) {
      await _client.rename(old, target);
      rethrow;
    }
    await _client.remove(old);
  }

  /// Keeps the owner and the permissions of the file that is replaced.
  Future<void> _copyAccess(SftpFile file, SftpFileAttrs replaced) async {
    final own = await file.stat();
    if (own.userID != replaced.userID || own.groupID != replaced.groupID) {
      await file.setStat(
        SftpFileAttrs(userID: replaced.userID, groupID: replaced.groupID),
      );
    }
    if (replaced.mode != null) {
      await file.setStat(SftpFileAttrs(mode: replaced.mode));
    }
  }

  Future<void> _removeIfThere(String path) async {
    if (await _find(path, followLink: false) != null) {
      await _client.remove(path);
    }
  }

  @override
  Future<void> createFolder(String path) => _translate(path: path, () async {
    await _mustBeFree(path);
    await _client.mkdir(path);
  });

  @override
  Future<void> rename(String from, String to) =>
      _translate(path: from, () async {
        // OpenSSH would replace a file that is there without a word.
        await _mustBeFree(to);
        await _client.rename(from, to);
      });

  Future<void> _mustBeFree(String path) async {
    if (await _find(path, followLink: false) != null) {
      throw const FilesFailure(FilesError.exists);
    }
  }

  @override
  Future<void> delete(RemoteFile file) => _translate(path: file.path, () async {
    if (!file.isFolder || file.isLink) return _client.remove(file.path);
    // The server gives no reason when it refuses to remove a folder.
    if (await _hasEntries(file.path)) {
      throw const FilesFailure(FilesError.notEmpty);
    }
    await _client.rmdir(file.path);
  });

  Future<bool> _hasEntries(String path) => _client
      .readdir(path)
      .any((batch) => batch.any((n) => _isEntry(n.filename)));

  @override
  Future<void> close() => _client.close();
}

/// Runs [action] and turns what goes wrong into a [FilesFailure]. [path] is what
/// the action is about.
Future<T> _translate<T>(Future<T> Function() action, {String? path}) async {
  try {
    return await action();
  } catch (error) {
    final failure = _failure(error);
    // What is not UTF-8 in a name was replaced when it was read, and the server
    // knows no file by the name that came out of that.
    if (failure.error == FilesError.notFound &&
        (path?.contains('\ufffd') ?? false)) {
      throw const FilesFailure(FilesError.unreadableName);
    }
    throw failure;
  }
}

FilesFailure _failure(Object error) => switch (error) {
  FilesFailure() => error,
  SftpStatusError(:final code) => FilesFailure(switch (code) {
    SftpStatusCode.noSuchFile => FilesError.notFound,
    SftpStatusCode.permissionDenied => FilesError.denied,
    SftpStatusCode.opUnsupported => FilesError.unsupported,
    SftpStatusCode.noConnection ||
    SftpStatusCode.connectionLost => FilesError.disconnected,
    _ => FilesError.other,
  }),
  SSHChannelOpenError() => const FilesFailure(FilesError.unsupported),
  SftpAbortError() || SSHError() => const FilesFailure(FilesError.disconnected),
  _ => const FilesFailure(FilesError.other),
};
