import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/routes.dart';
import '../../../core/storage/app_database.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/form_fields.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/connection_repository.dart';
import '../domain/connection_profile_x.dart';
import 'connection_card.dart';
import 'open_connection.dart';
import 'quick_connect_sheet.dart';

enum _Filter { all, favorites, recent }

/// The first screen. Figma: 01 to 04 Connections.
class ConnectionsScreen extends ConsumerStatefulWidget {
  const ConnectionsScreen({super.key});

  @override
  ConsumerState<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends ConsumerState<ConnectionsScreen> {
  final _search = TextEditingController();
  _Filter _filter = _Filter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final connections = ref.watch(connectionsProvider);
    final hasConnections = connections.value?.isNotEmpty ?? false;
    return Scaffold(
      appBar: AppBar(
        title: Text(hasConnections ? l10n.navConnections : l10n.appTitle),
        actions: [
          if (hasConnections) ...[
            ShellTaktIconButton(
              icon: Icons.science_rounded,
              label: l10n.connectionsDemo,
              onPressed: () => openDemo(context, ref),
            ),
            ShellTaktIconButton(
              icon: Icons.bolt_rounded,
              label: l10n.connectionsQuick,
              onPressed: () => showQuickConnect(context, ref),
            ),
          ],
        ],
      ),
      floatingActionButton: hasConnections
          ? FloatingActionButton.extended(
              onPressed: () => context.push(Routes.newConnection),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.connectionsNew),
            )
          : null,
      body: connections.when(
        loading: LoadingView.new,
        error: (_, _) => ErrorView(
          message: l10n.errorGeneric,
          retryLabel: l10n.actionRetry,
          onRetry: () => ref.invalidate(connectionsProvider),
        ),
        data: (all) =>
            all.isEmpty ? _buildWelcome(l10n) : _buildList(l10n, all),
      ),
    );
  }

  Widget _buildWelcome(AppLocalizations l10n) => StateMessage(
    icon: Icons.dns_rounded,
    title: l10n.connectionsEmptyTitle,
    body: l10n.connectionsEmptyBody,
    actions: [
      ShellTaktButton(
        label: l10n.connectionsNew,
        icon: Icons.add_rounded,
        onPressed: () => context.push(Routes.newConnection),
      ),
      ShellTaktButton(
        label: l10n.connectionsQuick,
        icon: Icons.bolt_rounded,
        variant: ButtonVariant.secondary,
        onPressed: () => showQuickConnect(context, ref),
      ),
      ShellTaktButton(
        label: l10n.connectionsDemo,
        icon: Icons.terminal_rounded,
        variant: ButtonVariant.outline,
        onPressed: () => openDemo(context, ref),
      ),
    ],
  );

  List<ConnectionProfile> _visible(List<ConnectionProfile> all) {
    final matching = all.where((p) => p.matches(_search.text));
    return switch (_filter) {
      _Filter.all => matching.toList(),
      _Filter.favorites => matching.where((p) => p.isFavorite).toList(),
      _Filter.recent =>
        matching.where((p) => p.lastConnectedAt != null).toList()
          ..sort((a, b) => b.lastConnectedAt!.compareTo(a.lastConnectedAt!)),
    };
  }

  Widget _buildList(AppLocalizations l10n, List<ConnectionProfile> all) {
    final visible = _visible(all);
    return ContentWidth(
      child: ListView(
        // Room for the button that floats above the list.
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.s8,
          AppSpacing.s16,
          96,
        ),
        children: [
          ShellTaktSearchField(
            hint: l10n.connectionsSearchHint,
            controller: _search,
            clearLabel: l10n.actionClear,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.s12),
          FilterChips(
            options: _Filter.values,
            selected: _filter,
            labelOf: (filter) => switch (filter) {
              _Filter.all => l10n.connectionsFilterAll,
              _Filter.favorites => l10n.connectionsFilterFavorites,
              _Filter.recent => l10n.connectionsFilterRecent,
            },
            onSelected: (filter) => setState(() => _filter = filter),
          ),
          const SizedBox(height: AppSpacing.s12),
          if (_search.text.isNotEmpty && visible.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.connectionsMatches(visible.length),
                  style: AppTypography.caption.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ),
            ),
          if (visible.isEmpty) _buildNothingFound(l10n),
          for (final profile in visible)
            Padding(
              key: ValueKey(profile.id),
              padding: const EdgeInsets.only(bottom: AppSpacing.s12),
              child: ConnectionCard(profile: profile),
            ),
        ],
      ),
    );
  }

  Widget _buildNothingFound(AppLocalizations l10n) {
    final (title, body) = switch (_filter) {
      _ when _search.text.isNotEmpty => (
        l10n.connectionsNoMatchTitle,
        l10n.connectionsNoMatchBody,
      ),
      _Filter.favorites => (
        l10n.connectionsNoFavoritesTitle,
        l10n.connectionsNoFavoritesBody,
      ),
      _ => (l10n.connectionsNoRecentTitle, l10n.connectionsNoRecentBody),
    };
    return StateMessage(
      icon: Icons.search_off_rounded,
      title: title,
      body: body,
    );
  }
}
