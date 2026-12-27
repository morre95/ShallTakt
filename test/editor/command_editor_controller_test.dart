import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/editor/application/command_editor_controller.dart';

void main() {
  late CommandEditorController editor;

  setUp(() => editor = CommandEditorController());
  tearDown(() => editor.dispose());

  void type(String text, {int? cursor}) {
    editor.replaceAll(text);
    if (cursor != null) {
      editor.text.selection = TextSelection.collapsed(offset: cursor);
    }
  }

  int cursor() => editor.text.selection.extentOffset;

  test('inserts at the cursor and moves past the text', () {
    type('ls /tmp', cursor: 2);
    editor.insert(' -l');
    expect(editor.text.text, 'ls -l /tmp');
    expect(cursor(), 5);
  });

  test('replaces the selection', () {
    type('ls /tmp');
    editor.text.selection = const TextSelection(baseOffset: 3, extentOffset: 7);
    editor.insert('/var');
    expect(editor.text.text, 'ls /var');
  });

  test('treats an emoji as one step', () {
    type('a👩‍💻b', cursor: 1);
    editor.moveHorizontally(forward: true);
    editor.insert('|');
    expect(editor.text.text, 'a👩‍💻|b');
  });

  test('moves between lines and keeps the column', () {
    type('first\nab\nthird', cursor: 4);
    expect(editor.moveVertically(down: true), isTrue);
    expect(cursor(), 8, reason: 'the end of the shorter line');
    expect(editor.moveVertically(down: true), isTrue);
    expect(cursor(), 11);
    expect(editor.moveVertically(down: true), isFalse);
  });

  test('moves to the edges of the current line', () {
    type('one\ntwo', cursor: 5);
    editor.moveToLineEdge(end: true);
    expect(cursor(), 7);
    editor.moveToLineEdge(end: false);
    expect(cursor(), 4);
  });

  test('deletes the character after the cursor', () {
    type('abc', cursor: 1);
    editor.deleteForward();
    expect(editor.text.text, 'ac');
  });

  test('cuts the selection', () {
    type('ls /tmp');
    editor.text.selection = const TextSelection(baseOffset: 2, extentOffset: 7);
    expect(editor.cutSelection(), ' /tmp');
    expect(editor.text.text, 'ls');
  });

  group('browseHistory', () {
    const commands = ['newest', 'older'];

    test('gives the own draft back at the end', () {
      type('unfinished');
      editor.browseHistory(commands, older: true);
      expect(editor.text.text, 'newest');
      editor.browseHistory(commands, older: true);
      expect(editor.text.text, 'older');
      editor.browseHistory(commands, older: true);
      expect(editor.text.text, 'older');
      editor
        ..browseHistory(commands, older: false)
        ..browseHistory(commands, older: false);
      expect(editor.text.text, 'unfinished');
    });

    test('starts over after the text was edited', () {
      editor.browseHistory(commands, older: true);
      editor.insert('!');
      editor.browseHistory(commands, older: true);
      expect(editor.text.text, 'newest');
      editor.browseHistory(commands, older: false);
      expect(editor.text.text, 'newest!');
    });
  });

  test('resizing stays within the limits', () {
    editor.resizeBy(-1000, maxHeight: 300);
    expect(editor.expandedHeight, CommandEditorController.minExpandedHeight);
    editor.resizeBy(1000, maxHeight: 300);
    expect(editor.expandedHeight, 300);
  });
}
