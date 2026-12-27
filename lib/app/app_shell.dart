import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/sessions/application/session_manager.dart';
import '../l10n/generated/app_localizations.dart';

/// The four main screens with bottom navigation. Figma: Bottom Navigation.
class AppShell extends ConsumerWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sessionCount = ref.watch(
      sessionManagerProvider.select((s) => s.sessions.length),
    );
    return PopScope(
      // Back goes to the first tab before it leaves the app.
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.dns_rounded),
              label: l10n.navConnections,
            ),
            NavigationDestination(
              icon: Badge.count(
                count: sessionCount,
                isLabelVisible: sessionCount > 0,
                child: const Icon(Icons.layers_rounded),
              ),
              label: l10n.navSessions,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bookmark_rounded),
              label: l10n.navSnippets,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_rounded),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
