import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/routes.dart';
import '../../../core/storage/app_database.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../sessions/application/session_manager.dart';
import '../../settings/application/settings_controller.dart';
import '../domain/connection_profile_x.dart';

/// Starts a new session and shows it.
void openConnection(
  BuildContext context,
  WidgetRef ref,
  ConnectionProfile profile,
) {
  final session = ref.read(sessionManagerProvider.notifier).open(profile);
  context.push(Routes.terminal(session.id));
}

/// Opens the local demo, which shows the app without a server.
void openDemo(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  openConnection(
    context,
    ref,
    newConnectionProfile(
      ref.read(settingsProvider).connection,
      id: demoConnectionId,
      name: l10n.demoName,
      host: 'demo',
      username: 'demo',
    ),
  );
}
