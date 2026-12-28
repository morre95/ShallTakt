import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shelltakt/core/storage/tables.dart';
import 'package:shelltakt/features/connections/data/connection_repository.dart';
import 'package:shelltakt/features/editor/presentation/editor_field.dart';
import 'package:shelltakt/features/keyboard/presentation/keyboard_toolbar.dart';
import 'package:shelltakt/features/keyboard/presentation/terminal_key.dart';
import 'package:shelltakt/features/ssh/data/credential_store.dart';

import '../test/support/builders.dart';
import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the demo runs commands in both modes and survives leaving', (
    tester,
  ) async {
    final app = await DeviceApp.start(tester);
    await app.tap(find.text(app.l10n.connectionsDemo));
    await app.waitForOutput('demo@shelltakt');

    // Editor mode: nothing runs until Run is pressed.
    await app.tap(find.byType(EditorField));
    await app.write('echo räksmörgås');
    expect(app.terminalText, isNot(contains('räksmörgås')));
    await app.tap(find.text(app.l10n.editorRun));
    await app.waitForOutput('\nräksmörgås');

    // Direct mode: keys go straight to the shell.
    await app.tap(find.byIcon(Icons.bolt_rounded));
    expect(app.session.mode, InputMode.direct);
    await app.tap(find.widgetWithText(TerminalKey, 'Ctrl'));
    await app.tap(find.widgetWithText(TerminalKey, 'C'));
    await app.waitForOutput('^C');

    // Leaving the terminal keeps the session.
    final session = app.session;
    await tester.binding.handlePopRoute();
    await app.waitFor(find.byType(NavigationBar));
    expect(session.isConnected, isTrue);
    await app.tap(find.text(app.l10n.navSessions));
    await app.tap(find.text(session.label));
    await app.waitFor(find.byType(KeyboardToolbar));
    expect(app.session, same(session));
    session.disconnect();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('sessions keep their own drafts while the app is hidden', (
    tester,
  ) async {
    final app = await DeviceApp.start(tester);
    await app.tap(find.text(app.l10n.connectionsDemo));
    await app.waitForOutput('demo@shelltakt');
    final first = app.session;
    await app.write('echo first');

    await app.tap(find.byIcon(Icons.layers_rounded));
    await app.tap(find.text(app.l10n.sessionsNewOn(first.profile.name)));
    await app.waitUntil(() => app.session.isConnected, 'the second session');
    final second = app.session;
    expect(second, isNot(same(first)));
    expect(second.editor.text.text, isEmpty);
    await app.write('echo second');

    await app.hideAndShow();
    expect([first.isConnected, second.isConnected], [true, true]);
    expect(second.editor.text.text, 'echo second');

    await app.tap(find.byIcon(Icons.layers_rounded));
    await app.tap(find.text(first.label));
    await app.tap(find.text(app.l10n.editorRun));
    await app.waitForOutput('\nfirst');
    expect(second.terminal.buffer.getText(), isNot(contains('second')));
    first.disconnect();
    second.disconnect();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('passwords are kept by the secure storage of the device', (
    tester,
  ) async {
    final app = await DeviceApp.start(tester);
    final credentials = app.container.read(credentialStoreProvider);
    final connections = app.container.read(connectionRepositoryProvider);
    final profile = buildProfile(
      id: 'integration-test',
    ).copyWith(keyId: const Value(null));
    try {
      await connections.save(profile);
      await credentials.savePassword(profile.id, 'hemligt åäö');
      expect(await credentials.password(profile.id), 'hemligt åäö');
      await app.waitFor(find.text(profile.name));
    } finally {
      await connections.delete(profile);
    }
    expect(await credentials.password(profile.id), isNull);
  });
}
