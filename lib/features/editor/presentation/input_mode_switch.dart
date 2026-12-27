import 'package:flutter/material.dart';

import '../../../core/storage/tables.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';

String inputModeName(AppLocalizations l10n, InputMode mode) => switch (mode) {
  InputMode.direct => l10n.modeDirect,
  InputMode.editor => l10n.modeEditor,
};

/// Switches between direct mode and edit mode. Figma: Input Mode Switch.
class InputModeSwitch extends StatelessWidget {
  const InputModeSwitch({
    required this.mode,
    required this.onChanged,
    this.isCompact = false,
    super.key,
  });

  final InputMode mode;
  final ValueChanged<InputMode> onChanged;

  /// Hides the label when other tools need the room.
  final bool isCompact;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: AppLocalizations.of(context).modeSwitch,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.backgroundSurface,
        borderRadius: AppRadius.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in const [InputMode.direct, InputMode.editor])
            _Segment(
              mode: option,
              isSelected: option == mode,
              showLabel: option == mode && !isCompact,
              onTap: () => onChanged(option),
            ),
        ],
      ),
    ),
  );
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.mode,
    required this.isSelected,
    required this.showLabel,
    required this.onTap,
  });

  final InputMode mode;
  final bool isSelected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final color = isSelected ? colors.accentPrimary : colors.textSecondary;
    final name = inputModeName(l10n, mode);
    return Semantics(
      button: true,
      selected: isSelected,
      label: name,
      hint: mode == InputMode.direct
          ? l10n.modeDirectHint
          : l10n.modeEditorHint,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: AppSizes.terminalKeyRow,
          child: Center(
            child: Container(
              height: 32,
              margin: const EdgeInsets.all(2),
              constraints: const BoxConstraints(minWidth: AppSpacing.s40),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
              decoration: BoxDecoration(
                color: isSelected ? colors.accentPrimarySubtle : null,
                borderRadius: AppRadius.pill,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.s8,
                children: [
                  Icon(
                    mode == InputMode.direct
                        ? Icons.bolt_rounded
                        : Icons.edit_rounded,
                    size: 16,
                    color: color,
                  ),
                  if (showLabel)
                    Text(
                      name,
                      // The bar has a fixed height, so large text stops growing.
                      textScaler: MediaQuery.textScalerOf(
                        context,
                      ).clamp(maxScaleFactor: 1.3),
                      style: AppTypography.label.copyWith(color: color),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
