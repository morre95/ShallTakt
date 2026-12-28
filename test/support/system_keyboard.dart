import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A keyboard that edits the hidden line of direct mode, and reports it the way
/// Android does: every edit says which line it changed.
///
/// Without [receivesResets] it types faster than the answers from the app
/// arrive, so it keeps editing the line it had.
class SystemKeyboard {
  SystemKeyboard(this._tester, {this.receivesResets = true}) {
    receiveReset();
  }

  final WidgetTester _tester;
  final bool receivesResets;

  String _line = '';
  TextRange _composing = TextRange.empty;

  /// Takes over the line that the app sent last.
  void receiveReset() {
    _line = _tester.testTextInput.editingState!['text'] as String;
    _composing = TextRange.empty;
  }

  /// Inserts [text] at the end, in place of any composed text.
  void insert(String text) =>
      _replace(_replaced, text, composing: TextRange.empty);

  /// Shows [text] as composed, in place of what was composed before.
  void compose(String text) {
    final start = _replaced.start;
    _replace(
      _replaced,
      text,
      composing: TextRange(start: start, end: start + text.length),
    );
  }

  /// Android reports this without any deltas.
  void finishComposing() {
    _composing = TextRange.empty;
    _send(const []);
  }

  void delete() {
    final end = _line.length;
    _replace(
      TextRange(start: end - 1, end: end),
      '',
      composing: TextRange.empty,
    );
  }

  TextRange get _replaced =>
      _composing.isValid ? _composing : TextRange.collapsed(_line.length);

  void _replace(TextRange range, String text, {required TextRange composing}) {
    final before = _line;
    _line = before.replaceRange(range.start, range.end, text);
    _composing = composing;
    _send([
      {
        'oldText': before,
        'deltaText': text,
        'deltaStart': range.start,
        'deltaEnd': range.end,
        'selectionBase': _line.length,
        'selectionExtent': _line.length,
        'composingBase': composing.start,
        'composingExtent': composing.end,
      },
    ]);
  }

  void _send(List<Map<String, Object>> deltas) {
    _tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.textInput.name,
      SystemChannels.textInput.codec.encodeMethodCall(
        MethodCall('TextInputClient.updateEditingStateWithDeltas', [
          // Accepted for whichever client is connected, in debug builds only.
          -1,
          {'deltas': deltas},
        ]),
      ),
      null,
    );
    if (receivesResets && !_composing.isValid) receiveReset();
  }
}
