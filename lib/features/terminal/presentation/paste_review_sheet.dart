import 'package:flutter/material.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/components/dialogs.dart';
import '../../../design_system/components/surfaces.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/terminal_text.dart';

/// What the user decided. Null means that nothing should be pasted.
sealed class PasteDecision {
  const PasteDecision(this.text);

  final String text;
}

class PasteIntoEditor extends PasteDecision {
  const PasteIntoEditor(super.text);
}

class PasteDirectly extends PasteDecision {
  const PasteDirectly(super.text);
}

/// Shows text that could run commands before any of it is sent. Figma:
/// Paste review.
Future<PasteDecision?> reviewPaste(
  BuildContext context,
  PasteAnalysis analysis, {
  required bool isBracketed,
}) => showShellTaktSheet<PasteDecision>(
  context,
  title: AppLocalizations.of(context).pasteReviewTitle,
  builder: (_) => _PasteReview(analysis: analysis, isBracketed: isBracketed),
);

class _PasteReview extends StatefulWidget {
  const _PasteReview({required this.analysis, required this.isBracketed});

  final PasteAnalysis analysis;
  final bool isBracketed;

  @override
  State<_PasteReview> createState() => _PasteReviewState();
}

class _PasteReviewState extends State<_PasteReview> {
  static const _maxShownLines = 8;

  late bool _shouldStrip = widget.analysis.hasTrailingBreak;

  String get _text => _shouldStrip
      ? widget.analysis.withoutTrailingBreaks
      : widget.analysis.text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final analysis = widget.analysis;
    final hiddenLines = analysis.lines.length - _maxShownLines;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          InlineBanner(tone: Tone.warning, message: _describe(l10n)),
          CodeBox(analysis.lines.take(_maxShownLines).join('\n')),
          if (hiddenLines > 0)
            Text(
              l10n.pasteReviewMore(hiddenLines),
              style: AppTypography.caption.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          if (analysis.hasTrailingBreak)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _shouldStrip,
              onChanged: (value) =>
                  setState(() => _shouldStrip = value ?? true),
              title: Text(l10n.pasteReviewStrip, style: AppTypography.label),
            ),
          ShellTaktButton(
            label: l10n.pasteReviewEdit,
            icon: Icons.edit_rounded,
            onPressed: () => Navigator.pop(context, PasteIntoEditor(_text)),
          ),
          ButtonPair(
            secondary: ShellTaktButton(
              label: l10n.actionCancel,
              variant: ButtonVariant.secondary,
              onPressed: () => Navigator.pop(context),
            ),
            primary: ShellTaktButton(
              label: l10n.pasteReviewAnyway,
              variant: ButtonVariant.danger,
              onPressed: () => Navigator.pop(context, PasteDirectly(_text)),
            ),
          ),
        ],
      ),
    );
  }

  String _describe(AppLocalizations l10n) {
    final analysis = widget.analysis;
    return [
      if (analysis.hasTrailingBreak && !analysis.isMultiline)
        l10n.pasteReviewTrailing
      else
        l10n.pasteReviewLines(analysis.lines.length),
      if (analysis.removedCharacters > 0)
        l10n.pasteReviewControl(analysis.removedCharacters),
      if (widget.isBracketed) l10n.pasteReviewBracketed,
    ].join(' ');
  }
}
