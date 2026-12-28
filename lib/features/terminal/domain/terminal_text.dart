import 'package:flutter/foundation.dart';

/// Removes characters that can act as commands to a terminal. Keeps line
/// breaks and tabs. Escape is what matters most: without it, pasted text
/// cannot end bracketed paste and smuggle in a command.
String stripControlCharacters(String text) =>
    normalizeLineBreaks(text).replaceAll(_controlCharacters, '');

String normalizeLineBreaks(String text) =>
    text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

/// C0 except tab and line feed, DEL, C1, and the invisible characters that
/// reorder text so that it reads differently from what is sent.
final _controlCharacters = RegExp(
  '[\x00-\x08\x0b-\x1f\x7f-\x9f\u200e\u200f\u202a-\u202e\u2066-\u2069]',
);

/// What a paste would do if it were sent as it is.
@immutable
class PasteAnalysis {
  const PasteAnalysis._({
    required this.text,
    required this.lines,
    required this.hasTrailingBreak,
    required this.removedCharacters,
  });

  factory PasteAnalysis.of(String raw) {
    final normalized = normalizeLineBreaks(raw);
    final text = normalized.replaceAll(_controlCharacters, '');
    final hasTrailingBreak = text.endsWith('\n');
    final body = hasTrailingBreak ? text.substring(0, text.length - 1) : text;
    return PasteAnalysis._(
      text: text,
      lines: body.split('\n'),
      hasTrailingBreak: hasTrailingBreak,
      removedCharacters: normalized.length - text.length,
    );
  }

  /// The text without control characters.
  final String text;
  final List<String> lines;
  final bool hasTrailingBreak;
  final int removedCharacters;

  bool get isMultiline => lines.length > 1;

  /// True when pasting could run something, or when the text is not what it
  /// looked like.
  bool get needsReview =>
      isMultiline || hasTrailingBreak || removedCharacters > 0;

  String get withoutTrailingBreaks => text.replaceFirst(RegExp(r'\n+$'), '');
}

const _pasteStart = '\x1b[200~';
const _pasteEnd = '\x1b[201~';

/// Bytes for pasting [text] into the running program.
String encodePaste(String text, {required bool bracketed}) {
  final safe = stripControlCharacters(text);
  return bracketed
      ? '$_pasteStart$safe$_pasteEnd'
      : safe.replaceAll('\n', '\r');
}

/// Bytes that run [command] from the editor in the interactive shell.
///
/// With bracketed paste the shell receives several lines as one unit, and tabs
/// are not taken for completion. Without it, Ctrl+V tells most shells to take
/// the tab after it as it is.
String encodeCommand(String command, {required bool bracketed}) {
  final safe = stripControlCharacters(command);
  final needsBrackets = safe.contains('\n') || safe.contains('\t');
  if (bracketed && needsBrackets) return '$_pasteStart$safe$_pasteEnd\r';
  final typed = safe.replaceAll('\n', '\r').replaceAll('\t', '\x16\t');
  return typed.endsWith('\r') ? typed : '$typed\r';
}

/// Whether [line], the text before the cursor, looks like a program asking for
/// a secret. Only ever used to avoid saving input, so a false positive is
/// harmless. It is a guess and never a promise.
bool looksLikePasswordPrompt(String line) => _passwordPrompt.hasMatch(line);

/// A question that ends with a colon may have more of them, as in an address.
/// One that ends with `>` may not, because many shell prompts look like that.
final _passwordPrompt = RegExp(
  r'(password|passphrase|passcode|passwort|lösenord|lösenfras|pin|token|'
  r'secret|verification code|otp)(.*:|[^:?>]*[?>])\s*$',
  caseSensitive: false,
  unicode: true,
);

/// Whether [command] seems to contain a secret that should not be saved.
bool looksLikeSecret(String command) => _secret.hasMatch(command);

final _secret = RegExp(
  r'(PRIVATE KEY|'
  r'(password|passwd|token|secret|api[_-]?key|access[_-]?key)\s*[=:]\s*\S|'
  r'--password[ =]\S|sshpass\s+-p|'
  r'authorization:\s*(bearer|basic)|'
  r'https?://[^/\s:]+:[^@\s]+@)',
  caseSensitive: false,
);
