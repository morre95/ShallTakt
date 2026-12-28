import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/routes.dart';
import '../../../core/utils/time_format.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/pulse_indicator.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/session_manager.dart';
import '../application/terminal_session.dart';
import 'close_session.dart';
import 'rename_session.dart';
import 'session_labels.dart';

/// Every open session. Figma: 37 Active sessions.
class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(sessionManagerProvider);
    final sessions = state.sessions;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sessionsTitle)),
      body: sessions.isEmpty
          ? StateMessage(
              icon: Icons.layers_rounded,
              title: l10n.sessionsEmptyTitle,
              body: l10n.sessionsEmptyBody,
              actions: [
                ShellTaktButton(
                  label: l10n.sessionsShowConnections,
                  onPressed: () => context.go(Routes.connections),
                ),
              ],
            )
          : ContentWidth(
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.s16),
                itemCount: sessions.length + 1,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.s12),
                itemBuilder: (context, index) => index == 0
                    ? Text(
                        l10n.sessionsSummary(
                          state.connectedCount,
                          sessions.length - state.connectedCount,
                        ),
                        style: AppTypography.label.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      )
                    : SessionCard(session: sessions[index - 1]),
              ),
            ),
    );
  }
}

/// Figma: Session Card.
class SessionCard extends ConsumerWidget {
  const SessionCard({required this.session, super.key});

  final TerminalSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lastLine = session.lastLine;
    return ShellTaktCard(
      isHighlighted: session.isConnected,
      onTap: () {
        ref.read(sessionManagerProvider.notifier).activate(session.id);
        context.push(Routes.terminal(session.id));
      },
      child: Column(
        spacing: AppSpacing.s8,
        children: [
          Row(
            spacing: AppSpacing.s12,
            children: [
              PulseIndicator(state: session.status.pulse),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title,
                    ),
                    Text(
                      _statusLine(l10n),
                      style: AppTypography.caption.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              ShellTaktIconButton(
                icon: Icons.edit_rounded,
                label: l10n.actionRename,
                onPressed: () => renameSession(context, session),
              ),
              ShellTaktIconButton(
                icon: Icons.close_rounded,
                label: l10n.terminalMenuCloseSession,
                onPressed: () => closeSession(context, ref, session),
              ),
            ],
          ),
          CodeBox(
            lastLine.isEmpty ? l10n.sessionNoOutput : lastLine,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  String _statusLine(AppLocalizations l10n) {
    final lostAt = session.disconnectedAt;
    return session.status == SessionStatus.disconnected && lostAt != null
        ? l10n.sessionLostAt(formatRelativeDay(l10n, lostAt))
        : session.status.label(l10n);
  }
}
