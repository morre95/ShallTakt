import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../tokens/app_dimensions.dart';
import '../tokens/app_typography.dart';
import 'buttons.dart';

/// Limits line length on wide screens and centers the content.
class ContentWidth extends StatelessWidget {
  const ContentWidth({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
      child: child,
    ),
  );
}

/// A bordered card, tappable when [onTap] is set.
class ShellTaktCard extends StatelessWidget {
  const ShellTaktCard({
    required this.child,
    this.onTap,
    this.onLongPress,
    this.isHighlighted = false,
    this.padding = const EdgeInsets.all(AppSpacing.s12),
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isHighlighted;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.backgroundSurface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.large,
        side: BorderSide(
          color: isHighlighted ? colors.borderFocused : colors.borderDefault,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// A tinted square with an icon.
class IconTile extends StatelessWidget {
  const IconTile({
    required this.icon,
    required this.color,
    required this.background,
    super.key,
  });

  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    width: AppSizes.iconTile,
    height: AppSizes.iconTile,
    decoration: BoxDecoration(
      color: background,
      borderRadius: AppRadius.medium,
    ),
    child: Icon(icon, color: color, size: AppSizes.icon),
  );
}

enum Tone { neutral, info, warning, danger }

extension ToneColors on Tone {
  ({Color color, Color subtle}) of(BuildContext context) {
    final colors = context.colors;
    return switch (this) {
      Tone.neutral => (
        color: colors.accentPrimary,
        subtle: colors.accentPrimarySubtle,
      ),
      Tone.info => (color: colors.statusInfo, subtle: colors.statusInfoSubtle),
      Tone.warning => (
        color: colors.statusWarning,
        subtle: colors.statusWarningSubtle,
      ),
      Tone.danger => (
        color: colors.statusError,
        subtle: colors.statusErrorSubtle,
      ),
    };
  }
}

/// A message inside a screen, announced when it appears. Figma: Banner.
class InlineBanner extends StatelessWidget {
  const InlineBanner({
    required this.message,
    this.tone = Tone.info,
    this.leading,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String message;
  final Tone tone;
  final Widget? leading;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = tone.of(context);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        decoration: BoxDecoration(
          color: palette.subtle,
          borderRadius: AppRadius.medium,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
        constraints: const BoxConstraints(minHeight: AppSizes.iconTile),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            leading ??
                Icon(
                  switch (tone) {
                    Tone.neutral || Tone.info => Icons.info_rounded,
                    Tone.warning => Icons.warning_rounded,
                    Tone.danger => Icons.error_rounded,
                  },
                  size: AppSpacing.s20,
                  color: palette.color,
                ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
                child: Text(message, style: AppTypography.label),
              ),
            ),
            if (actionLabel != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  textStyle: AppTypography.label,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                  ),
                ),
                child: Text(actionLabel!),
              ),
          ],
        ),
      ),
    );
  }
}

/// Fills a screen that has nothing else to show. Figma: State Message.
class StateMessage extends StatelessWidget {
  const StateMessage({
    required this.icon,
    required this.title,
    required this.body,
    this.tone = Tone.neutral,
    this.actions = const [],
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;
  final Tone tone;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = tone.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxDialogWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: palette.subtle,
                  borderRadius: AppRadius.large,
                ),
                child: Icon(icon, size: 28, color: palette.color),
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                title,
                style: AppTypography.heading,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                body,
                style: AppTypography.body.copyWith(color: colors.textSecondary),
                textAlign: TextAlign.center,
              ),
              if (actions.isNotEmpty) const SizedBox(height: AppSpacing.s24),
              for (final action in actions)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                  child: SizedBox(width: double.infinity, child: action),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Monospace text in a terminal-colored box, for commands and fingerprints.
class CodeBox extends StatelessWidget {
  const CodeBox(this.text, {this.color, this.maxLines, super.key});

  final String text;
  final Color? color;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s12,
      vertical: AppSpacing.s8,
    ),
    decoration: BoxDecoration(
      color: context.colors.backgroundTerminal,
      borderRadius: AppRadius.small,
    ),
    child: Text(
      text,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: AppTypography.terminalSmall.copyWith(color: color),
    ),
  );
}

/// Shown while a list loads.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

/// Shown when stored data could not be read.
class ErrorView extends StatelessWidget {
  const ErrorView({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
    super.key,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => StateMessage(
    icon: Icons.error_rounded,
    tone: Tone.danger,
    title: message,
    body: '',
    actions: [ShellTaktButton(label: retryLabel, onPressed: onRetry)],
  );
}

/// A row of choices where one is selected.
class FilterChips<T> extends StatelessWidget {
  const FilterChips({
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    super.key,
  });

  final List<T> options;
  final T selected;
  final String Function(T option) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: AppSpacing.s8,
        children: [
          for (final option in options)
            ChoiceChip(
              label: Text(labelOf(option)),
              selected: option == selected,
              onSelected: (_) => onSelected(option),
              showCheckmark: false,
              labelStyle: AppTypography.label.copyWith(
                color: option == selected
                    ? colors.accentPrimary
                    : colors.textSecondary,
              ),
              backgroundColor: colors.backgroundSurface,
              selectedColor: colors.accentPrimarySubtle,
              shape: const StadiumBorder(),
              side: BorderSide(
                color: option == selected
                    ? colors.borderFocused
                    : colors.borderDefault,
              ),
            ),
        ],
      ),
    );
  }
}
