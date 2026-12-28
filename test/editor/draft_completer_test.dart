import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/features/demo/demo_files.dart';
import 'package:shelltakt/features/editor/application/command_editor_controller.dart';
import 'package:shelltakt/features/editor/application/draft_completer.dart';
import 'package:shelltakt/features/ssh/domain/remote_files.dart';

void main() {
  late CommandEditorController editor;
  late DraftCompleter completer;
  late _Files files;
  late int openings;
  String? shellFolder;

  setUp(() {
    editor = CommandEditorController();
    files = _Files();
    openings = 0;
    shellFolder = null;
    completer = DraftCompleter(
      editor,
      openFiles: () async {
        openings++;
        return files;
      },
      shellFolder: () => shellFolder,
    );
  });
  tearDown(() {
    completer.dispose();
    editor.dispose();
  });

  Future<void> tab({List<String> history = const []}) =>
      completer.complete(() async => history);

  Future<void> tabIn(String draft, {List<String> history = const []}) {
    editor.replaceAll(draft);
    return tab(history: history);
  }

  List<String> offered() => [
    for (final suggestion
        in (completer.state! as CompletionOffered).suggestions)
      suggestion.label,
  ];

  test('completes from the root and from home', () async {
    await tabIn('cat /home/demo/no');
    expect(editor.text.text, 'cat /home/demo/notes.txt ');
    await tabIn('cat ~/no');
    expect(editor.text.text, 'cat ~/notes.txt ');
    expect(completer.state, isNull);
    expect(openings, 1);
  });

  test('completes from the folder of the shell when it is known', () async {
    await tabIn('cat index');
    expect(editor.text.text, 'cat index');
    expect(completer.state, isA<CompletionNeedsFolder>());
    shellFolder = '/home/demo/webb';
    await tab();
    expect(editor.text.text, 'cat index.html ');
  });

  test('goes on with every press', () async {
    await tabIn('ls ~/we');
    expect(editor.text.text, 'ls ~/webb/');
    await tab();
    expect(offered(), ['css/', 'index.html']);
    completer.accept((completer.state! as CompletionOffered).suggestions.first);
    expect(editor.text.text, 'ls ~/webb/css/');
    expect(completer.state, isNull);
  });

  test('indents at the start of a line', () async {
    await tab();
    expect(editor.text.text, '\t');
    await tabIn('do\n');
    expect(editor.text.text, 'do\n\t');
    expect(openings, 0);
  });

  test('keeps what is selected', () async {
    editor.replaceAll('cat ~/no');
    editor.selectAll();
    await tab();
    expect(editor.text.text, 'cat ~/notes.txt ');
  });

  test('offers earlier commands without asking the server', () async {
    await tabIn('git ch', history: ['git checkout a', 'git checkout b']);
    expect(editor.text.text, 'git checkout ');
    expect(offered(), ['git checkout a', 'git checkout b']);
    expect(openings, 0);
  });

  test('says when there is nothing', () async {
    await tabIn('cat ~/x');
    expect(completer.state, isA<CompletionNotFound>());
    await tabIn('cat /nowhere/x');
    expect(completer.state, isA<CompletionNotFound>());
  });

  test('says why the server gave no names', () async {
    files.failure = const FilesFailure(FilesError.denied);
    await tabIn('cat /root/x');
    expect(
      completer.state,
      isA<CompletionFailed>().having(
        (s) => s.error,
        'error',
        FilesError.denied,
      ),
    );
    // Earlier commands help all the same.
    await tabIn('cat /root/x', history: ['cat /root/xyz']);
    expect(editor.text.text, 'cat /root/xyz');
  });

  test('forgets the answer when the draft or the cursor changes', () async {
    for (final change in [
      () => editor.insert('x'),
      () => editor.moveHorizontally(forward: false),
      completer.dismiss,
      completer.onDisconnected,
    ]) {
      await tabIn('ls ~/webb/');
      expect(completer.state, isNotNull);
      change();
      expect(completer.state, isNull);
    }
  });

  test('a late answer changes nothing', () async {
    final gate = files.gate = Completer<void>();
    final completing = tabIn('cat ~/no');
    editor.insert('\n');
    gate.complete();
    await completing;
    expect(editor.text.text, 'cat ~/no\n');
    expect(completer.state, isNull);
  });

  test('a second press while waiting is the same press', () async {
    final gate = files.gate = Completer<void>();
    final presses = [tabIn('ls ~/we'), tab()];
    gate.complete();
    await Future.wait(presses);
    expect(editor.text.text, 'ls ~/webb/');
  });

  testWidgets('says that it waits, but not at once', (tester) async {
    final gate = files.gate = Completer<void>();
    final completing = tabIn('cat ~/no');
    await tester.pump(const Duration(milliseconds: 100));
    expect(completer.state, isNull);
    await tester.pump(const Duration(milliseconds: 300));
    expect(completer.state, isA<CompletionReading>());
    gate.complete();
    await completing;
    expect(completer.state, isNull);
  });

  test('opens the files again for a new connection', () async {
    await tabIn('cat ~/no');
    completer.onDisconnected();
    await pumpEventQueue();
    expect(files.isClosed, isTrue);
    await tabIn('cat ~/no');
    expect(openings, 2);
  });
}

class _Files extends DemoFiles {
  /// Holds every answer until it completes.
  Completer<void>? gate;
  FilesFailure? failure;
  bool isClosed = false;

  @override
  Future<RemoteFolder> list(String path) async {
    await gate?.future;
    if (failure case final failure?) throw failure;
    return super.list(path);
  }

  @override
  Future<void> close() async => isClosed = true;
}
