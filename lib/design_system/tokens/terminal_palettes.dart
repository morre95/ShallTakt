import 'package:flutter/painting.dart';

/// The sixteen ANSI colors in order: black, red, green, yellow, blue, magenta,
/// cyan, white, and then their bright versions.
abstract final class TerminalPalettes {
  static const shellTakt = [
    Color(0xFF202630),
    Color(0xFFFF647C),
    Color(0xFF64F5BC),
    Color(0xFFFFCA65),
    Color(0xFF70B7FF),
    Color(0xFFB49AFF),
    Color(0xFF6FE3F0),
    Color(0xFFD5DAE3),
    Color(0xFF687080),
    Color(0xFFFF8C9E),
    Color(0xFF97FAD3),
    Color(0xFFFFDC97),
    Color(0xFF9DCDFF),
    Color(0xFFCDBCFF),
    Color(0xFFA1EEF6),
    Color(0xFFF2F4F8),
  ];

  static const highContrast = [
    Color(0xFF3A3A3A),
    Color(0xFFFF5C5C),
    Color(0xFF3DFF8B),
    Color(0xFFFFE34D),
    Color(0xFF66B3FF),
    Color(0xFFFF7DFF),
    Color(0xFF4DFFFF),
    Color(0xFFFFFFFF),
    Color(0xFF9A9A9A),
    Color(0xFFFF9090),
    Color(0xFF8CFFBB),
    Color(0xFFFFF08F),
    Color(0xFF9CCEFF),
    Color(0xFFFFB0FF),
    Color(0xFF9CFFFF),
    Color(0xFFFFFFFF),
  ];

  static const muted = [
    Color(0xFF262C36),
    Color(0xFFD9808C),
    Color(0xFF8CC9AE),
    Color(0xFFD9BE86),
    Color(0xFF86AFD6),
    Color(0xFFA999D1),
    Color(0xFF8ABFC7),
    Color(0xFFB9C0CC),
    Color(0xFF6B7484),
    Color(0xFFE5A3AC),
    Color(0xFFADDAC6),
    Color(0xFFE6D2A8),
    Color(0xFFA9C7E3),
    Color(0xFFC3B7E0),
    Color(0xFFADD4DA),
    Color(0xFFDDE1E8),
  ];
}
