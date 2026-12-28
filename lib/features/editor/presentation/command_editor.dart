import 'package:flutter/material.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/command_editor_controller.dart';
import 'editor_field.dart';
import 'run_button.dart';

/// Writes and edits a command before it runs. Starts as a single line, grows
/// to five and then scrolls. Can be made taller by hand. Figma: Command
/// Editor.
class CommandEditor extends StatelessWidget {
  const CommandEditor({
    required this.controller,
    required this.undo,
    required this.focusNode,
    required this.canRun,
    required this.enterRuns,
    required this.maxHeight,
    required this.onRun,
    required this.onTab,
    required this.onCharacter,
    required this.onPaste,
    required this.onHistory,
    required this.onSaveSnippet,
    required this.onFullscreen,
    this.singleRowLines,
    super.key,
  });

  static const _maxLines = 5;

  final CommandEditorController controller;
  final UndoHistoryController undo;
  final FocusNode focusNode;
  final bool canRun;
  final bool enterRuns;

  /// Limit for resizing by hand.
  final double maxHeight;

  final VoidCallback onRun;
  final VoidCallback onTab;
  final bool Function(String character) onCharacter;
  final VoidCallback onPaste;
  final VoidCallback onHistory;
  final VoidCallback onSaveSnippet;
  final VoidCallback onFullscreen;

  /// Keeps the text and its controls on one row that shows at most this many
  /// lines, for landscape with an open keyboard.
  final int? singleRowLines;

  bool get _isSingleRow => singleRowLines != null;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ListenableBuilder(
      listenable: Listenable.merge([controller, focusNode]),
      builder: (context, _) {
        final width = constraints.maxWidth;
        final isExpanded =
            !_isSingleRow && controller.size == EditorSize.expanded;
        final isTall =
            isExpanded || !_isSingleRow && !_fitsOnOneLine(context, width);
        return ColoredBox(
          color: context.colors.backgroundSurface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isExpanded) _buildResizeHandle(context),
              Padding(
                // Keeps the text field and its focus when the layout changes.
                key: const ValueKey('field'),
                padding: const EdgeInsets.all(AppSpacing.s8),
                child: Row(
                  spacing: AppSpacing.s8,
                  children: [
                    Expanded(
                      key: const ValueKey('field'),
                      child: _buildField(context, isTall, isExpanded),
                    ),
                    if (!isTall)
                      RunButton(
                        isEnabled: canRun && !controller.isEmpty,
                        isCompact: true,
                        onPressed: onRun,
                      ),
                  ],
                ),
              ),
              if (isTall) _buildActions(context, width, isExpanded: isExpanded),
            ],
          ),
        );
      },
    ),
  );

  /// Whether the text fits next to the icons and the compact run button.
  bool _fitsOnOneLine(BuildContext context, double width) {
    if (controller.isMultiline) return false;
    const reserved = 190;
    final characterWidth = MediaQuery.textScalerOf(
      context,
    ).scale(AppTypography.commandEditor.fontSize! * 0.6);
    final columns = (width - reserved) / characterWidth;
    return controller.text.text.length <= columns;
  }

  Widget _buildField(BuildContext context, bool isTall, bool isExpanded) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.editorControl),
      height: isExpanded
          ? controller.expandedHeight.clamp(0, maxHeight).toDouble()
          : null,
      decoration: BoxDecoration(
        color: colors.backgroundTerminal,
        borderRadius: AppRadius.medium,
        border: Border.all(
          color: focusNode.hasFocus
              ? colors.borderFocused
              : colors.borderDefault,
        ),
      ),
      child: Row(
        children: [
          if (!isTall)
            _FieldIcon(
              icon: Icons.history_rounded,
              label: l10n.editorHistory,
              onPressed: onHistory,
            ),
          Expanded(
            key: const ValueKey('text'),
            child: EditorField(
              controller: controller,
              undo: undo,
              focusNode: focusNode,
              onCharacter: onCharacter,
              onRun: onRun,
              onTab: onTab,
              onPaste: onPaste,
              enterRuns: enterRuns,
              minLines: isExpanded ? null : 1,
              maxLines: isExpanded ? null : singleRowLines ?? _maxLines,
              expands: isExpanded,
              contentPadding: EdgeInsets.symmetric(
                horizontal: isTall ? AppSpacing.s12 : 0,
                vertical: AppSpacing.s8,
              ),
            ),
          ),
          if (!isTall)
            _FieldIcon(
              icon: Icons.open_in_full_rounded,
              label: l10n.editorExpand,
              // There is no room to grow in here.
              onPressed: _isSingleRow ? onFullscreen : controller.toggleSize,
              onLongPress: onFullscreen,
            ),
        ],
      ),
    );
  }

  Widget _buildResizeHandle(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void resize(double delta) =>
        controller.resizeBy(delta, maxHeight: maxHeight);
    return Semantics(
      label: l10n.editorResize,
      slider: true,
      onIncrease: () => resize(AppSpacing.s40),
      onDecrease: () => resize(-AppSpacing.s40),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: (details) => resize(-details.delta.dy),
        child: SizedBox(
          height: AppSpacing.s20,
          width: double.infinity,
          child: Center(
            child: Container(
              width: AppSpacing.s32,
              height: AppSpacing.s4,
              decoration: BoxDecoration(
                color: context.colors.textDisabled,
                borderRadius: AppRadius.pill,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Whether the long label fits next to the five tools.
  bool _fitsFullRunLabel(BuildContext context, double width) {
    const tools = 5 * AppSpacing.s40 + 2 * AppSpacing.s8;
    const buttonFrame = 50;
    final label = MediaQuery.textScalerOf(context).scale(115);
    return width >= tools + buttonFrame + label;
  }

  Widget _buildActions(
    BuildContext context,
    double width, {
    required bool isExpanded,
  }) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s8,
        0,
        AppSpacing.s8,
        AppSpacing.s8,
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ShellTaktIconButton(
                    icon: Icons.history_rounded,
                    label: l10n.editorHistory,
                    isCompact: true,
                    onPressed: onHistory,
                  ),
                  ShellTaktIconButton(
                    icon: Icons.star_outline_rounded,
                    label: l10n.editorSaveSnippet,
                    isCompact: true,
                    onPressed: controller.isEmpty ? null : onSaveSnippet,
                  ),
                  ShellTaktIconButton(
                    icon: Icons.backspace_outlined,
                    label: l10n.editorClear,
                    isCompact: true,
                    onPressed: controller.isEmpty ? null : controller.clear,
                  ),
                  ShellTaktIconButton(
                    icon: isExpanded
                        ? Icons.close_fullscreen_rounded
                        : Icons.open_in_full_rounded,
                    label: isExpanded ? l10n.editorCollapse : l10n.editorExpand,
                    isCompact: true,
                    onPressed: controller.toggleSize,
                  ),
                  ShellTaktIconButton(
                    icon: Icons.fullscreen_rounded,
                    label: l10n.editorFullscreen,
                    isCompact: true,
                    onPressed: onFullscreen,
                  ),
                ],
              ),
            ),
          ),
          RunButton(
            isEnabled: canRun && !controller.isEmpty,
            isCompact: !_fitsFullRunLabel(context, width),
            onPressed: onRun,
          ),
        ],
      ),
    );
  }
}

class _FieldIcon extends StatelessWidget {
  const _FieldIcon({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.onLongPress,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      canRequestFocus: false,
      borderRadius: AppRadius.medium,
      onTap: onPressed,
      onLongPress: onLongPress,
      child: SizedBox(
        width: AppSpacing.s40,
        height: AppSizes.editorControl,
        child: Icon(
          icon,
          size: AppSizes.iconSmall,
          color: context.colors.textSecondary,
        ),
      ),
    ),
  );
}
