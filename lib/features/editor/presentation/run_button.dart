import 'package:flutter/material.dart';

import '../../../design_system/tokens/app_dimensions.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Sends the draft to the shell. Figma: Run Button.
class RunButton extends StatelessWidget {
  const RunButton({
    required this.isEnabled,
    required this.onPressed,
    this.isCompact = false,
    super.key,
  });

  final bool isEnabled;
  final VoidCallback onPressed;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: l10n.editorRunFull,
      excludeFromSemantics: true,
      child: FilledButton.icon(
        onPressed: isEnabled ? onPressed : null,
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, AppSizes.editorControl),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
        ),
        icon: const Icon(Icons.play_arrow_rounded, size: AppSizes.iconSmall),
        label: Text(isCompact ? l10n.editorRun : l10n.editorRunFull),
      ),
    );
  }
}
