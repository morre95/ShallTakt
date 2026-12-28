import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/routes.dart';
import '../../../core/storage/tables.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/components/buttons.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../keyboard/presentation/keyboard_toolbar.dart';
import '../../sessions/application/session_manager.dart';
import '../../sessions/application/terminal_session.dart';
import '../../settings/application/settings_controller.dart';
import '../../terminal/presentation/terminal_actions.dart';
import 'completion_bar.dart';
import 'edit_bar.dart';
import 'editor_field.dart';
import 'line_numbers.dart';
import 'run_button.dart';

/// The draft of a session in full height, with line numbers. Edits the same
/// text as the small editor. Figma: 27 Fullscreen editor.
class EditorScreen extends ConsumerWidget {
  const EditorScreen({required this.sessionId, super.key});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(
      sessionManagerProvider.select((s) => s.find(sessionId)),
    );
    return session == null ? const Scaffold() : _EditorView(session: session);
  }
}

class _EditorView extends ConsumerStatefulWidget {
  const _EditorView({required this.session});

  final TerminalSession session;

  @override
  ConsumerState<_EditorView> createState() => _EditorViewState();
}

class _EditorViewState extends ConsumerState<_EditorView> {
  /// Below this height the text gets the room of the run row and the edit bar.
  static const double _crampedHeight = 420;

  final _focus = FocusNode(debugLabel: 'fullscreen editor');
  final _undo = UndoHistoryController();
  late final _actions = TerminalActions(ref, widget.session);

  TerminalSession get _session => widget.session;

  @override
  void initState() {
    super.initState();
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _focus.dispose();
    _undo.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    await _actions.run(context);
    // A draft that was sent is gone, so there is nothing left to edit here.
    if (mounted && _session.editor.isEmpty) Navigator.pop(context);
  }

  Future<void> _openHistory() async {
    final command = await context.push<String>(
      Routes.terminalHistory(_session.id),
    );
    if (command != null && mounted) {
      await insertIntoEditor(context, _session, command);
    }
  }

  void _toggleKeyboard(bool isVisible) {
    if (!isVisible) _focus.requestFocus();
    SystemChannels.textInput.invokeMethod<void>(
      isVisible ? 'TextInput.hide' : 'TextInput.show',
    );
  }

  void _onModeChanged(InputMode mode) {
    if (mode == InputMode.editor) return;
    _session.mode = mode;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).keyboard;
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final isKeyboardVisible = keyboardHeight > 0;
    final isCramped =
        MediaQuery.sizeOf(context).height - keyboardHeight < _crampedHeight;
    return Scaffold(
      appBar: _buildAppBar(context, showsRunButton: isCramped),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => Column(
                  children: [
                    Expanded(child: _buildText(settings.enterRuns)),
                    // Goes before the text when there is not room for both.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: constraints.maxHeight,
                      ),
                      child: CompletionBar(completer: _session.completer),
                    ),
                  ],
                ),
              ),
            ),
            if (!isCramped) ...[
              Padding(
                padding: const EdgeInsets.all(AppSpacing.s8),
                child: SizedBox(
                  width: double.infinity,
                  child: _buildRunButton(isCompact: false),
                ),
              ),
              EditBar(
                session: _session,
                undo: _undo,
                isKeyboardVisible: isKeyboardVisible,
                onModeChanged: _onModeChanged,
                onCopyText: (text) =>
                    Clipboard.setData(ClipboardData(text: text)),
                onPaste: () => _actions.paste(context),
                onSelectOutput: null,
                onToggleKeyboard: () => _toggleKeyboard(isKeyboardVisible),
              ),
            ],
            KeyboardToolbar(
              controller: _session.keyboard,
              settings: settings,
              isSingleRow:
                  MediaQuery.orientationOf(context) == Orientation.landscape,
              onKey: _actions.pressKey,
              onCtrlLetter: _actions.pressCtrlLetter,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRunButton({required bool isCompact}) => ListenableBuilder(
    listenable: Listenable.merge([_session, _session.editor]),
    builder: (context, _) => RunButton(
      isEnabled: _session.isConnected && !_session.editor.isEmpty,
      isCompact: isCompact,
      onPressed: _run,
    ),
  );

  PreferredSizeWidget _buildAppBar(
    BuildContext context, {
    required bool showsRunButton,
  }) {
    final l10n = AppLocalizations.of(context);
    final editor = _session.editor;
    return AppBar(
      leading: ShellTaktIconButton(
        icon: Icons.close_fullscreen_rounded,
        label: l10n.editorCollapse,
        onPressed: () => Navigator.pop(context),
      ),
      title: ListenableBuilder(
        listenable: editor,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.editorFullscreenTitle, style: AppTypography.label),
            Text(
              l10n.editorLines(_session.label, editor.lineCount),
              style: AppTypography.caption.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      actions: [
        ShellTaktIconButton(
          icon: Icons.history_rounded,
          label: l10n.editorHistory,
          onPressed: _openHistory,
        ),
        ListenableBuilder(
          listenable: editor,
          builder: (context, _) => Row(
            children: [
              ShellTaktIconButton(
                icon: Icons.star_outline_rounded,
                label: l10n.editorSaveSnippet,
                onPressed: editor.isEmpty
                    ? null
                    : () => context.push(
                        Routes.newSnippet,
                        extra: editor.text.text,
                      ),
              ),
              ShellTaktIconButton(
                icon: Icons.backspace_outlined,
                label: l10n.editorClear,
                onPressed: editor.isEmpty ? null : editor.clear,
              ),
            ],
          ),
        ),
        if (showsRunButton)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s8),
            child: _buildRunButton(isCompact: true),
          ),
      ],
    );
  }

  Widget _buildText(bool enterRuns) => ColoredBox(
    color: context.colors.backgroundTerminal,
    child: LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s8),
        child: LineNumbers(
          controller: _session.editor.text,
          style: AppTypography.commandEditor,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: max(0, constraints.maxHeight - 2 * AppSpacing.s8),
            ),
            child: EditorField(
              controller: _session.editor,
              undo: _undo,
              focusNode: _focus,
              enterRuns: enterRuns,
              onRun: _run,
              onTab: _actions.complete,
              onCharacter: _actions.interceptCharacter,
              onPaste: () => _actions.paste(context),
            ),
          ),
        ),
      ),
    ),
  );
}
