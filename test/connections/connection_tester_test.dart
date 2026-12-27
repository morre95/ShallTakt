import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/connections/application/connection_tester.dart';
import 'package:shelltakt/features/sessions/application/session_manager.dart';
import 'package:shelltakt/features/ssh/domain/connection_failure.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';

import '../support/builders.dart';
import '../support/fakes.dart';

/// A server that answers at once, and a user who takes their time.
class _SlowUserConnector implements ShellConnector {
  static const thinking = Duration(milliseconds: 80);

  final transport = FakeTransport();
  late ShellRequest request;

  @override
  Future<ShellTransport> connect(ShellRequest request) async {
    this.request = request;
    await Future<void>.delayed(thinking);
    request
      ..onStage(ConnectionStage.connecting)
      ..onStage(ConnectionStage.verifyingHost);
    await Future<void>.delayed(thinking);
    request.onStage(ConnectionStage.authenticating);
    return transport;
  }
}

void main() {
  ConnectionTester buildTester(ShellConnector connector) {
    final container = ProviderContainer(
      overrides: [
        shellConnectorProvider(false).overrideWithValue(connector),
        connectionInteractorProvider.overrideWithValue(FakeInteractor()),
      ],
    );
    addTearDown(container.dispose);
    return container.read(connectionTesterProvider);
  }

  test('does not count the time the user spends on questions', () async {
    final elapsed = await buildTester(
      _SlowUserConnector(),
    ).test(buildProfile(), cancel: CancelSignal());
    expect(elapsed, lessThan(_SlowUserConnector.thinking));
  });

  test('closes the shell and never starts tmux', () async {
    final connector = _SlowUserConnector();
    await buildTester(
      connector,
    ).test(buildProfile().copyWith(useTmux: true), cancel: CancelSignal());
    expect(connector.request.profile.useTmux, isFalse);
    expect(await connector.transport.done, ShellEnd.exited);
  });

  test('passes the reason on when it does not work', () {
    const failure = ConnectionFailure(FailureKind.refused);
    expect(
      buildTester(
        FakeConnector([failure]),
      ).test(buildProfile(), cancel: CancelSignal()),
      throwsA(failure),
    );
  });
}
