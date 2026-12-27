// Connects from an Android emulator to a real OpenSSH server on the computer.
// Started by `tool/ssh_check.sh --emulator <id>`, which makes the server and a
// key that is worthless once the server has stopped.
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shelltakt/core/storage/tables.dart';
import 'package:shelltakt/features/connections/data/connection_repository.dart';
import 'package:shelltakt/features/editor/presentation/editor_field.dart';
import 'package:shelltakt/features/ssh/data/key_repository.dart';
import 'package:shelltakt/features/ssh/data/trusted_host_repository.dart';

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

  testWidgets('connects, asks about the host once and runs commands', (
    tester,
  ) async {
    final app = await DeviceApp.start(tester);
    final connections = app.container.read(connectionRepositoryProvider);
    final keys = app.container.read(keyRepositoryProvider);
    final hosts = app.container.read(trustedHostRepositoryProvider);
    final key = await keys.import(
      name: 'integration test',
      text: utf8.decode(base64Decode(_key)),
    );
    final profile = buildProfile(
      id: 'ssh-integration-test',
      host: _host,
      port: _port,
      username: _user,
    ).copyWith(authMethod: AuthMethod.privateKey, keyId: Value(key.id));

    Future<void> run(String command) async {
      await tester.enterText(
        find.descendant(
          of: find.byType(EditorField),
          matching: find.byType(EditableText),
        ),
        command,
      );
      await tester.pump(const Duration(milliseconds: 300));
      await app.tap(find.text(app.l10n.editorRun));
    }

    try {
      await connections.save(profile);
      await app.tap(find.text(profile.name));

      await app.waitFor(find.text(app.l10n.hostKeyTitle));
      expect(find.textContaining(_fingerprint), findsOneWidget);
      expect(app.session.isConnected, isFalse);
      await app.tap(find.text(app.l10n.hostKeyTrust));

      await app.waitForOutput(r'check$ ');
      await run('echo räksmörgås');
      await app.waitForOutput('\nräksmörgås');
      final terminal = app.session.terminal;
      await run('size');
      await app.waitForOutput('${terminal.viewHeight} ${terminal.viewWidth}');

      // The key is trusted now, so there is no question the second time.
      app.session.disconnect();
      await app.waitUntil(() => !app.session.isConnected, 'the disconnect');
      await app.session.connect();
      await app.waitUntil(() => app.session.isConnected, 'the reconnect');
      expect(find.text(app.l10n.hostKeyTitle), findsNothing);
      app.session.disconnect();
      await tester.pump(const Duration(seconds: 1));
    } finally {
      await connections.delete(profile);
      await keys.delete(key);
      final host = await hosts.find(_host, _port);
      if (host != null) await hosts.remove(host);
    }
  });
}
