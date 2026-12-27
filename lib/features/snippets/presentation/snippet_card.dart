import 'package:flutter/material.dart';

import '../../../core/storage/app_database.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Figma: Snippet Card.
class SnippetCard extends StatelessWidget {
  const SnippetCard({
    required this.snippet,
    required this.onTap,
    this.trailing,
    super.key,
  });

  final Snippet snippet;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ShellTaktCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(snippet.name, style: AppTypography.title),
                    if (snippet.description.isNotEmpty)
                      Text(
                        snippet.description,
                        style: AppTypography.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (snippet.isFavorite)
                Icon(
                  Icons.star_rounded,
                  size: AppSizes.iconSmall,
                  color: colors.accentSecondary,
                  semanticLabel: AppLocalizations.of(context).snippetFavorite,
                ),
              ?trailing,
            ],
          ),
          CodeBox(snippet.command, color: colors.accentPrimary, maxLines: 3),
        ],
      ),
    );
  }
}
