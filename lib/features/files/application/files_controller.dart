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
    this.isExchanging = false,
    this.error,
    this.transfer,
  });

  /// The folder that is shown. Null before the first one has been read.
  final RemoteFolder? folder;
  final bool isLoading;

  /// From the moment the user picks a file on the phone until it has been sent.
  final bool isExchanging;

  /// Why there is no folder to show.
  final FilesError? error;
  final Transfer? transfer;

  bool get canGoUp => folder != null && folder!.path != '/';

  FilesState get loading => FilesState(
    folder: folder,
    isExchanging: isExchanging,
    transfer: transfer,
  );

  FilesState withFolder(RemoteFolder? folder) => FilesState(
    folder: folder,
    isLoading: false,
    isExchanging: isExchanging,
    transfer: transfer,
  );

  FilesState withError(FilesError error) => FilesState(
    isLoading: false,
    isExchanging: isExchanging,
    error: error,
    transfer: transfer,
  );

  FilesState withExchange({required bool isExchanging}) => FilesState(
    folder: folder,
    isLoading: isLoading,
    isExchanging: isExchanging,
    error: error,
  );

  FilesState withTransfer(Transfer? transfer) => FilesState(
    folder: folder,
    isLoading: isLoading,
    isExchanging: isExchanging,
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

  /// The folder the user asked for last. It may still be on its way.
  String? _wanted;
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
    _wanted = path;
    state = state.loading;
    // The user may have moved on while the server was thinking.
    bool isWanted() => ref.mounted && read == _reads;
    try {
      final folder = await _run((files) => files.list(path));
      if (!isWanted()) return;
      folder.files.sort(compareFiles);
      state = state.withFolder(folder);
    } on FilesFailure {
      if (isWanted()) {
        _wanted = state.folder?.path;
        state = state.withFolder(state.folder);
      }
      rethrow;
    }
  }

  Future<void> openParent() => open(p.posix.dirname(folder));

  Future<void> refresh() => open(folder);

  /// Whether the back gesture should go up instead of leaving.
  bool get isBelowHome => _home != null && p.posix.isWithin(_home!, folder);

  /// The path of the folder that is shown.
  String get folder => state.folder?.path ?? '/';

  // Changes. They name their folder, because another one may be shown before
  // the user has answered a question about the change.

  Future<void> createFolder(String folder, String name) => _change(
    folder,
    (files) => files.createFolder(p.posix.join(folder, name)),
  );

  Future<void> rename(RemoteFile file, String name) => _change(
    file.folder,
    (files) => files.rename(file.path, p.posix.join(file.folder, name)),
  );

  Future<void> delete(RemoteFile file) =>
      _change(file.folder, (files) => files.delete(file));

  Future<void> _change(
    String folder,
    Future<void> Function(RemoteFiles files) action,
  ) async {
    await _run(action);
    await _showChangeIn(folder);
  }

  /// Leaves the user alone who is on the way to another folder.
  Future<void> _showChangeIn(String folder) async {
    if (ref.mounted && _wanted == folder) await open(folder);
  }

  // Transfers

  /// Runs [action], which picks a file on the phone and sends it. Does nothing
  /// while another one is running.
  Future<void> exchange(Future<void> Function() action) async {
    if (state.isExchanging) return;
    // Goes on if the user returns to the terminal.
    final link = ref.keepAlive();
    state = state.withExchange(isExchanging: true);
    try {
      await action();
    } finally {
      if (ref.mounted) state = state.withExchange(isExchanging: false);
      link.close();
    }
  }

  /// Puts [document] in [folder], and closes it. False when the name is taken
  /// and [confirmReplace] says no.
  Future<bool> upload(
    PickedDocument document, {
    required String folder,
    required Future<bool> Function(String name) confirmReplace,
  }) async {
    final name = safeFileName(document.name);
    final path = p.posix.join(folder, name);
    var isOverwriting = false;
    try {
      if (await _run((files) => files.exists(path)) &&
          !await confirmReplace(name)) {
        return false;
      }
      await _transfer(
        Transfer(name: name, isUpload: true, total: document.size),
        (files, cancel, onProgress) => files.write(
          path,
          document.read(),
          onProgress: onProgress,
          onOverwrite: () => isOverwriting = true,
          cancel: cancel,
        ),
      );
    } on FilesFailure {
      // Also when it was cancelled: the old contents are gone.
      if (isOverwriting) throw const FilesFailure(FilesError.incomplete);
      rethrow;
    } finally {
      await document.close();
    }
    await _showChangeIn(folder);
    return true;
  }

  /// Saves [file] in [document], or removes the document when that fails.
  Future<void> download(RemoteFile file, NewDocument document) async {
    try {
      await _transfer(
        Transfer(name: file.name, isUpload: false, total: file.size),
        (files, cancel, onProgress) async {
          var bytes = 0;
          await for (final part in files.read(file.path)) {
            if (cancel.isCancelled) return;
            await document.write(part);
            onProgress(bytes += part.length);
          }
        },
      );
      await document.close();
    } catch (_) {
      // Half a file looks like a whole one.
      await document.discard();
      rethrow;
    }
  }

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

    // A transfer that was cancelled still has to clean up on the server.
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
