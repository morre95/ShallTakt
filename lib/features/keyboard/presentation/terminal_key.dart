import 'dart:async';

import 'package:flutter/material.dart';

import '../../../design_system/app_theme.dart';
import '../../../design_system/tokens/app_dimensions.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../application/keyboard_controller.dart';

/// One key above the system keyboard. Never takes focus, so the system
/// keyboard stays open. Figma: Keyboard/Key.
class TerminalKey extends StatefulWidget {
  const TerminalKey({
    required this.label,
    required this.semanticLabel,
    required this.onPressed,
    this.onLongPress,
    this.repeatInterval,
    this.isModifier = false,
    this.latch = LatchState.off,
    super.key,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;

  /// Set for keys that repeat while they are held.
  final Duration? repeatInterval;
  final bool isModifier;
  final LatchState latch;

  @override
  State<TerminalKey> createState() => _TerminalKeyState();
}

class _TerminalKeyState extends State<TerminalKey> {
  static const _repeatDelay = Duration(milliseconds: 400);

  Timer? _repeatTimer;
  bool _isPressed = false;
  bool _hasRepeated = false;

  @override
  void dispose() {
    _repeatTimer?.cancel();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _hasRepeated = false;
    final interval = widget.repeatInterval;
    if (interval == null) return;
    _repeatTimer = Timer(_repeatDelay, () {
      _hasRepeated = true;
      widget.onPressed();
      _repeatTimer = Timer.periodic(interval, (_) => widget.onPressed());
    });
  }

  void _release() {
    _repeatTimer?.cancel();
    if (_isPressed) setState(() => _isPressed = false);
  }

  void _onTapUp(TapUpDetails details) {
    _release();
    if (!_hasRepeated) widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final isLocked = widget.latch == LatchState.locked;
    final isActive = widget.latch != LatchState.off;
    return Semantics(
      button: true,
      toggled: widget.isModifier ? isActive : null,
      label: widget.semanticLabel,
      onTap: widget.onPressed,
      onLongPress: widget.onLongPress,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _release,
        onLongPress: widget.onLongPress,
        // The touch area fills the row, the visible key is a bit smaller.
        child: SizedBox(
          height: AppSizes.terminalKeyRow,
          child: Center(
            child: Container(
              height: AppSizes.terminalKey,
              alignment: Alignment.center,
              decoration: _decoration(context, isActive, isLocked),
              child: _KeyFace(
                label: widget.label,
                latch: widget.latch,
              ),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _decoration(
    BuildContext context,
    bool isActive,
    bool isLocked,
  ) {
    final colors = context.colors;
    final Color background;
    if (isLocked) {
      background = colors.keyboardLocked;
    } else if (isActive || _isPressed) {
      background = colors.keyboardActive;
    } else {
      background = widget.isModifier
          ? colors.keyboardModifier
          : colors.keyboardKey;
    }
    return BoxDecoration(
      color: background,
      borderRadius: AppRadius.small,
      border: widget.isModifier
          ? Border.all(
              color: isActive ? colors.borderFocused : colors.borderDefault,
            )
          : null,
    );
  }
}

/// The label, with a dot when the key is armed and a lock when it is locked,
/// so the state does not depend on color.
class _KeyFace extends StatelessWidget {
  const _KeyFace({required this.label, required this.latch});

  final String label;
  final LatchState latch;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isLocked = latch == LatchState.locked;
    final foreground = isLocked ? colors.textOnAccent : colors.textPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      // Keys have a fixed size, so large text shrinks to fit.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            Text(
              label,
              style: AppTypography.keyboardKey.copyWith(color: foreground),
            ),
            if (isLocked)
              Icon(Icons.lock_rounded, size: 12, color: foreground)
            else if (latch == LatchState.once)
              Icon(Icons.circle, size: 5, color: colors.accentPrimary),
          ],
        ),
      ),
    );
  }
}
