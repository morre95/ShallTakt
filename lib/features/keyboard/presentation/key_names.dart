import '../../../l10n/generated/app_localizations.dart';
import '../domain/toolbar_key.dart';

/// Spoken names. A screen reader says nothing useful for `|` or `~`.
String keyName(AppLocalizations l10n, ToolbarKey key) => switch (key) {
  ToolbarKey.escape => l10n.keyEscape,
  ToolbarKey.ctrl => l10n.keyControl,
  ToolbarKey.alt => l10n.keyAlt,
  ToolbarKey.tab => l10n.keyTab,
  ToolbarKey.left => l10n.keyLeft,
  ToolbarKey.up => l10n.keyUp,
  ToolbarKey.down => l10n.keyDown,
  ToolbarKey.right => l10n.keyRight,
  ToolbarKey.slash => l10n.keySlash,
  ToolbarKey.hyphen => l10n.keyHyphen,
  ToolbarKey.underscore => l10n.keyUnderscore,
  ToolbarKey.pipe => l10n.keyPipe,
  ToolbarKey.tilde => l10n.keyTilde,
  ToolbarKey.period => l10n.keyPeriod,
  ToolbarKey.colon => l10n.keyColon,
  ToolbarKey.dollar => l10n.keyDollar,
  ToolbarKey.backslash => l10n.keyBackslash,
  ToolbarKey.ampersand => l10n.keyAmpersand,
  ToolbarKey.asterisk => l10n.keyAsterisk,
  ToolbarKey.exclamation => l10n.keyExclamation,
  ToolbarKey.equals => l10n.keyEquals,
  ToolbarKey.plus => l10n.keyPlus,
  ToolbarKey.doubleQuote => l10n.keyDoubleQuote,
  ToolbarKey.singleQuote => l10n.keySingleQuote,
  ToolbarKey.backtick => l10n.keyBacktick,
  ToolbarKey.semicolon => l10n.keySemicolon,
  ToolbarKey.greater => l10n.keyGreater,
  ToolbarKey.less => l10n.keyLess2,
  ToolbarKey.parenOpen => l10n.keyParenOpen,
  ToolbarKey.parenClose => l10n.keyParenClose,
  ToolbarKey.braceOpen => l10n.keyBraceOpen,
  ToolbarKey.braceClose => l10n.keyBraceClose,
  ToolbarKey.bracketOpen => l10n.keyBracketOpen,
  ToolbarKey.bracketClose => l10n.keyBracketClose,
  ToolbarKey.hash => l10n.keyHash,
  ToolbarKey.percent => l10n.keyPercent,
  ToolbarKey.at => l10n.keyAt,
  ToolbarKey.comma => l10n.keyComma,
  ToolbarKey.question => l10n.keyQuestion,
  ToolbarKey.caret => l10n.keyCaret,
  ToolbarKey.home => l10n.keyHome,
  ToolbarKey.end => l10n.keyEnd,
  ToolbarKey.pageUp => l10n.keyPageUp,
  ToolbarKey.pageDown => l10n.keyPageDown,
  ToolbarKey.insert => l10n.keyInsert,
  ToolbarKey.delete => l10n.keyDeleteForward,
  ToolbarKey.f1 ||
  ToolbarKey.f2 ||
  ToolbarKey.f3 ||
  ToolbarKey.f4 ||
  ToolbarKey.f5 ||
  ToolbarKey.f6 ||
  ToolbarKey.f7 ||
  ToolbarKey.f8 ||
  ToolbarKey.f9 ||
  ToolbarKey.f10 ||
  ToolbarKey.f11 ||
  ToolbarKey.f12 => key.label,
};
