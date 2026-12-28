import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/routes.dart';
import '../../../core/platform/device_service.dart';
import '../../../core/storage/tables.dart';
import '../../../design_system/app_theme.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../connections/domain/connection_profile_x.dart';
import '../../editor/presentation/command_editor.dart';
import '../../editor/presentation/completion_bar.dart';
import '../../editor/presentation/edit_bar.dart';
import '../../keyboard/presentation/keyboard_toolbar.dart';
import '../../sessions/application/session_manager.dart';
import '../../sessions/application/terminal_session.dart';
import '../../sessions/presentation/close_session.dart';
import '../../sessions/presentation/rename_session.dart';
import '../../sessions/presentation/session_switcher.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';
import '../../snippets/presentation/snippet_picker.dart';
import 'direct_input.dart';
import 'font_size_sheet.dart';
import 'terminal_actions.dart';
import 'terminal_header.dart';
import 'terminal_interaction.dart';
import 'terminal_menu.dart';
import 'terminal_status.dart';
import 'terminal_viewport.dart';

/// Shows one session. The session lives in [SessionManager], so leaving this
/// screen does not disconnect. Figma: 05 Terminal.
class TerminalScreen extends ConsumerWidget {
  const TerminalScreen({required this.sessionId, super.key});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(
      sessionManagerProvider.select((s) => s.find(sessionId)),
    );
    // Closed from here or from the session list; the route is on its way out.
    if (session == null) return const Scaffold();
    return _TerminalView(key: ValueKey(sessionId), session: session);
  }
}

class _TerminalView extends ConsumerStatefulWidget {
  const _TerminalView({required this.session, super.key});

  final TerminalSession session;

  @override
  ConsumerState<_TerminalView> createState() => _TerminalViewState();
}

class _TerminalViewState extends ConsumerState<_TerminalView> {
  /// Below this height the header and the edit bar give way to the text.
  static const double _crampedHeight = 300;
  static const double _minTerminalHeight = 48;

  /// Below this height the terminal, the editor and the keys do not fit
  /// together, and the text matters more than the keys.
  static const double _heightForKeys = 176;

  final _editorFocus = FocusNode(debugLabel: 'command editor');
  final _editorUndo = UndoHistoryController();
  final _directFocus = FocusNode(debugLabel: 'direct input');
  final _composing = ValueNotifier('');
  late final _interaction = TerminalInteraction(widget.session);
  late final _actions = TerminalActions(
    ref,
    widget.session,
    onInput: _interaction.scrollToBottom,
  );
  late final DeviceService _device = ref.read(deviceServiceProvider);
  late InputMode _shownMode = widget.session.mode;
  bool _isFullscreen = false;

  TerminalSession get _session => widget.session;
  bool get _isEditing => _session.mode == InputMode.editor;
  FocusNode get _inputFocus => _isEditing ? _editorFocus : _directFocus;

  @override
  void initState() {
    super.initState();
    _session.addListener(_onSessionChanged);
    if (ref.read(settingsProvider).terminal.keepScreenOn) {
      _device.setKeepScreenOn(enabled: true).ignore();
    }
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    _device.setKeepScreenOn(enabled: false).ignore();
    if (_isFullscreen) _showSystemBars(isVisible: true);
    _editorFocus.dispose();
    _editorUndo.dispose();
    _directFocus.dispose();
    _composing.dispose();
    _interaction.dispose();
    super.dispose();
  }

  /// Moves an open keyboard to the input that is now in use, whoever changed
  /// the mode.
  void _onSessionChanged() {
    if (_session.mode == _shownMode) return;
    _shownMode = _session.mode;
    final hadFocus = _editorFocus.hasFocus || _directFocus.hasFocus;
    if (!hadFocus) return;
    // The new input cannot take the focus until it has been built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showKeyboard();
    });
  }

  void _showKeyboard() {
    _inputFocus.requestFocus();
    // Focus alone does not bring back a keyboard the user has swiped away.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => SystemChannels.textInput.invokeMethod<void>('TextInput.show'),
    );
  }

  void _onTerminalTap() {
    // Uncovers the end of the output.
    _session.completer.dismiss();
    _showKeyboard();
  }

  void _toggleKeyboard(bool isVisible) => isVisible
      ? SystemChannels.textInput.invokeMethod<void>('TextInput.hide')
      : _showKeyboard();

  void _showSystemBars({required bool isVisible}) =>
      SystemChrome.setEnabledSystemUIMode(
        isVisible ? SystemUiMode.edgeToEdge : SystemUiMode.immersiveSticky,
      );

  void _toggleFullscreen() {
    setState(() => _isFullscreen = !_isFullscreen);
    _showSystemBars(isVisible: !_isFullscreen);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final isKeyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    return PopScope(
      canPop: !_isFullscreen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _toggleFullscreen();
      },
      child: Scaffold(
        backgroundColor: context.colors.backgroundPrimary,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([_session, _directFocus]),
            builder: (context, _) => LayoutBuilder(
              builder: (context, constraints) => _buildLayout(
                settings,
                height: constraints.maxHeight,
                isKeyboardVisible: isKeyboardVisible,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLayout(
    AppSettings settings, {
    required double height,
    required bool isKeyboardVisible,
  }) {
    final isCramped = height < _crampedHeight;
    final isHeaderVisible =
        settings.appearance.showHeader && !_isFullscreen && !isCramped;
    final hasTerminal = _session.hasConnected;
    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Column(
                children: [
                  if (isHeaderVisible || !hasTerminal) _buildHeader(),
                  Expanded(
                    child: hasTerminal
                        ? Stack(
                            children: [
                              Positioned.fill(child: _buildTerminal()),
                              if (!isHeaderVisible)
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: _buildMenu(),
                                ),
                            ],
                          )
                        : ConnectingView(
                            session: _session,
                            onCancel: _abandon,
                            onRetry: _session.connect,
                            onEdit: _session.profile.isSaved ? _edit : null,
                          ),
                  ),
                ],
              ),
              // On top of the output, which would otherwise get another size
              // each time. Large text can leave less than this of it.
              if (hasTerminal && _isEditing)
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: CompletionBar(completer: _session.completer),
                  ),
                ),
            ],
          ),
        ),
        if (hasTerminal)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: (height - _minTerminalHeight).clamp(
                0,
                double.infinity,
              ),
            ),
            child: SingleChildScrollView(
              reverse: true,
              child: _buildInputPanel(
                settings,
                height: height,
                isCramped: isCramped,
                isKeyboardVisible: isKeyboardVisible,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader() => TerminalHeader(
    session: _session,
    sessionCount: ref.watch(
      sessionManagerProvider.select((s) => s.sessions.length),
    ),
    onBack: () => Navigator.maybePop(context),
    onShowSessions: _switchSession,
    menu: _buildMenu(),
  );

  Widget _buildMenu() => TerminalMenu(
    session: _session,
    isFullscreen: _isFullscreen,
    onSelected: _onMenuSelected,
  );

  Widget _buildTerminal() => DirectInput(
    session: _session,
    focusNode: _directFocus,
    composing: _composing,
    onInput: _interaction.scrollToBottom,
    onCopy: () => copySelection(context, _interaction),
    onPaste: () => _actions.paste(context),
    onTextBlock: (text) => _actions.pasteDirectly(context, text),
    child: TerminalViewport(
      interaction: _interaction,
      isInputActive: !_isEditing && _directFocus.hasFocus,
      composing: _composing,
      onTap: _onTerminalTap,
      onSendToEditor: (text) => insertIntoEditor(context, _session, text),
    ),
  );

  Widget _buildInputPanel(
    AppSettings settings, {
    required double height,
    required bool isCramped,
    required bool isKeyboardVisible,
  }) {
    final hasRoom = height >= _heightForKeys;
    final hasLargeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TerminalNotice(
          session: _session,
          maxAttempts: settings.connection.reconnectAttempts,
          onReconnect: _session.connect,
        ),
        if (_isEditing)
          CommandEditor(
            controller: _session.editor,
            undo: _editorUndo,
            focusNode: _editorFocus,
            canRun: _session.isConnected,
            enterRuns: settings.keyboard.enterRuns,
            maxHeight: height * 0.45,
            onRun: () => _actions.run(context),
            onTab: _actions.complete,
            onCharacter: _actions.interceptCharacter,
            onPaste: () => _actions.paste(context),
            onHistory: _openHistory,
            onSaveSnippet: _saveSnippet,
            onFullscreen: () =>
                context.push(Routes.terminalEditor(_session.id)),
            singleRowLines: isCramped
                ? (hasRoom && !hasLargeText ? 2 : 1)
                : null,
          ),
        if (!isCramped)
          EditBar(
            session: _session,
            undo: _editorUndo,
            isKeyboardVisible: isKeyboardVisible,
            onModeChanged: (mode) => _session.mode = mode,
            onCopyText: (text) => Clipboard.setData(ClipboardData(text: text)),
            onPaste: () => _actions.paste(context),
            onSelectOutput: _interaction.selectLastLine,
            onToggleKeyboard: () => _toggleKeyboard(isKeyboardVisible),
          ),
        if (hasRoom || !_isEditing)
          KeyboardToolbar(
            controller: _session.keyboard,
            settings: settings.keyboard,
            isSingleRow:
                MediaQuery.orientationOf(context) == Orientation.landscape,
            onKey: _actions.pressKey,
            onCtrlLetter: _actions.pressCtrlLetter,
          ),
        const SizedBox(height: AppSpacing.s4),
      ],
    );
  }

  // Navigation

  void _abandon() {
    _session.disconnect();
    ref.read(sessionManagerProvider.notifier).close(_session.id);
    Navigator.maybePop(context);
  }

  void _edit() => context.push(Routes.connection(_session.profile.id));

  Future<void> _switchSession() async {
    final id = await showSessionSwitcher(context, currentId: _session.id);
    if (id == null || id == _session.id || !mounted) return;
    ref.read(sessionManagerProvider.notifier).activate(id);
    context.pushReplacement(Routes.terminal(id));
  }

  Future<void> _openHistory() async {
    final command = await context.push<String>(
      Routes.terminalHistory(_session.id),
    );
    if (command != null && mounted) {
      await insertIntoEditor(context, _session, command);
    }
  }

  Future<void> _openSnippets() async {
    final command = await pickSnippet(
      context,
      connectionId: _session.profile.id,
    );
    if (command != null && mounted) {
      await insertIntoEditor(context, _session, command);
    }
  }

  void _saveSnippet() =>
      context.push(Routes.newSnippet, extra: _session.editor.text.text);

  Future<void> _close() async {
    final isClosed = await closeSession(context, ref, _session);
    if (isClosed && mounted) Navigator.of(context).pop();
  }

  void _onMenuSelected(TerminalMenuItem item) {
    switch (item) {
      case TerminalMenuItem.snippets:
        _openSnippets();
      case TerminalMenuItem.history:
        _openHistory();
      case TerminalMenuItem.files:
        context.push(Routes.files(_session.id));
      case TerminalMenuItem.privateSession:
        _session.isPrivate = !_session.isPrivate;
      case TerminalMenuItem.fullscreen:
        _toggleFullscreen();
      case TerminalMenuItem.fontSize:
        showFontSizeSheet(context);
      case TerminalMenuItem.clear:
        _session.clearBuffer();
      case TerminalMenuItem.rename:
        renameSession(context, _session);
      case TerminalMenuItem.reconnect:
        _session.connect();
      case TerminalMenuItem.disconnect:
        disconnectSessions(
          context,
          ref,
          name: _session.label,
          sessions: [_session],
        );
      case TerminalMenuItem.close:
        _close();
    }
  }
}
