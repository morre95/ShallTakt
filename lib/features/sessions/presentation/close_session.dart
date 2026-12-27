import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/components/dialogs.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/application/settings_controller.dart';
import '../application/session_manager.dart';
import '../application/terminal_session.dart';

/// Closes [session], after asking when it is connected and the user has not
/// turned the question off. True when it was closed.
Future<bool> closeSession(
  BuildContext context,
  WidgetRef ref,
  TerminalSession session,
) async {
  final l10n = AppLocalizations.of(context);
  final mayClose =
      !session.isConnected ||
      await _confirm(
        context,
        ref,
        title: l10n.sessionCloseTitle(session.label),
        confirmLabel: l10n.sessionCloseConfirm,
      );
  if (mayClose) ref.read(sessionManagerProvider.notifier).close(session.id);
  return mayClose;
}

/// Disconnects [sessions], which belong to the connection called [name]. Keeps
/// them open, so their output can still be read.
Future<void> disconnectSessions(
  BuildContext context,
  WidgetRef ref, {
  required String name,
  required Iterable<TerminalSession> sessions,
}) async {
  final l10n = AppLocalizations.of(context);
  final open = sessions.toList();
  final mayDisconnect =
      !open.any((s) => s.isConnected) ||
      await _confirm(
        context,
        ref,
        title: l10n.connectionDisconnectTitle(name),
        confirmLabel: l10n.connectionDisconnectConfirm,
      );
  if (mayDisconnect) await Future.wait([for (final s in open) s.disconnect()]);
}

/// Asks before programs in a terminal are ended, unless the user has turned
/// the question off.
Future<bool> _confirm(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String confirmLabel,
}) async {
  if (!ref.read(settingsProvider).security.confirmClose) return true;
  final l10n = AppLocalizations.of(context);
  final settings = ref.read(settingsProvider.notifier);
  var shouldNotAskAgain = false;
  final isConfirmed = await confirmAction(
    context,
    icon: Icons.power_settings_new_rounded,
    title: title,
    body: l10n.sessionCloseBody,
    cancelLabel: l10n.actionCancel,
    confirmLabel: confirmLabel,
    content: StatefulBuilder(
      builder: (context, setState) => CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: shouldNotAskAgain,
        onChanged: (value) =>
            setState(() => shouldNotAskAgain = value ?? false),
        title: Text(l10n.sessionCloseDontAsk, style: AppTypography.label),
      ),
    ),
  );
  if (isConfirmed && shouldNotAskAgain) {
    await settings.updateSecurity((s) => s.copyWith(confirmClose: false));
  }
  return isConfirmed;
}
