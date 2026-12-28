import 'dart:async';
import 'dart:typed_data';

import '../../../core/storage/app_database.dart';
import 'connection_interactor.dart';
import 'remote_files.dart';

/// Steps of an attempt that the interface shows.
enum ConnectionStage { connecting, verifyingHost, authenticating }

enum ShellEnd {
  /// The remote shell exited, for example after `exit`.
  exited,

  /// The connection went away underneath the shell.
  lost,
}

/// Secrets the user typed for one session. Kept in memory so the session can
/// reconnect after a network drop, and gone when the session is closed.
class SessionSecrets {
  String? password;
  String? passphrase;

  void clear() {
    password = null;
    passphrase = null;
  }
}

/// Lets the user abandon an attempt that is in progress.
class CancelSignal {
  final _completer = Completer<void>();

  bool get isCancelled => _completer.isCompleted;
  Future<void> get whenCancelled => _completer.future;

  void cancel() {
    if (!isCancelled) _completer.complete();
  }
}

class ShellRequest {
  const ShellRequest({
    required this.profile,
    required this.columns,
    required this.rows,
    required this.secrets,
    required this.interactor,
    required this.onStage,
    required this.cancel,
  });

  final ConnectionProfile profile;
  final int columns;
  final int rows;
  final SessionSecrets secrets;
  final ConnectionInteractor interactor;
  final void Function(ConnectionStage stage) onStage;
  final CancelSignal cancel;
}

/// An open interactive shell. The only thing a session knows about SSH, which
/// lets the demo and the tests provide their own.
abstract interface class ShellTransport {
  /// Raw bytes. A multi-byte character may be split between events.
  Stream<Uint8List> get output;
  Future<ShellEnd> get done;

  void write(Uint8List data);
  void resize(int columns, int rows, int pixelWidth, int pixelHeight);

  /// Asks the other side for a sign of life. Without an answer the shell ends
  /// as [ShellEnd.lost].
  void checkAlive();

  /// Reaches the files on the same server, without another login. Throws a
  /// [FilesFailure]. The caller closes them; they also end with the shell.
  Future<RemoteFiles> openFiles();
  Future<void> close();
}

abstract interface class ShellConnector {
  /// Opens a shell or throws a `ConnectionFailure`.
  Future<ShellTransport> connect(ShellRequest request);
}
