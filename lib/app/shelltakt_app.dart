import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design_system/app_theme.dart';
import '../features/app_lock/app_lock_gate.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/terminal/presentation/terminal_style.dart';
import '../l10n/generated/app_localizations.dart';
import 'device_sync.dart';
import 'router.dart';

class ShellTaktApp extends ConsumerWidget {
  const ShellTaktApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ref.watch(appColorsProvider);
    final languageCode = ref.watch(
      settingsProvider.select((s) => s.languageCode),
    );
    final theme = AppTheme.build(colors);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      // Light mode is prepared for in the tokens but not designed yet.
      themeMode: ThemeMode.dark,
      theme: theme,
      darkTheme: theme,
      locale: languageCode == null ? null : Locale(languageCode),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.overlay(colors),
        child: DeviceSync(child: AppLockGate(child: child!)),
      ),
    );
  }
}
