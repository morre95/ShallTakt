import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/device_service.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/form_fields.dart';
import '../../../design_system/components/settings_rows.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../connections/domain/address_parser.dart';
import '../application/settings_controller.dart';
import '../domain/app_settings.dart';
import 'settings_scaffold.dart';

/// Figma: 44 Connection settings.
class ConnectionSettingsScreen extends ConsumerWidget {
  const ConnectionSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider.select((s) => s.connection));
    final controller = ref.read(settingsProvider.notifier);
    String seconds(int value) =>
        value == 0 ? l10n.valueOff : l10n.secondsValue(value);
    return SettingsPage(
      title: l10n.settingsConnections,
      children: [
        SettingsGroup(
          title: l10n.connectionsDefaults,
          children: [
            SettingsRow(
              label: l10n.formPort,
              value: '${settings.port}',
              onTap: () => _changePort(context, ref),
            ),
            SettingsChoiceRow(
              label: l10n.formTimeout,
              options: ConnectionSettings.timeoutOptions,
              selected: settings.timeoutSeconds,
              labelOf: seconds,
              onChanged: (v) => controller.updateConnection(
                (s) => s.copyWith(timeoutSeconds: v),
              ),
            ),
            SettingsChoiceRow(
              label: l10n.formKeepAlive,
              options: ConnectionSettings.keepAliveOptions,
              selected: settings.keepAliveSeconds,
              labelOf: seconds,
              onChanged: (v) => controller.updateConnection(
                (s) => s.copyWith(keepAliveSeconds: v),
              ),
            ),
            SettingsSwitchRow(
              label: l10n.connectionsTmux,
              supporting: l10n.connectionsTmuxHint,
              value: settings.useTmux,
              onChanged: (v) =>
                  controller.updateConnection((s) => s.copyWith(useTmux: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.connectionsNetwork,
          children: [
            SettingsSwitchRow(
              label: l10n.connectionsAutoReconnect,
              supporting: l10n.connectionsAutoReconnectHint,
              value: settings.autoReconnect,
              onChanged: (v) => controller.updateConnection(
                (s) => s.copyWith(autoReconnect: v),
              ),
            ),
            SettingsChoiceRow(
              label: l10n.connectionsAttempts,
              options: ConnectionSettings.attemptOptions,
              selected: settings.reconnectAttempts,
              labelOf: (count) => '$count',
              onChanged: (v) => controller.updateConnection(
                (s) => s.copyWith(reconnectAttempts: v),
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.connectionsBackground,
          children: [
            SettingsSwitchRow(
              label: l10n.connectionsKeepAlive,
              supporting: l10n.connectionsKeepAliveHint,
              value: settings.keepAliveInBackground,
              onChanged: (v) => _setKeepAlive(context, ref, isEnabled: v),
            ),
          ],
        ),
      ],
    );
  }

  /// The service runs without the permission too, but then nothing shows that
  /// it does, so the user is told.
  Future<void> _setKeepAlive(
    BuildContext context,
    WidgetRef ref, {
    required bool isEnabled,
  }) async {
    final l10n = AppLocalizations.of(context);
    await ref
        .read(settingsProvider.notifier)
        .updateConnection((s) => s.copyWith(keepAliveInBackground: isEnabled));
    if (!isEnabled) return;
    final isGranted = await ref
        .read(deviceServiceProvider)
        .requestNotificationPermission();
    if (!isGranted && context.mounted) {
      showMessage(context, l10n.connectionsKeepAliveDenied);
    }
  }

  Future<void> _changePort(BuildContext context, WidgetRef ref) async {
    final port = await showShellTaktSheet<int>(
      context,
      title: AppLocalizations.of(context).formPort,
      builder: (_) =>
          _PortForm(initial: ref.read(settingsProvider).connection.port),
    );
    if (port == null) return;
    await ref
        .read(settingsProvider.notifier)
        .updateConnection((s) => s.copyWith(port: port));
  }
}

class _PortForm extends StatefulWidget {
  const _PortForm({required this.initial});

  final int initial;

  @override
  State<_PortForm> createState() => _PortFormState();
}

class _PortFormState extends State<_PortForm> {
  final _form = GlobalKey<FormState>();
  late final _port = TextEditingController(text: '${widget.initial}');

  @override
  void dispose() {
    _port.dispose();
    super.dispose();
  }

  void _save() {
    if (_form.currentState!.validate()) {
      Navigator.pop(context, parsePort(_port.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s12,
          children: [
            ShellTaktTextField(
              label: l10n.formPort,
              controller: _port,
              autofocus: true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) =>
                  parsePort(value ?? '') == null ? l10n.validationPort : null,
              onSubmitted: (_) => _save(),
            ),
            ShellTaktButton(label: l10n.actionSave, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
