import '../../ssh/domain/remote_files.dart';

/// The way to the files of a session. Opened when they are first needed, and
/// again after the session has lost its connection and got a new one.
class FilesLink {
  FilesLink(this._open);

  final Future<RemoteFiles> Function() _open;
  Future<RemoteFiles>? _files;

  /// Throws a [FilesFailure] when the files cannot be reached.
  Future<T> run<T>(Future<T> Function(RemoteFiles files) action) async {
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
    }
  }

  /// For good. The link does not open the files again.
  void close() => _files?.then((files) => files.close()).ignore();

  void _forget(Future<RemoteFiles> opening) {
    if (!identical(_files, opening)) return;
    close();
    _files = null;
  }
}
