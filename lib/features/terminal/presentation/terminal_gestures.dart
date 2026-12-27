import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:xterm/xterm.dart';

import '../../sessions/application/terminal_session.dart';
import 'terminal_interaction.dart';

/// Touch handling for the terminal: scroll, pinch, tap, and selection by
/// double tap, triple tap or long press.
class TerminalGestures extends StatefulWidget {
  const TerminalGestures({
    required this.interaction,
    required this.onTap,
    required this.onSelected,
    required this.child,
    this.onZoomStart,
    this.onZoom,
    this.onZoomEnd,
    super.key,
  });

  final TerminalInteraction interaction;
  final VoidCallback onTap;

  /// Called when a gesture has finished selecting.
  final VoidCallback onSelected;

  /// Zoom callbacks. Null turns pinching off.
  final VoidCallback? onZoomStart;
  final ValueChanged<double>? onZoom;
  final VoidCallback? onZoomEnd;
  final Widget child;

  @override
  State<TerminalGestures> createState() => _TerminalGesturesState();
}

class _TerminalGesturesState extends State<TerminalGestures> {
  static const _edgeSize = 32.0;
  static const _autoScrollInterval = Duration(milliseconds: 50);

  Drag? _drag;
  bool _isZooming = false;
  double _programScroll = 0;

  int _tapCount = 0;
  Duration _pointerDownTime = Duration.zero;
  Duration _lastTapTime = Duration.zero;
  Offset _lastTapPosition = Offset.zero;
  CellOffset? _tappedCell;

  BufferRange? _initialWord;
  Offset _selectionPosition = Offset.zero;
  Timer? _autoScroll;

  TerminalInteraction get _interaction => widget.interaction;
  TerminalSession get _session => _interaction.session;

  @override
  void dispose() {
    _autoScroll?.cancel();
    _drag?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (event) => _pointerDownTime = event.timeStamp,
    onPointerSignal: _onPointerSignal,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: _onTapUp,
      onScaleStart: _onScaleStart,
      onScaleUpdate: _onScaleUpdate,
      onScaleEnd: _onScaleEnd,
      onLongPressStart: _onLongPressStart,
      onLongPressMoveUpdate: _onLongPressMove,
      onLongPressEnd: (_) => _finishSelecting(),
      onLongPressCancel: () => _autoScroll?.cancel(),
      child: widget.child,
    ),
  );

  // Taps. Counted here because GestureDetector would delay every single tap
  // to see whether another one follows.

  void _onTapUp(TapUpDetails details) {
    if (!_interaction.isReady) return;
    final position = details.globalPosition;
    final isRepeat =
        _pointerDownTime - _lastTapTime < kDoubleTapTimeout &&
        (position - _lastTapPosition).distance < kDoubleTapSlop;
    _tapCount = isRepeat && _tapCount < 3 ? _tapCount + 1 : 1;
    _lastTapTime = _pointerDownTime;
    _lastTapPosition = position;
    switch (_tapCount) {
      case 1:
        // Kept for the next tap: the first one may open the keyboard, which
        // moves the text under the finger.
        _tappedCell = _interaction.cellAt(position);
        _onSingleTap(_tappedCell!);
      case 2:
        _interaction.selectWordAt(_tappedCell!);
        widget.onSelected();
      case 3:
        _interaction.selectLineAt(_tappedCell!);
        widget.onSelected();
    }
  }

  void _onSingleTap(CellOffset cell) {
    if (_interaction.hasSelection) {
      _interaction.clearSelection();
      return;
    }
    _session.clickMouse(cell);
    widget.onTap();
  }

  // One finger scrolls, two fingers zoom.

  void _onScaleStart(ScaleStartDetails details) {
    if (!_interaction.isReady) return;
    if (details.pointerCount > 1) {
      _isZooming = widget.onZoom != null;
      if (_isZooming) widget.onZoomStart?.call();
    } else if (_session.wantsScrollEvents) {
      _programScroll = 0;
    } else {
      _drag = _interaction.scroll.position.drag(
        DragStartDetails(globalPosition: details.focalPoint),
        () => _drag = null,
      );
    }
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (_isZooming) {
      widget.onZoom!(details.scale);
      return;
    }
    if (details.pointerCount > 1) return;
    final delta = details.focalPointDelta.dy;
    if (_drag != null) {
      _drag!.update(
        DragUpdateDetails(
          globalPosition: details.focalPoint,
          delta: Offset(0, delta),
          primaryDelta: delta,
        ),
      );
    } else if (_session.wantsScrollEvents) {
      _scrollProgram(delta, details.focalPoint);
    }
  }

  void _onScaleEnd(ScaleEndDetails details) {
    if (_isZooming) {
      _isZooming = false;
      widget.onZoomEnd?.call();
      return;
    }
    final velocity = details.velocity.pixelsPerSecond.dy;
    _drag?.end(
      DragEndDetails(
        velocity: Velocity(pixelsPerSecond: Offset(0, velocity)),
        primaryVelocity: velocity,
      ),
    );
    _drag = null;
  }

  /// Turns finger movement into wheel steps, one per line.
  void _scrollProgram(double delta, Offset position) {
    _programScroll += delta;
    final lineHeight = _interaction.cellSize.height;
    while (_programScroll.abs() >= lineHeight) {
      final isUp = _programScroll > 0;
      _programScroll -= isUp ? lineHeight : -lineHeight;
      _session.scrollProgram(up: isUp, cell: _interaction.cellAt(position));
    }
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_interaction.isReady) return;
    if (_session.wantsScrollEvents) {
      _scrollProgram(-event.scrollDelta.dy, event.position);
    } else {
      _interaction.scrollBy(event.scrollDelta.dy);
    }
  }

  // Long press selects a word and extends it while the finger moves.

  void _onLongPressStart(LongPressStartDetails details) {
    if (!_interaction.isReady) return;
    HapticFeedback.selectionClick();
    _selectionPosition = details.globalPosition;
    _interaction.selectWordAt(_interaction.cellAt(details.globalPosition));
    _initialWord = _interaction.selection;
  }

  void _onLongPressMove(LongPressMoveUpdateDetails details) {
    if (_initialWord == null) return;
    _selectionPosition = details.globalPosition;
    _extendSelection();
    _updateAutoScroll();
  }

  void _extendSelection() {
    final word = _initialWord!;
    final cell = _interaction.cellAt(_selectionPosition);
    final isBefore = cell.isBefore(word.begin);
    _interaction.select(
      isBefore
          ? BufferRangeLine(cell, word.end)
          : BufferRangeLine(
              word.begin,
              cell.isBefore(word.end)
                  ? word.end
                  : CellOffset(cell.x + 1, cell.y),
            ),
    );
  }

  /// Keeps scrolling while the finger rests near the top or bottom edge.
  void _updateAutoScroll() {
    final box = context.findRenderObject()! as RenderBox;
    final y = box.globalToLocal(_selectionPosition).dy;
    final direction = y < _edgeSize
        ? -1
        : y > box.size.height - _edgeSize
        ? 1
        : 0;
    _autoScroll?.cancel();
    if (direction == 0) return;
    _autoScroll = Timer.periodic(_autoScrollInterval, (timer) {
      final step = direction * _interaction.cellSize.height;
      if (_interaction.scrollBy(step)) {
        _extendSelection();
      } else {
        timer.cancel();
      }
    });
  }

  void _finishSelecting() {
    _autoScroll?.cancel();
    _initialWord = null;
    if (_interaction.hasSelection) widget.onSelected();
  }
}
