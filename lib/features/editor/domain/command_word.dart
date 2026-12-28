/// How the text at the cursor is quoted.
enum Quoting { none, single, double }

/// The word that ends at the cursor, the way a shell reads it.
class CommandWord {
  const CommandWord({
    required this.text,
    required this.quoting,
    required this.isCommand,
    required this.startsAtHome,
  });

  /// Without quotes and backslashes.
  final String text;
  final Quoting quoting;

  /// Whether it names what to run, and not something to run it on.
  final bool isCommand;

  /// Whether it starts with a tilde that the shell replaces.
  final bool startsAtHome;

  /// Finds the word at the end of [draft], the text before the cursor. Null
  /// when only the shell can tell what it stands for, as with a variable or a
  /// pattern.
  static CommandWord? endOf(String draft) => _Reader(draft).read();
}

class _Reader {
  _Reader(this._draft);

  final String _draft;
  int _next = 0;

  final _text = StringBuffer();
  var _quoting = Quoting.none;
  bool _hasStarted = false;
  bool _isKnown = true;
  bool _isCommand = true;
  bool _startsAtHome = false;

  CommandWord? read() {
    while (_next < _draft.length) {
      final character = _draft[_next++];
      switch (_quoting) {
        case Quoting.none:
          _readPlain(character);
        case Quoting.single:
          character == "'" ? _quoting = Quoting.none : _text.write(character);
        case Quoting.double:
          _readDoubleQuoted(character);
      }
    }
    if (!_isKnown) return null;
    return CommandWord(
      text: _text.toString(),
      quoting: _quoting,
      isCommand: _isCommand,
      startsAtHome: _startsAtHome,
    );
  }

  void _readPlain(String character) {
    switch (character) {
      case ' ' || '\t':
        if (_hasStarted) _startWord(isCommand: false);
      case '\n' || ';' || '|' || '&' || '(' || ')':
        _startWord(isCommand: true);
      case '<' || '>' || '=':
        // A path often follows directly, as in --file=/etc/hosts.
        _startWord(isCommand: false);
      case '#' when !_hasStarted:
        _skipComment();
      case "'":
        _open(Quoting.single);
      case '"':
        _open(Quoting.double);
      case r'\':
        _readEscaped();
      case r'$' || '`' || '*' || '?' || '[' || '{':
        _isKnown = false;
        _add(character);
      case '~' when !_hasStarted:
        _startsAtHome = true;
        _add(character);
      default:
        _add(character);
    }
  }

  void _readDoubleQuoted(String character) {
    switch (character) {
      case '"':
        _quoting = Quoting.none;
      case r'$' || '`':
        _isKnown = false;
      case r'\' when _next == _draft.length:
        _isKnown = false;
      case r'\' when r'$`"\'.contains(_draft[_next]):
        _text.write(_draft[_next++]);
      default:
        _text.write(character);
    }
  }

  void _readEscaped() {
    // Whatever comes next would be escaped.
    if (_next == _draft.length) {
      _isKnown = false;
      return;
    }
    final character = _draft[_next++];
    // The line goes on after an escaped line break.
    if (character != '\n') _add(character);
  }

  void _skipComment() {
    final end = _draft.indexOf('\n', _next);
    _isKnown = end >= 0;
    _next = end < 0 ? _draft.length : end;
  }

  void _open(Quoting quoting) {
    _quoting = quoting;
    _hasStarted = true;
  }

  void _add(String character) {
    _text.write(character);
    _hasStarted = true;
  }

  void _startWord({required bool isCommand}) {
    _text.clear();
    _hasStarted = false;
    _isKnown = true;
    _isCommand = isCommand;
    _startsAtHome = false;
  }
}

/// Characters that mean nothing special to any common shell. Everything
/// outside ASCII is one of them.
final _plain = RegExp(r'[A-Za-z0-9_./,+@:-]|[^\x00-\x7f]');

/// [text] as it has to be written to continue a word that is quoted like
/// [quoting]. Null when that cannot be done.
String? quoteForShell(String text, Quoting quoting) => switch (quoting) {
  Quoting.none => text.replaceAllMapped(
    RegExp('.', dotAll: true),
    (match) => _plain.hasMatch(match[0]!) ? match[0]! : '\\${match[0]}',
  ),
  // Between quotes fish reads a backslash and a backtick in its own way. All
  // shells agree on them outside the quotes.
  Quoting.single => text.replaceAllMapped(
    RegExp(r"['\\]"),
    (match) => "'\\${match[0]}'",
  ),
  // Between double quotes bash looks for earlier commands after an
  // exclamation mark, and keeps a backslash in front of it.
  Quoting.double when text.contains('!') => null,
  Quoting.double => text.replaceAllMapped(
    RegExp(r'[$`"\\]'),
    (match) => match[0] == '`' ? r'"\`"' : '\\${match[0]}',
  ),
};
