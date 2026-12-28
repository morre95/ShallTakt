import 'dart:convert';

/// A pretend shell. Understands a handful of commands and edits a line the way
/// a real one does. Nothing is ever executed: every answer is text in this
/// file.
class DemoShell {
  DemoShell({
    required this.emit,
    required this.onExit,
    required this.onDrop,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _bytes = const Utf8Decoder(
      allowMalformed: true,
    ).startChunkedConversion(StringConversionSink.fromStringSink(_pending));
  }

  static const _prompt =
      '\x1b]7;file://shelltakt/home/demo\x07'
      '\x1b[1;32mdemo@shelltakt\x1b[0m:\x1b[1;34m~\x1b[0m\$ ';
  static const _greeting =
      '\x1b[1;35mShellTakt demo\x1b[0m\r\n'
      'Nothing you type here runs on a real computer.\r\n'
      'Type \x1b[1mhelp\x1b[0m to see what you can try.\r\n\r\n';

  final void Function(String text) emit;

  /// Called after `exit` or Ctrl+D.
  final void Function() onExit;

  /// Called by `drop`, which simulates a lost connection.
  final void Function() onDrop;
  final DateTime Function() _clock;

  final _pending = StringBuffer();
  late final ByteConversionSink _bytes;
  final _history = <String>[];
  int _historyIndex = 0;
  String _line = '';
  int _cursor = 0;
  bool _isPasting = false;
  bool _isFullScreen = false;
  int _columns = 80;
  int _rows = 24;

  void start({required int columns, required int rows}) {
    resize(columns, rows);
    // Bracketed paste on, like bash and zsh.
    emit('\x1b[?2004h$_greeting$_prompt');
  }

  void resize(int columns, int rows) {
    _columns = columns;
    _rows = rows;
    if (_isFullScreen) _drawFullScreen();
  }

  void input(List<int> data) {
    _bytes.add(data);
    final text = _pending.toString();
    _pending.clear();
    for (final match in _token.allMatches(text)) {
      _handle(match[0]!);
    }
  }

  /// One escape sequence, or one character.
  static final _token = RegExp(
    '\x1b\\[[0-9;?]*[A-Za-z~]|\x1bO[A-Z]|\x1b|[^\x1b]',
    unicode: true,
    dotAll: true,
  );

  void _handle(String token) {
    if (_isFullScreen) {
      if (token == 'q' || token == '\x03') _leaveFullScreen();
      return;
    }
    switch (token) {
      case '\x1b[200~':
        _isPasting = true;
      case '\x1b[201~':
        _isPasting = false;
      case '\r' when !_isPasting:
        _submit();
      case '\r' || '\n':
        _insert('\n');
      case '\x7f' || '\b':
        if (_cursor > 0) _replace(_cursor - 1, _cursor, '');
      case '\x1b[3~':
        if (_cursor < _line.length) _replace(_cursor, _cursor + 1, '');
      case '\x03':
        emit('^C\r\n');
        _newPrompt();
      case '\x04':
        if (_line.isEmpty) _exit();
      case '\x0c':
        emit('\x1b[H\x1b[2J');
        _redraw();
      case '\x15':
        _replace(0, _cursor, '');
      case '\x01' || '\x1b[H' || '\x1bOH':
        _moveTo(0);
      case '\x05' || '\x1b[F' || '\x1bOF':
        _moveTo(_line.length);
      case '\x1b[D' || '\x1bOD':
        if (_cursor > 0) _moveTo(_cursor - 1);
      case '\x1b[C' || '\x1bOC':
        if (_cursor < _line.length) _moveTo(_cursor + 1);
      case '\x1b[A' || '\x1bOA':
        _browseHistory(-1);
      case '\x1b[B' || '\x1bOB':
        _browseHistory(1);
      default:
        if (token.codeUnitAt(0) >= 0x20) _insert(token);
    }
  }

  void _insert(String text) {
    if (_cursor == _line.length) {
      _line += text;
      _cursor = _line.length;
      emit(_visible(text));
    } else {
      _replace(_cursor, _cursor, text);
    }
  }

  void _replace(int start, int end, String text) {
    _line = _line.replaceRange(start, end, text);
    _cursor = start + text.length;
    _redraw();
  }

  void _moveTo(int cursor) {
    _cursor = cursor;
    _redraw();
  }

  void _redraw() {
    final back = _line.length - _cursor;
    emit(
      '\r\x1b[K$_prompt${_visible(_line)}${back > 0 ? '\x1b[${back}D' : ''}',
    );
  }

  static String _visible(String text) => text.replaceAll('\n', '\r\n> ');

  void _browseHistory(int step) {
    final index = _historyIndex + step;
    if (index < 0 || index > _history.length) return;
    _historyIndex = index;
    _line = index == _history.length ? '' : _history[index];
    _cursor = _line.length;
    _redraw();
  }

  void _submit() {
    final input = _line;
    emit('\r\n');
    if (input.trim().isNotEmpty) _history.add(input);
    for (final command in input.split('\n')) {
      if (!_run(command.trim())) return;
    }
    _newPrompt();
  }

  void _newPrompt() {
    _line = '';
    _cursor = 0;
    _historyIndex = _history.length;
    emit(_prompt);
  }

  /// False when the shell should not show a new prompt.
  bool _run(String command) {
    if (command.isEmpty || command.startsWith('#')) return true;
    final words = command.split(RegExp(r'\s+'));
    switch (words.first) {
      case 'exit' || 'logout':
        _exit();
        return false;
      case 'drop':
        onDrop();
        return false;
      case 'fullscreen':
        _isFullScreen = true;
        emit('\x1b[?1049h\x1b[?25l');
        _drawFullScreen();
        return false;
      case 'clear':
        emit('\x1b[H\x1b[2J');
      case 'echo':
        _print(_unquote(command.substring(4).trimLeft()));
      default:
        _print(_answer(words));
    }
    return true;
  }

  String _answer(List<String> words) => switch (words) {
    ['help'] => _help,
    ['pwd'] => '/home/demo',
    ['whoami'] => 'demo',
    ['hostname'] => 'shelltakt',
    ['date'] => _clock().toString().split('.').first,
    ['ls'] =>
      '\x1b[1;34mbackup\x1b[0m  notes.txt  \x1b[1;32mdeploy.sh\x1b[0m  '
          '\x1b[1;34mwebb\x1b[0m',
    ['ls', final flags] when RegExp(r'^-[lah]+$').hasMatch(flags) => _longList,
    ['colors'] => _colors(),
    ['long'] => [
      for (var i = 1; i <= 200; i++) 'line ${'$i'.padLeft(3)} of 200',
    ].join('\n'),
    _ => '${words.first}: not part of the demo. Type help for a list.',
  };

  void _exit() {
    emit('logout\r\n');
    onExit();
  }

  void _print(String text) => emit('${text.replaceAll('\n', '\r\n')}\r\n');

  static String _unquote(String text) {
    final isQuoted =
        text.length >= 2 &&
        (text.startsWith('"') || text.startsWith("'")) &&
        text.endsWith(text[0]);
    return isQuoted ? text.substring(1, text.length - 1) : text;
  }

  void _drawFullScreen() {
    final title = ' fullscreen demo, $_columns × $_rows '.padRight(_columns);
    final help = ' press q to leave '.padRight(_columns);
    emit(
      '\x1b[2J\x1b[H\x1b[7m${title.substring(0, _columns)}\x1b[0m'
      '\x1b[3;3HPrograms like vim, htop and less work this way.'
      '\x1b[$_rows;1H\x1b[7m${help.substring(0, _columns)}\x1b[0m',
    );
  }

  void _leaveFullScreen() {
    _isFullScreen = false;
    emit('\x1b[?25h\x1b[?1049l');
    _newPrompt();
  }

  static String _colors() => [
    for (final base in [30, 90])
      [for (var i = 0; i < 8; i++) '\x1b[${base + i}m ████ \x1b[0m'].join(),
    [
      for (var i = 0; i < 32; i++)
        '\x1b[48;2;${100 - i * 3};${245 - i * 6};${188 + i * 2}m \x1b[0m',
    ].join(),
    '\x1b[1mbold\x1b[0m  \x1b[3mitalic\x1b[0m  \x1b[4munderline\x1b[0m  '
        '\x1b[7minverse\x1b[0m  åäö ÅÄÖ € → ✓',
  ].join('\n');

  static const _help =
      '\x1b[1mTry\x1b[0m\n'
      '  pwd, ls, ls -lah, whoami, hostname, date, echo, clear\n'
      '  colors      colors and text styles\n'
      '  long        200 lines to scroll through\n'
      '  fullscreen  a program that uses the whole screen\n'
      '  drop        lose the connection\n'
      '  exit        end the session';

  static const _longList =
      'total 28K\n'
      'drwxr-xr-x 4 demo demo 4.0K Dec 24 09:12 \x1b[1;34m.\x1b[0m\n'
      'drwxr-xr-x 3 root root 4.0K Nov  3 18:40 \x1b[1;34m..\x1b[0m\n'
      '-rw-r--r-- 1 demo demo  220 Nov  3 18:40 .bash_logout\n'
      'drwxr-xr-x 2 demo demo 4.0K Dec 23 21:05 \x1b[1;34mbackup\x1b[0m\n'
      '-rwxr-xr-x 1 demo demo  612 Dec 19 16:27 \x1b[1;32mdeploy.sh\x1b[0m\n'
      '-rw-r--r-- 1 demo demo 1.4K Dec 24 09:12 notes.txt\n'
      'drwxr-xr-x 5 demo demo 4.0K Dec 22 11:48 \x1b[1;34mwebb\x1b[0m';
}
