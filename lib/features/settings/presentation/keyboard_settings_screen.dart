import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/routes.dart';
import '../../../core/storage/tables.dart';
import '../../../design_system/components/settings_rows.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../editor/presentation/input_mode_switch.dart';
import '../application/settings_controller.dart';
import '../domain/app_settings.dart';
import 'settings_scaffold.dart';

/// Figma: 43 Keyboard settings.
class KeyboardSettingsScreen extends ConsumerWidget {
  const KeyboardSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider.select((s) => s.keyboard));
    final controller = ref.read(settingsProvider.notifier);
    return SettingsPage(
      title: l10n.settingsKeyboard,
      children: [
        SettingsGroup(
          title: l10n.keyboardInput,
          children: [
            SettingsChoiceRow(
              label: l10n.keyboardDefaultMode,
              options: InputMode.values,
              selected: settings.defaultMode,
              labelOf: (mode) => inputModeName(l10n, mode),
              onChanged: (v) =>
                  controller.updateKeyboard((s) => s.copyWith(defaultMode: v)),
            ),
            SettingsChoiceRow(
              label: l10n.keyboardEnter,
              options: const [false, true],
              selected: settings.enterRuns,
              labelOf: (runs) =>
                  runs ? l10n.keyboardEnterRun : l10n.keyboardEnterNewline,
              onChanged: (v) =>
                  controller.updateKeyboard((s) => s.copyWith(enterRuns: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.keyboardRows,
          children: [
            SettingsSwitchRow(
              label: l10n.keyboardRow1,
              value: settings.showRow1,
              onChanged: (v) =>
                  controller.updateKeyboard((s) => s.copyWith(showRow1: v)),
            ),
            SettingsSwitchRow(
              label: l10n.keyboardRow2,
              value: settings.showRow2,
              onChanged: (v) =>
                  controller.updateKeyboard((s) => s.copyWith(showRow2: v)),
            ),
            SettingsRow(
              label: l10n.keyboardCustomize,
              supporting: l10n.keyboardCustomizeHint,
              onTap: () => context.push(Routes.customizeKeys),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.keyboardFeel,
          children: [
            SettingsSwitchRow(
              label: l10n.keyboardHaptics,
              value: settings.haptics,
              onChanged: (v) =>
                  controller.updateKeyboard((s) => s.copyWith(haptics: v)),
            ),
            SettingsChoiceRow(
              label: l10n.keyboardRepeat,
              options: KeyRepeat.values,
              selected: settings.repeat,
              labelOf: (repeat) => switch (repeat) {
                KeyRepeat.off => l10n.repeatOff,
                KeyRepeat.slow => l10n.repeatSlow,
                KeyRepeat.normal => l10n.repeatNormal,
                KeyRepeat.fast => l10n.repeatFast,
              },
              onChanged: (v) =>
                  controller.updateKeyboard((s) => s.copyWith(repeat: v)),
            ),
            SettingsSwitchRow(
              label: l10n.keyboardLock,
              value: settings.longPressLocks,
              onChanged: (v) => controller.updateKeyboard(
                (s) => s.copyWith(longPressLocks: v),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
