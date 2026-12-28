import 'package:flutter/services.dart';

/// Watches what the system keyboard inserts into the editor. Lets Ctrl and Alt
/// from the toolbar act on the next letter, and Enter run the command when the
/// user has chosen that.
class EditorInputFormatter extends TextInputFormatter {
  EditorInputFormatter({
    required this.onCharacter,
    required this.onEnter,
    required this.onTab,
  });

  /// Returns true when the character was used for something else and must not
  /// be inserted.
  final bool Function(String character) onCharacter;

  /// Null inserts a line break.
  final VoidCallback? onEnter;

  /// Some keyboards write a tab instead of reporting the key.
  final VoidCallback onTab;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final inserted = _insertedText(oldValue, newValue);
    if (inserted == null) return newValue;
    if (inserted == '\n') {
      if (onEnter == null) return newValue;
      // Running clears the text, which must not happen while the field is
      // still handling this change.
      Future.microtask(onEnter!);
      return oldValue;
    }
    if (inserted == '\t') {
      Future.microtask(onTab);
      return oldValue;
    }
    return inserted.runes.length == 1 && onCharacter(inserted)
        ? oldValue
        : newValue;
  }

  /// The text that replaced the old selection, or null for other changes.
  static String? _insertedText(
    TextEditingValue before,
    TextEditingValue after,
  ) {
    final selection = before.selection;
    if (!selection.isValid) return null;
    final prefix = selection.textBefore(before.text);
    final suffix = selection.textAfter(before.text);
    final length = after.text.length - prefix.length - suffix.length;
    final isInsertion =
        length > 0 &&
        after.text.startsWith(prefix) &&
        after.text.endsWith(suffix);
    return isInsertion
        ? after.text.substring(prefix.length, prefix.length + length)
        : null;
  }
}
