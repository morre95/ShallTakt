import 'package:flutter/material.dart';

import '../../../core/storage/tables.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../sessions/application/terminal_session.dart';
import 'input_mode_switch.dart';

/// Mode switch and clipboard tools between the editor and the keys. The tools
/// follow what is selected. Figma: Edit Bar.
class EditBar extends StatelessWidget {
  const EditBar({
    required this.session,
    required this.undo,
    required this.isKeyboardVisible,
    required this.onModeChanged,
    required this.onCopyText,
    required this.onPaste,
    required this.onSelectOutput,
    required this.onToggleKeyboard,
    super.key,
  });

  final TerminalSession session;

  /// Of the editor this bar belongs to.
  final UndoHistoryController undo;
  final bool isKeyboardVisible;
  final ValueChanged<InputMode> onModeChanged;

  /// Puts text from the editor on the clipboard.
  final ValueChanged<String> onCopyText;
  final VoidCallback onPaste;

  /// Starts selecting terminal output without a gesture. Null where no output
  /// is shown.
  final VoidCallback? onSelectOutput;
  final VoidCallback onToggleKeyboard;

  @override
  Widget build(BuildContext context) {
    final editor = session.editor;
    return ListenableBuilder(
      listenable: Listenable.merge([session, editor, undo]),
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final isEditing = session.mode == InputMode.editor;
        final hasSelection = isEditing && editor.hasSelection;
        final hasProgramHint = isEditing && session.isProgramInFrontOfShell;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
          child: Row(
            children: [
              InputModeSwitch(
                mode: session.mode,
                isCompact:
                    hasSelection ||
                    !_fitsModeName(context, hasProgramHint: hasProgramHint),
                onChanged: onModeChanged,
              ),
              if (hasProgramHint) _ProgramHint(message: l10n.editorAppRunning),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Row(
                      children: [
                        if (hasSelection)
                          ..._selectionTools(l10n)
                        else if (isEditing)
                          ..._undoTools(l10n)
                        else
                          _tool(
                            Icons.text_fields_rounded,
                            l10n.selectionStart,
                            onSelectOutput,
                          ),
                        _tool(
                          Icons.content_paste_rounded,
                          l10n.actionPaste,
                          onPaste,
                        ),
                        if (hasSelection)
                          _tool(
                            Icons.select_all_rounded,
                            l10n.actionSelectAll,
                            editor.selectAll,
                          ),
                        _tool(
                          isKeyboardVisible
                              ? Icons.keyboard_hide_rounded
                              : Icons.keyboard_rounded,
                          isKeyboardVisible
                              ? l10n.keyboardHide
                              : l10n.keyboardShow,
                          onToggleKeyboard,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Large text would push undo out of view.
  bool _fitsModeName(BuildContext context, {required bool hasProgramHint}) {
    final tools = (hasProgramHint ? 5 : 4) * AppSpacing.s40 + 2 * AppSpacing.s8;
    const switchFrame = 80;
    final name = MediaQuery.textScalerOf(context).scale(104);
    return MediaQuery.sizeOf(context).width >= tools + switchFrame + name;
  }

  List<Widget> _selectionTools(AppLocalizations l10n) => [
    _tool(
      Icons.content_cut_rounded,
      l10n.actionCut,
      () => onCopyText(session.editor.cutSelection()),
    ),
    _tool(
      Icons.copy_rounded,
      l10n.actionCopy,
      () => onCopyText(session.editor.selectedText),
    ),
  ];

  List<Widget> _undoTools(AppLocalizations l10n) => [
    _tool(
      Icons.undo_rounded,
      l10n.actionUndo,
      undo.value.canUndo ? undo.undo : null,
    ),
    _tool(
      Icons.redo_rounded,
      l10n.actionRedo,
      undo.value.canRedo ? undo.redo : null,
    ),
  ];

  Widget _tool(IconData icon, String label, VoidCallback? onPressed) =>
      ShellTaktIconButton(
        icon: icon,
        label: label,
        isCompact: true,
        onPressed: onPressed,
      );
}

/// Says on a tap that the command goes to the program that has the screen.
class _ProgramHint extends StatelessWidget {
  const _ProgramHint({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: message,
    child: Tooltip(
      message: message,
      excludeFromSemantics: true,
      triggerMode: TooltipTriggerMode.tap,
      // Two sentences take longer to read than the name of a button.
      showDuration: const Duration(seconds: 6),
      preferBelow: false,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: SizedBox(
        width: AppSizes.terminalKey,
        height: AppSizes.terminalKeyRow,
        child: Icon(
          Icons.info_rounded,
          size: AppSpacing.s20,
          color: context.colors.statusInfo,
        ),
      ),
    ),
  );
}
