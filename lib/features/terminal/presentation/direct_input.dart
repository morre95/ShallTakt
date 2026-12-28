import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../core/storage/tables.dart';
import '../../keyboard/domain/toolbar_key.dart';
import '../../sessions/application/terminal_session.dart';
import '../domain/key_encoder.dart';
import '../domain/terminal_text.dart';

/// Sends what is typed on the system keyboard or a hardware keyboard straight
/// to the shell, key by key.
///
/// The system keyboard edits a hidden line that starts as [_sentinel]. Whatever
/// is added to it was typed; whatever is missing was deleted. The line is reset
/// after every change, so that there is always something to delete and nothing
/// that was typed stays in it.
class DirectInput extends StatefulWidget {
  const DirectInput({
    required this.session,
    required this.focusNode,
    required this.composing,
    required this.onInput,
    required this.onCopy,
    required this.onPaste,
    required this.onTextBlock,
    required this.child,
    super.key,
  });

  final TerminalSession session;
  final FocusNode focusNode;

  /// Text the input method has not committed yet.
  final ValueNotifier<String> composing;

  /// Called after every key press.
  final VoidCallback onInput;

  /// Ctrl+Shift+C and Ctrl+Shift+V.
  final VoidCallback onCopy;
  final VoidCallback onPaste;

  /// Several characters that came at once. The keyboard does not say where they
  /// are from, and it may be its own clipboard.
  final ValueChanged<String> onTextBlock;
  final Widget child;

  @override
  State<DirectInput> createState() => _DirectInputState();
}

class _DirectInputState extends State<DirectInput>
    with TextInputClient
    implements DeltaTextInputClient {
  static const _sentinel = '    ';
  static const _emptyLine = TextEditingValue(
    text: _sentinel,
    selection: TextSelection.collapsed(offset: _sentinel.length),
  );

  TextInputConnection? _connection;

  /// The hidden line as the keyboard sees it.
  TextEditingValue _value = _emptyLine;

  /// The part of the line that has been dealt with. The rest is composed text.
  String _handled = _sentinel;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChanged);
    _connection?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: widget.focusNode,
    // In editor mode no key may reach the shell, however the focus is moved.
    canRequestFocus: widget.session.mode == InputMode.direct,
    onKeyEvent: _onKeyEvent,
    child: widget.child,
  );

  void _onFocusChanged() {
    if (widget.focusNode.hasFocus) {
      _openConnection();
    } else {
      _connection?.close();
      _connection = null;
      widget.composing.value = '';
    }
  }

  void _openConnection() {
    if (_connection?.attached ?? false) return;
    _value = _emptyLine;
    _handled = _sentinel;
    _connection =
        TextInput.attach(
            this,
            TextInputConfiguration(
              viewId: View.of(context).viewId,
              inputType: TextInputType.multiline,
              inputAction: TextInputAction.newline,
              enableDeltaModel: true,
              // Together these ask Android for a keyboard without a dictionary, so
              // every key arrives at once and nothing is learned from it.
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              smartDashesType: SmartDashesType.disabled,
              smartQuotesType: SmartQuotesType.disabled,
              keyboardAppearance: Brightness.dark,
            ),
          )
          ..setEditingState(_emptyLine)
          ..show();
  }

  // System keyboard

  @override
  TextEditingValue get currentTextEditingValue => _value;

  @override
  AutofillScope? get currentAutofillScope => null;

  /// Not used by the platform when it sends deltas.
  @override
  void updateEditingValue(TextEditingValue value) {}

  @override
  void updateEditingValueWithDeltas(List<TextEditingDelta> deltas) {
    // Android reports the end of a composition as a change without deltas.
    if (deltas.isEmpty) _commit();
    for (final delta in deltas) {
      if (delta.oldText != _value.text) _startFrom(delta.oldText);
      final wasComposing = _isComposing;
      _value = delta.apply(_value);
      if (!_isComposing) _commit(wasComposed: wasComposing);
    }
    widget.composing.value = _isComposing
        ? _value.composing.textInside(_value.text)
        : '';
    if (!_isComposing) _resetLine();
  }

  bool get _isComposing =>
      _value.isComposingRangeValid && !_value.composing.isCollapsed;

  /// The keyboard changed a line from before or after the last reset, because
  /// keys and resets cross each other on the way. What that line held has
  /// already been dealt with, except for text that was still being composed.
  void _startFrom(String line) {
    _commit();
    _value = TextEditingValue(text: line);
    _handled = line;
  }

  /// Sends the difference between what was dealt with and what the line holds.
  void _commit({bool wasComposed = true}) {
    final line = _value.text;
    _value = _value.copyWith(composing: TextRange.empty);
    if (line == _handled) return;
    final kept = _commonPrefixLength(line, _handled);
    final deleted = _handled.substring(kept).characters.length;
    _handled = line;
    for (var i = 0; i < deleted; i++) {
      widget.session.pressSpecial(SpecialKey.backspace);
    }
    _insert(line.substring(kept), wasComposed: wasComposed);
    widget.onInput();
  }

  void _insert(String text, {required bool wasComposed}) {
    final isBlock = text.characters.length > 1;
    if (isBlock && (!wasComposed || PasteAnalysis.of(text).needsReview)) {
      widget.onTextBlock(text);
    } else if (normalizeLineBreaks(text) == '\n') {
      widget.session.pressSpecial(SpecialKey.enter);
    } else {
      widget.session.typeText(text);
    }
  }

  void _resetLine() {
    if (_value.text == _sentinel && _value.selection == _emptyLine.selection) {
      return;
    }
    _value = _emptyLine;
    _handled = _sentinel;
    _connection?.setEditingState(_emptyLine);
  }

  static int _commonPrefixLength(String a, String b) {
    var length = 0;
    while (length < a.length && length < b.length && a[length] == b[length]) {
      length++;
    }
    return length;
  }

  @override
  void performAction(TextInputAction action) {
    // Keyboards that report a new line as an action also insert it.
    if (action == TextInputAction.newline) return;
    widget.session.pressSpecial(SpecialKey.enter);
    widget.onInput();
  }

  @override
  void connectionClosed() => _connection = null;

  @override
  void performPrivateCommand(String action, Map<String, dynamic> data) {}

  @override
  void updateFloatingCursor(RawFloatingCursorPoint point) {}

  @override
  void showAutocorrectionPromptRect(int start, int end) {}

  // Hardware keyboard

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    final isAltGr = keyboard.isLogicalKeyPressed(LogicalKeyboardKey.altRight);
    final ctrl = keyboard.isControlPressed;
    final alt = keyboard.isAltPressed && !isAltGr;
    final shift = keyboard.isShiftPressed;

    if (ctrl && shift && _isClipboardShortcut(event.logicalKey)) {
      return KeyEventResult.handled;
    }
    final special = hardwareKeys[event.logicalKey];
    if (special != null) {
      widget.session.pressSpecial(special, ctrl: ctrl, alt: alt, shift: shift);
      widget.onInput();
      return KeyEventResult.handled;
    }
    final text = ctrl || alt ? event.logicalKey.keyLabel : event.character;
    if (text == null || text.isEmpty || text.codeUnitAt(0) < 0x20) {
      return KeyEventResult.ignored;
    }
    if (ctrl || alt) {
      if (text.runes.length > 1) return KeyEventResult.ignored;
      final letter = shift ? text : text.toLowerCase();
      if (!_sendCombination(letter, ctrl: ctrl, alt: alt)) {
        return KeyEventResult.ignored;
      }
    } else {
      widget.session.typeText(text);
    }
    widget.onInput();
    return KeyEventResult.handled;
  }

  bool _sendCombination(String key, {required bool ctrl, required bool alt}) {
    if (ctrl && KeyEncoder.controlCode(key) == null) return false;
    widget.session.typeCombination(key, ctrl: ctrl, alt: alt);
    return true;
  }

  bool _isClipboardShortcut(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.keyC) {
      widget.onCopy();
    } else if (key == LogicalKeyboardKey.keyV) {
      widget.onPaste();
    } else {
      return false;
    }
    return true;
  }
}

final hardwareKeys = {
  LogicalKeyboardKey.escape: SpecialKey.escape,
  LogicalKeyboardKey.tab: SpecialKey.tab,
  LogicalKeyboardKey.enter: SpecialKey.enter,
  LogicalKeyboardKey.numpadEnter: SpecialKey.enter,
  LogicalKeyboardKey.backspace: SpecialKey.backspace,
  LogicalKeyboardKey.arrowLeft: SpecialKey.arrowLeft,
  LogicalKeyboardKey.arrowUp: SpecialKey.arrowUp,
  LogicalKeyboardKey.arrowDown: SpecialKey.arrowDown,
  LogicalKeyboardKey.arrowRight: SpecialKey.arrowRight,
  LogicalKeyboardKey.home: SpecialKey.home,
  LogicalKeyboardKey.end: SpecialKey.end,
  LogicalKeyboardKey.pageUp: SpecialKey.pageUp,
  LogicalKeyboardKey.pageDown: SpecialKey.pageDown,
  LogicalKeyboardKey.insert: SpecialKey.insert,
  LogicalKeyboardKey.delete: SpecialKey.delete,
  LogicalKeyboardKey.f1: SpecialKey.f1,
  LogicalKeyboardKey.f2: SpecialKey.f2,
  LogicalKeyboardKey.f3: SpecialKey.f3,
  LogicalKeyboardKey.f4: SpecialKey.f4,
  LogicalKeyboardKey.f5: SpecialKey.f5,
  LogicalKeyboardKey.f6: SpecialKey.f6,
  LogicalKeyboardKey.f7: SpecialKey.f7,
  LogicalKeyboardKey.f8: SpecialKey.f8,
  LogicalKeyboardKey.f9: SpecialKey.f9,
  LogicalKeyboardKey.f10: SpecialKey.f10,
  LogicalKeyboardKey.f11: SpecialKey.f11,
  LogicalKeyboardKey.f12: SpecialKey.f12,
};
