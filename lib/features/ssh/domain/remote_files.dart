import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'shell_transport.dart';

enum FilesError {
  notFound,
  denied,

  /// Something else already has the name.
  exists,

  /// Only empty folders can be removed.
  notEmpty,

  /// The name is not UTF-8, so the server cannot be told which file is meant.
  unreadableName,

  /// The server offers a shell but no files.
  unsupported,
  disconnected,
  cancelled,

  /// The transfer stopped after the old file had been overwritten.
  incomplete,

  /// The phone could not read or save its side of a transfer.
  phone,
  other,
}

class FilesFailure implements Exception {
  const FilesFailure(this.error);

  final FilesError error;

  @override
  String toString() => 'FilesFailure(${error.name})';
}

enum RemoteFileKind {
  file,
  folder,

  /// A device, pipe or socket. Reading one may never end.
  special,
}

/// Something in a folder on the server. The name comes from the server and may
/// hold any character except a slash.
class RemoteFile {
  const RemoteFile({
    required this.folder,
    required this.name,
    required this.kind,
    this.isLink = false,
    this.size,
    this.modified,
    this.permissions,
  });

  /// The path of the folder it is in.
  final String folder;
  final String name;

  /// For a link, what it leads to.
  final RemoteFileKind kind;
  final bool isLink;
  final int? size;
  final DateTime? modified;

  /// The nine lowest permission bits.
  final int? permissions;

  String get path => p.posix.join(folder, name);
  bool get isFolder => kind == RemoteFileKind.folder;
}

class RemoteFolder {
  const RemoteFolder({
    required this.path,
    required this.files,
    this.isComplete = true,
  });

  final String path;
  final List<RemoteFile> files;

  /// False when the folder holds more than is worth reading on a phone.
  final bool isComplete;
}

/// The files on the server of an open session. Every method throws a
/// [FilesFailure] when it cannot do what it says.
abstract interface class RemoteFiles {
  /// The folder a new shell starts in.
  Future<String> home();
  Future<RemoteFolder> list(String path);

  /// Whether [path] is taken, also by a link that leads nowhere.
  Future<bool> exists(String path);

  /// The contents of a file, as fast as the listener takes them.
  Stream<Uint8List> read(String path);

  /// Puts [data] in a file and replaces the one that is there. The old file
  /// stays as it was until everything has arrived, unless only its contents may
  /// be changed. Then [onOverwrite] is called before they are.
  Future<void> write(
    String path,
    Stream<Uint8List> data, {
    required void Function(int bytes) onProgress,
    required void Function() onOverwrite,
    required CancelSignal cancel,
  });

  Future<void> createFolder(String path);

  /// Never replaces anything.
  Future<void> rename(String from, String to);

  /// Removes a file, a link or an empty folder.
  Future<void> delete(RemoteFile file);
  Future<void> close();
}
