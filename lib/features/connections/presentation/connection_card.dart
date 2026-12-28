import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/routes.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/storage/secure_store.dart';
import '../../../core/utils/time_format.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/pulse_indicator.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../sessions/application/session_manager.dart';
import '../../sessions/application/terminal_session.dart';
import '../../sessions/presentation/close_session.dart';
import '../../sessions/presentation/session_labels.dart';
import '../data/connection_repository.dart';
import '../domain/connection_profile_x.dart';
import 'open_connection.dart';

/// One saved server. A tap goes to its open terminal, or connects. Figma:
/// Connection Card.
class ConnectionCard extends ConsumerWidget {
  const ConnectionCard({required this.profile, super.key});

  final ConnectionProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final tag = colors.connectionTag(profile.colorIndex);
    final sessions = ref
        .watch(sessionManagerProvider)
        .forConnection(profile.id)
        .toList();
    return ShellTaktCard(
      isHighlighted: sessions.any((s) => s.isConnected),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s12,
        AppSpacing.s12,
        AppSpacing.s4,
        AppSpacing.s12,
      ),
      onTap: () => sessions.isEmpty
          ? openConnection(context, ref, profile)
          : _show(context, ref, sessions.last),
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          IconTile(
            icon: Icons.terminal_rounded,
            color: tag.color,
            background: tag.subtle,
          ),
          Expanded(child: _buildText(context, sessions)),
          _ConnectionMenu(profile: profile, sessions: sessions),
        ],
      ),
    );
  }

  Widget _buildText(BuildContext context, List<TerminalSession> sessions) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final lastUsed = profile.lastConnectedAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Row(
          spacing: AppSpacing.s4,
          children: [
            Flexible(
              child: Text(
                profile.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.title,
              ),
            ),
            if (profile.isFavorite)
              Icon(
                Icons.star_rounded,
                size: AppSizes.iconSmall,
                color: colors.accentSecondary,
                semanticLabel: l10n.connectionFavorite,
              ),
          ],
        ),
        Text(
          profile.address,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.terminalSmall.copyWith(
            color: colors.textSecondary,
          ),
        ),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (sessions.isNotEmpty) StatusBadge(status: sessions.last.status),
            Text(
              lastUsed == null
                  ? l10n.connectionNeverUsed
                  : l10n.connectionLast(formatRelativeDay(l10n, lastUsed)),
              style: AppTypography.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

void _show(BuildContext context, WidgetRef ref, TerminalSession session) {
  ref.read(sessionManagerProvider.notifier).activate(session.id);
  context.push(Routes.terminal(session.id));
}

/// Figma: Status Badge.
class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  final SessionStatus status;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.backgroundElevated,
      borderRadius: AppRadius.pill,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s4,
        children: [
          PulseIndicator(state: status.pulse),
          Flexible(
            child: Text(
              status.label(AppLocalizations.of(context)),
              style: AppTypography.caption,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ConnectionMenu extends ConsumerWidget {
  const _ConnectionMenu({required this.profile, required this.sessions});

  final ConnectionProfile profile;
  final List<TerminalSession> sessions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(connectionRepositoryProvider);
    final isActive = sessions.any((s) => s.isConnected || s.status.isBusy);
    void connect() => openConnection(context, ref, profile);
    final actions = <(String, VoidCallback)>[
      if (sessions.isEmpty)
        (l10n.connectionActionConnect, connect)
      else ...[
        (l10n.connectionActionOpen, () => _show(context, ref, sessions.last)),
        (l10n.connectionActionNewSession, connect),
      ],
      if (isActive)
        (
          l10n.connectionActionDisconnect,
          () => disconnectSessions(
            context,
            ref,
            name: profile.name,
            sessions: sessions,
          ),
        ),
      (
        profile.isFavorite
            ? l10n.connectionActionUnfavorite
            : l10n.connectionActionFavorite,
        () =>
            repository.setFavorite(profile.id, isFavorite: !profile.isFavorite),
      ),
      (l10n.actionEdit, () => context.push(Routes.connection(profile.id))),
      (
        l10n.actionDuplicate,
        () => repository.duplicate(
          profile,
          name: l10n.connectionCopyName(profile.name),
        ),
      ),
      (l10n.actionDelete, () => _delete(context, ref)),
    ];
    return PopupMenuButton<VoidCallback>(
      tooltip: l10n.actionMore,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        for (final (label, action) in actions)
          PopupMenuItem(value: action, child: Text(label)),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(connectionRepositoryProvider);
    final manager = ref.read(sessionManagerProvider.notifier);
    final isConfirmed = await confirmAction(
      context,
      icon: Icons.delete_rounded,
      title: l10n.connectionDeleteTitle(profile.name),
      body: l10n.connectionDeleteBody,
      cancelLabel: l10n.actionCancel,
      confirmLabel: l10n.actionDelete,
    );
    if (!isConfirmed) return;
    var message = l10n.connectionDeleted(profile.name);
    try {
      await repository.delete(profile);
      for (final session in sessions) {
        manager.close(session.id);
      }
    } on SecureStoreException {
      message = l10n.errorSecretNotDeleted;
    }
    if (context.mounted) showMessage(context, message);
  }
}
