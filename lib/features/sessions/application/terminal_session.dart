import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:xterm/xterm.dart';

import '../../../core/storage/app_database.dart';
import '../../../core/storage/tables.dart';
import '../../connections/domain/connection_profile_x.dart';
import '../../editor/application/command_editor_controller.dart';
import '../../editor/application/draft_completer.dart';
import '../../keyboard/application/keyboard_controller.dart';
import '../../keyboard/domain/toolbar_key.dart';
import '../../ssh/domain/connection_failure.dart';
import '../../ssh/domain/connection_interactor.dart';
import '../../ssh/domain/remote_files.dart';
import '../../ssh/domain/shell_transport.dart';
import '../../terminal/domain/buffer_text.dart';
import '../../terminal/domain/key_encoder.dart';
import '../../terminal/domain/mouse_encoder.dart';
import '../../terminal/domain/output_guard.dart';
import '../../terminal/domain/terminal_text.dart';
import '../../terminal/domain/word_separators.dart';
import '../domain/prompt_tracker.dart';
import '../domain/shell_folder.dart';

enum SessionStatus {
  disconnected,
  connecting,
  verifyingHost,
  authenticating,
  connected,
  reconnecting,
  disconnecting,
  failed;

  bool get isBusy => switch (this) {
    connecting ||
    verifyingHost ||
    authenticating ||
    reconnecting ||
    disconnecting => true,
    _ => false,
  };
}

/// Settings a session follows. Read when they are needed, so a change applies
/// to sessions that are already open.
typedef ReconnectPolicy = ({bool isEnabled, int attempts});

/// One shell and everything that belongs to it: terminal contents, draft,
/// input mode and modifier keys. Exists independently of any screen.
class TerminalSession extends ChangeNotifier {
  TerminalSession({
    required this.id,
    required this._profile,
    required this._label,
    required this._connector,
    required this._interactor,
    required this._reconnectPolicy,
    required int scrollbackLines,
    required InputMode defaultMode,
    this._isPrivate = false,
    this._findSavedProfile,
    this.onConnected,
    this.onCommand,
  }) : _mode = _profile.inputMode ?? defaultMode {
    terminal = Terminal(
      maxLines: scrollbackLines,
      platform: TerminalTargetPlatform.linux,
      wordSeparators: terminalWordSeparators,
      onOutput: _send,
      onResize: _onResize,
      // Titles, icons and private sequences come from the server and are
      // ignored on purpose. See docs/SECURITY.md.
    );
  }

  /// Leaves alternate screen, mouse, paste and cursor modes that a program
  /// left behind when the connection went away.
  static const _resetModes =
      '\x1b[?1049l\x1b[?1000l\x1b[?1002l\x1b[?1003l\x1b[?1006l'
      '\x1b[?2004l\x1b[?1l\x1b>\x1b[?25h\x1b[0m\r\n';
  static const _resizeDelay = Duration(milliseconds: 80);
  static const _maxReconnectDelay = Duration(seconds: 15);

  /// An attempt without a network costs next to nothing. The phone may still
  /// reach a computer on its own hotspot or cable.
  static const _offlineReconnectDelay = Duration(seconds: 30);

  /// Most commands are done before this, and need no comment.
  static const _busyDelay = Duration(seconds: 1);

  final String id;
  final ShellConnector _connector;
  final ConnectionInteractor _interactor;
  final ReconnectPolicy Function() _reconnectPolicy;

  /// Reads the connection as it is saved now. Null when it has been deleted.
  final Future<ConnectionProfile?> Function()? _findSavedProfile;
  final void Function(TerminalSession session)? onConnected;

  /// Called for commands that may be added to the history.
  final void Function(TerminalSession session, String command)? onCommand;

  late final Terminal terminal;
  late final _guard = OutputGuard(terminal, onFolder: _folder.onReport);
  final selection = TerminalController();
  final editor = CommandEditorController();
  late final completer = DraftCompleter(
    editor,
    openFiles: openFiles,
    shellFolder: () => _folder.path,
  );
  final keyboard = KeyboardController();
  final _secrets = SessionSecrets();
  final _prompt = PromptTracker();
  final _folder = ShellFolder();

  ConnectionProfile _profile;
  String _label;
  SessionStatus _status = SessionStatus.disconnected;
  ConnectionFailure? _failure;
  InputMode _mode;
  bool _isPrivate;
  bool _hasConnected = false;
  bool _isDisposed = false;
  bool _wasFullScreen = false;
  bool _isAtPasswordPrompt = false;
  bool _isBusy = false;
  bool _isOffline = false;
  int _reconnectAttempt = 0;
  DateTime? _disconnectedAt;
  ShellTransport? _transport;
  CancelSignal? _cancel;
  Timer? _resizeTimer;
  Timer? _busyTimer;
  Completer<void>? _retryNow;

  /// The connection as it was when the user last asked to connect.
  ConnectionProfile get profile => _profile;

  /// Name shown to the user. Numbered at first when a server has several
  /// sessions.
  String get label => _label;
  SessionStatus get status => _status;
  ConnectionFailure? get failure => _failure;
  InputMode get mode => _mode;
  bool get isPrivate => _isPrivate;
  bool get isConnected => _status == SessionStatus.connected;

  /// Whether a shell has been open, so there is output worth showing.
  bool get hasConnected => _hasConnected;
  int get reconnectAttempt => _reconnectAttempt;
  DateTime? get disconnectedAt => _disconnectedAt;

  /// True while a program such as vim owns the whole screen.
  bool get isFullScreenProgram => terminal.isUsingAltBuffer;

  /// Whether a command reaches that program instead of the shell. The tmux that
  /// the app starts always has the screen, and what runs in it is the shell.
  bool get isProgramInFrontOfShell =>
      isConnected && isFullScreenProgram && !_profile.useTmux;

  /// A guess based on the text before the cursor when the last output came. A
  /// program still waits for its answer after the terminal has changed size.
  bool get isAtPasswordPrompt => _isAtPasswordPrompt;

  /// A guess that something the user ran has not finished, so that the next
  /// command would go to it instead of to the shell.
  bool get isBusy => _isBusy;

  /// Whether the next attempt to reconnect waits for the phone to get a network.
  bool get isWaitingForNetwork =>
      _isOffline && _status == SessionStatus.reconnecting;

  /// The last line with content, for the session list.
  String get lastLine {
    final buffer = terminal.buffer;
    for (var y = buffer.absoluteCursorY; y >= 0; y--) {
      final text = buffer.lines[y].getText().trimRight();
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  set label(String value) {
    if (_label == value) return;
    _label = value;
    notifyListeners();
  }

  set mode(InputMode value) {
    if (_mode == value) return;
    _mode = value;
    completer.dismiss();
    notifyListeners();
  }

  set isPrivate(bool value) {
    if (_isPrivate == value) return;
    _isPrivate = value;
    notifyListeners();
  }

  // Connection

  Future<void> connect() async {
    if (_status.isBusy || isConnected) return;
    _reconnectAttempt = 0;
    _setStatus(SessionStatus.connecting);
    final cancel = _cancel = CancelSignal();
    final failure = await _attempt(cancel, usesSavedProfile: true);
    // The user may have cancelled this attempt and started another one.
    if (failure != null && identical(_cancel, cancel)) {
      _setStatus(
        _hasConnected ? SessionStatus.disconnected : SessionStatus.failed,
        failure: failure,
      );
    }
  }

  Future<void> disconnect() async {
    _cancel?.cancel();
    final transport = _transport;
    if (transport == null) {
      if (_status.isBusy) _setStatus(SessionStatus.disconnected);
      return;
    }
    _setStatus(SessionStatus.disconnecting);
    await transport.close();
  }

  /// Tells the session that the phone got another network, or lost the one it
  /// had.
  void onNetworkChanged({required bool isAvailable}) {
    _isOffline = !isAvailable;
    if (isAvailable) {
      recover();
    } else if (_status == SessionStatus.reconnecting) {
      notifyListeners();
    }
  }

  /// Finds out at once whether the connection survived a new network or a phone
  /// that has been asleep, and does not wait to restore one that was lost.
  void recover() {
    switch (_status) {
      case SessionStatus.connected:
        _transport?.checkAlive();
      case SessionStatus.reconnecting when !_isOffline:
        final retryNow = _retryNow;
        if (retryNow != null && !retryNow.isCompleted) retryNow.complete();
      case SessionStatus.disconnected
          when (_failure?.isTransient ?? false) && _reconnectPolicy().isEnabled:
        unawaited(_reconnect());
      default:
    }
  }

  /// Returns null on success.
  Future<ConnectionFailure?> _attempt(
    CancelSignal cancel, {
    bool usesSavedProfile = false,
  }) async {
    if (usesSavedProfile) await _updateProfile();
    if (_isDisposed || cancel.isCancelled) {
      return const ConnectionFailure(FailureKind.cancelled);
    }
    try {
      final transport = await _connector.connect(
        ShellRequest(
          profile: profile,
          columns: terminal.viewWidth,
          rows: terminal.viewHeight,
          secrets: _secrets,
          interactor: _interactor,
          onStage: (stage) {
            if (!cancel.isCancelled) _onStage(stage);
          },
          cancel: cancel,
        ),
      );
      if (_isDisposed || cancel.isCancelled) {
        await transport.close();
        return const ConnectionFailure(FailureKind.cancelled);
      }
      _attach(transport);
      return null;
    } on ConnectionFailure catch (failure) {
      // A password that stopped working must not be tried again.
      if (failure.kind == FailureKind.authentication) _secrets.clear();
      return failure;
    }
  }

  /// Takes over what the user has corrected in the connection. Only when the
  /// user asks to connect: a session that reconnects by itself must not turn up
  /// on another server.
  Future<void> _updateProfile() async {
    final saved = await _findSavedProfile?.call();
    if (saved == null || _isDisposed) return;
    final old = _profile;
    _profile = saved;
    if (_label == old.name) _label = saved.name;
    // What was typed for one account must never be sent to another.
    final isSameAccount =
        old.address == saved.address &&
        old.authMethod == saved.authMethod &&
        old.keyId == saved.keyId;
    if (!isSameAccount) _secrets.clear();
  }

  void _onStage(ConnectionStage stage) {
    if (_isDisposed || _status == SessionStatus.reconnecting) return;
    _setStatus(switch (stage) {
      ConnectionStage.connecting => SessionStatus.connecting,
      ConnectionStage.verifyingHost => SessionStatus.verifyingHost,
      ConnectionStage.authenticating => SessionStatus.authenticating,
    });
  }

  void _attach(ShellTransport transport) {
    _transport = transport;
    _hasConnected = true;
    _forgetPrompt();
    _folder.reset();
    _guard.reset();
    // The decoder keeps the start of a character that was split between
    // packets, and replaces bytes that are not UTF-8.
    final decoder = const Utf8Decoder(
      allowMalformed: true,
    ).startChunkedConversion(_OutputSink(_onOutput));
    transport.output.listen(decoder.add, onDone: decoder.close);
    transport.done.then((end) => _onEnd(transport, end));
    transport.resize(terminal.viewWidth, terminal.viewHeight, 0, 0);
    _setStatus(SessionStatus.connected);
    onConnected?.call(this);
  }

  void _onOutput(String text) {
    if (_isDisposed) return;
    _guard.write(text);
    final line = terminal.buffer.textBeforeCursor;
    _watchPrompt(line);
    final wasAtPasswordPrompt = _isAtPasswordPrompt;
    _isAtPasswordPrompt = looksLikePasswordPrompt(line);
    if (isFullScreenProgram == _wasFullScreen &&
        _isAtPasswordPrompt == wasAtPasswordPrompt) {
      return;
    }
    _wasFullScreen = isFullScreenProgram;
    notifyListeners();
  }

  void _watchPrompt(String line) {
    if (isFullScreenProgram || _prompt.isReady(line)) {
      _busyTimer?.cancel();
      _busyTimer = null;
      _setBusy(false);
    } else {
      _busyTimer ??= Timer(_busyDelay, () => _setBusy(true));
    }
  }

  void _setBusy(bool value) {
    if (_isBusy == value) return;
    _isBusy = value;
    notifyListeners();
  }

  void _forgetPrompt() {
    _prompt.reset();
    _busyTimer?.cancel();
    _busyTimer = null;
    _isBusy = false;
  }

  void _onEnd(ShellTransport transport, ShellEnd end) {
    if (_isDisposed || !identical(_transport, transport)) return;
    _transport = null;
    completer.onDisconnected();
    _forgetPrompt();
    _disconnectedAt = DateTime.now();
    terminal.write(_resetModes);
    _wasFullScreen = isFullScreenProgram;
    final wasRequested = _status == SessionStatus.disconnecting;
    if (end == ShellEnd.lost && !wasRequested) {
      unawaited(_reconnect());
    } else {
      _setStatus(SessionStatus.disconnected);
    }
  }

  /// Opens a new shell after a network drop. Never sends anything to it:
  /// earlier commands are not run again.
  Future<void> _reconnect() async {
    ConnectionFailure failure = const ConnectionFailure(FailureKind.lost);
    final policy = _reconnectPolicy();
    if (policy.isEnabled) {
      for (var attempt = 1; attempt <= policy.attempts;) {
        _reconnectAttempt = attempt;
        _setStatus(SessionStatus.reconnecting);
        final cancel = _cancel = CancelSignal();
        final retryNow = _retryNow = Completer<void>();
        final isOffline = _isOffline;
        final timer = Timer(
          isOffline ? _offlineReconnectDelay : _delayBefore(attempt),
          () {
            if (!retryNow.isCompleted) retryNow.complete();
          },
        );
        await Future.any([retryNow.future, cancel.whenCancelled]);
        timer.cancel();
        if (_isDisposed || cancel.isCancelled) return;
        final result = await _attempt(cancel);
        if (result == null || _isDisposed || !identical(_cancel, cancel)) {
          return;
        }
        failure = result;
        if (!result.isTransient) break;
        // Waiting for a network must not use up the attempts.
        if (!isOffline) attempt++;
      }
    }
    if (_status == SessionStatus.disconnected) return;
    _setStatus(SessionStatus.disconnected, failure: failure);
  }

  static Duration _delayBefore(int attempt) {
    final delay = Duration(seconds: 1 << (attempt - 1).clamp(0, 4));
    return delay < _maxReconnectDelay ? delay : _maxReconnectDelay;
  }

  // Input

  /// Text typed in direct mode. Armed modifiers apply to a single character,
  /// never to a whole word from a suggestion.
  void typeText(String text) {
    if (text.isEmpty) return;
    final modifiers = keyboard.consume();
    final isSingle = text.runes.length == 1;
    _send(
      isSingle
          ? KeyEncoder.text(text, ctrl: modifiers.ctrl, alt: modifiers.alt)
          : text,
    );
  }

  /// A key held together with real modifier keys on a hardware keyboard.
  void typeCombination(String key, {required bool ctrl, required bool alt}) =>
      _send(KeyEncoder.text(key, ctrl: ctrl, alt: alt));

  void pressSpecial(
    SpecialKey key, {
    bool ctrl = false,
    bool alt = false,
    bool shift = false,
  }) {
    final modifiers = keyboard.consume();
    _send(
      KeyEncoder.special(
        key,
        ctrl: ctrl || modifiers.ctrl,
        alt: alt || modifiers.alt,
        shift: shift,
        applicationCursor: terminal.cursorKeysMode,
      ),
    );
  }

  /// Sends Ctrl plus [letter], for example the interrupt from Ctrl+C.
  void pressControl(String letter) {
    keyboard.consume();
    final code = KeyEncoder.controlCode(letter);
    if (code != null) _send(code);
  }

  /// Whether the running program scrolls its own contents, so a swipe belongs
  /// to it instead of to the scrollback. A program that has not asked for the
  /// mouse gets arrow keys, and only in direct mode: in tmux they reach the
  /// shell, which puts an old command on its line.
  bool get wantsScrollEvents =>
      terminal.mouseMode.reportScroll ||
      (isFullScreenProgram && _mode == InputMode.direct);

  /// One step of scrolling in the running program.
  void scrollProgram({required bool up, required CellOffset cell}) {
    if (terminal.mouseMode.reportScroll) {
      _sendMouse(up ? MouseAction.wheelUp : MouseAction.wheelDown, cell);
    } else {
      // Programs without mouse support, such as less and man.
      _send(
        KeyEncoder.special(
          up ? SpecialKey.arrowUp : SpecialKey.arrowDown,
          applicationCursor: terminal.cursorKeysMode,
        ),
      );
    }
  }

  /// Forwards a tap to programs that asked for mouse events.
  void clickMouse(CellOffset cell) {
    if (terminal.mouseMode == MouseMode.none) return;
    _sendMouse(MouseAction.press, cell);
    if (terminal.mouseMode != MouseMode.clickOnly) {
      _sendMouse(MouseAction.release, cell);
    }
  }

  void _sendMouse(MouseAction action, CellOffset cell) => _send(
    encodeMouse(
      action,
      column: cell.x,
      row: cell.y - terminal.buffer.scrollBack,
      mode: terminal.mouseReportMode,
    ),
  );

  void paste(String text) =>
      _send(encodePaste(text, bracketed: terminal.bracketedPasteMode));

  /// Whether the shell could take the tabs in the draft for the Tab key, and
  /// complete what is before them unseen. Not every shell can be told not to.
  bool get mayCompleteTabs =>
      editor.text.text.contains('\t') && !terminal.bracketedPasteMode;

  /// Sends the draft to the shell. Only the Run button and the shortcut the
  /// user has configured call this. Returns false and keeps the draft when
  /// nothing could be sent.
  bool runDraft() {
    final command = editor.text.text;
    if (!isConnected || editor.isEmpty) return false;
    final mayBeSecret = isAtPasswordPrompt || looksLikeSecret(command);
    if (!isAtPasswordPrompt && !isFullScreenProgram) {
      _prompt.onRun(terminal.buffer.textBeforeCursor);
    }
    _send(encodeCommand(command, bracketed: terminal.bracketedPasteMode));
    if (!_isPrivate && !mayBeSecret) onCommand?.call(this, command);
    editor.clear();
    return true;
  }

  /// The files on the server, over the connection of the shell.
  Future<RemoteFiles> openFiles() async =>
      await _transport?.openFiles() ??
      (throw const FilesFailure(FilesError.disconnected));

  void clearBuffer() {
    _guard.clearScrollback();
    // Lets the program redraw its own prompt.
    pressControl('L');
  }

  void _send(String data) {
    _folder.onSend(data);
    _transport?.write(Uint8List.fromList(utf8.encode(data)));
  }

  /// The keyboard animation changes the height many times. The server only
  /// needs to know the final size.
  void _onResize(int columns, int rows, int pixelWidth, int pixelHeight) {
    _guard.onResize(columns, rows);
    _resizeTimer?.cancel();
    _resizeTimer = Timer(
      _resizeDelay,
      () => _transport?.resize(columns, rows, pixelWidth, pixelHeight),
    );
  }

  void _setStatus(SessionStatus status, {ConnectionFailure? failure}) {
    if (_isDisposed) return;
    _status = status;
    _failure = failure;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _cancel?.cancel();
    _resizeTimer?.cancel();
    _busyTimer?.cancel();
    unawaited(_transport?.close());
    _transport = null;
    _secrets.clear();
    terminal.onOutput = null;
    terminal.onResize = null;
    selection.dispose();
    completer.dispose();
    editor.dispose();
    keyboard.dispose();
    super.dispose();
  }
}

/// Receives decoded text.
class _OutputSink implements Sink<String> {
  const _OutputSink(this._onText);

  final void Function(String text) _onText;

  @override
  void add(String data) => _onText(data);

  @override
  void close() {}
}
