// Connects from an Android emulator to a real OpenSSH server on the computer.
// Started by `tool/ssh_check.sh --emulator <id>`, which makes the server and a
// key that is worthless once the server has stopped.
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shelltakt/core/storage/tables.dart';
import 'package:shelltakt/features/connections/data/connection_repository.dart';
import 'package:shelltakt/features/ssh/data/key_repository.dart';
import 'package:shelltakt/features/ssh/data/trusted_host_repository.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';
import 'package:shelltakt/features/terminal/presentation/terminal_viewport.dart';

import '../test/support/builders.dart';
import 'support.dart';

const _port = int.fromEnvironment('SSH_CHECK_PORT');
const _user = String.fromEnvironment('SSH_CHECK_USER');
const _key = String.fromEnvironment('SSH_CHECK_KEY');
const _fingerprint = String.fromEnvironment('SSH_CHECK_FINGERPRINT');

/// The computer, as an Android emulator sees it.
const _host = '10.0.2.2';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Opens a session, answers the question about the host and runs [body].
  /// Leaves nothing behind on the device.
  Future<void> withSession(
    WidgetTester tester,
    Future<void> Function(DeviceApp app) body, {
    bool useTmux = false,
  }) async {
    final app = await DeviceApp.start(tester);
    final connections = app.container.read(connectionRepositoryProvider);
    final keys = app.container.read(keyRepositoryProvider);
    final hosts = app.container.read(trustedHostRepositoryProvider);
    final key = await keys.import(
      name: 'integration test',
      text: utf8.decode(base64Decode(_key)),
    );
    final profile =
        buildProfile(
          id: 'ssh-integration-test',
          host: _host,
          port: _port,
          username: _user,
        ).copyWith(
          authMethod: AuthMethod.privateKey,
          keyId: Value(key.id),
          useTmux: useTmux,
        );
    try {
      await connections.save(profile);
      await app.tap(find.text(profile.name));
      await app.waitFor(find.text(app.l10n.hostKeyTitle));
      expect(find.textContaining(_fingerprint), findsOneWidget);
      expect(app.session.isConnected, isFalse);
      await app.tap(find.text(app.l10n.hostKeyTrust));
      await app.waitForOutput(r'check$');
      await body(app);
      app.session.disconnect();
      await tester.pump(const Duration(seconds: 1));
    } finally {
      await connections.delete(profile);
      await keys.delete(key);
      final host = await hosts.find(_host, _port);
      if (host != null) await hosts.remove(host);
    }
  }

  testWidgets('asks about the host once and runs commands', (tester) async {
    await withSession(tester, (app) async {
      await app.run('echo räksmörgås');
      await app.waitForOutput('\nräksmörgås');
      final terminal = app.session.terminal;
      await app.run('size');
      await app.waitForOutput('${terminal.viewHeight} ${terminal.viewWidth}');

      // The key is trusted now, so there is no question the second time.
      app.session.disconnect();
      await app.waitUntil(() => !app.session.isConnected, 'the disconnect');
      await app.session.connect();
      await app.waitUntil(() => app.session.isConnected, 'the reconnect');
      expect(find.text(app.l10n.hostKeyTitle), findsNothing);
    });
  });

  testWidgets('comes back after an interruption and runs nothing again', (
    tester,
  ) async {
    await withSession(tester, (app) async {
      await app.run('echo once');
      await app.waitForOutput('\nonce');
      await app.run('drop');
      await app.waitUntil(() => !app.session.isConnected, 'the interruption');
      await app.write('echo draft');
      await app.waitUntil(() => app.session.isConnected, 'the reconnect');
      expect('\nonce'.allMatches(app.terminalText), hasLength(1));
      expect(app.session.editor.text.text, 'echo draft');
      await app.tap(find.text(app.l10n.editorRun));
      await app.waitForOutput('\ndraft');
    });
  });

  testWidgets('a swipe in tmux leaves the command line alone', (tester) async {
    await withSession(tester, useTmux: true, (app) async {
      if (!app.session.isFullScreenProgram) {
        return markTestSkipped('tmux is not installed on the computer');
      }
      expect(find.byTooltip(app.l10n.editorAppRunning), findsNothing);
      await tester.drag(find.byType(TerminalViewport), const Offset(-60, 200));
      await tester.pump(const Duration(milliseconds: 350));
      await app.run('echo räksmörgås');
      await app.waitForOutput('\nräksmörgås');
    });
  });

  testWidgets('sends a file and fetches it unchanged', (tester) async {
    await withSession(tester, (app) async {
      final files = await app.session.openFiles();
      final path = '${await files.home()}/from the phone';
      final contents = utf8.encode('räksmörgås');
      await files.write(
        path,
        Stream.value(contents),
        onProgress: (_) {},
        onOverwrite: () => fail('nothing is replaced'),
        cancel: CancelSignal(),
      );
      final parts = await files.read(path).toList();
      expect(parts.expand((part) => part), contents);
      await files.close();
    });
  });
}
