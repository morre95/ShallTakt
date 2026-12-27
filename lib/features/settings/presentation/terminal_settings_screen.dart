import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/components/settings_rows.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/settings_controller.dart';
import '../domain/app_settings.dart';
import 'settings_scaffold.dart';
import 'settings_screen.dart';

/// Figma: 42 Terminal settings.
class TerminalSettingsScreen extends ConsumerWidget {
  const TerminalSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider.select((s) => s.terminal));
    final controller = ref.read(settingsProvider.notifier);
    return SettingsPage(
      title: l10n.settingsTerminal,
      children: [
        SettingsGroup(
          title: l10n.terminalDisplay,
          children: [
            SettingsChoiceRow(
              label: l10n.terminalScrollback,
              supporting: l10n.terminalScrollbackHint,
              options: TerminalSettings.scrollbackOptions,
              selected: settings.scrollbackLines,
              labelOf: (count) => formatCount(l10n, count),
              onChanged: (v) => controller.updateTerminal(
                (s) => s.copyWith(scrollbackLines: v),
              ),
            ),
            SettingsSwitchRow(
              label: l10n.terminalKeepAwake,
              supporting: l10n.terminalKeepAwakeHint,
              value: settings.keepScreenOn,
              onChanged: (v) =>
                  controller.updateTerminal((s) => s.copyWith(keepScreenOn: v)),
            ),
            SettingsSwitchRow(
              label: l10n.terminalPinch,
              value: settings.pinchZoom,
              onChanged: (v) =>
                  controller.updateTerminal((s) => s.copyWith(pinchZoom: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.terminalClipboard,
          children: [
            SettingsSwitchRow(
              label: l10n.terminalCopyOnSelect,
              value: settings.copyOnSelect,
              onChanged: (v) =>
                  controller.updateTerminal((s) => s.copyWith(copyOnSelect: v)),
            ),
            SettingsChoiceRow(
              label: l10n.terminalPasteReview,
              options: PasteReview.values,
              selected: settings.pasteReview,
              labelOf: (review) => switch (review) {
                PasteReview.multiline => l10n.pasteReviewMultiline,
                PasteReview.always => l10n.pasteReviewAlways,
              },
              onChanged: (v) =>
                  controller.updateTerminal((s) => s.copyWith(pasteReview: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.terminalHistory,
          children: [
            SettingsSwitchRow(
              label: l10n.terminalHistoryPersist,
              supporting: l10n.terminalHistoryPersistHint,
              value: settings.persistHistory,
              onChanged: (v) => controller.updateTerminal(
                (s) => s.copyWith(persistHistory: v),
              ),
            ),
            SettingsChoiceRow(
              label: l10n.terminalHistoryLimit,
              options: TerminalSettings.historyLimitOptions,
              selected: settings.historyLimit,
              labelOf: (count) => formatCount(l10n, count),
              onChanged: (v) =>
                  controller.updateTerminal((s) => s.copyWith(historyLimit: v)),
            ),
          ],
        ),
      ],
    );
  }
}
