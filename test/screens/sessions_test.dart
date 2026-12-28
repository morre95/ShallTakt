import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/core/platform/device_service.dart';
import 'package:shelltakt/design_system/components/buttons.dart';
import 'package:shelltakt/features/editor/presentation/run_button.dart';
import 'package:shelltakt/features/sessions/application/session_manager.dart';
import 'package:shelltakt/features/sessions/application/terminal_session.dart';
import 'package:shelltakt/features/settings/domain/app_settings.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';

import '../support/app.dart';
import '../support/builders.dart';
import '../support/fakes.dart';

void main() {
  late FakeConnector connector;
  late FakeDeviceService device;

  setUp(() {
    connector = FakeConnector();
    device = FakeDeviceService();
  });

  /// Opens a terminal on each of two servers. The second is shown.
  Future<TestApp> openTwo(
    WidgetTester tester, {
    AppSettings settings = const AppSettings(),
  }) async {
    final app = await TestApp.start(
      tester,
      connector: connector,
      device: device,
      settings: settings,
      connections: [
        buildProfile(),
        buildProfile(id: 'web', name: 'Webbserver', host: 'web.example.org'),
      ],
    );
    await app.tapText('Hemservern');
    app.sendBack();
    await app.settle();
    await app.tapText('Webbserver');
    return app;
  }

  List<TerminalSession> sessionsOf(TestApp app) =>
      app.container.read(sessionManagerProvider).sessions;

  Future<void> openSwitcher(TestApp app) =>
      app.tap(find.byIcon(Icons.layers_rounded).last);

  group('the switcher', () {
    testWidgets('lists every session and shows the chosen one', (tester) async {
      final app = await openTwo(tester);
      app.session.editor.replaceAll('draft on web');
      await openSwitcher(app);
      expect(find.widgetWithText(ListTile, 'Hemservern'), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'Webbserver'), findsOneWidget);

      await app.tap(find.widgetWithText(ListTile, 'Hemservern'));
      expect(app.session.label, 'Hemservern');
      expect(app.session.editor.isEmpty, isTrue);
      expect(sessionsOf(app).last.editor.text.text, 'draft on web');
    });

    testWidgets('sends input to the session that is shown', (tester) async {
      final app = await openTwo(tester);
      await openSwitcher(app);
      await app.tap(find.widgetWithText(ListTile, 'Hemservern'));
      app.session.editor.replaceAll('uptime');
      await app.settle();
      await app.tap(find.byType(RunButton));
      expect(connector.transports.first.sent, 'uptime\r');
      expect(connector.transports.last.sent, isEmpty);
    });

    testWidgets('opens one more session on the same server', (tester) async {
      final app = await openTwo(tester);
      await openSwitcher(app);
      await app.tapText(app.l10n.sessionsNewOn('Webbserver'));
      expect(sessionsOf(app), hasLength(3));
      expect(app.session.label, 'Webbserver, 2');
      expect(connector.requests.last.profile.id, 'web');
    });
  });

  group('renaming', () {
    Future<void> openDialog(TestApp app) async {
      await app.tapTooltip(app.l10n.actionMore);
      await app.tapText(app.l10n.actionRename);
    }

    testWidgets('changes the session but not the connection', (tester) async {
      final app = await openTwo(tester);
      await openDialog(app);
      await tester.enterText(find.byType(EditableText).last, '  Loggar ');
      await app.settle();
      await app.tapText(app.l10n.actionSave);
      expect(app.session.label, 'Loggar');
      expect(find.text('Loggar'), findsOneWidget);
      expect(
        (await app.savedConnections()).map((c) => c.name),
        unorderedEquals(['Hemservern', 'Webbserver']),
      );
    });

    testWidgets('needs a name', (tester) async {
      final app = await openTwo(tester);
      await openDialog(app);
      await tester.enterText(find.byType(EditableText).last, '   ');
      await app.settle();
      final save = find.widgetWithText(ShellTaktButton, app.l10n.actionSave);
      expect(tester.widget<ShellTaktButton>(save).onPressed, isNull);
      await app.tapText(app.l10n.actionCancel);
      expect(app.session.label, 'Webbserver');
    });
  });

  group('the button in the notification', () {
    const defaults = AppSettings();
    final settings = defaults.copyWith(
      connection: defaults.connection.copyWith(keepAliveInBackground: true),
      // The question must come even for those who have turned it off.
      security: defaults.security.copyWith(confirmClose: false),
    );

    testWidgets('disconnects all sessions after a question', (tester) async {
      final app = await openTwo(tester, settings: settings);
      expect(device.disconnectLabel, app.l10n.notificationDisconnect(2));

      device
        ..emit(DeviceEvent.disconnectRequested)
        ..emit(DeviceEvent.disconnectRequested);
      await app.settle();
      expect(find.text(app.l10n.disconnectAllTitle(2)), findsOneWidget);
      expect(sessionsOf(app).every((s) => s.isConnected), isTrue);

      await app.tapText(app.l10n.notificationDisconnect(2));
      expect(sessionsOf(app).any((s) => s.isConnected), isFalse);
      expect(sessionsOf(app), hasLength(2));
      expect(device.notificationTitle, isNull);
    });

    testWidgets('changes nothing when the user backs out', (tester) async {
      final app = await openTwo(tester, settings: settings);
      device.emit(DeviceEvent.disconnectRequested);
      await app.settle();
      await app.tapText(app.l10n.actionCancel);
      expect(sessionsOf(app).every((s) => s.isConnected), isTrue);
    });
  });

  testWidgets('the notification stays while a session reconnects', (
    tester,
  ) async {
    const defaults = AppSettings();
    final app = await openTwo(
      tester,
      settings: defaults.copyWith(
        connection: defaults.connection.copyWith(keepAliveInBackground: true),
      ),
    );
    device.emit(DeviceEvent.networkLost);
    for (final transport in [...connector.transports]) {
      transport.end(ShellEnd.lost);
    }
    await app.settle();
    expect(device.notificationTitle, app.l10n.notificationTitle(2));
    expect(find.text(app.l10n.terminalWaitingForNetwork), findsOneWidget);

    device.emit(DeviceEvent.networkAvailable);
    await app.settle();
    expect(sessionsOf(app).every((s) => s.isConnected), isTrue);
    expect(connector.transports, hasLength(4));
    expect(connector.last.sent, isEmpty);
  });

  testWidgets('says that the last command is still running', (tester) async {
    final app = await openTwo(tester);
    connector.last.emit(r'alex@web:~$ ');
    await app.settle();
    app.session.editor.replaceAll('sleep 60');
    await app.settle();
    await app.tap(find.byType(RunButton));
    connector.last.emit('sleep 60\r\n');
    await app.settle();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(app.l10n.editorBusy), findsOneWidget);

    connector.last.emit(r'alex@web:~$ ');
    await app.settle();
    expect(find.text(app.l10n.editorBusy), findsNothing);
  });
}
