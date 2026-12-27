import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:xterm/xterm.dart';

import '../../../design_system/tokens/app_colors.dart';
import '../../../design_system/tokens/app_typography.dart';
import '../../../design_system/tokens/terminal_palettes.dart';
import '../../settings/application/settings_controller.dart';
import '../../settings/domain/app_settings.dart';

/// Colors for the interface and the terminal, from the appearance settings.
final appColorsProvider = Provider<AppColors>(
  (ref) => ref.watch(settingsProvider.select((s) => s.appearance.amoled))
      ? AppColors.amoled
      : AppColors.dark,
);

/// Providers keep one instance per setting. xterm compares themes and styles
/// by identity and throws away its glyph cache when they change.
final terminalThemeProvider = Provider<TerminalTheme>((ref) {
  final colors = ref.watch(appColorsProvider);
  final scheme = ref.watch(settingsProvider.select((s) => s.appearance.scheme));
  final ansi = switch (scheme) {
    TerminalScheme.shellTakt => TerminalPalettes.shellTakt,
    TerminalScheme.highContrast => TerminalPalettes.highContrast,
    TerminalScheme.muted => TerminalPalettes.muted,
  };
  return TerminalTheme(
    // TerminalCursor paints the cursor instead.
    cursor: Colors.transparent,
    selection: colors.terminalSelection,
    foreground: ansi[scheme == TerminalScheme.muted ? 7 : 15],
    background: colors.backgroundTerminal,
    black: ansi[0],
    red: ansi[1],
    green: ansi[2],
    yellow: ansi[3],
    blue: ansi[4],
    magenta: ansi[5],
    cyan: ansi[6],
    white: ansi[7],
    brightBlack: ansi[8],
    brightRed: ansi[9],
    brightGreen: ansi[10],
    brightYellow: ansi[11],
    brightBlue: ansi[12],
    brightMagenta: ansi[13],
    brightCyan: ansi[14],
    brightWhite: ansi[15],
    searchHitBackground: colors.statusWarning,
    searchHitBackgroundCurrent: colors.accentPrimary,
    searchHitForeground: colors.textOnAccent,
  );
});

TerminalStyle terminalStyleFor(AppearanceSettings appearance, double size) =>
    TerminalStyle(
      fontSize: size,
      height: appearance.lineHeight,
      fontFamily: switch (appearance.font) {
        TerminalFont.jetBrainsMono => AppTypography.monoFamily,
        TerminalFont.system => 'monospace',
      },
      // Keeps box drawing and symbols that the chosen font lacks readable.
      fontFamilyFallback: const [
        AppTypography.monoFamily,
        'monospace',
        'Noto Sans Mono',
        'Noto Sans Symbols',
        'Noto Color Emoji',
      ],
    );
