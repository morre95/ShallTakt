import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/platform/document_access.dart';
import '../../sessions/application/session_manager.dart';
import '../../ssh/domain/remote_files.dart';
import '../../ssh/domain/shell_transport.dart';
import '../domain/file_names.dart';

/// A file on its way to or from the server.
@immutable
class Transfer {
  const Transfer({
    required this.name,
    required this.isUpload,
    required this.total,
    this.bytes = 0,
  });

  final String name;
  final bool isUpload;
  final int bytes;

  /// Null when nobody knows how large the file is.
  final int? total;

  double? get progress => switch (total) {
    null || 0 => null,
    final total => (bytes / total).clamp(0.0, 1.0),
  };

  Transfer withBytes(int bytes) =>
      Transfer(name: name, isUpload: isUpload, total: total, bytes: bytes);
}

@immutable
class FilesState {
  const FilesState({
    this.folder,
    this.isLoading = true,
    this.error,
    this.transfer,
  });

  /// The folder that is shown. Null before the first one has been read.
  final RemoteFolder? folder;
  final bool isLoading;

  /// Why there is no folder to show.
  final FilesError? error;
  final Transfer? transfer;

  bool get canGoUp => folder != null && folder!.path != '/';

  FilesState get loading => FilesState(folder: folder, transfer: transfer);

  FilesState withFolder(RemoteFolder? folder) =>
      FilesState(folder: folder, isLoading: false, transfer: transfer);

  FilesState withError(FilesError error) =>
      FilesState(isLoading: false, error: error, transfer: transfer);

  FilesState withTransfer(Transfer? transfer) => FilesState(
    folder: folder,
    isLoading: isLoading,
    error: error,
    transfer: transfer,
  );
}

/// Browses the files on the server of one session. Lives as long as its screen,
/// or longer while a transfer is running.
class FilesController extends Notifier<FilesState> {
  FilesController(this.sessionId);

  final String sessionId;

  Future<RemoteFiles>? _files;
  CancelSignal? _cancel;
  String? _home;
  int _reads = 0;

  @override
  FilesState build() {
    ref.onDispose(() => _files?.then((files) => files.close()).ignore());
    unawaited(Future.microtask(start));
    return const FilesState();
  }

  /// Shows the folder that a new shell starts in.
  Future<void> start() async {
    if (!ref.mounted) return;
    state = state.loading;
    try {
      final home = await _run((files) => files.home());
      _home = home;
      await open(home);
    } on FilesFailure catch (failure) {
      if (ref.mounted) state = state.withError(failure.error);
    }
  }

  Future<void> open(String path) async {
    if (!ref.mounted) return;
    final read = ++_reads;
    state = state.loading;
    // The user may have moved on while the server was thinking.
    bool isWanted() => ref.mounted && read == _reads;
    try {
      final folder = await _run((files) => files.list(path));
      if (!isWanted()) return;
      folder.files.sort(compareFiles);
      state = state.withFolder(folder);
    } on FilesFailure {
      if (isWanted()) state = state.withFolder(state.folder);
      rethrow;
    }
  }

  Future<void> openParent() => open(p.posix.dirname(_path));

  Future<void> refresh() => open(_path);

  /// Whether the back gesture should go up instead of leaving.
  bool get isBelowHome => _home != null && p.posix.isWithin(_home!, _path);

  String get _path => state.folder?.path ?? '/';

  String _inFolder(String name) => p.posix.join(_path, name);

  // Changes

  Future<void> createFolder(String name) =>
      _change((files) => files.createFolder(_inFolder(name)));

  Future<void> rename(RemoteFile file, String name) => _change(
    (files) =>
        files.rename(file.path, p.posix.join(p.posix.dirname(file.path), name)),
  );

  Future<void> delete(RemoteFile file) =>
      _change((files) => files.delete(file));

  Future<void> _change(Future<void> Function(RemoteFiles files) action) async {
    await _run(action);
    await refresh();
  }

  // Transfers

  Future<bool> exists(String name) =>
      _run((files) => files.exists(_inFolder(name)));

  /// Puts [document] in the folder that is shown, in place of a file with the
  /// same name.
  Future<void> upload(PickedDocument document) async {
    final name = safeFileName(document.name);
    final path = _inFolder(name);
    await _transfer(
      Transfer(name: name, isUpload: true, total: document.size),
      (files, cancel, onProgress) async {
        try {
          await files.write(
            path,
            document.read(),
            onProgress: onProgress,
            cancel: cancel,
          );
        } finally {
          await document.close();
        }
      },
    );
    if (ref.mounted && p.posix.dirname(path) == _path) await refresh();
  }

  Future<void> download(RemoteFile file, NewDocument document) => _transfer(
    Transfer(name: file.name, isUpload: false, total: file.size),
    (files, cancel, onProgress) async {
      try {
        var bytes = 0;
        await for (final part in files.read(file.path)) {
          if (cancel.isCancelled) {
            throw const FilesFailure(FilesError.cancelled);
          }
          await document.write(part);
          onProgress(bytes += part.length);
        }
        await document.close();
      } catch (_) {
        // Half a file looks like a whole one.
        await document.discard();
        rethrow;
      }
    },
  );

  void cancelTransfer() => _cancel?.cancel();

  Future<void> _transfer(
    Transfer transfer,
    Future<void> Function(
      RemoteFiles files,
      CancelSignal cancel,
      void Function(int bytes) onProgress,
    )
    action,
  ) async {
    final cancel = _cancel = CancelSignal();
    void show(Transfer? transfer) {
      if (ref.mounted) state = state.withTransfer(transfer);
    }

    // Goes on if the user returns to the terminal, until it has cleaned up.
    final link = ref.keepAlive();
    show(transfer);
    final job = _run(
      (files) => action(files, cancel, (bytes) {
        if (!cancel.isCancelled) show(transfer.withBytes(bytes));
      }),
    ).whenComplete(link.close);
    try {
      // Cancelling must not wait for a network that does not answer.
      await Future.any([job, cancel.whenCancelled]);
      if (cancel.isCancelled) throw const FilesFailure(FilesError.cancelled);
    } finally {
      show(null);
    }
  }

  // Shared

  /// Opens the files when they are needed, also after the session has lost its
  /// connection and got a new one.
  Future<T> _run<T>(Future<T> Function(RemoteFiles files) action) async {
    final opening = _files ??= _open();
    final RemoteFiles files;
    try {
      files = await opening;
    } on FilesFailure {
      _forget(opening);
      rethrow;
    }
    try {
      return await action(files);
    } on FilesFailure catch (failure) {
      if (failure.error == FilesError.disconnected) _forget(opening);
      rethrow;
    } on PlatformException {
      throw const FilesFailure(FilesError.phone);
    }
  }

  Future<RemoteFiles> _open() async =>
      await ref.read(sessionManagerProvider).find(sessionId)?.openFiles() ??
      (throw const FilesFailure(FilesError.disconnected));

  void _forget(Future<RemoteFiles> opening) {
    if (!identical(_files, opening)) return;
    _files = null;
    opening.then((files) => files.close()).ignore();
  }
}

final filesControllerProvider = NotifierProvider.autoDispose
    .family<FilesController, FilesState, String>(FilesController.new);
