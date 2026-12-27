import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../../sessions/application/session_manager.dart';
import '../../ssh/domain/shell_transport.dart';

/// Tries a connection from the form without saving it.
class ConnectionTester {
  const ConnectionTester(this._ref);

  final Ref _ref;

  /// Signs in and opens a shell, then closes it at once. Returns how long the
  /// server took to answer. Throws a `ConnectionFailure` when it does not work.
  Future<Duration> test(
    ConnectionProfile profile, {
    required CancelSignal cancel,
    String? password,
  }) async {
    final watch = Stopwatch();
    final transport = await _ref
        .read(shellConnectorProvider(false))
        .connect(
          ShellRequest(
            // A test must not leave a tmux session behind on the server.
            profile: profile.copyWith(useTmux: false),
            columns: 80,
            rows: 24,
            secrets: SessionSecrets()..password = password,
            interactor: _ref.read(connectionInteractorProvider),
            cancel: cancel,
            // Leaves out the time the user spends on questions: the one about
            // the passphrase comes before, the others after.
            onStage: (stage) => switch (stage) {
              ConnectionStage.connecting => watch.start(),
              _ => watch.stop(),
            },
          ),
        );
    await transport.close();
    return watch.elapsed;
  }
}

final connectionTesterProvider = Provider(ConnectionTester.new);
