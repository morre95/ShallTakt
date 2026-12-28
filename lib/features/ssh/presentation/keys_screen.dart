import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../../../core/storage/secure_store.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/key_repository.dart';
import 'import_key_sheet.dart';

/// Imported SSH keys. Figma: 46 SSH keys.
class KeysScreen extends ConsumerWidget {
  const KeysScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final keys = ref.watch(sshKeysProvider).value;
    final usage = ref.watch(keyUsageProvider).value ?? const {};
    void import() => showImportKeySheet(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.securityKeys)),
      floatingActionButton: keys == null || keys.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: import,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.keysImport),
            ),
      body: switch (keys) {
        null => const LoadingView(),
        [] => StateMessage(
          icon: Icons.key_rounded,
          title: l10n.keysEmptyTitle,
          body: l10n.keysEmptyBody,
          actions: [
            ShellTaktButton(
              label: l10n.keysImport,
              icon: Icons.add_rounded,
              onPressed: import,
            ),
          ],
        ),
        _ => ContentWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16,
              AppSpacing.s16,
              AppSpacing.s16,
              96,
            ),
            children: [
              for (final key in keys)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                  child: _KeyCard(sshKey: key, usageCount: usage[key.id] ?? 0),
                ),
              InlineBanner(message: l10n.keysNotice),
            ],
          ),
        ),
      },
    );
  }
}

class _KeyCard extends ConsumerWidget {
  const _KeyCard({required this.sshKey, required this.usageCount});

  final SshKey sshKey;
  final int usageCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final details = l10n.keysUsedBy(sshKey.type, usageCount);
    return ShellTaktCard(
      padding: const EdgeInsets.only(
        left: AppSpacing.s12,
        top: AppSpacing.s12,
        bottom: AppSpacing.s12,
      ),
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          Icon(Icons.key_rounded, color: colors.accentSecondary),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sshKey.name, style: AppTypography.title),
                Text(
                  sshKey.isEncrypted ? l10n.keysProtected(details) : details,
                  style: AppTypography.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                Text(
                  sshKey.fingerprint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.terminalSmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: l10n.actionMore,
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => _copyPublicKey(context),
                child: Text(l10n.keysCopyPublic),
              ),
              PopupMenuItem(
                value: () => _delete(context, ref),
                child: Text(l10n.actionDelete),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _copyPublicKey(BuildContext context) {
    Clipboard.setData(ClipboardData(text: sshKey.publicKey)).ignore();
    showMessage(context, AppLocalizations.of(context).keysPublicCopied);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final isConfirmed = await confirmAction(
      context,
      icon: Icons.delete_rounded,
      title: l10n.keysDeleteTitle(sshKey.name),
      body: l10n.keysDeleteBody,
      cancelLabel: l10n.actionCancel,
      confirmLabel: l10n.actionDelete,
    );
    if (!isConfirmed || !context.mounted) return;
    try {
      await ref.read(keyRepositoryProvider).delete(sshKey);
    } on SecureStoreException {
      if (context.mounted) showMessage(context, l10n.errorSecretNotDeleted);
    }
  }
}
