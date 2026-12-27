import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shelltakt/app/app_shell.dart';
import 'package:shelltakt/app/router.dart';
import 'package:shelltakt/core/navigation/routes.dart';
import 'package:shelltakt/core/storage/tables.dart';
import 'package:shelltakt/features/keyboard/domain/toolbar_key.dart';
import 'package:shelltakt/features/settings/domain/app_settings.dart';

import '../support/app.dart';
import '../support/builders.dart';
import '../support/fakes.dart';

void main() {
  Future<void> show(TestApp app, String route) async {
    app.container.read(routerProvider).go(route);
    await app.settle();
  }

  testWidgets('changes the default input mode', (tester) async {
    final app = await TestApp.start(tester);
    await show(app, Routes.keyboard);
    await app.tapText(app.l10n.keyboardDefaultMode);
    await app.tapText(app.l10n.modeDirect);
    expect(app.settings.keyboard.defaultMode, InputMode.direct);
  });

  testWidgets('switches language at once', (tester) async {
    final app = await TestApp.start(tester);
    await show(app, Routes.settings);
    await app.tapText(app.l10n.settingsLanguage);
    await app.tapText(app.l10n.settingsLanguageEnglish);
    expect(find.text('Settings'), findsWidgets);
    expect(app.settings.languageCode, 'en');
  });

  testWidgets('removes a key from a row', (tester) async {
    final app = await TestApp.start(tester);
    await show(app, Routes.customizeKeys);
    await app.tapText(app.l10n.customizeRow1);
    await app.tapTooltip(app.l10n.customizeRemove(app.l10n.keyEscape));
    expect(app.settings.keyboard.row1, isNot(contains(ToolbarKey.escape)));
  });

  group('app lock', () {
    const defaults = AppSettings();
    final locked = defaults.copyWith(
      security: defaults.security.copyWith(appLock: true),
    );

    testWidgets('hides everything until the user is confirmed', (tester) async {
      final user = FakeAuthenticator(isConfirmed: false);
      final app = await TestApp.start(
        tester,
        settings: locked,
        authenticator: user,
        connections: [buildProfile()],
      );
      expect(find.text(app.l10n.securityLocked), findsOneWidget);
      expect(find.text('Hemservern').hitTestable(), findsNothing);

      user.isConfirmed = true;
      await app.tapText(app.l10n.securityUnlock);
      expect(find.text(app.l10n.securityLocked), findsNothing);
      expect(find.text('Hemservern'), findsOneWidget);
    });

    testWidgets('locks again when the app is left', (tester) async {
      final user = FakeAuthenticator();
      final app = await TestApp.start(
        tester,
        settings: locked,
        authenticator: user,
      );
      expect(find.byType(AppShell), findsOneWidget);
      user.isConfirmed = false;
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await app.settle();
      expect(find.text(app.l10n.securityLocked), findsOneWidget);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await app.settle();
      expect(find.text(app.l10n.securityLocked), findsOneWidget);
      expect(user.questions, 2);
    });

    testWidgets('cannot be turned on without a screen lock', (tester) async {
      final app = await TestApp.start(
        tester,
        authenticator: FakeAuthenticator(isSupported: false),
      );
      await show(app, Routes.security);
      await app.tapText(app.l10n.securityLock);
      expect(app.settings.security.appLock, isFalse);
      expect(find.text(app.l10n.securityLockUnavailable), findsOneWidget);
    });
  });

  group('the device', () {
    testWidgets('hides the app from screenshots when asked', (tester) async {
      final device = FakeDeviceService();
      final app = await TestApp.start(tester, device: device);
      expect(device.isSecure, isFalse);
      await show(app, Routes.security);
      await app.tapText(app.l10n.securityHide);
      expect(device.isSecure, isTrue);
    });

    testWidgets('runs the service only while a server is connected', (
      tester,
    ) async {
      const defaults = AppSettings();
      final device = FakeDeviceService();
      final connector = FakeConnector();
      final app = await TestApp.start(
        tester,
        device: device,
        connector: connector,
        settings: defaults.copyWith(
          connection: defaults.connection.copyWith(keepAliveInBackground: true),
        ),
        connections: [buildProfile()],
      );
      expect(device.notificationTitle, isNull);
      await app.tapText('Hemservern');
      expect(device.notificationTitle, app.l10n.notificationTitle(1));
      expect(device.isScreenKeptOn, isTrue);
      await app.session.disconnect();
      await app.settle();
      expect(device.notificationTitle, isNull);
    });
  });

  testWidgets('back goes to the first tab before it leaves', (tester) async {
    final app = await TestApp.start(tester);
    await app.tapText(app.l10n.navSettings);
    app.sendBack();
    await app.settle();
    final shell = tester.widget<AppShell>(find.byType(AppShell)).shell;
    expect(shell.currentIndex, 0);
    expect(
      GoRouter.of(tester.element(find.byType(AppShell))).canPop(),
      isFalse,
    );
  });
}
