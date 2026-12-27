import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/sessions/application/session_manager.dart';
import 'package:shelltakt/features/sessions/application/terminal_session.dart';
import 'package:shelltakt/l10n/generated/app_localizations.dart';
import 'package:shelltakt/main.dart' as app;

/// The real app on a real device: real storage, plugins and system keyboard.
class DeviceApp {
  DeviceApp._(this.tester);

  final WidgetTester tester;

  static Future<DeviceApp> start(WidgetTester tester) async {
    await app.main();
    final device = DeviceApp._(tester);
    await device.waitFor(find.byType(NavigationBar));
    return device;
  }

  BuildContext get _context => tester.element(find.byType(Scaffold).first);

  AppLocalizations get l10n => AppLocalizations.of(_context);

  ProviderContainer get container => ProviderScope.containerOf(_context);

  TerminalSession get session => container.read(sessionManagerProvider).active!;

  String get terminalText => session.terminal.buffer.getText();

  /// Pumps until [condition] holds. Not `pumpAndSettle`, because the cursor
  /// blinks for ever.
  Future<void> waitUntil(bool Function() condition, String what) async {
    final deadline = DateTime.now().add(const Duration(seconds: 20));
    while (!condition()) {
      if (DateTime.now().isAfter(deadline)) fail('Waited in vain for $what');
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 350));
  }

  Future<void> waitFor(Finder finder) =>
      waitUntil(() => finder.hitTestable().evaluate().isNotEmpty, '$finder');

  Future<void> waitForOutput(String text) =>
      waitUntil(() => terminalText.contains(text), 'the output "$text"');

  Future<void> tap(Finder finder) async {
    await waitFor(finder);
    await tester.tap(finder.hitTestable().last);
    await tester.pump(const Duration(milliseconds: 350));
  }
}
