import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/navigation/routes.dart';
import '../design_system/components/buttons.dart';
import '../design_system/components/surfaces.dart';
import '../features/connections/presentation/connection_form_screen.dart';
import '../features/connections/presentation/connections_screen.dart';
import '../features/editor/presentation/editor_screen.dart';
import '../features/files/presentation/files_screen.dart';
import '../features/history/presentation/history_screen.dart';
import '../features/keyboard/presentation/customize_keys_screen.dart';
import '../features/sessions/presentation/sessions_screen.dart';
import '../features/settings/presentation/about_screen.dart';
import '../features/settings/presentation/appearance_screen.dart';
import '../features/settings/presentation/connection_settings_screen.dart';
import '../features/settings/presentation/keyboard_settings_screen.dart';
import '../features/settings/presentation/security_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/settings/presentation/terminal_settings_screen.dart';
import '../features/snippets/presentation/snippet_form_screen.dart';
import '../features/snippets/presentation/snippets_screen.dart';
import '../features/ssh/presentation/dialog_interactor.dart';
import '../features/ssh/presentation/keys_screen.dart';
import '../features/ssh/presentation/trusted_hosts_screen.dart';
import '../features/terminal/presentation/terminal_screen.dart';
import '../l10n/generated/app_localizations.dart';
import 'app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: ref.watch(rootNavigatorKeyProvider),
    initialLocation: Routes.connections,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          _branch(Routes.connections, const ConnectionsScreen()),
          _branch(Routes.sessions, const SessionsScreen()),
          _branch(Routes.snippets, const SnippetsScreen()),
          _branch(Routes.settings, const SettingsScreen()),
        ],
      ),
      // Everything below covers the bottom navigation.
      ..._connectionRoutes,
      ..._terminalRoutes,
      ..._snippetRoutes,
      ..._settingsRoutes,
    ],
    errorBuilder: (_, _) => const _NotFoundScreen(),
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (_, _) => screen)],
);

final _connectionRoutes = [
  GoRoute(
    path: Routes.newConnection,
    builder: (_, _) => const ConnectionFormScreen(),
  ),
  GoRoute(
    path: Routes.connection(':id'),
    builder: (_, state) =>
        ConnectionFormScreen(connectionId: state.pathParameters['id']),
  ),
];

final _terminalRoutes = [
  GoRoute(
    path: Routes.terminal(':id'),
    builder: (_, state) =>
        TerminalScreen(sessionId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: Routes.terminalEditor(':id'),
    builder: (_, state) => EditorScreen(sessionId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: Routes.terminalHistory(':id'),
    builder: (_, state) =>
        HistoryScreen(sessionId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: Routes.files(':id'),
    builder: (_, state) => FilesScreen(sessionId: state.pathParameters['id']!),
  ),
];

final _snippetRoutes = [
  GoRoute(
    path: Routes.newSnippet,
    builder: (_, state) =>
        SnippetFormScreen(initialCommand: state.extra as String?),
  ),
  GoRoute(
    path: Routes.snippet(':id'),
    builder: (_, state) =>
        SnippetFormScreen(snippetId: state.pathParameters['id']),
  ),
];

final _settingsRoutes = [
  for (final (path, screen) in const <(String, Widget)>[
    (Routes.appearance, AppearanceScreen()),
    (Routes.terminalSettings, TerminalSettingsScreen()),
    (Routes.keyboard, KeyboardSettingsScreen()),
    (Routes.customizeKeys, CustomizeKeysScreen()),
    (Routes.connectionSettings, ConnectionSettingsScreen()),
    (Routes.security, SecurityScreen()),
    (Routes.keys, KeysScreen()),
    (Routes.trustedHosts, TrustedHostsScreen()),
    (Routes.about, AboutScreen()),
  ])
    GoRoute(path: path, builder: (_, _) => screen),
];

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: StateMessage(
        icon: Icons.explore_off_rounded,
        title: l10n.pageNotFound,
        body: '',
        actions: [
          ShellTaktButton(
            label: l10n.navConnections,
            onPressed: () => context.go(Routes.connections),
          ),
        ],
      ),
    );
  }
}
