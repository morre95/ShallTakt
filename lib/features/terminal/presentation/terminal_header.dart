import 'package:flutter/material.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/pulse_indicator.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../connections/domain/connection_profile_x.dart';
import '../../sessions/application/terminal_session.dart';
import '../../sessions/presentation/session_labels.dart';

/// Name, state and tools for the current session. Figma: Terminal Header.
class TerminalHeader extends StatelessWidget {
  const TerminalHeader({
    required this.session,
    required this.sessionCount,
    required this.onBack,
    required this.onShowSessions,
    required this.menu,
    super.key,
  });

  final TerminalSession session;
  final int sessionCount;
  final VoidCallback onBack;
  final VoidCallback onShowSessions;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: AppSizes.terminalHeader,
      child: Row(
        children: [
          ShellTaktIconButton(
            icon: Icons.arrow_back_rounded,
            label: l10n.actionBack,
            onPressed: onBack,
          ),
          Expanded(child: _buildTitle(context, l10n)),
          if (session.isPrivate)
            Tooltip(
              message: l10n.terminalPrivateBadge,
              child: Icon(
                Icons.visibility_off_rounded,
                size: AppSizes.iconSmall,
                color: context.colors.accentSecondary,
                semanticLabel: l10n.terminalPrivateBadge,
              ),
            ),
          _SessionCountButton(count: sessionCount, onPressed: onShowSessions),
          menu,
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context, AppLocalizations l10n) {
    final isDemo = session.profile.isDemo;
    return Row(
      spacing: AppSpacing.s8,
      children: [
        PulseIndicator(
          state: session.status.pulse,
          semanticLabel: session.status.label(l10n),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                // The header has a fixed height, so large text stops growing.
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.2),
                style: AppTypography.label.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                session.isConnected
                    ? (isDemo ? l10n.demoHost : session.profile.userAtHost)
                    : session.status.label(l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.2),
                style: AppTypography.caption.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SessionCountButton extends StatelessWidget {
  const _SessionCountButton({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).terminalSessions(count),
      excludeSemantics: true,
      onTap: onPressed,
      child: InkWell(
        borderRadius: AppRadius.medium,
        onTap: onPressed,
        child: SizedBox(
          height: AppSizes.touchTarget,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
            child: Row(
              spacing: AppSpacing.s4,
              children: [
                const Icon(Icons.layers_rounded),
                Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  height: 20,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: colors.accentPrimary,
                    borderRadius: AppRadius.pill,
                  ),
                  child: Text(
                    '$count',
                    textScaler: TextScaler.noScaling,
                    style: AppTypography.label.copyWith(
                      color: colors.textOnAccent,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
