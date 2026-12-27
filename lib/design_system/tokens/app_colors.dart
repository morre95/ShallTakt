import 'package:flutter/material.dart';

/// Semantic color tokens. One field per variable in the Figma collection
/// "Color"; the two constants below are its two modes.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.backgroundPrimary,
    required this.backgroundTerminal,
    required this.backgroundSurface,
    required this.backgroundElevated,
    required this.keyboardKey,
    required this.keyboardModifier,
  });

  static const dark = AppColors(
    backgroundPrimary: Color(0xFF080B10),
    backgroundTerminal: Color(0xFF05080D),
    backgroundSurface: Color(0xFF151A22),
    backgroundElevated: Color(0xFF202630),
    keyboardKey: Color(0xFF202630),
    keyboardModifier: Color(0xFF151A22),
  );

  static const amoled = AppColors(
    backgroundPrimary: Color(0xFF000000),
    backgroundTerminal: Color(0xFF000000),
    backgroundSurface: Color(0xFF0D1117),
    backgroundElevated: Color(0xFF151A22),
    keyboardKey: Color(0xFF151A22),
    keyboardModifier: Color(0xFF0D1117),
  );

  final Color backgroundPrimary;
  final Color backgroundTerminal;
  final Color backgroundSurface;
  final Color backgroundElevated;
  final Color keyboardKey;
  final Color keyboardModifier;

  // Shared by both dark modes. A future light mode turns these into fields.
  Color get scrim => const Color(0xA3000000);
  Color get accentPrimary => const Color(0xFF64F5BC);
  Color get accentPrimarySubtle => const Color(0x2964F5BC);
  Color get accentSecondary => const Color(0xFFB49AFF);
  Color get accentSecondarySubtle => const Color(0x2EB49AFF);
  Color get textPrimary => const Color(0xFFF2F4F8);
  Color get textSecondary => const Color(0xFF98A2B3);
  Color get textDisabled => const Color(0xFF687080);
  Color get textOnAccent => const Color(0xFF080B10);
  Color get borderDefault => const Color(0xFF303745);
  Color get borderFocused => accentPrimary;
  Color get statusConnected => accentPrimary;
  Color get statusConnecting => statusWarning;
  Color get statusDisconnected => textSecondary;
  Color get statusError => const Color(0xFFFF647C);
  Color get statusErrorSubtle => const Color(0x29FF647C);
  Color get statusWarning => const Color(0xFFFFCA65);
  Color get statusWarningSubtle => const Color(0x29FFCA65);
  Color get statusInfo => const Color(0xFF70B7FF);
  Color get statusInfoSubtle => const Color(0x2970B7FF);
  Color get terminalSelection => const Color(0x4764F5BC);
  Color get keyboardActive => const Color(0x4764F5BC);
  Color get keyboardLocked => accentPrimary;

  /// Colors a connection can be tagged with, with their tinted backgrounds.
  List<({Color color, Color subtle})> get connectionTags => [
    (color: accentPrimary, subtle: accentPrimarySubtle),
    (color: statusInfo, subtle: statusInfoSubtle),
    (color: accentSecondary, subtle: accentSecondarySubtle),
    (color: statusWarning, subtle: statusWarningSubtle),
    (color: statusError, subtle: statusErrorSubtle),
  ];

  ({Color color, Color subtle}) connectionTag(int index) =>
      connectionTags[index.clamp(0, connectionTags.length - 1)];

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      backgroundPrimary: mix(backgroundPrimary, other.backgroundPrimary),
      backgroundTerminal: mix(backgroundTerminal, other.backgroundTerminal),
      backgroundSurface: mix(backgroundSurface, other.backgroundSurface),
      backgroundElevated: mix(backgroundElevated, other.backgroundElevated),
      keyboardKey: mix(keyboardKey, other.keyboardKey),
      keyboardModifier: mix(keyboardModifier, other.keyboardModifier),
    );
  }
}
