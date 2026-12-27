import 'package:flutter/widgets.dart';

/// Text styles. Names match the Figma text styles. Colors are applied by the
/// theme or by the component, never here.
abstract final class AppTypography {
  static const uiFamily = 'Inter';
  static const monoFamily = 'JetBrains Mono';

  static const display = TextStyle(
    fontFamily: uiFamily,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w700,
  );
  static const heading = TextStyle(
    fontFamily: uiFamily,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w600,
  );
  static const title = TextStyle(
    fontFamily: uiFamily,
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w600,
  );
  static const body = TextStyle(
    fontFamily: uiFamily,
    fontSize: 15,
    height: 22 / 15,
  );
  static const label = TextStyle(
    fontFamily: uiFamily,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w500,
  );
  static const caption = TextStyle(
    fontFamily: uiFamily,
    fontSize: 12,
    height: 16 / 12,
  );
  static const button = TextStyle(
    fontFamily: uiFamily,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w600,
  );
  static const terminalSmall = TextStyle(
    fontFamily: monoFamily,
    fontSize: 12,
    height: 17 / 12,
  );
  static const commandEditor = TextStyle(
    fontFamily: monoFamily,
    fontSize: 15,
    height: 22 / 15,
  );
  static const keyboardKey = TextStyle(
    fontFamily: monoFamily,
    fontSize: 14,
    height: 18 / 14,
    fontWeight: FontWeight.w500,
  );
}
