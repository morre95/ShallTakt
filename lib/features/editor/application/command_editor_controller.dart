import 'package:flutter/widgets.dart';

import '../domain/completion.dart';

/// How much room the editor takes on the terminal screen.
enum EditorSize { compact, expanded }

/// The draft of one session. Lives as long as the session, so it survives
/// switching modes, sessions and screens.
class CommandEditorController extends ChangeNotifier {
  CommandEditorController() {
    text.addListener(_onTextChanged);
  }

  static const double minExpandedHeight = 96;
  static const double defaultExpandedHeight = 140;
  static const _spaces = '    ';

  final text = TextEditingController();

  EditorSize _size = EditorSize.compact;
  double _expandedHeight = defaultExpandedHeight;
  String _lastText = '';

  /// Position in the history while stepping through it, newest first. Null
  /// when the text is the user's own.
  int? _historyIndex;
  String _ownDraft = '';

  EditorSize get size => _size;
  double get expandedHeight => _expandedHeight;
  bool get isEmpty => text.text.trim().isEmpty;
  bool get isMultiline => text.text.contains('\n');
  int get lineCount => '\n'.allMatches(text.text).length + 1;
  bool get hasSelection =>
      text.selection.isValid && !text.selection.isCollapsed;

  void toggleSize() {
    _size = _size == EditorSize.compact
        ? EditorSize.expanded
        : EditorSize.compact;
    notifyListeners();
  }

  void resizeBy(double delta, {required double maxHeight}) {
    final upper = maxHeight < minExpandedHeight ? minExpandedHeight : maxHeight;
    final height = (_expandedHeight + delta).clamp(minExpandedHeight, upper);
    if (height == _expandedHeight) return;
    _expandedHeight = height;
    notifyListeners();
  }

  /// Replaces the selection, or inserts at the cursor.
  void insert(String value) {
    final selection = _validSelection;
    text.value = TextEditingValue(
      text: text.text.replaceRange(selection.start, selection.end, value),
      selection: TextSelection.collapsed(
        offset: selection.start + value.length,
      ),
    );
  }

  void replaceAll(String value) => text.value = TextEditingValue(
    text: value,
    selection: TextSelection.collapsed(offset: value.length),
  );

  void clear() => replaceAll('');

  void selectAll() => text.selection = TextSelection(
    baseOffset: 0,
    extentOffset: text.text.length,
  );

  /// Where Tab completes.
  CompletionPoint get completionPoint => CompletionPoint(
    before: _validSelection.textBefore(text.text),
    after: _validSelection.textAfter(text.text),
  );

  /// Indents with spaces instead. The cursor ends up last.
  void replaceTabs() => replaceAll(text.text.replaceAll('\t', _spaces));

  String get selectedText => _validSelection.textInside(text.text);

  /// Returns the selection and removes it from the draft.
  String cutSelection() {
    final value = selectedText;
    insert('');
    return value;
  }

  /// Moves by one user-perceived character, so an emoji is one step.
  void moveHorizontally({required bool forward}) {
    final selection = _validSelection;
    if (!selection.isCollapsed) {
      return _moveTo(forward ? selection.end : selection.start);
    }
    final offset = selection.extentOffset;
    if (forward) {
      final rest = text.text.substring(offset).characters;
      if (rest.isNotEmpty) _moveTo(offset + rest.first.length);
    } else {
      final before = text.text.substring(0, offset).characters;
      if (before.isNotEmpty) _moveTo(offset - before.last.length);
    }
  }

  /// Moves one line, keeping the column. False when there is no such line.
  bool moveVertically({required bool down}) {
    final value = text.text;
    final offset = _validSelection.extentOffset;
    final lineStart = _lineStart(offset);
    final column = offset - lineStart;
    if (down) {
      final lineEnd = _lineEnd(offset);
      if (lineEnd == value.length) return false;
      final nextStart = lineEnd + 1;
      _moveTo((nextStart + column).clamp(nextStart, _lineEnd(nextStart)));
    } else {
      if (lineStart == 0) return false;
      final previousEnd = lineStart - 1;
      final previousStart = _lineStart(previousEnd);
      _moveTo((previousStart + column).clamp(previousStart, previousEnd));
    }
    return true;
  }

  /// Steps through [commands], newest first, like the arrow keys in a shell.
  /// The user's own draft comes back at the end.
  void browseHistory(List<String> commands, {required bool older}) {
    final index = (_historyIndex ?? -1) + (older ? 1 : -1);
    if (index < -1 || index >= commands.length) return;
    if (_historyIndex == null) _ownDraft = text.text;
    replaceAll(index < 0 ? _ownDraft : commands[index]);
    // Set last, because changing the text resets it.
    _historyIndex = index < 0 ? null : index;
  }

  void moveToLineEdge({required bool end}) {
    final offset = _validSelection.extentOffset;
    _moveTo(end ? _lineEnd(offset) : _lineStart(offset));
  }

  void deleteForward() {
    final selection = _validSelection;
    if (!selection.isCollapsed) return insert('');
    final rest = text.text.substring(selection.extentOffset).characters;
    if (rest.isEmpty) return;
    text.value = TextEditingValue(
      text: text.text.replaceRange(
        selection.extentOffset,
        selection.extentOffset + rest.first.length,
        '',
      ),
      selection: selection,
    );
  }

  TextSelection get _validSelection => text.selection.isValid
      ? text.selection
      : TextSelection.collapsed(offset: text.text.length);

  void _moveTo(int offset) =>
      text.selection = TextSelection.collapsed(offset: offset);

  int _lineStart(int offset) =>
      offset == 0 ? 0 : text.text.lastIndexOf('\n', offset - 1) + 1;

  int _lineEnd(int offset) {
    final index = text.text.indexOf('\n', offset);
    return index < 0 ? text.text.length : index;
  }

  void _onTextChanged() {
    if (text.text == _lastText) {
      notifyListeners();
      return;
    }
    _lastText = text.text;
    _historyIndex = null;
    if (text.text.isEmpty) _size = EditorSize.compact;
    notifyListeners();
  }

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }
}
