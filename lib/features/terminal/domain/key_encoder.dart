import '../../keyboard/domain/toolbar_key.dart';

/// Translates keys into the bytes an xterm-256color program expects.
abstract final class KeyEncoder {
  /// [applicationCursor] is DECCKM, which full-screen programs turn on.
  static String special(
    SpecialKey key, {
    bool ctrl = false,
    bool alt = false,
    bool shift = false,
    bool applicationCursor = false,
  }) {
    final modifier = 1 + (shift ? 1 : 0) + (alt ? 2 : 0) + (ctrl ? 4 : 0);
    final metaPrefix = alt ? '\x1b' : '';
    return switch (key) {
      SpecialKey.escape => '$metaPrefix\x1b',
      SpecialKey.tab => shift ? '\x1b[Z' : '$metaPrefix\t',
      SpecialKey.enter => '$metaPrefix\r',
      SpecialKey.backspace => '$metaPrefix${ctrl ? '\b' : '\x7f'}',
      SpecialKey.arrowUp => _cursor('A', modifier, applicationCursor),
      SpecialKey.arrowDown => _cursor('B', modifier, applicationCursor),
      SpecialKey.arrowRight => _cursor('C', modifier, applicationCursor),
      SpecialKey.arrowLeft => _cursor('D', modifier, applicationCursor),
      SpecialKey.home => _cursor('H', modifier, applicationCursor),
      SpecialKey.end => _cursor('F', modifier, applicationCursor),
      SpecialKey.insert => _tilde(2, modifier),
      SpecialKey.delete => _tilde(3, modifier),
      SpecialKey.pageUp => _tilde(5, modifier),
      SpecialKey.pageDown => _tilde(6, modifier),
      SpecialKey.f1 => _function('P', modifier),
      SpecialKey.f2 => _function('Q', modifier),
      SpecialKey.f3 => _function('R', modifier),
      SpecialKey.f4 => _function('S', modifier),
      SpecialKey.f5 => _tilde(15, modifier),
      SpecialKey.f6 => _tilde(17, modifier),
      SpecialKey.f7 => _tilde(18, modifier),
      SpecialKey.f8 => _tilde(19, modifier),
      SpecialKey.f9 => _tilde(20, modifier),
      SpecialKey.f10 => _tilde(21, modifier),
      SpecialKey.f11 => _tilde(23, modifier),
      SpecialKey.f12 => _tilde(24, modifier),
    };
  }

  /// Typed text with modifiers applied. Characters that have no control code,
  /// such as `å`, are sent as they are.
  static String text(String text, {bool ctrl = false, bool alt = false}) {
    if (text.isEmpty) return text;
    final body = ctrl ? controlCode(text) ?? text : text;
    return alt ? '\x1b$body' : body;
  }

  /// The C0 code for Ctrl plus a single [character], or null if there is none.
  static String? controlCode(String character) {
    if (character.length != 1) return null;
    final code = character.toUpperCase().codeUnitAt(0);
    // `@` to `_` covers the letters and [ \ ] ^ _.
    if (code >= 0x40 && code <= 0x5F) return String.fromCharCode(code & 0x1F);
    return switch (character) {
      ' ' => '\x00',
      '/' || '-' => '\x1f',
      '?' => '\x7f',
      _ => null,
    };
  }

  static String _cursor(String letter, int modifier, bool application) {
    if (modifier > 1) return '\x1b[1;$modifier$letter';
    return application ? '\x1bO$letter' : '\x1b[$letter';
  }

  static String _tilde(int code, int modifier) =>
      modifier > 1 ? '\x1b[$code;$modifier~' : '\x1b[$code~';

  static String _function(String letter, int modifier) =>
      modifier > 1 ? '\x1b[1;$modifier$letter' : '\x1bO$letter';
}
