import 'package:flutter/material.dart';

import '../../../core/storage/tables.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/pulse_indicator.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../connections/domain/connection_profile_x.dart';
import '../../sessions/application/terminal_session.dart';
import '../../sessions/presentation/session_labels.dart';
import '../../ssh/domain/connection_failure.dart';

/// Shown instead of the terminal until a shell has opened. Figma: 10
/// Connection failed.
class ConnectingView extends StatelessWidget {
  const ConnectingView({
    required this.session,
    required this.onCancel,
    required this.onRetry,
    required this.onEdit,
    super.key,
  });

  final TerminalSession session;
  final VoidCallback onCancel;
  final VoidCallback onRetry;

  /// Null when the connection is not saved.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = session.failure;
    if (!session.status.isBusy && failure != null) {
      return StateMessage(
        icon: Icons.link_off_rounded,
        tone: Tone.danger,
        title: l10n.failureTitle,
        body: describeFailure(l10n, failure, session.profile),
        actions: [
          ShellTaktButton(
            label: l10n.actionRetry,
            icon: Icons.refresh_rounded,
            onPressed: onRetry,
          ),
          if (onEdit != null)
            ShellTaktButton(
              label: l10n.failureEditConnection,
              icon: Icons.edit_rounded,
              variant: ButtonVariant.secondary,
              onPressed: onEdit,
            ),
        ],
      );
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          spacing: AppSpacing.s16,
          children: [
            Transform.scale(
              scale: 2,
              child: PulseIndicator(state: session.status.pulse),
            ),
            Semantics(
              liveRegion: true,
              child: Text(
                session.status.label(l10n),
                style: AppTypography.title,
              ),
            ),
            Text(
              l10n.terminalConnectingTo(session.profile.address),
              textAlign: TextAlign.center,
              style: AppTypography.terminalSmall,
            ),
            ShellTaktButton(
              label: l10n.actionCancel,
              variant: ButtonVariant.secondary,
              onPressed: onCancel,
            ),
          ],
        ),
      ),
    );
  }
}

/// Explains why the terminal does not respond, and what the editor's text
/// will reach. At most one message at a time, the most important first.
class TerminalNotice extends StatelessWidget {
  const TerminalNotice({
    required this.session,
    required this.maxAttempts,
    required this.onReconnect,
    super.key,
  });

  final TerminalSession session;
  final int maxAttempts;
  final VoidCallback onReconnect;

  @override
  Widget build(BuildContext context) {
    final notice = _notice(AppLocalizations.of(context));
    if (notice == null) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.all(AppSpacing.s8), child: notice);
  }

  Widget? _notice(AppLocalizations l10n) {
    switch (session.status) {
      case SessionStatus.reconnecting:
        return InlineBanner(
          tone: Tone.warning,
          leading: PulseIndicator(state: session.status.pulse),
          message: session.isWaitingForNetwork
              ? l10n.terminalWaitingForNetwork
              : l10n.terminalReconnecting(
                  session.reconnectAttempt,
                  maxAttempts,
                ),
        );
      case SessionStatus.disconnected || SessionStatus.failed:
        final failure = session.failure;
        return InlineBanner(
          tone: failure == null ? Tone.info : Tone.danger,
          message: switch (failure?.kind) {
            null => l10n.terminalEnded,
            FailureKind.lost => l10n.terminalDisconnected,
            _ => describeFailure(l10n, failure!, session.profile),
          },
          actionLabel: l10n.terminalReconnect,
          onAction: onReconnect,
        );
      case SessionStatus.connected when session.mode == InputMode.editor:
        // The tmux that the app starts always has the screen, and what runs in
        // it is the shell.
        if (session.isFullScreenProgram && !session.profile.useTmux) {
          return InlineBanner(message: l10n.editorAppRunning);
        }
        if (session.isAtPasswordPrompt) {
          return InlineBanner(message: l10n.editorPasswordPrompt);
        }
        return session.isBusy ? InlineBanner(message: l10n.editorBusy) : null;
      default:
        return null;
    }
  }
}
