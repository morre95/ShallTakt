import 'package:flutter/widgets.dart';
import 'package:xterm/xterm.dart';

import '../../sessions/application/terminal_session.dart';
import '../domain/buffer_text.dart';

/// Connects positions on the screen with cells in the terminal, and owns
/// scrolling and selection. The only place that reaches into xterm's view.
class TerminalInteraction {
  TerminalInteraction(this.session);

  final TerminalSession session;
  final scroll = ScrollController();
  final viewKey = GlobalKey<TerminalViewState>();

  Buffer get _buffer => session.terminal.buffer;

  /// False until the view has been laid out once.
  bool get isReady => viewKey.currentState != null && scroll.hasClients;

  Size get cellSize => viewKey.currentState!.renderTerminal.cellSize;

  /// The cell under a global position.
  CellOffset cellAt(Offset position) {
    final render = viewKey.currentState!.renderTerminal;
    return render.getCellOffset(render.globalToLocal(position));
  }

  /// Top left corner of [cell], relative to the view.
  Offset positionOf(CellOffset cell) =>
      viewKey.currentState!.renderTerminal.getOffset(cell);

  Offset get cursorPosition =>
      viewKey.currentState!.renderTerminal.cursorOffset;

  // Scrolling

  bool get isAtBottom =>
      !scroll.hasClients ||
      scroll.position.pixels >= scroll.position.maxScrollExtent - 1;

  void scrollToBottom() {
    if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
  }

  /// Scrolls by [delta] pixels. False when there is nothing more to show.
  bool scrollBy(double delta) {
    final position = scroll.position;
    final target = (position.pixels + delta).clamp(
      0.0,
      position.maxScrollExtent,
    );
    if (target == position.pixels) return false;
    scroll.jumpTo(target);
    return true;
  }

  // Selection. End columns are exclusive.

  bool get hasSelection => selection != null;

  BufferRange? get selection {
    final range = session.selection.selection?.normalized;
    return range == null || range.isCollapsed ? null : range;
  }

  String get selectedText {
    final range = selection;
    return range == null ? '' : _buffer.textIn(range);
  }

  void select(BufferRange range) => session.selection.setSelection(
    _buffer.createAnchorFromOffset(range.begin),
    _buffer.createAnchorFromOffset(range.end),
  );

  void clearSelection() => session.selection.clearSelection();

  void selectWordAt(CellOffset cell) => select(_buffer.wordAt(cell));

  void selectLineAt(CellOffset cell) => select(_buffer.logicalLineAt(cell.y));

  /// Grows the selection to cover complete lines.
  void selectWholeLines() {
    final range = selection;
    if (range == null) return;
    select(
      BufferRangeLine(
        _buffer.logicalLineAt(range.begin.y).begin,
        _buffer.logicalLineAt(range.end.y).end,
      ),
    );
  }

  void selectAll() => select(_buffer.everything);

  /// Starts a selection without a gesture, on the last line with content.
  void selectLastLine() => select(
    _buffer.logicalLineAt(_buffer.everything.end.y),
  );

  void dispose() => scroll.dispose();
}
