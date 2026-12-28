import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/close_route.dart';
import '../../../core/storage/app_database.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/form_fields.dart';
import '../../../design_system/components/settings_rows.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/application/settings_controller.dart';
import '../data/connection_repository.dart';
import '../domain/address_parser.dart';
import '../domain/connection_profile_x.dart';
import 'open_connection.dart';

/// Connects to an address without filling in a form. Figma: 07 Quick connect.
Future<void> showQuickConnect(BuildContext context, WidgetRef ref) async {
  final profile = await showShellTaktSheet<ConnectionProfile>(
    context,
    title: AppLocalizations.of(context).quickTitle,
    builder: (_) => const _QuickConnectForm(),
  );
  if (profile != null && context.mounted) {
    openConnection(context, ref, profile);
  }
}

class _QuickConnectForm extends ConsumerStatefulWidget {
  const _QuickConnectForm();

  @override
  ConsumerState<_QuickConnectForm> createState() => _QuickConnectFormState();
}

class _QuickConnectFormState extends ConsumerState<_QuickConnectForm> {
  final _form = GlobalKey<FormState>();
  final _address = TextEditingController();
  bool _shouldSave = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    if (_isSaving || !_form.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final address = parseAddress(_address.text)!;
    final profile = newConnectionProfile(
      ref.read(settingsProvider).connection,
      id: _shouldSave ? null : temporaryConnectionId(),
      name: address.host,
      host: address.host,
      username: address.username,
      port: address.port,
    );
    try {
      if (_shouldSave) {
        await ref.read(connectionRepositoryProvider).save(profile);
      }
    } catch (_) {
      if (mounted) setState(() => _isSaving = false);
      rethrow;
    }
    if (mounted) context.closeRoute(profile);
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
              label: l10n.quickField,
              hint: 'user@example.com:22',
              controller: _address,
              autofocus: true,
              isMonospace: true,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.go,
              validator: (value) => parseAddress(value ?? '') == null
                  ? l10n.validationQuick
                  : null,
              onSubmitted: (_) => _connect(),
            ),
            SettingsSwitchRow(
              icon: Icons.bookmark_rounded,
              label: l10n.quickSave,
              value: _shouldSave,
              onChanged: (value) => setState(() => _shouldSave = value),
            ),
            ShellTaktButton(
              label: l10n.connectionActionConnect,
              onPressed: _connect,
              isLoading: _isSaving,
            ),
          ],
        ),
      ),
    );
  }
}
