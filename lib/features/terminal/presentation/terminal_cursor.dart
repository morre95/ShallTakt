import 'dart:async';

import 'package:flutter/material.dart';
import 'package:xterm/xterm.dart';

import '../../../design_system/app_theme.dart';
import '../../settings/domain/app_settings.dart';
import 'terminal_interaction.dart';

/// Lets Flutter widgets listen to xterm's own observer type.
class TerminalListenable implements Listenable {
  const TerminalListenable(this._terminal);

  final Terminal _terminal;

  @override
  void addListener(VoidCallback listener) => _terminal.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _terminal.removeListener(listener);
}

/// Paints the cursor and text that an input method is still composing. xterm
/// draws bar and underline cursors on the wrong row and cannot blink.
class TerminalCursor extends StatefulWidget {
  const TerminalCursor({
    required this.interaction,
    required this.style,
    required this.shape,
    required this.isActive,
    required this.shouldBlink,
    required this.composing,
    super.key,
  });

  final TerminalInteraction interaction;
  final TerminalStyle style;
  final CursorShape shape;

  /// Filled when typing goes to the terminal, outlined otherwise.
  final bool isActive;
  final bool shouldBlink;
  final ValueNotifier<String> composing;

  @override
  State<TerminalCursor> createState() => _TerminalCursorState();
}

class _TerminalCursorState extends State<TerminalCursor> {
  static const _blinkInterval = Duration(milliseconds: 530);

  final _isVisible = ValueNotifier(true);
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restart();
  }

  @override
  void didUpdateWidget(TerminalCursor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shouldBlink != widget.shouldBlink ||
        oldWidget.isActive != widget.isActive) {
      _restart();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _isVisible.dispose();
    super.dispose();
  }

  void _restart() {
    _timer?.cancel();
    _isVisible.value = true;
    final shouldBlink =
        widget.shouldBlink &&
        widget.isActive &&
        !MediaQuery.disableAnimationsOf(context);
    if (!shouldBlink) return;
    _timer = Timer.periodic(
      _blinkInterval,
      (_) => _isVisible.value = !_isVisible.value,
    );
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomPaint(
      size: Size.infinite,
      painter: _CursorPainter(
        interaction: widget.interaction,
        style: widget.style,
        shape: widget.shape,
        isActive: widget.isActive,
        isVisible: _isVisible,
        composing: widget.composing,
        color: context.colors.accentPrimary,
        textColor: context.colors.textOnAccent,
      ),
    ),
  );
}

class _CursorPainter extends CustomPainter {
  _CursorPainter({
    required this.interaction,
    required this.style,
    required this.shape,
    required this.isActive,
    required this.isVisible,
    required this.composing,
    required this.color,
    required this.textColor,
  }) : super(
         repaint: Listenable.merge([
           TerminalListenable(interaction.session.terminal),
           interaction.scroll,
           isVisible,
           composing,
         ]),
       );

  final TerminalInteraction interaction;
  final TerminalStyle style;
  final CursorShape shape;
  final bool isActive;
  final ValueNotifier<bool> isVisible;
  final ValueNotifier<String> composing;
  final Color color;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (!interaction.isReady) return;
    final position = interaction.cursorPosition;
    if (composing.value.isNotEmpty) {
      _paintText(canvas, position, composing.value, underline: true);
      return;
    }
    if (!interaction.session.terminal.cursorVisibleMode) return;
    final cell = position & interaction.cellSize;
    final paint = Paint()..color = color;
    if (!isActive) {
      paint.style = PaintingStyle.stroke;
      canvas.drawRect(cell.deflate(0.5), paint);
      return;
    }
    if (!isVisible.value) return;
    switch (shape) {
      case CursorShape.block:
        canvas.drawRect(cell, paint);
        _paintCharacter(canvas, position);
      case CursorShape.underline:
        canvas.drawRect(
          Rect.fromLTRB(cell.left, cell.bottom - 2, cell.right, cell.bottom),
          paint,
        );
      case CursorShape.bar:
        canvas.drawRect(
          Rect.fromLTWH(cell.left, cell.top, 2, cell.height),
          paint,
        );
    }
  }

  /// The block would hide the character it stands on.
  void _paintCharacter(Canvas canvas, Offset position) {
    final buffer = interaction.session.terminal.buffer;
    final codePoint = buffer.currentLine.getCodePoint(buffer.cursorX);
    if (codePoint <= 0x20) return;
    _paintText(canvas, position, String.fromCharCode(codePoint));
  }

  void _paintText(
    Canvas canvas,
    Offset position,
    String text, {
    bool underline = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style.toTextStyle(
          color: textColor,
          backgroundColor: underline ? color : null,
          underline: underline,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, position)
      ..dispose();
  }

  @override
  bool shouldRepaint(_CursorPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.shape != shape ||
      oldDelegate.isActive != isActive ||
      oldDelegate.color != color;
}
