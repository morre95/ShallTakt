/// What a key on the toolbar does when it is pressed.
enum ToolbarKeyKind { symbol, special, modifier }

/// Keys that send a control sequence instead of text.
enum SpecialKey {
  escape,
  tab,
  enter,
  backspace,
  arrowLeft,
  arrowUp,
  arrowDown,
  arrowRight,
  home,
  end,
  pageUp,
  pageDown,
  insert,
  delete,
  f1,
  f2,
  f3,
  f4,
  f5,
  f6,
  f7,
  f8,
  f9,
  f10,
  f11,
  f12;

  bool get repeats => switch (this) {
    arrowLeft ||
    arrowUp ||
    arrowDown ||
    arrowRight ||
    pageUp ||
    pageDown ||
    backspace ||
    delete => true,
    _ => false,
  };
}

enum KeyModifier { ctrl, alt }

/// Every key the user can place above the system keyboard. The enum name is
/// what gets persisted, so renaming a value needs a migration.
enum ToolbarKey {
  escape.special('Esc', SpecialKey.escape),
  ctrl.modifier('Ctrl', KeyModifier.ctrl),
  alt.modifier('Alt', KeyModifier.alt),
  tab.special('Tab', SpecialKey.tab),
  left.special('←', SpecialKey.arrowLeft),
  up.special('↑', SpecialKey.arrowUp),
  down.special('↓', SpecialKey.arrowDown),
  right.special('→', SpecialKey.arrowRight),
  slash.symbol('/'),
  hyphen.symbol('-'),
  underscore.symbol('_'),
  pipe.symbol('|'),
  tilde.symbol('~'),
  period.symbol('.'),
  colon.symbol(':'),
  dollar.symbol(r'$'),
  backslash.symbol(r'\'),
  ampersand.symbol('&'),
  asterisk.symbol('*'),
  exclamation.symbol('!'),
  equals.symbol('='),
  plus.symbol('+'),
  doubleQuote.symbol('"'),
  singleQuote.symbol("'"),
  backtick.symbol('`'),
  semicolon.symbol(';'),
  greater.symbol('>'),
  less.symbol('<'),
  parenOpen.symbol('('),
  parenClose.symbol(')'),
  braceOpen.symbol('{'),
  braceClose.symbol('}'),
  bracketOpen.symbol('['),
  bracketClose.symbol(']'),
  hash.symbol('#'),
  percent.symbol('%'),
  at.symbol('@'),
  comma.symbol(','),
  question.symbol('?'),
  caret.symbol('^'),
  home.special('Home', SpecialKey.home),
  end.special('End', SpecialKey.end),
  pageUp.special('PgUp', SpecialKey.pageUp),
  pageDown.special('PgDn', SpecialKey.pageDown),
  insert.special('Ins', SpecialKey.insert),
  delete.special('Del', SpecialKey.delete),
  f1.special('F1', SpecialKey.f1),
  f2.special('F2', SpecialKey.f2),
  f3.special('F3', SpecialKey.f3),
  f4.special('F4', SpecialKey.f4),
  f5.special('F5', SpecialKey.f5),
  f6.special('F6', SpecialKey.f6),
  f7.special('F7', SpecialKey.f7),
  f8.special('F8', SpecialKey.f8),
  f9.special('F9', SpecialKey.f9),
  f10.special('F10', SpecialKey.f10),
  f11.special('F11', SpecialKey.f11),
  f12.special('F12', SpecialKey.f12);

  const ToolbarKey.symbol(this.label)
    : kind = ToolbarKeyKind.symbol,
      special = null,
      modifier = null;

  const ToolbarKey.special(this.label, SpecialKey this.special)
    : kind = ToolbarKeyKind.special,
      modifier = null;

  const ToolbarKey.modifier(this.label, KeyModifier this.modifier)
    : kind = ToolbarKeyKind.modifier,
      special = null;

  /// What the key shows, and for symbols also what it types.
  final String label;
  final ToolbarKeyKind kind;
  final SpecialKey? special;
  final KeyModifier? modifier;

  bool get repeats => special?.repeats ?? false;
}

/// Contents of the rows and panels above the system keyboard.
abstract final class KeyboardLayouts {
  static const row1 = [
    ToolbarKey.escape,
    ToolbarKey.ctrl,
    ToolbarKey.alt,
    ToolbarKey.tab,
    ToolbarKey.left,
    ToolbarKey.up,
    ToolbarKey.down,
    ToolbarKey.right,
  ];

  static const row2 = [
    ToolbarKey.slash,
    ToolbarKey.hyphen,
    ToolbarKey.underscore,
    ToolbarKey.pipe,
    ToolbarKey.tilde,
    ToolbarKey.period,
    ToolbarKey.colon,
    ToolbarKey.dollar,
  ];

  static const extra = [
    ToolbarKey.home,
    ToolbarKey.end,
    ToolbarKey.pageUp,
    ToolbarKey.pageDown,
    ToolbarKey.delete,
  ];

  /// Rows of the panel that opens from the "…" key.
  static const symbolPanel = [
    [
      ToolbarKey.backslash,
      ToolbarKey.ampersand,
      ToolbarKey.asterisk,
      ToolbarKey.exclamation,
      ToolbarKey.equals,
      ToolbarKey.plus,
      ToolbarKey.doubleQuote,
      ToolbarKey.singleQuote,
      ToolbarKey.backtick,
      ToolbarKey.semicolon,
    ],
    [
      ToolbarKey.greater,
      ToolbarKey.less,
      ToolbarKey.parenOpen,
      ToolbarKey.parenClose,
      ToolbarKey.braceOpen,
      ToolbarKey.braceClose,
      ToolbarKey.bracketOpen,
      ToolbarKey.bracketClose,
      ToolbarKey.hash,
      ToolbarKey.percent,
    ],
    [
      ToolbarKey.home,
      ToolbarKey.end,
      ToolbarKey.pageUp,
      ToolbarKey.pageDown,
      ToolbarKey.insert,
      ToolbarKey.delete,
    ],
  ];

  static const functionKeys = [
    ToolbarKey.f1,
    ToolbarKey.f2,
    ToolbarKey.f3,
    ToolbarKey.f4,
    ToolbarKey.f5,
    ToolbarKey.f6,
    ToolbarKey.f7,
    ToolbarKey.f8,
    ToolbarKey.f9,
    ToolbarKey.f10,
    ToolbarKey.f11,
    ToolbarKey.f12,
  ];

  /// Letters shown on row 2 while Ctrl is active.
  static const ctrlLetters = ['C', 'D', 'Z', 'L', 'A', 'E', 'U', 'R'];
}
