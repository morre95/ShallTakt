import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/routes.dart';
import '../../../core/storage/app_database.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/form_fields.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../sessions/application/session_manager.dart';
import '../../terminal/presentation/terminal_actions.dart';
import '../data/snippet_repository.dart';
import 'snippet_card.dart';

/// Saved commands. Figma: 29 Snippets.
class SnippetsScreen extends ConsumerStatefulWidget {
  const SnippetsScreen({super.key});

  @override
  ConsumerState<SnippetsScreen> createState() => _SnippetsScreenState();
}

class _SnippetsScreenState extends ConsumerState<SnippetsScreen> {
  final _search = TextEditingController();
  String? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Puts the command in the editor of the session used last.
  Future<void> _insert(Snippet snippet) async {
    final session = ref.read(sessionManagerProvider).active;
    if (session == null) {
      showMessage(
        context,
        AppLocalizations.of(context).snippetInsertNoSession,
      );
      return;
    }
    await insertIntoEditor(context, session, snippet.command);
    if (mounted) await context.push(Routes.terminal(session.id));
  }

  Future<void> _delete(Snippet snippet) async {
    final l10n = AppLocalizations.of(context);
    final isConfirmed = await confirmAction(
      context,
      icon: Icons.delete_rounded,
      title: l10n.snippetDeleteTitle(snippet.name),
      body: l10n.snippetDeleteBody,
      cancelLabel: l10n.actionCancel,
      confirmLabel: l10n.actionDelete,
    );
    if (isConfirmed) {
      await ref.read(snippetRepositoryProvider).delete(snippet);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final snippets = ref.watch(snippetsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.snippetsTitle)),
      floatingActionButton: snippets.value?.isEmpty ?? true
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push(Routes.newSnippet),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.snippetsNew),
            ),
      body: snippets.when(
        loading: LoadingView.new,
        error: (_, _) => ErrorView(
          message: l10n.errorGeneric,
          retryLabel: l10n.actionRetry,
          onRetry: () => ref.invalidate(snippetsProvider),
        ),
        data: _buildList,
      ),
    );
  }

  Widget _buildList(List<Snippet> snippets) {
    final l10n = AppLocalizations.of(context);
    if (snippets.isEmpty) {
      return StateMessage(
        icon: Icons.bookmark_rounded,
        title: l10n.snippetsEmptyTitle,
        body: l10n.snippetsEmptyBody,
        actions: [
          ShellTaktButton(
            label: l10n.snippetsNew,
            icon: Icons.add_rounded,
            onPressed: () => context.push(Routes.newSnippet),
          ),
        ],
      );
    }
    final categories = {
      for (final snippet in snippets)
        if (snippet.category.isNotEmpty) snippet.category,
    }.toList()..sort();
    final visible = [
      for (final snippet in snippets)
        if (snippet.matches(_search.text) &&
            (_category == null || snippet.category == _category))
          snippet,
    ];
    return ContentWidth(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.s8,
          AppSpacing.s16,
          96,
        ),
        children: [
          ShellTaktSearchField(
            hint: l10n.snippetsSearch,
            controller: _search,
            clearLabel: l10n.actionClear,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.s12),
          if (categories.isNotEmpty) ...[
            FilterChips<String?>(
              options: [null, ...categories],
              selected: _category,
              labelOf: (category) => category ?? l10n.snippetsAllCategories,
              onSelected: (category) => setState(() => _category = category),
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
          if (visible.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s24),
                child: Text(l10n.snippetsNoMatch),
              ),
            ),
          for (final snippet in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s12),
              child: SnippetCard(
                snippet: snippet,
                onTap: () => _insert(snippet),
                trailing: _buildMenu(snippet),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMenu(Snippet snippet) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<VoidCallback>(
      tooltip: l10n.actionMore,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: () => context.push(Routes.snippet(snippet.id)),
          child: Text(l10n.actionEdit),
        ),
        PopupMenuItem(
          value: () => _delete(snippet),
          child: Text(l10n.actionDelete),
        ),
      ],
    );
  }
}
