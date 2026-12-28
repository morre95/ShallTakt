import 'package:flutter/material.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../files/presentation/file_labels.dart';
import '../application/draft_completer.dart';
import '../domain/completion.dart';

/// What Tab found for the draft, or why it found nothing. Takes no room when
/// there is nothing to tell. Figma: Completion Bar.
class CompletionBar extends StatelessWidget {
  const CompletionBar({required this.completer, super.key});

  final DraftCompleter completer;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: completer,
    builder: (context, _) {
      final state = completer.state;
      if (state == null) return const SizedBox.shrink();
      final l10n = AppLocalizations.of(context);
      final colors = context.colors;
      return Semantics(
        container: true,
        liveRegion: true,
        label: state is CompletionOffered
            ? l10n.editorSuggestions(state.suggestions.length)
            : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.backgroundSurface,
            border: Border(top: BorderSide(color: colors.borderDefault)),
          ),
          child: switch (state) {
            CompletionOffered(:final suggestions) => _Suggestions(
              // Starts from the left again when Tab has found others.
              key: ObjectKey(suggestions),
              suggestions: suggestions,
              onSelected: completer.accept,
            ),
            CompletionReading() => _Note(l10n.editorCompleting),
            CompletionNotFound() => _Note(l10n.editorNoSuggestions),
            CompletionNeedsFolder() => _Note(l10n.editorFolderUnknown),
            CompletionFailed(:final error) => _Note(error.label(l10n)),
          },
        ),
      );
    },
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    // Large text can need more room than there is next to the keyboard.
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Text(
        text,
        style: AppTypography.label.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    ),
  );
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({
    required this.suggestions,
    required this.onSelected,
    super.key,
  });

  final List<Suggestion> suggestions;
  final ValueChanged<Suggestion> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSizes.touchTarget,
    // Builds only what is seen. A folder may hold thousands of files.
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      itemCount: suggestions.length,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s4),
      itemBuilder: (context, index) => _SuggestionChip(
        suggestion: suggestions[index],
        onPressed: () => onSelected(suggestions[index]),
      ),
    ),
  );
}

/// Looks like a terminal key, and never takes the focus from the editor either.
class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({required this.suggestion, required this.onPressed});

  /// Leaves a part of the next one in view, so that it shows that there is one.
  static const double _maxWidth = 260;

  final Suggestion suggestion;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isFolder = suggestion.kind == SuggestionKind.folder;
    return Semantics(
      button: true,
      label: suggestion.label,
      excludeSemantics: true,
      onTap: onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        // The touch area fills the row, the visible chip is a bit smaller.
        child: Center(
          child: Container(
            constraints: const BoxConstraints(
              minWidth: AppSizes.touchTarget,
              minHeight: AppSizes.terminalKey,
              maxWidth: _maxWidth,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
            decoration: BoxDecoration(
              color: colors.keyboardKey,
              borderRadius: AppRadius.small,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s8,
              children: [
                Icon(
                  switch (suggestion.kind) {
                    SuggestionKind.folder => Icons.folder_rounded,
                    SuggestionKind.file => Icons.insert_drive_file_rounded,
                    SuggestionKind.command => Icons.history_rounded,
                  },
                  size: AppSizes.iconSmall,
                  color: isFolder ? colors.accentPrimary : colors.textSecondary,
                ),
                Flexible(
                  child: Text(
                    suggestion.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.keyboardKey.copyWith(
                      color: colors.textPrimary,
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
