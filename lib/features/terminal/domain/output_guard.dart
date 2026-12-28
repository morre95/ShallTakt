import 'dart:math';

import 'package:xterm/xterm.dart';

/// Stands between the server and the terminal, and only lets through what the
/// terminal can handle.
///
/// Output is untrusted. The terminal package throws or freezes on sequences
/// with colors that do not exist, enormous numbers or no end, lets the server
/// change the size of the screen, and prints the contents of sequences it does
/// not know. It also loses track of its rows in some cases. Sequences are told
/// apart like in a VT500: https://vt100.net/emu/dec_ansi_parser
class OutputGuard {
  OutputGuard(this._terminal, {this._onFolder});

  /// Far more than any screen, and small enough to count with.
  static const _maxNumber = 9999;

  /// Longer than any sequence that means something.
  static const _maxBodyLength = 256;

  /// Longer than the path of any folder, also when it is encoded.
  static const _maxCommandLength = 16 * 1024;

  static const _escape = 0x1b;
  static const _cancel = 0x18;
  static const _substitute = 0x1a;
  static const _bell = 0x07;
  static const _delete = 0x7f;

  static final _csi = RegExp(r'^([<=>?]?)([0-9:;]*)$');

  final Terminal _terminal;

  /// Called when the shell reports which folder it is in. The report has not
  /// been checked.
  final void Function(String report)? _onFolder;

  /// What the terminal has not been given yet.
  final _ready = StringBuffer();

  /// The sequence so far. Outlives a chunk, because it may be split anywhere.
  final _body = StringBuffer();
  var _state = _State.text;
  var _widest = 0;

  void write(String chunk) {
    _widest = max(_widest, _terminal.viewWidth);
    var i = 0;
    while (i < chunk.length) {
      if (_state == _State.text) {
        final end = chunk.indexOf('\x1b', i);
        _ready.write(chunk.substring(i, end < 0 ? null : end));
        if (end < 0) break;
        _begin(_State.escape);
        i = end + 1;
      } else if (_take(chunk.codeUnitAt(i))) {
        i++;
      }
    }
    _flush();
  }

  /// Forgets a sequence that never got its end.
  void reset() => _state = _State.text;

  /// Must be called before the terminal gets another size.
  void onResize(int columns, int rows) {
    if (_terminal.isUsingAltBuffer) _makeRoomFor(rows);
    if (columns != _terminal.viewWidth) _prepareWidth(columns);
  }

  /// A full-screen program has no scrollback. The rows above the cursor that a
  /// lower screen cannot show are dropped, but the terminal package forgets to
  /// count the others again, so that a selection ends up on the wrong ones.
  void _makeRoomFor(int rows) {
    final buffer = _terminal.buffer;
    final hidden = max(buffer.cursorY - (rows - 1), 0);
    buffer.lines.remove(0, buffer.scrollBack + hidden);
  }

  void _prepareWidth(int columns) {
    final width = _terminal.viewWidth;
    final lines = _terminal.mainBuffer.lines;
    // The terminal package mixes up the rows of a buffer that has dropped its
    // oldest ones. Giving it another limit puts them in order.
    final limit = lines.maxLength;
    lines
      ..maxLength = limit + 1
      ..maxLength = limit;
    // It also fails when exactly one column is added and a row ends in the
    // middle of a wide character.
    if (columns != width + 1) return;
    lines.forEach((line) {
      if (line.getWidth(width - 1) == 2) line.resetCell(width - 1);
    });
  }

  void _begin(_State state) {
    _state = state;
    _body.clear();
  }

  void _flush() {
    if (_ready.isEmpty) return;
    _terminal.write(_ready.toString());
    _ready.clear();
    _keepTrackOfRows();
  }

  /// The terminal package loses track of rows that move within the screen. Such
  /// a row cannot be selected, and the package fails when it moves one again. To
  /// put a row where it already is tells it its place.
  void _keepTrackOfRows() {
    for (final buffer in [_terminal.mainBuffer, _terminal.altBuffer]) {
      final lines = buffer.lines;
      for (var y = buffer.scrollBack; y < buffer.height; y++) {
        if (!lines[y].attached) lines[y] = lines[y];
      }
    }
  }

  /// Handles the next character of a sequence. False when it is not a part of
  /// it, but text that follows.
  bool _take(int char) {
    switch (char) {
      case _escape:
        if (_state == _State.command) _endCommand();
        _begin(_State.escape);
      case _cancel || _substitute:
        _state = _State.text;
      case _ when _state == _State.string:
        if (char == _bell) _state = _State.text;
      case _bell when _state == _State.command:
        _endCommand();
        _state = _State.text;
      case _ when _state == _State.command:
        if (_body.length < _maxCommandLength) _body.writeCharCode(char);
      case < 0x20:
        // Works in the middle of a sequence too.
        _ready.writeCharCode(char);
      case _delete:
        break;
      case > _delete:
        _state = _State.text;
        return false;
      case _ when _state == _State.csi:
        _takeCsi(char);
      default:
        _takeEscape(char);
    }
    return true;
  }

  void _takeEscape(int char) {
    final text = String.fromCharCode(char);
    if (char < 0x30) return _remember(text);
    _state = _State.text;
    switch ('$_body$text') {
      case '[':
        _begin(_State.csi);
      case ']':
        _begin(_State.command);
      case 'P' || 'X' || '^' || '_':
        // Images and messages. None is used.
        _begin(_State.string);
      case 'M':
        _ready.write('\x1bM');
        _flush();
      case '7' || 'D' || 'E' || 'H' || '=' || '>':
        _ready.write('\x1b$text');
      case '8':
        _ready.write('\x1b8');
        _keepCursorInside();
      case final body when body.length == 2 && '()'.contains(body[0]):
        _ready.write('\x1b$body');
    }
  }

  /// Titles, colors, links and the clipboard are thrown away. Only the folder of
  /// the shell is used.
  void _endCommand() {
    final command = _body.toString();
    if (command.startsWith('7;') && command.length < _maxCommandLength) {
      _onFolder?.call(command.substring(2));
    }
  }

  void _takeCsi(int char) {
    final text = String.fromCharCode(char);
    if (char < 0x40) return _remember(text);
    _state = _State.text;
    final match = _csi.firstMatch(_body.toString());
    if (match != null) _pass(match[1]!, match[2]!, text);
  }

  void _remember(String text) {
    if (_body.length < _maxBodyLength) _body.write(text);
  }

  void _pass(String prefix, String body, String command) {
    final isKnown = switch (prefix) {
      '' => true,
      '?' => 'hlJKn'.contains(command),
      '>' || '=' => command == 'c',
      _ => false,
    };
    if (!isKnown || _body.length >= _maxBodyLength) return;
    final numbers = _numbersIn(body);
    final passed = command == 'm' ? _styles(numbers) : numbers;
    switch (command) {
      // A sequence without numbers would mean something else.
      case _ when passed.contains(null) || passed.isEmpty != numbers.isEmpty:
        return;
      case 't' when passed.firstOrNull != 18:
        // Only the question about the size. The rest belongs to a window.
        return;
      case 'b' when passed.isNotEmpty:
        passed[0] = min(passed[0]!, _terminal.viewWidth);
      case 'r' when passed.length == 2 && passed[1] == 0:
        passed.removeLast();
      case 'J' when passed.length == 1 && passed[0] == 3:
        return clearScrollback();
      case 'J' || 'K' when passed.length == 1 && passed[0] == 1:
        return _eraseToCursor(command);
      case '@' || 'L' || 'M' || 'P' || 'S' || 'T' || 'X' when passed.isNotEmpty:
        passed[0] = max(passed[0]!, 1);
    }
    if (command == 'P') _settleOnLastColumn();
    _ready.write('\x1b[$prefix${passed.join(';')}$command');
    // These move rows, or choose which ones move. What follows may move the same
    // rows again.
    if ('MSTr'.contains(command)) _flush();
    if (prefix == '?' && command == 'l' && passed.contains(1048)) {
      _keepCursorInside();
    }
  }

  /// Null stands for something that is not a plain number.
  static List<int?> _numbersIn(String body) {
    final parts = body.split(';');
    if (parts.every((part) => part.isEmpty)) return [];
    return [
      for (final part in parts)
        if (part.isEmpty)
          0
        else if (part.contains(':'))
          null
        else
          min(int.tryParse(part) ?? _maxNumber, _maxNumber),
    ];
  }

  /// The styles that can be drawn. The terminal package fails on a color that
  /// is cut short, and later on one that does not exist.
  static List<int?> _styles(List<int?> numbers) {
    final styles = <int?>[];
    var i = 0;
    while (i < numbers.length) {
      final style = numbers[i];
      final length = switch (style) {
        38 || 48 || 58 => switch (numbers.elementAtOrNull(i + 1)) {
          5 => 3,
          2 => 5,
          _ => null,
        },
        _ => 1,
      };
      if (length == null || i + length > numbers.length) break;
      final parts = numbers.sublist(i, i + length);
      // Underlines have no color of their own here.
      final canBeDrawn =
          style != 58 && parts.every((part) => part != null && part <= 255);
      if (canBeDrawn) styles.addAll(parts);
      i += length;
    }
    return styles;
  }

  /// Removes everything above the screen. The terminal package forgets to count
  /// the rows again, so that a selection made afterwards ends up on others.
  void clearScrollback() {
    _flush();
    final buffer = _terminal.buffer;
    buffer.lines.remove(0, buffer.scrollBack);
  }

  /// Erases from the start of the row, or of the screen, up to and including the
  /// cursor. The terminal package leaves the cursor out, and fails when that
  /// means nothing at all.
  void _eraseToCursor(String command) {
    _flush();
    final buffer = _terminal.buffer;
    final x = buffer.cursorX;
    buffer
      ..setCursorX(x)
      ..cursorGoForward();
    _ready.write('\x1b[1$command');
    _flush();
    buffer.setCursorX(x);
  }

  /// The place that the cursor returns to can be outside of a screen that has
  /// become smaller, where the terminal package cannot write.
  void _keepCursorInside() {
    _flush();
    final buffer = _terminal.buffer;
    buffer.setCursorY(buffer.cursorY);
    if (_terminal.viewWidth < _widest) buffer.setCursorX(buffer.cursorX);
  }

  /// After a full row the cursor waits beyond the last column, where there is
  /// nothing to delete.
  void _settleOnLastColumn() {
    _flush();
    final buffer = _terminal.buffer;
    buffer.setCursorX(buffer.cursorX);
  }
}

enum _State {
  text,

  /// After ESC.
  escape,

  /// After ESC [
  csi,

  /// After ESC ]
  command,

  /// Something with contents of any length, which is thrown away.
  string,
}
