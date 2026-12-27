import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/settings_rows.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_scaffold.dart';
import '../application/keyboard_controller.dart';
import '../domain/toolbar_key.dart';
import 'key_names.dart';
import 'keyboard_toolbar.dart';

/// The rows a user can change.
enum KeyRow {
  first,
  second,
  extra;

  String name(AppLocalizations l10n) => switch (this) {
    first => l10n.customizeRow1,
    second => l10n.customizeRow2,
    extra => l10n.customizeExtra,
  };

  List<ToolbarKey> keysIn(KeyboardSettings settings) => switch (this) {
    first => settings.row1,
    second => settings.row2,
    extra => settings.extra,
  };

  bool isShownIn(KeyboardSettings settings) => switch (this) {
    first => settings.showRow1,
    second => settings.showRow2,
    extra => settings.showExtra,
  };

  KeyboardSettings withKeys(KeyboardSettings settings, List<ToolbarKey> keys) =>
      switch (this) {
        first => settings.copyWith(row1: keys),
        second => settings.copyWith(row2: keys),
        extra => settings.copyWith(extra: keys),
      };

  KeyboardSettings withVisibility(
    KeyboardSettings settings, {
    required bool isShown,
  }) => switch (this) {
    first => settings.copyWith(showRow1: isShown),
    second => settings.copyWith(showRow2: isShown),
    extra => settings.copyWith(showExtra: isShown),
  };
}

/// Chooses rows and opens them for editing, with the real toolbar as preview.
/// Figma: 35 Customize keys.
class CustomizeKeysScreen extends ConsumerStatefulWidget {
  const CustomizeKeysScreen({super.key});

  @override
  ConsumerState<CustomizeKeysScreen> createState() =>
      _CustomizeKeysScreenState();
}

class _CustomizeKeysScreenState extends ConsumerState<CustomizeKeysScreen> {
  final _preview = KeyboardController();

  @override
  void dispose() {
    _preview.dispose();
    super.dispose();
  }

  void _reset() => ref
      .read(settingsProvider.notifier)
      .updateKeyboard(
        (s) => s.copyWith(
          row1: KeyboardLayouts.row1,
          row2: KeyboardLayouts.row2,
          extra: KeyboardLayouts.extra,
          showRow1: true,
          showRow2: true,
          showExtra: false,
          ctrlShortcuts: true,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider.select((s) => s.keyboard));
    final controller = ref.read(settingsProvider.notifier);
    return SettingsPage(
      title: l10n.customizeTitle,
      actions: [TextButton(onPressed: _reset, child: Text(l10n.actionReset))],
      children: [
        Text(
          l10n.customizeBody,
          style: AppTypography.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        KeyboardToolbar(
          controller: _preview,
          settings: settings,
          onKey: (_) {},
          onCtrlLetter: (_) {},
        ),
        const SizedBox(height: AppSpacing.s16),
        SettingsGroup(
          children: [
            for (final row in KeyRow.values)
              SettingsRow(
                label: row.name(l10n),
                supporting: _describe(l10n, row.keysIn(settings)),
                trailing: Switch(
                  value: row.isShownIn(settings),
                  onChanged: (v) => controller.updateKeyboard(
                    (s) => row.withVisibility(s, isShown: v),
                  ),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _EditRowScreen(row: row),
                  ),
                ),
              ),
          ],
        ),
        SettingsGroup(
          children: [
            SettingsSwitchRow(
              label: l10n.customizeCtrl,
              supporting: l10n.customizeCtrlHint,
              value: settings.ctrlShortcuts,
              onChanged: (v) => controller.updateKeyboard(
                (s) => s.copyWith(ctrlShortcuts: v),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _describe(AppLocalizations l10n, List<ToolbarKey> keys) => keys.isEmpty
      ? l10n.customizeEditRow(0)
      : keys.map((key) => key.label).join('  ');
}

/// Figma: 36 Reorder keys.
class _EditRowScreen extends ConsumerWidget {
  const _EditRowScreen({required this.row});

  final KeyRow row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final keys = row.keysIn(
      ref.watch(settingsProvider.select((s) => s.keyboard)),
    );
    void save(List<ToolbarKey> updated) => ref
        .read(settingsProvider.notifier)
        .updateKeyboard((s) => row.withKeys(s, updated));

    return Scaffold(
      appBar: AppBar(title: Text(row.name(l10n))),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.customizeAdd),
        onPressed: () async {
          final key = await _pickKey(context, keys);
          if (key != null) save([...keys, key]);
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Text(
              keys.isEmpty ? l10n.customizeEmptyRow : l10n.customizeOrderHint,
              style: AppTypography.body.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: ReorderableListView(
              padding: const EdgeInsets.only(bottom: 96),
              onReorderItem: (from, to) {
                final updated = [...keys];
                updated.insert(to, updated.removeAt(from));
                save(updated);
              },
              children: [
                for (final key in keys)
                  _buildKey(context, l10n, key, () {
                    save([...keys]..remove(key));
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKey(
    BuildContext context,
    AppLocalizations l10n,
    ToolbarKey key,
    VoidCallback onRemove,
  ) => Dismissible(
    key: ValueKey(key),
    onDismissed: (_) => onRemove(),
    child: ListTile(
      leading: SizedBox(
        width: AppSpacing.s48,
        child: Text(key.label, style: AppTypography.keyboardKey),
      ),
      title: Text(keyName(l10n, key), style: AppTypography.body),
      trailing: ShellTaktIconButton(
        icon: Icons.remove_circle_outline_rounded,
        label: l10n.customizeRemove(keyName(l10n, key)),
        onPressed: onRemove,
      ),
    ),
  );

  Future<ToolbarKey?> _pickKey(BuildContext context, List<ToolbarKey> used) =>
      showShellTaktSheet<ToolbarKey>(
        context,
        title: AppLocalizations.of(context).customizeAdd,
        builder: (context) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          child: Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final key in ToolbarKey.values)
                if (!used.contains(key))
                  ActionChip(
                    label: Text(key.label, style: AppTypography.keyboardKey),
                    tooltip: keyName(AppLocalizations.of(context), key),
                    onPressed: () => Navigator.pop(context, key),
                  ),
            ],
          ),
        ),
      );
}
