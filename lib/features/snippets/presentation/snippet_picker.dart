import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/form_fields.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/snippet_repository.dart';
import 'snippet_card.dart';

/// Lets the user choose a snippet for a server. Returns its command, which is
/// placed in the editor and not run.
Future<String?> pickSnippet(
  BuildContext context, {
  required String connectionId,
}) => showShellTaktSheet<String>(
  context,
  title: AppLocalizations.of(context).snippetsChoose,
  builder: (_) => _SnippetPicker(connectionId: connectionId),
);

class _SnippetPicker extends ConsumerStatefulWidget {
  const _SnippetPicker({required this.connectionId});

  final String connectionId;

  @override
  ConsumerState<_SnippetPicker> createState() => _SnippetPickerState();
}

class _SnippetPickerState extends ConsumerState<_SnippetPicker> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final all = [
      for (final snippet
          in ref.watch(snippetsProvider).value ?? const <Snippet>[])
        if (snippet.appliesTo(widget.connectionId)) snippet,
    ];
    final matching = all.where((s) => s.matches(_search.text)).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      child: Column(
        spacing: AppSpacing.s8,
        children: [
          if (all.isNotEmpty)
            ShellTaktSearchField(
              hint: l10n.snippetsSearch,
              controller: _search,
              clearLabel: l10n.actionClear,
              onChanged: (_) => setState(() {}),
            ),
          if (matching.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s24),
              child: Text(
                all.isEmpty ? l10n.snippetsEmptyBody : l10n.snippetsNoMatch,
                textAlign: TextAlign.center,
                style: AppTypography.body,
              ),
            ),
          for (final snippet in matching)
            SnippetCard(
              snippet: snippet,
              onTap: () => Navigator.pop(context, snippet.command),
            ),
        ],
      ),
    );
  }
}
