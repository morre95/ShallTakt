import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/terminal/domain/mouse_encoder.dart';
import 'package:xterm/xterm.dart';

void main() {
  String encode(MouseAction action, MouseReportMode mode) =>
      encodeMouse(action, column: 4, row: 2, mode: mode);

  test('reports the wheel without modifiers', () {
    expect(encode(MouseAction.wheelUp, MouseReportMode.sgr), '\x1b[<64;5;3M');
    expect(encode(MouseAction.wheelDown, MouseReportMode.sgr), '\x1b[<65;5;3M');
  });

  test('ends a release with a small m', () {
    expect(encode(MouseAction.release, MouseReportMode.sgr), '\x1b[<0;5;3m');
  });

  test('uses button 3 for release in the oldest format', () {
    expect(encode(MouseAction.release, MouseReportMode.normal), '\x1b[M#%#');
  });
}
