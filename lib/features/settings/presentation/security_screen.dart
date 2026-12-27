import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/routes.dart';
import '../../../core/platform/authenticator.dart';
import '../../../core/storage/secure_store.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/settings_rows.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../history/data/command_history.dart';
import '../../ssh/data/credential_store.dart';
import '../../ssh/data/key_repository.dart';
import '../../ssh/data/trusted_host_repository.dart';
import '../application/settings_controller.dart';
import 'settings_scaffold.dart';

/// Figma: 45 Security.
class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider.select((s) => s.security));
    final controller = ref.read(settingsProvider.notifier);
    return SettingsPage(
      title: l10n.settingsSecurity,
      children: [
        SettingsGroup(
          title: l10n.securityAccess,
          children: [
            SettingsSwitchRow(
              icon: Icons.fingerprint_rounded,
              label: l10n.securityLock,
              supporting: l10n.securityLockHint,
              value: settings.appLock,
              onChanged: (v) => _setAppLock(context, ref, isEnabled: v),
            ),
            SettingsSwitchRow(
              icon: Icons.visibility_off_rounded,
              label: l10n.securityHide,
              value: settings.hideInScreenshots,
              onChanged: (v) => controller.updateSecurity(
                (s) => s.copyWith(hideInScreenshots: v),
              ),
            ),
            SettingsSwitchRow(
              icon: Icons.history_toggle_off_rounded,
              label: l10n.securityPrivate,
              supporting: l10n.securityPrivateHint,
              value: settings.privateSessions,
              onChanged: (v) => controller.updateSecurity(
                (s) => s.copyWith(privateSessions: v),
              ),
            ),
            SettingsSwitchRow(
              icon: Icons.power_settings_new_rounded,
              label: l10n.securityConfirmClose,
              value: settings.confirmClose,
              onChanged: (v) =>
                  controller.updateSecurity((s) => s.copyWith(confirmClose: v)),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.securityKeysAndHosts,
          children: [
            SettingsRow(
              icon: Icons.key_rounded,
              label: l10n.securityKeys,
              value: '${ref.watch(sshKeysProvider).value?.length ?? 0}',
              onTap: () => context.push(Routes.keys),
            ),
            SettingsRow(
              icon: Icons.dns_rounded,
              label: l10n.securityHosts,
              value: '${ref.watch(trustedHostsProvider).value?.length ?? 0}',
              onTap: () => context.push(Routes.trustedHosts),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.securityErase,
          children: [
            SettingsRow(
              icon: Icons.password_rounded,
              label: l10n.securityErasePasswords,
              onTap: () => _erase(
                context,
                title: l10n.securityErasePasswordsTitle,
                body: l10n.securityErasePasswordsBody,
                action: ref.read(credentialStoreProvider).clearPasswords,
              ),
            ),
            SettingsRow(
              icon: Icons.history_rounded,
              label: l10n.securityEraseHistory,
              onTap: () => _erase(
                context,
                title: l10n.securityEraseHistoryTitle,
                body: l10n.securityEraseHistoryBody,
                action: () async {
                  await ref.read(databaseHistoryProvider).clearAll();
                  await ref.read(memoryHistoryProvider).clearAll();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Turning the lock on or off takes the same proof as opening the app.
  Future<void> _setAppLock(
    BuildContext context,
    WidgetRef ref, {
    required bool isEnabled,
  }) async {
    final l10n = AppLocalizations.of(context);
    final authenticator = ref.read(authenticatorProvider);
    final controller = ref.read(settingsProvider.notifier);
    if (!await authenticator.isAvailable()) {
      if (context.mounted) showMessage(context, l10n.securityLockUnavailable);
      return;
    }
    if (!await authenticator.authenticate(l10n.securityLockReason)) return;
    await controller.updateSecurity((s) => s.copyWith(appLock: isEnabled));
  }

  Future<void> _erase(
    BuildContext context, {
    required String title,
    required String body,
    required Future<void> Function() action,
  }) async {
    final l10n = AppLocalizations.of(context);
    final isConfirmed = await confirmAction(
      context,
      icon: Icons.delete_forever_rounded,
      title: title,
      body: body,
      cancelLabel: l10n.actionCancel,
      confirmLabel: l10n.actionClear,
    );
    if (!isConfirmed) return;
    var message = l10n.securityErased;
    try {
      await action();
    } on SecureStoreException {
      message = l10n.errorGeneric;
    }
    if (context.mounted) showMessage(context, message);
  }
}
