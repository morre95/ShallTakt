import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/components/settings_rows.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../terminal/presentation/font_size_sheet.dart';
import '../../terminal/presentation/terminal_style.dart';
import '../application/settings_controller.dart';
import '../domain/app_settings.dart';
import 'settings_scaffold.dart';
import 'settings_screen.dart';

/// Figma: 41 Appearance.
class AppearanceScreen extends ConsumerWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider.select((s) => s.appearance));
    final controller = ref.read(settingsProvider.notifier);
    return SettingsPage(
      title: l10n.settingsAppearance,
      children: [
        const _Preview(),
        const SizedBox(height: AppSpacing.s20),
        SettingsGroup(
          title: l10n.appearanceTheme,
          children: [
            SettingsSwitchRow(
              label: l10n.appearanceAmoled,
              supporting: l10n.appearanceAmoledHint,
              value: settings.amoled,
              onChanged: (v) =>
                  controller.updateAppearance((s) => s.copyWith(amoled: v)),
            ),
            SettingsChoiceRow(
              label: l10n.appearanceScheme,
              options: TerminalScheme.values,
              selected: settings.scheme,
              labelOf: (scheme) => switch (scheme) {
                TerminalScheme.shellTakt => l10n.schemeShellTakt,
                TerminalScheme.highContrast => l10n.schemeContrast,
                TerminalScheme.muted => l10n.schemeMuted,
              },
              onChanged: (v) =>
                  controller.updateAppearance((s) => s.copyWith(scheme: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.appearanceText,
          children: [
            SettingsChoiceRow(
              label: l10n.appearanceFont,
              options: TerminalFont.values,
              selected: settings.font,
              labelOf: (font) => terminalFontName(l10n, font),
              onChanged: (v) =>
                  controller.updateAppearance((s) => s.copyWith(font: v)),
            ),
            SettingsRow(
              label: l10n.appearanceSize,
              value: l10n.appearanceSizeValue(settings.fontSize.round()),
              onTap: () => showFontSizeSheet(context),
            ),
            SettingsChoiceRow(
              label: l10n.appearanceLineHeight,
              options: AppearanceSettings.lineHeights,
              selected: settings.lineHeight,
              labelOf: NumberFormat('0.0', l10n.localeName).format,
              onChanged: (v) =>
                  controller.updateAppearance((s) => s.copyWith(lineHeight: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.appearanceCursor,
          children: [
            SettingsChoiceRow(
              label: l10n.appearanceCursorShape,
              options: CursorShape.values,
              selected: settings.cursorShape,
              labelOf: (shape) => switch (shape) {
                CursorShape.block => l10n.cursorBlock,
                CursorShape.underline => l10n.cursorUnderline,
                CursorShape.bar => l10n.cursorBar,
              },
              onChanged: (v) => controller.updateAppearance(
                (s) => s.copyWith(cursorShape: v),
              ),
            ),
            SettingsSwitchRow(
              label: l10n.appearanceCursorBlink,
              value: settings.cursorBlink,
              onChanged: (v) => controller.updateAppearance(
                (s) => s.copyWith(cursorBlink: v),
              ),
            ),
            SettingsSwitchRow(
              label: l10n.appearanceHeader,
              value: settings.showHeader,
              onChanged: (v) =>
                  controller.updateAppearance((s) => s.copyWith(showHeader: v)),
            ),
          ],
        ),
      ],
    );
  }
}

/// Shows the chosen font and colors on a few lines of terminal text.
class _Preview extends ConsumerWidget {
  const _Preview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    final theme = ref.watch(terminalThemeProvider);
    final style = terminalStyleFor(appearance, appearance.fontSize);
    TextSpan span(String text, Color color) => TextSpan(
      text: text,
      style: TextStyle(color: color),
    );
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s12),
        decoration: BoxDecoration(
          color: theme.background,
          borderRadius: AppRadius.large,
          border: Border.all(color: context.colors.borderDefault),
        ),
        child: Text.rich(
          textScaler: TextScaler.noScaling,
          maxLines: 2,
          overflow: TextOverflow.clip,
          TextSpan(
            style: style.toTextStyle(color: theme.foreground),
            children: [
              span('alex@home', theme.green),
              const TextSpan(text: ':'),
              span('~', theme.blue),
              const TextSpan(text: r'$ ls /srv'),
              span('\nbackup  media  webb', theme.blue),
            ],
          ),
        ),
      ),
    );
  }
}
