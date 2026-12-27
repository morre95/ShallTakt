import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../tokens/app_dimensions.dart';

enum ButtonVariant { primary, secondary, outline, danger }

/// The app's button. Figma: Button.
class ShellTaktButton extends StatelessWidget {
  const ShellTaktButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = ButtonVariant.primary,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ButtonVariant variant;

  /// Shows progress and ignores presses, so an action cannot run twice.
  final bool isLoading;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: _style(context),
    onPressed: isLoading ? null : onPressed,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.s8,
      children: [
        if (isLoading)
          const SizedBox.square(
            dimension: AppSizes.iconSmall,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else if (icon != null)
          Icon(icon, size: AppSizes.iconSmall),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    ),
  );

  ButtonStyle? _style(BuildContext context) {
    final colors = context.colors;
    return switch (variant) {
      ButtonVariant.primary => null,
      ButtonVariant.secondary => FilledButton.styleFrom(
        backgroundColor: colors.backgroundElevated,
        foregroundColor: colors.textPrimary,
      ),
      ButtonVariant.outline => FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: colors.textPrimary,
        side: BorderSide(color: colors.borderDefault),
      ),
      ButtonVariant.danger => FilledButton.styleFrom(
        backgroundColor: colors.statusErrorSubtle,
        foregroundColor: colors.statusError,
      ),
    };
  }
}

/// Two buttons of equal width, the main action to the right.
class ButtonPair extends StatelessWidget {
  const ButtonPair({required this.secondary, required this.primary, super.key});

  final Widget secondary;
  final Widget primary;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.s8,
    children: [
      Expanded(child: secondary),
      Expanded(child: primary),
    ],
  );
}

/// An icon that acts. The label is required because it is what a screen reader
/// says. Figma: Icon Button.
class ShellTaktIconButton extends StatelessWidget {
  const ShellTaktIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
    this.isCompact = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  /// 40 dp instead of 48, for the dense rows around the terminal.
  final bool isCompact;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: Icon(icon),
    tooltip: label,
    color: color,
    onPressed: onPressed,
    constraints: isCompact
        ? const BoxConstraints.tightFor(
            width: AppSizes.terminalKey,
            height: AppSizes.terminalKeyRow,
          )
        : null,
    padding: EdgeInsets.zero,
    style: isCompact
        ? IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap)
        : null,
  );
}
