import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../../../core/storage/tables.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/form_fields.dart';
import '../../../design_system/components/settings_rows.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../editor/presentation/input_mode_switch.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../../ssh/data/key_repository.dart';
import '../../ssh/presentation/import_key_sheet.dart';

/// How to sign in: password or key.
class AuthenticationSection extends ConsumerWidget {
  const AuthenticationSection({
    required this.profile,
    required this.password,
    required this.hasSavedPassword,
    required this.savesPassword,
    required this.onSavesPasswordChanged,
    required this.onMethodChanged,
    required this.onKeyChanged,
    super.key,
  });

  final ConnectionProfile profile;
  final TextEditingController password;
  final bool hasSavedPassword;
  final bool savesPassword;
  final ValueChanged<bool> onSavesPasswordChanged;
  final ValueChanged<AuthMethod> onMethodChanged;
  final ValueChanged<String?> onKeyChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        SegmentedButton<AuthMethod>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: AuthMethod.password,
              label: Text(l10n.formPassword),
            ),
            ButtonSegment(
              value: AuthMethod.privateKey,
              label: Text(l10n.formKey),
            ),
          ],
          selected: {profile.authMethod},
          onSelectionChanged: (selection) => onMethodChanged(selection.single),
        ),
        if (profile.authMethod == AuthMethod.password)
          ..._buildPassword(l10n)
        else
          _buildKey(context, l10n, ref),
      ],
    );
  }

  List<Widget> _buildPassword(AppLocalizations l10n) => [
    SecretField(
      label: l10n.formPassword,
      controller: password,
      hint: l10n.formPasswordAsk,
      helper: hasSavedPassword
          ? l10n.formPasswordSaved
          : l10n.formPasswordHelper,
      showLabel: l10n.actionShowPassword,
      hideLabel: l10n.actionHidePassword,
    ),
    SettingsGroup(
      children: [
        SettingsSwitchRow(
          icon: Icons.lock_rounded,
          label: l10n.formSavePassword,
          value: savesPassword,
          onChanged: onSavesPasswordChanged,
        ),
      ],
    ),
  ];

  Widget _buildKey(BuildContext context, AppLocalizations l10n, WidgetRef ref) {
    final keys = ref.watch(sshKeysProvider).value ?? const <SshKey>[];
    final selected = keys.where((k) => k.id == profile.keyId).firstOrNull;
    return FormField<String>(
      // Rebuilt when the choice changes, so the error goes away.
      key: ValueKey(selected?.id),
      validator: (_) => selected == null ? l10n.formKeyNone : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsGroup(
            children: [
              SettingsRow(
                icon: Icons.key_rounded,
                label: selected?.name ?? l10n.formKeyNone,
                supporting: keys.isEmpty ? l10n.formKeyMissing : selected?.type,
                onTap: () => keys.isEmpty
                    ? _importKey(context)
                    : _chooseKey(context, l10n, keys, selected),
              ),
            ],
          ),
          if (field.hasError)
            Text(
              field.errorText!,
              style: AppTypography.caption.copyWith(
                color: context.colors.statusError,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _chooseKey(
    BuildContext context,
    AppLocalizations l10n,
    List<SshKey> keys,
    SshKey? selected,
  ) async {
    final key = await pickOption<SshKey>(
      context,
      title: l10n.formKeyNone,
      options: keys,
      selected: selected,
      labelOf: (key) => '${key.name} (${key.type})',
      action: (
        icon: Icons.add_rounded,
        label: l10n.keysImport,
        onTap: () => _importKey(context),
      ),
    );
    if (key != null) onKeyChanged(key.id);
  }

  Future<void> _importKey(BuildContext context) async {
    final key = await showImportKeySheet(context);
    if (key != null) onKeyChanged(key.id);
  }
}

/// The color that tells servers apart in the list.
class ColorPickerRow extends StatelessWidget {
  const ColorPickerRow({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.formColor,
          style: AppTypography.label.copyWith(color: colors.textSecondary),
        ),
        Wrap(
          children: [
            for (final (index, tag) in colors.connectionTags.indexed)
              Semantics(
                button: true,
                selected: index == selected,
                label: l10n.formColorValue(index + 1),
                child: InkResponse(
                  onTap: () => onChanged(index),
                  child: SizedBox.square(
                    dimension: AppSizes.touchTarget,
                    child: Center(
                      child: Container(
                        width: AppSpacing.s32,
                        height: AppSpacing.s32,
                        decoration: BoxDecoration(
                          color: tag.color,
                          borderRadius: AppRadius.pill,
                        ),
                        child: index == selected
                            ? Icon(
                                Icons.check_rounded,
                                size: AppSizes.iconSmall,
                                color: colors.textOnAccent,
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Settings most people never change.
class AdvancedSection extends ConsumerWidget {
  const AdvancedSection({
    required this.profile,
    required this.onChanged,
    super.key,
  });

  final ConnectionProfile profile;
  final ValueChanged<ConnectionProfile> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final defaultMode = ref.watch(
      settingsProvider.select((s) => s.keyboard.defaultMode),
    );
    String seconds(int value) =>
        value == 0 ? l10n.valueOff : l10n.secondsValue(value);
    return SettingsGroup(
      children: [
        ExpansionTile(
          leading: Icon(
            Icons.tune_rounded,
            size: AppSizes.icon,
            color: context.colors.textSecondary,
          ),
          title: Text(l10n.formAdvanced, style: AppTypography.body),
          subtitle: Text(
            l10n.formAdvancedHint,
            style: AppTypography.caption.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          shape: const Border(),
          children: [
            SettingsRow(
              label: l10n.formKeepAlive,
              value: seconds(profile.keepAliveSeconds),
              onTap: () => _choose(
                context,
                title: l10n.formKeepAlive,
                options: ConnectionSettings.keepAliveOptions,
                selected: profile.keepAliveSeconds,
                labelOf: seconds,
                apply: (v) => profile.copyWith(keepAliveSeconds: v),
              ),
            ),
            SettingsRow(
              label: l10n.formTimeout,
              value: seconds(profile.timeoutSeconds),
              onTap: () => _choose(
                context,
                title: l10n.formTimeout,
                options: ConnectionSettings.timeoutOptions,
                selected: profile.timeoutSeconds,
                labelOf: seconds,
                apply: (v) => profile.copyWith(timeoutSeconds: v),
              ),
            ),
            SettingsRow(
              label: l10n.formInputMode,
              value: inputModeName(l10n, profile.inputMode ?? defaultMode),
              onTap: () => _choose(
                context,
                title: l10n.formInputMode,
                options: InputMode.values,
                selected: profile.inputMode ?? defaultMode,
                labelOf: (mode) => inputModeName(l10n, mode),
                apply: (v) => profile.copyWith(inputMode: Value(v)),
              ),
            ),
            SettingsSwitchRow(
              label: l10n.formTmux,
              supporting: l10n.formTmuxHint,
              value: profile.useTmux,
              onChanged: (v) => onChanged(profile.copyWith(useTmux: v)),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _choose<T>(
    BuildContext context, {
    required String title,
    required List<T> options,
    required T selected,
    required String Function(T option) labelOf,
    required ConnectionProfile Function(T option) apply,
  }) async {
    final option = await pickOption(
      context,
      title: title,
      options: options,
      selected: selected,
      labelOf: labelOf,
    );
    if (option != null) onChanged(apply(option));
  }
}
