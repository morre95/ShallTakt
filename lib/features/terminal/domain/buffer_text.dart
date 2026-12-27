import 'dart:math';

import 'package:xterm/xterm.dart';

import 'word_separators.dart';

/// Enough for a question that holds a long path or address.
const _maxCharactersBeforeCursor = 512;

/// Reading and measuring text in a terminal buffer. Rows that the terminal
/// wrapped belong to the same logical line, so a long command or path can be
/// selected and copied in one piece.
extension BufferText on Buffer {
  /// The text in [range], whose end column is exclusive. Holds no escape codes
  /// because the buffer never does. Spaces a program painted to fill out a row
  /// are left out, as are the breaks between wrapped rows.
  String textIn(BufferRange range) {
    final normalized = range.normalized;
    final text = StringBuffer();
    for (var y = normalized.begin.y; y <= normalized.end.y; y++) {
      if (y < 0 || y >= height) continue;
      final from = y == normalized.begin.y ? normalized.begin.x : 0;
      final to = y == normalized.end.y ? normalized.end.x : viewWidth;
      final continues = y < normalized.end.y && _continues(y);
      final row = lines[y].cells(from, min(to, lines[y].length));
      text.write(continues ? row : row.trimRight());
      if (y < normalized.end.y && !continues) text.write('\n');
    }
    return text.toString();
  }

  /// The word around [cell], following wrapped rows. A blank cell selects only
  /// itself.
  BufferRangeLine wordAt(CellOffset cell) {
    if (_isSeparator(cell)) {
      return BufferRangeLine(cell, CellOffset(cell.x + 1, cell.y));
    }
    var begin = cell;
    for (
      var next = _before(begin);
      next != null && !_isSeparator(next);
      next = _before(next)
    ) {
      begin = next;
    }
    var last = cell;
    for (
      var next = _after(last);
      next != null && !_isSeparator(next);
      next = _after(next)
    ) {
      last = next;
    }
    return BufferRangeLine(begin, CellOffset(last.x + 1, last.y));
  }

  /// Every row of the logical line that contains row [y].
  BufferRangeLine logicalLineAt(int y) {
    var first = y;
    while (first > 0 && lines[first].isWrapped) {
      first--;
    }
    var last = y;
    while (_continues(last)) {
      last++;
    }
    return BufferRangeLine(CellOffset(0, first), CellOffset(viewWidth, last));
  }

  /// The end of the logical line up to the cursor, such as the question of a
  /// program that waits for an answer. Output without line breaks can be one
  /// line of thousands of rows, so only its last rows are read.
  String get textBeforeCursor {
    final y = absoluteCursorY;
    final maxRows = (_maxCharactersBeforeCursor / viewWidth).ceil();
    var first = y;
    while (first > 0 && lines[first].isWrapped && y - first + 1 < maxRows) {
      first--;
    }
    // On a full row the cursor stays on the last character instead of after it.
    final end = cursorX == viewWidth - 1 ? viewWidth : cursorX;
    return textIn(BufferRangeLine(CellOffset(0, first), CellOffset(end, y)));
  }

  /// From the first row to the last one with content.
  BufferRangeLine get everything {
    var last = height - 1;
    while (last > 0 && lines[last].getText().trim().isEmpty) {
      last--;
    }
    return BufferRangeLine(const CellOffset(0, 0), CellOffset(viewWidth, last));
  }

  bool _continues(int y) => y + 1 < height && lines[y + 1].isWrapped;

  bool _isSeparator(CellOffset cell) {
    final line = lines[cell.y];
    if (line.isSecondHalf(cell.x)) return false;
    return terminalWordSeparators.contains(line.getCodePoint(cell.x));
  }

  CellOffset? _before(CellOffset cell) {
    if (cell.x > 0) return CellOffset(cell.x - 1, cell.y);
    return cell.y > 0 && lines[cell.y].isWrapped
        ? CellOffset(viewWidth - 1, cell.y - 1)
        : null;
  }

  CellOffset? _after(CellOffset cell) {
    if (cell.x + 1 < viewWidth) return CellOffset(cell.x + 1, cell.y);
    return _continues(cell.y) ? CellOffset(0, cell.y + 1) : null;
  }
}

extension on BufferLine {
  /// Whether column [x] is covered by the wide character before it.
  bool isSecondHalf(int x) =>
      x > 0 && getCodePoint(x) == 0 && getWidth(x - 1) == 2;

  /// Like [getText], but keeps the gaps that a program made by moving the
  /// cursor instead of printing spaces.
  String cells(int from, int to) {
    final text = StringBuffer();
    for (var x = from; x < to; x++) {
      if (isSecondHalf(x)) continue;
      final codePoint = getCodePoint(x);
      text.writeCharCode(codePoint == 0 ? 0x20 : codePoint);
    }
    return text.toString();
  }
}
