import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/command_editor_controller.dart';
import 'editor_input_formatter.dart';

/// The text field for commands. Everything a phone does to help with prose is
/// off, because it would change the command.
class EditorField extends StatelessWidget {
  const EditorField({
    required this.controller,
    required this.undo,
    required this.focusNode,
    required this.onCharacter,
    required this.onRun,
    required this.onTab,
    required this.onPaste,
    required this.enterRuns,
    this.minLines,
    this.maxLines,
    this.expands = false,
    this.contentPadding = EdgeInsets.zero,
    super.key,
  });

  final CommandEditorController controller;

  /// Of this field only. Two fields that share one undo each other's work: the
  /// small editor is still there behind the fullscreen one.
  final UndoHistoryController undo;
  final FocusNode focusNode;

  /// See [EditorInputFormatter.onCharacter].
  final bool Function(String character) onCharacter;
  final VoidCallback onRun;
  final VoidCallback onTab;
  final VoidCallback onPaste;
  final bool enterRuns;
  final int? minLines;
  final int? maxLines;
  final bool expands;
  final EdgeInsets contentPadding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, control: true): onRun,
        // Otherwise Tab moves to the Run button, and Enter then presses it.
        // Shift and Tab still leaves the editor.
        const SingleActivator(LogicalKeyboardKey.tab): onTab,
      },
      child: TextField(
        controller: controller.text,
        undoController: undo,
        focusNode: focusNode,
        minLines: minLines,
        maxLines: maxLines,
        expands: expands,
        textAlignVertical: expands ? TextAlignVertical.top : null,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        smartDashesType: SmartDashesType.disabled,
        smartQuotesType: SmartQuotesType.disabled,
        style: AppTypography.commandEditor,
        inputFormatters: [
          EditorInputFormatter(
            onCharacter: onCharacter,
            onEnter: enterRuns ? onRun : null,
            onTab: onTab,
          ),
        ],
        contextMenuBuilder: _buildContextMenu,
        // Keys around the editor must not close the keyboard.
        onTapOutside: (_) {},
        decoration: InputDecoration(
          hintText: l10n.editorHint,
          hintMaxLines: 1,
          hintStyle: AppTypography.commandEditor.copyWith(
            color: context.colors.textDisabled,
          ),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: contentPadding,
        ),
      ),
    );
  }

  /// The system menu, but pasting goes the same way as the paste button.
  Widget _buildContextMenu(BuildContext context, EditableTextState state) =>
      AdaptiveTextSelectionToolbar.buttonItems(
        anchors: state.contextMenuAnchors,
        buttonItems: [
          for (final item in state.contextMenuButtonItems)
            item.type == ContextMenuButtonType.paste
                ? item.copyWith(
                    onPressed: () {
                      state.hideToolbar();
                      onPaste();
                    },
                  )
                : item,
        ],
      );
}
