import 'dart:math';

import 'package:xterm/xterm.dart';

import 'buffer_text.dart';

/// Finds what has been written to a terminal since the last time it was asked,
/// for those who hear the output instead of seeing it.
class RecentOutput {
  RecentOutput(this._terminal);

  /// Nobody wants to hear a long listing from the start.
  static const _maxRows = 12;

  final Terminal _terminal;

  /// Follows the row that the cursor was on, also when it moves.
  CellAnchor? _mark;
  Buffer? _markedBuffer;
  String _markedText = '';

  /// Empty when nothing is new. In a full-screen program, which draws all over
  /// the place, it is the row that the cursor has come to.
  String take() {
    final buffer = _terminal.buffer;
    final cursorRow = buffer.absoluteCursorY;
    final isSameBuffer = identical(_markedBuffer, buffer);
    // Gone when so much was written that its row has been dropped.
    final markedRow = isSameBuffer && (_mark?.attached ?? false)
        ? _mark!.y
        : null;
    final first = isSameBuffer && !_terminal.isUsingAltBuffer
        ? min(markedRow ?? 0, cursorRow)
        : cursorRow;
    final start = max(first, cursorRow - _maxRows + 1);

    final text = _textIn(start, cursorRow);
    final isContinued = start == markedRow && text.startsWith(_markedText);
    final news = isContinued ? text.substring(_markedText.length) : text;

    _mark?.dispose();
    _mark = buffer.createAnchor(buffer.viewWidth, cursorRow);
    _markedBuffer = buffer;
    _markedText = _textIn(cursorRow, cursorRow);
    return news.trim();
  }

  String _textIn(int first, int last) {
    final buffer = _terminal.buffer;
    return buffer.textIn(
      BufferRangeLine(CellOffset(0, first), CellOffset(buffer.viewWidth, last)),
    );
  }

  void dispose() => _mark?.dispose();
}
