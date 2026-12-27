import 'package:xterm/xterm.dart';

enum MouseAction {
  press(0),
  release(0),
  wheelUp(64),
  wheelDown(65);

  const MouseAction(this.button);

  final int button;
}

/// Bytes that tell a program about the mouse, for programs that asked for it.
/// xterm.dart has its own encoder, but it reports the wheel as Shift+wheel.
String encodeMouse(
  MouseAction action, {
  required int column,
  required int row,
  required MouseReportMode mode,
}) {
  final x = column + 1;
  final y = row + 1;
  // The older formats cannot say which button was released.
  final legacyButton = action == MouseAction.release ? 3 : action.button;
  return switch (mode) {
    MouseReportMode.sgr =>
      '\x1b[<${action.button};$x;$y'
          '${action == MouseAction.release ? 'm' : 'M'}',
    MouseReportMode.urxvt => '\x1b[${32 + legacyButton};$x;${y}M',
    MouseReportMode.normal || MouseReportMode.utf =>
      '\x1b[M${String.fromCharCodes([
        32 + legacyButton,
        // Positions above 95 would not survive UTF-8 encoding.
        32 + x.clamp(1, 95),
        32 + y.clamp(1, 95),
      ])}',
  };
}
