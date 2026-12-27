import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/app_info.dart';
import '../../../core/navigation/routes.dart';
import '../../../design_system/components/settings_rows.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../editor/presentation/input_mode_switch.dart';
import '../application/settings_controller.dart';
import '../domain/app_settings.dart';
import 'settings_scaffold.dart';

String terminalFontName(AppLocalizations l10n, TerminalFont font) =>
    switch (font) {
      TerminalFont.jetBrainsMono => AppTypography.monoFamily,
      TerminalFont.system => l10n.fontSystem,
    };

/// Figma: 40 Settings.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final appearance = settings.appearance;
    return SettingsPage(
      title: l10n.settingsTitle,
      children: [
        SettingsGroup(
          title: l10n.settingsGroupTerminal,
          children: [
            SettingsRow(
              icon: Icons.palette_rounded,
              label: l10n.settingsAppearance,
              supporting: l10n.settingsAppearanceValue(
                appearance.amoled
                    ? l10n.settingsThemeAmoled
                    : l10n.settingsThemeDark,
                terminalFontName(l10n, appearance.font),
                appearance.fontSize.round(),
              ),
              onTap: () => context.push(Routes.appearance),
            ),
            SettingsRow(
              icon: Icons.terminal_rounded,
              label: l10n.settingsTerminal,
              supporting: l10n.settingsScrollbackValue(
                formatCount(l10n, settings.terminal.scrollbackLines),
              ),
              onTap: () => context.push(Routes.terminalSettings),
            ),
            SettingsRow(
              icon: Icons.keyboard_rounded,
              label: l10n.settingsKeyboard,
              supporting: l10n.settingsKeyboardValue(
                inputModeName(l10n, settings.keyboard.defaultMode),
              ),
              onTap: () => context.push(Routes.keyboard),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.settingsGroupConnection,
          children: [
            SettingsRow(
              icon: Icons.dns_rounded,
              label: l10n.settingsConnections,
              supporting: l10n.settingsConnectionsHint,
              onTap: () => context.push(Routes.connectionSettings),
            ),
            SettingsRow(
              icon: Icons.shield_rounded,
              label: l10n.settingsSecurity,
              supporting: l10n.settingsSecurityHint,
              onTap: () => context.push(Routes.security),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.settingsGroupGeneral,
          children: [
            SettingsChoiceRow(
              icon: Icons.translate_rounded,
              label: l10n.settingsLanguage,
              // An empty code follows the device.
              options: const ['', 'sv', 'en'],
              selected: settings.languageCode ?? '',
              labelOf: (code) => switch (code) {
                'sv' => l10n.settingsLanguageSwedish,
                'en' => l10n.settingsLanguageEnglish,
                _ => l10n.settingsLanguageSystem,
              },
              onChanged: (code) => ref
                  .read(settingsProvider.notifier)
                  .update((s) => s.withLanguage(code.isEmpty ? null : code)),
            ),
            SettingsRow(
              icon: Icons.info_rounded,
              label: l10n.settingsAbout,
              value: appVersion,
              onTap: () => context.push(Routes.about),
            ),
          ],
        ),
      ],
    );
  }
}

/// "10 000" in Swedish, "10,000" in English.
String formatCount(AppLocalizations l10n, int count) =>
    NumberFormat.decimalPattern(l10n.localeName).format(count);
