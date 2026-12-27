import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/core/storage/tables.dart';
import 'package:shelltakt/features/connections/domain/connection_profile_x.dart';
import 'package:shelltakt/features/editor/presentation/editor_field.dart';
import 'package:shelltakt/features/keyboard/presentation/terminal_key.dart';
import 'package:shelltakt/features/settings/domain/app_settings.dart';
import 'package:shelltakt/features/ssh/domain/connection_failure.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';
import 'package:shelltakt/features/terminal/presentation/terminal_viewport.dart';

import '../support/app.dart';
import '../support/builders.dart';
import '../support/fakes.dart';

void main() {
  late FakeConnector connector;

  setUp(() => connector = FakeConnector());

  Future<TestApp> openTerminal(
    WidgetTester tester, {
    AppSettings settings = const AppSettings(),
  }) async {
    final app = await TestApp.start(
      tester,
      connector: connector,
      settings: settings,
      connections: [buildProfile()],
    );
    await app.tapText('Hemservern');
    return app;
  }

  Finder key(String label) => find.widgetWithText(TerminalKey, label);
  Finder editor() => find.descendant(
    of: find.byType(EditorField),
    matching: find.byType(EditableText),
  );

  Future<void> receive(TestApp app, String text) async {
    connector.last.emit(text);
    await app.settle();
  }

  group('editor mode', () {
    testWidgets('sends the draft only when Run is pressed', (tester) async {
      final app = await openTerminal(tester);
      await tester.enterText(editor(), 'uptime');
      await app.settle();
      expect(connector.last.sent, isEmpty);
      await app.tapText(app.l10n.editorRun);
      expect(connector.last.sent, 'uptime\r');
      expect(app.session.editor.text.text, isEmpty);
    });

    testWidgets('a new line does not run anything', (tester) async {
      final app = await openTerminal(tester);
      await tester.enterText(editor(), 'cd /tmp\nls');
      await app.settle();
      expect(connector.last.sent, isEmpty);
      expect(app.session.editor.lineCount, 2);
    });

    testWidgets('Enter runs when the user has chosen that', (tester) async {
      const defaults = AppSettings();
      final app = await openTerminal(
        tester,
        settings: defaults.copyWith(
          keyboard: defaults.keyboard.copyWith(enterRuns: true),
        ),
      );
      await tester.enterText(editor(), 'uptime');
      await tester.enterText(editor(), 'uptime\n');
      await app.settle();
      expect(connector.last.sent, 'uptime\r');
    });

    testWidgets('a pasted line break never runs', (tester) async {
      const defaults = AppSettings();
      final clipboard = FakeClipboard(tester)..text = 'reboot\n';
      final app = await openTerminal(
        tester,
        settings: defaults.copyWith(
          keyboard: defaults.keyboard.copyWith(enterRuns: true),
        ),
      );
      await app.tapTooltip(app.l10n.actionPaste);
      expect(app.session.editor.text.text, clipboard.text);
      expect(connector.last.sent, isEmpty);
    });

    testWidgets('a hardware Tab then Enter runs nothing', (tester) async {
      final app = await openTerminal(tester);
      await tester.enterText(editor(), 'rm -r /srv/da');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await app.settle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await app.settle();
      expect(connector.last.sent, isEmpty);
      expect(app.session.editor.text.text, 'rm -r /srv/da\t');
    });

    testWidgets('Shift and Tab leaves the editor, not the mode', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      await tester.enterText(editor(), 'ls');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await app.settle();
      final field = tester.widget<EditableText>(editor());
      expect(field.focusNode.hasFocus, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      expect(connector.last.sent, isEmpty);
      expect(app.session.editor.text.text, 'ls');
    });

    testWidgets('symbol keys write in the draft', (tester) async {
      final app = await openTerminal(tester);
      await tester.enterText(editor(), 'ls ');
      await app.tap(key('/'));
      expect(app.session.editor.text.text, 'ls /');
      expect(connector.last.sent, isEmpty);
    });

    testWidgets('Ctrl and a letter goes to the shell', (tester) async {
      final app = await openTerminal(tester);
      await tester.enterText(editor(), 'draft');
      await app.tap(key('Ctrl'));
      await app.tap(key('C'));
      expect(connector.last.sent, '\x03');
      expect(app.session.editor.text.text, 'draft');
    });

    testWidgets('Esc goes to the shell', (tester) async {
      final app = await openTerminal(tester);
      await app.tap(key('Esc'));
      expect(connector.last.sent, '\x1b');
    });

    testWidgets('warns about a password prompt', (tester) async {
      final app = await openTerminal(tester);
      await receive(app, '[sudo] password for alex: ');
      expect(find.text(app.l10n.editorPasswordPrompt), findsOneWidget);
    });

    testWidgets('warns when a program has the screen', (tester) async {
      final app = await openTerminal(tester);
      await receive(app, '\x1b[?1049h');
      expect(find.text(app.l10n.editorAppRunning), findsOneWidget);
    });

    testWidgets('grows to five lines and then scrolls', (tester) async {
      final app = await openTerminal(tester, settings: const AppSettings());
      double height() => tester.getSize(editor()).height;
      final one = height();
      await tester.enterText(editor(), List.filled(5, 'x').join('\n'));
      await app.settle();
      final five = height();
      await tester.enterText(editor(), List.filled(12, 'x').join('\n'));
      await app.settle();
      expect(five, greaterThan(one * 3));
      expect(height(), moreOrLessEquals(five, epsilon: 1));
    });
  });

  group('direct mode', () {
    Future<TestApp> openDirect(WidgetTester tester) async {
      const defaults = AppSettings();
      final app = await openTerminal(
        tester,
        settings: defaults.copyWith(
          keyboard: defaults.keyboard.copyWith(defaultMode: InputMode.direct),
        ),
      );
      await app.tap(find.byType(TerminalViewport));
      return app;
    }

    /// What the system keyboard reports after [text] was typed.
    void typeOnKeyboard(WidgetTester tester, String text) =>
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: '    $text',
            selection: TextSelection.collapsed(offset: 4 + text.length),
          ),
        );

    testWidgets('sends every key at once', (tester) async {
      await openDirect(tester);
      typeOnKeyboard(tester, 'l');
      typeOnKeyboard(tester, 'å');
      expect(connector.last.sent, 'lå');
    });

    testWidgets('sends backspace and Enter', (tester) async {
      await openDirect(tester);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '   ',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );
      typeOnKeyboard(tester, '\n');
      expect(connector.last.sent, '\x7f\r');
    });

    testWidgets('waits for composed text', (tester) async {
      await openDirect(tester);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '    に',
          selection: TextSelection.collapsed(offset: 5),
          composing: TextRange(start: 4, end: 5),
        ),
      );
      expect(connector.last.sent, isEmpty);
      typeOnKeyboard(tester, '日');
      expect(connector.last.sent, '日');
    });

    testWidgets('an armed Ctrl applies to the system keyboard', (tester) async {
      final app = await openDirect(tester);
      await app.tap(key('Ctrl'));
      typeOnKeyboard(tester, 'r');
      typeOnKeyboard(tester, 'r');
      expect(connector.last.sent, '\x12r');
    });

    testWidgets('a hardware keyboard works', (tester) async {
      await openDirect(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      expect(connector.last.sent, '\x04\x1b[A');
    });

    testWidgets('pastes one clean line at once', (tester) async {
      FakeClipboard(tester).text = 'git status';
      final app = await openDirect(tester);
      await app.tapTooltip(app.l10n.actionPaste);
      expect(connector.last.sent, 'git status');
    });

    testWidgets('shows several lines before they are sent', (tester) async {
      FakeClipboard(tester).text = 'cd /tmp\nrm -r x';
      final app = await openDirect(tester);
      await app.tapTooltip(app.l10n.actionPaste);
      expect(find.text(app.l10n.pasteReviewTitle), findsOneWidget);
      expect(connector.last.sent, isEmpty);

      await app.tapText(app.l10n.pasteReviewEdit);
      expect(app.session.mode, InputMode.editor);
      expect(app.session.editor.text.text, 'cd /tmp\nrm -r x');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(connector.last.sent, isEmpty);
    });

    testWidgets('sends several lines when the user insists', (tester) async {
      FakeClipboard(tester).text = 'a\nb';
      final app = await openDirect(tester);
      await app.tapTooltip(app.l10n.actionPaste);
      await app.tapText(app.l10n.pasteReviewAnyway);
      expect(connector.last.sent, 'a\rb');
    });
  });

  testWidgets('switching mode keeps the draft and the shell', (tester) async {
    final app = await openTerminal(tester);
    await tester.enterText(editor(), 'halvfärdig');
    await app.tap(find.byIcon(Icons.bolt_rounded));
    expect(app.session.mode, InputMode.direct);
    expect(editor(), findsNothing);
    await app.tap(find.byIcon(Icons.edit_rounded));
    expect(app.session.editor.text.text, 'halvfärdig');
    expect(connector.requests, hasLength(1));
  });

  testWidgets('a double tap selects a word that can be copied', (tester) async {
    final clipboard = FakeClipboard(tester);
    final app = await openTerminal(tester);
    await receive(app, 'cat /etc/hosts');
    final start = tester.getTopLeft(find.byType(TerminalViewport));
    final onPath = start + const Offset(70, 10);
    await tester.tapAt(onPath);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tapAt(onPath);
    await app.settle();
    await app.tapText(app.l10n.actionCopy);
    expect(clipboard.text, '/etc/hosts');
  });

  group('history', () {
    testWidgets('puts a command in the editor without running it', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      await tester.enterText(editor(), 'uptime');
      await app.settle();
      await app.tapText(app.l10n.editorRun);
      connector.last.clearSent();

      await app.tap(find.byIcon(Icons.history_rounded));
      await app.tapText('uptime');
      expect(app.session.editor.text.text, 'uptime');
      expect(connector.last.sent, isEmpty);
    });

    testWidgets('is not written to disk by default', (tester) async {
      final app = await openTerminal(tester);
      await tester.enterText(editor(), 'uptime');
      await app.settle();
      await app.tapText(app.l10n.editorRun);
      expect(await app.savedHistory(), isEmpty);
    });
  });

  group('leaving', () {
    testWidgets('back keeps the session connected', (tester) async {
      final app = await openTerminal(tester);
      app.sendBack();
      await app.settle();
      expect(find.byType(TerminalViewport), findsNothing);
      expect(app.session.isConnected, isTrue);
      expect(connector.last.isClosed, isFalse);
    });

    testWidgets('closing asks first', (tester) async {
      final app = await openTerminal(tester);
      await app.tapTooltip(app.l10n.actionMore);
      await app.tapText(app.l10n.terminalMenuCloseSession);
      expect(
        find.text(app.l10n.sessionCloseTitle('Hemservern')),
        findsOneWidget,
      );
      expect(connector.last.isClosed, isFalse);
      await app.tapText(app.l10n.sessionCloseConfirm);
      expect(connector.last.isClosed, isTrue);
      expect(find.byType(TerminalViewport), findsNothing);
    });
  });

  group('when the connection', () {
    testWidgets('fails, the reason is shown and can be retried', (
      tester,
    ) async {
      connector = FakeConnector([const ConnectionFailure(FailureKind.timeout)]);
      final app = await openTerminal(tester);
      expect(find.text(app.l10n.failureTitle), findsOneWidget);
      await app.tapText(app.l10n.actionRetry);
      expect(find.byType(TerminalViewport), findsOneWidget);
    });

    testWidgets('ends, the output stays and can be reconnected', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      await receive(app, 'last words');
      connector.last.end(ShellEnd.exited);
      await app.settle();
      expect(find.text(app.l10n.terminalEnded), findsOneWidget);
      expect(app.session.lastLine, 'last words');
      await app.tapText(app.l10n.terminalReconnect);
      expect(app.session.isConnected, isTrue);
    });

    testWidgets('is a demo, it says so', (tester) async {
      final app = await TestApp.start(tester);
      await app.openDemo();
      expect(app.session.profile.isDemo, isTrue);
      expect(find.text(app.l10n.demoName), findsOneWidget);
      expect(find.text(app.l10n.demoHost), findsOneWidget);
    });
  });
}
