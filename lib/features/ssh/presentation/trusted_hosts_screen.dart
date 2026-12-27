import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../../../core/utils/time_format.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../connections/domain/connection_profile_x.dart';
import '../../settings/presentation/settings_scaffold.dart';
import '../data/trusted_host_repository.dart';
import '../domain/host_key.dart';

/// Host keys the user has approved. Figma: 47 Trusted hosts.
class TrustedHostsScreen extends ConsumerWidget {
  const TrustedHostsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hosts = ref.watch(trustedHostsProvider).value;
    if (hosts != null && hosts.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.securityHosts)),
        body: StateMessage(
          icon: Icons.verified_user_rounded,
          title: l10n.hostsEmptyTitle,
          body: l10n.hostsEmptyBody,
        ),
      );
    }
    return SettingsPage(
      title: l10n.securityHosts,
      children: [
        for (final host in hosts ?? const <TrustedHost>[])
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s12),
            child: _buildCard(context, ref, l10n, host),
          ),
      ],
    );
  }

  Widget _buildCard(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    TrustedHost host,
  ) {
    final secondary = context.colors.textSecondary;
    final address = '${formatHost(host.host)}:${host.port}';
    return ShellTaktCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(address, style: AppTypography.title)),
              ShellTaktIconButton(
                icon: Icons.delete_rounded,
                label: l10n.actionDelete,
                onPressed: () => _remove(context, ref, host, address),
              ),
            ],
          ),
          Text(
            l10n.hostsAdded(
              describeKeyType(host.keyType),
              formatDate(l10n, host.createdAt),
            ),
            style: AppTypography.caption.copyWith(color: secondary),
          ),
          const SizedBox(height: AppSpacing.s4),
          SelectableText(
            host.fingerprint,
            style: AppTypography.terminalSmall.copyWith(color: secondary),
          ),
        ],
      ),
    );
  }

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    TrustedHost host,
    String address,
  ) async {
    final l10n = AppLocalizations.of(context);
    final isConfirmed = await confirmAction(
      context,
      icon: Icons.remove_moderator_rounded,
      title: l10n.hostsRemoveTitle(address),
      body: l10n.hostsRemoveBody,
      cancelLabel: l10n.actionCancel,
      confirmLabel: l10n.actionDelete,
    );
    if (isConfirmed) await ref.read(trustedHostRepositoryProvider).remove(host);
  }
}
