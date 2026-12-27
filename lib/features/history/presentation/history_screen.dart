import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/navigation/routes.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/form_fields.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../connections/domain/connection_profile_x.dart';
import '../../sessions/application/session_manager.dart';
import '../../sessions/application/terminal_session.dart';
import '../../settings/application/settings_controller.dart';
import '../data/command_history.dart';

/// Commands run from the editor on one server. Pops with the chosen command.
/// Figma: 28 Command history.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({required this.sessionId, super.key});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(
      sessionManagerProvider.select((s) => s.find(sessionId)),
    );
    return session == null ? const Scaffold() : _HistoryView(session: session);
  }
}

class _HistoryView extends ConsumerStatefulWidget {
  const _HistoryView({required this.session});

  final TerminalSession session;

  @override
  ConsumerState<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends ConsumerState<_HistoryView> {
  final _search = TextEditingController();
  late CommandHistory _history;
  late Stream<List<HistoryItem>> _items;

  String get _connectionId => widget.session.profile.id;

  @override
  void initState() {
    super.initState();
    _history = ref.read(commandHistoryProvider(widget.session.profile.isSaved));
    _items = _history.watch(_connectionId);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _clear(List<HistoryItem> items) async {
    final l10n = AppLocalizations.of(context);
    final count = items.where((i) => !i.isFavorite).length;
    final isConfirmed = await confirmAction(
      context,
      icon: Icons.delete_sweep_rounded,
      title: l10n.historyClearTitle,
      body: l10n.historyClearBody(count, widget.session.profile.name),
      cancelLabel: l10n.actionCancel,
      confirmLabel: l10n.actionClear,
    );
    if (isConfirmed) await _history.clear(_connectionId);
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _items,
    builder: (context, snapshot) {
      final l10n = AppLocalizations.of(context);
      final items = snapshot.data ?? const [];
      final query = _search.text.toLowerCase();
      final visible = items
          .where((i) => i.command.toLowerCase().contains(query))
          .toList();
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.historyTitle),
          actions: [
            ShellTaktIconButton(
              icon: Icons.delete_rounded,
              label: l10n.actionClear,
              onPressed: items.any((i) => !i.isFavorite)
                  ? () => _clear(items)
                  : null,
            ),
          ],
        ),
        // One scroll view, so the search field makes room in landscape.
        body: ContentWidth(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildTools(l10n)),
              if (items.isEmpty)
                SliverToBoxAdapter(
                  child: StateMessage(
                    icon: Icons.history_rounded,
                    title: l10n.historyEmptyTitle,
                    body: l10n.historyEmptyBody,
                  ),
                )
              else
                _buildList(visible),
            ],
          ),
        ),
      );
    },
  );

  Widget _buildTools(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.all(AppSpacing.s16),
    child: Column(
      spacing: AppSpacing.s12,
      children: [
        ShellTaktSearchField(
          hint: l10n.historySearch(widget.session.profile.name),
          controller: _search,
          clearLabel: l10n.actionClear,
          onChanged: (_) => setState(() {}),
        ),
        ?_buildNotice(l10n),
      ],
    ),
  );

  Widget? _buildNotice(AppLocalizations l10n) {
    if (widget.session.isPrivate) {
      return InlineBanner(message: l10n.historyPrivate);
    }
    final isPersistent =
        widget.session.profile.isSaved &&
        ref.watch(settingsProvider.select((s) => s.terminal.persistHistory));
    return isPersistent
        ? null
        : InlineBanner(
            message: l10n.historyVolatile,
            actionLabel: l10n.actionChange,
            onAction: () => context.push(Routes.terminalSettings),
          );
  }

  Widget _buildList(List<HistoryItem> items) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.s16,
      0,
      AppSpacing.s16,
      AppSpacing.s16,
    ),
    sliver: SliverList.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s8),
      itemBuilder: (context, index) => _HistoryRow(
        key: ValueKey(items[index].command),
        item: items[index],
        onTap: () => Navigator.pop(context, items[index].command),
        onToggleFavorite: () => _history.setFavorite(
          _connectionId,
          items[index].command,
          isFavorite: !items[index].isFavorite,
        ),
        onRemove: () {
          _history.remove(_connectionId, items[index].command);
          showMessage(context, AppLocalizations.of(context).historyDeleted);
        },
      ),
    ),
  );
}

/// Figma: History Item.
class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.item,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onRemove,
    super.key,
  });

  final HistoryItem item;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Dismissible(
      key: ValueKey(item.command),
      onDismissed: (_) => onRemove(),
      child: ShellTaktCard(
        padding: const EdgeInsets.only(left: AppSpacing.s12),
        onTap: onTap,
        child: Row(
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
                child: Text(
                  item.command,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.terminalSmall,
                ),
              ),
            ),
            Text(
              DateFormat.Hm(l10n.localeName).format(item.executedAt),
              style: AppTypography.caption.copyWith(
                color: colors.textSecondary,
              ),
            ),
            ShellTaktIconButton(
              icon: item.isFavorite
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
              label: item.isFavorite
                  ? l10n.connectionActionUnfavorite
                  : l10n.connectionActionFavorite,
              color: item.isFavorite ? colors.accentSecondary : null,
              onPressed: onToggleFavorite,
            ),
          ],
        ),
      ),
    );
  }
}
