import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/pulse_indicator.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/session_manager.dart';
import 'session_labels.dart';

/// Lets the user pick another session, or open one more on the same server.
/// Returns the id of the session to show.
Future<String?> showSessionSwitcher(
  BuildContext context, {
  required String currentId,
}) => showShellTaktSheet<String>(
  context,
  title: AppLocalizations.of(context).sessionsSwitcher,
  builder: (_) => _SessionList(currentId: currentId),
);

class _SessionList extends ConsumerWidget {
  const _SessionList({required this.currentId});

  final String currentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(sessionManagerProvider);
    final current = state.find(currentId);
    return Column(
      children: [
        for (final session in state.sessions)
          ListTile(
            leading: PulseIndicator(state: session.status.pulse),
            title: Text(session.label),
            subtitle: Text(session.status.label(l10n)),
            selected: session.id == currentId,
            selectedColor: context.colors.accentPrimary,
            trailing: session.id == currentId
                ? const Icon(Icons.check_rounded)
                : null,
            onTap: () => Navigator.pop(context, session.id),
          ),
        if (current != null)
          ListTile(
            leading: const Icon(Icons.add_rounded),
            title: Text(l10n.sessionsNewOn(current.profile.name)),
            onTap: () => Navigator.pop(
              context,
              ref
                  .read(sessionManagerProvider.notifier)
                  .open(current.profile)
                  .id,
            ),
          ),
      ],
    );
  }
}
