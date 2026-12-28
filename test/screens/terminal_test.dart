import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/app/router.dart';
import 'package:shelltakt/core/navigation/routes.dart';
import 'package:shelltakt/core/storage/app_database.dart';
import 'package:shelltakt/core/storage/tables.dart';
import 'package:shelltakt/features/connections/domain/connection_profile_x.dart';
import 'package:shelltakt/features/demo/demo_files.dart';
import 'package:shelltakt/features/editor/presentation/completion_bar.dart';
import 'package:shelltakt/features/editor/presentation/editor_field.dart';
import 'package:shelltakt/features/keyboard/presentation/terminal_key.dart';
import 'package:shelltakt/features/settings/domain/app_settings.dart';
import 'package:shelltakt/features/ssh/domain/connection_failure.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';
import 'package:shelltakt/features/terminal/presentation/terminal_viewport.dart';

import '../support/app.dart';
import '../support/builders.dart';
import '../support/fakes.dart';
import '../support/system_keyboard.dart';

void main() {
  late FakeConnector connector;

  setUp(() => connector = FakeConnector());

  Future<TestApp> openTerminal(
    WidgetTester tester, {
    AppSettings settings = const AppSettings(),
    ConnectionProfile? profile,
  }) async {
    final app = await TestApp.start(
      tester,
      connector: connector,
      settings: settings,
      connections: [profile ?? buildProfile()],
    );
    await app.tapText('Hemservern');
    return app;
  }

  Finder key(String label) => find.widgetWithText(TerminalKey, label);
  Finder editor() => find.descendant(
    of: find.byType(EditorField),
    matching: find.byType(EditableText),
  );

  Future<void> pressTab(TestApp app) async {
    await app.tap(key('Tab'));
    await app.settleReads();
  }

  Future<void> receive(TestApp app, String text) async {
    connector.last.emit(text);
    await app.settle();
  }

  group('a screen reader', () {
    SemanticsNode nodeOf(WidgetTester tester, Pattern label) =>
        tester.getSemantics(find.bySemanticsLabel(label));

    Iterable<String> announcements(WidgetTester tester) => tester
        .widgetList<Semantics>(find.byType(Semantics))
        .where((widget) => widget.properties.liveRegion ?? false)
        .map((widget) => widget.properties.label ?? '')
        .where((label) => label.isNotEmpty);

    testWidgets('finds every line at its place', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = await openTerminal(tester);
      await receive(app, 'first\r\n\r\nthird\r\n${'long ' * 30}end');
      expect(nodeOf(tester, 'first').rect.height, greaterThan(0));
      final first = tester.getRect(find.bySemanticsLabel('first'));
      final third = tester.getRect(find.bySemanticsLabel('third'));
      expect(third.top, closeTo(first.top + 2 * first.height, 0.1));
      // One line, although it takes several rows.
      final long = tester.getRect(find.bySemanticsLabel('${'long ' * 30}end'));
      expect(long.height, greaterThan(2 * first.height));
      semantics.dispose();
    });

    testWidgets('can be turned on while the terminal is open', (tester) async {
      final app = await openTerminal(tester);
      await receive(app, 'already here');
      final semantics = tester.ensureSemantics();
      await app.settle();
      expect(find.bySemanticsLabel('already here'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('hears new output, also the same once more', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = await openTerminal(tester);
      connector.last.emit('/home/alex');
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pump(const Duration(milliseconds: 500));
      expect(announcements(tester), ['/home/alex']);
      await app.settle();
      expect(announcements(tester), isEmpty);
      connector.last.emit('\r\n/home/alex');
      await tester.pump(const Duration(milliseconds: 10));
      await tester.pump(const Duration(milliseconds: 500));
      expect(announcements(tester), ['/home/alex']);
      await app.settle();
      semantics.dispose();
    });

    testWidgets('can go through what has scrolled away', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = await openTerminal(tester);
      await receive(
        app,
        [for (var i = 0; i < 200; i++) 'line $i.'].join('\r\n'),
      );
      expect(find.bySemanticsLabel('line 199.'), findsOneWidget);
      final terminal = nodeOf(
        tester,
        RegExp('^${app.l10n.terminalLabel('Hemservern')}'),
      );
      expect(
        terminal.getSemanticsData().hasAction(SemanticsAction.scrollUp),
        isFalse,
      );
      tester.semantics.scrollDown(
        scrollable: find.semantics.byLabel(
          RegExp('^${app.l10n.terminalLabel('Hemservern')}'),
        ),
      );
      await app.settle();
      expect(find.bySemanticsLabel('line 199.'), findsNothing);
      semantics.dispose();
    });
  });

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

    for (final isFullscreen in [false, true]) {
      final place = isFullscreen ? 'the whole screen' : 'the small editor';
      testWidgets('undoes and redoes in $place', (tester) async {
        final app = await openTerminal(tester);
        await tester.enterText(editor(), 'one');
        await app.settle();
        if (isFullscreen) {
          app.container
              .read(routerProvider)
              .push(Routes.terminalEditor(app.session.id));
          await app.settle();
        }
        await tester.enterText(editor(), 'one two');
        await app.settle();
        await app.tapTooltip(app.l10n.actionUndo);
        expect(app.session.editor.text.text, 'one');
        await app.tapTooltip(app.l10n.actionRedo);
        expect(app.session.editor.text.text, 'one two');
      });
    }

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
      await tester.enterText(editor(), 'rm -r ~/we');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await app.settleReads();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await app.settle();
      expect(connector.last.sent, isEmpty);
      expect(app.session.editor.text.text, 'rm -r ~/webb/');
      final field = tester.widget<EditableText>(editor());
      expect(field.focusNode.hasFocus, isTrue);
    });

    testWidgets('the Tab key completes, and a suggestion can be tapped', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      await tester.enterText(editor(), 'cat ~/webb/');
      final height = tester.getSize(find.byType(TerminalViewport)).height;
      await pressTab(app);
      expect(find.text('css/'), findsOneWidget);
      // The shell must not be told about another size each time.
      expect(tester.getSize(find.byType(TerminalViewport)).height, height);

      await app.tapText('index.html');
      expect(app.session.editor.text.text, 'cat ~/webb/index.html ');
      expect(find.text('css/'), findsNothing);
      expect(connector.last.sent, isEmpty);
      final field = tester.widget<EditableText>(editor());
      expect(field.focusNode.hasFocus, isTrue);
    });

    testWidgets('a tab from the system keyboard completes too', (tester) async {
      final app = await openTerminal(tester);
      await tester.enterText(editor(), 'cat ~/no');
      await tester.enterText(editor(), 'cat ~/no\t');
      await app.settleReads();
      expect(app.session.editor.text.text, 'cat ~/notes.txt ');
    });

    testWidgets('Tab finds what has been run before', (tester) async {
      final app = await openTerminal(tester);
      await tester.enterText(editor(), 'systemctl status nginx');
      await app.settle();
      await app.tapText(app.l10n.editorRun);
      connector.last.clearSent();
      await tester.enterText(editor(), 'sys');
      await pressTab(app);
      expect(app.session.editor.text.text, 'systemctl status nginx');
      expect(connector.last.sent, isEmpty);
    });

    testWidgets('says why Tab found nothing until something is done', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      await tester.enterText(editor(), 'cat no');
      await pressTab(app);
      expect(find.text(app.l10n.editorFolderUnknown), findsOneWidget);
      await app.tap(find.byType(TerminalViewport));
      expect(find.text(app.l10n.editorFolderUnknown), findsNothing);
    });

    testWidgets('leaves the answer to a password prompt alone', (tester) async {
      final app = await openTerminal(tester);
      await receive(app, '[sudo] password for alex: ');
      var questions = 0;
      connector.last.files = () async {
        questions++;
        return DemoFiles();
      };
      await tester.enterText(editor(), 'x /home/demo/no');
      await pressTab(app);
      expect(app.session.editor.text.text, 'x /home/demo/no');
      expect(questions, 0);
    });

    testWidgets('Tab with Alt still goes to the shell', (tester) async {
      final app = await openTerminal(tester);
      await tester.enterText(editor(), 'cat ~/no');
      await app.tap(key('Alt'));
      await app.tap(key('Tab'));
      expect(connector.last.sent, '\x1b\t');
      expect(app.session.editor.text.text, 'cat ~/no');
    });

    group('with tabs in the draft', () {
      Future<TestApp> runTabs(WidgetTester tester, {String output = ''}) async {
        final app = await openTerminal(tester);
        await receive(app, output);
        app.session.editor.replaceAll('do\n\tls');
        await app.settle();
        await app.tapText(app.l10n.editorRunFull);
        return app;
      }

      testWidgets('asks when the shell could complete them', (tester) async {
        final app = await runTabs(tester);
        expect(find.text(app.l10n.editorTabsTitle), findsOneWidget);
        expect(connector.last.sent, isEmpty);
        await app.tapText(app.l10n.editorTabsReplace);
        expect(connector.last.sent, 'do\r    ls\r');
      });

      testWidgets('sends them as text when the user wants to', (tester) async {
        final app = await runTabs(tester);
        await app.tapText(app.l10n.editorTabsKeep);
        expect(connector.last.sent, 'do\r\x16\tls\r');
      });

      testWidgets('keeps the draft when the user backs out', (tester) async {
        final app = await runTabs(tester);
        app.sendBack();
        await app.settle();
        expect(connector.last.sent, isEmpty);
        expect(app.session.editor.text.text, 'do\n\tls');
      });

      testWidgets('does not ask with bracketed paste', (tester) async {
        final app = await runTabs(tester, output: '\x1b[?2004h');
        expect(find.text(app.l10n.editorTabsTitle), findsNothing);
        expect(connector.last.sent, '\x1b[200~do\n\tls\x1b[201~\r');
      });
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

    group('when a program has the screen', () {
      testWidgets('says so without taking room from it', (tester) async {
        final app = await openTerminal(tester);
        final before = tester.getSize(find.byType(TerminalViewport));
        await receive(app, '\x1b[?1049h');
        expect(find.byTooltip(app.l10n.editorAppRunning), findsOneWidget);
        expect(tester.getSize(find.byType(TerminalViewport)), before);
      });

      testWidgets('explains it on a tap, and the editor keeps focus', (
        tester,
      ) async {
        final app = await openTerminal(tester);
        await app.tap(editor());
        await receive(app, '\x1b[?1049h');
        expect(find.text(app.l10n.editorAppRunning), findsNothing);
        await app.tapTooltip(app.l10n.editorAppRunning);
        expect(find.text(app.l10n.editorAppRunning), findsOneWidget);
        expect(tester.testTextInput.isVisible, isTrue);
      });

      testWidgets('says nothing in direct mode', (tester) async {
        final app = await openTerminal(tester);
        await receive(app, '\x1b[?1049h');
        app.session.mode = InputMode.direct;
        await app.settle();
        expect(find.byTooltip(app.l10n.editorAppRunning), findsNothing);
      });
    });

    group('in the tmux that the app started', () {
      final profile = buildProfile().copyWith(useTmux: true);

      testWidgets('does not say that a program has the screen', (tester) async {
        final app = await openTerminal(tester, profile: profile);
        await receive(app, '\x1b[?1049h');
        expect(find.byTooltip(app.l10n.editorAppRunning), findsNothing);
      });

      testWidgets('warns about a password prompt', (tester) async {
        final app = await openTerminal(tester, profile: profile);
        await receive(app, '\x1b[?1049h[sudo] password for alex: ');
        expect(find.text(app.l10n.editorPasswordPrompt), findsOneWidget);
      });
    });

    for (final (direction, offset) in [
      ('up', const Offset(0, -120)),
      ('down', const Offset(0, 120)),
      ('left and a little down', const Offset(-200, 40)),
    ]) {
      testWidgets('a swipe $direction sends nothing to a program', (
        tester,
      ) async {
        final app = await openTerminal(tester);
        await receive(app, '\x1b[?1049h');
        await tester.drag(find.byType(TerminalViewport), offset);
        await app.settle();
        expect(connector.last.sent, isEmpty);
      });
    }

    testWidgets('a swipe scrolls a program that supports a mouse', (
      tester,
    ) async {
      final app = await openTerminal(tester);
      await receive(app, '\x1b[?1049h\x1b[?1000h\x1b[?1006h');
      await tester.drag(find.byType(TerminalViewport), const Offset(0, 120));
      await app.settle();
      expect(connector.last.sent, startsWith('\x1b[<64;'));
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
    Future<TestApp> openDirect(
      WidgetTester tester, {
      TerminalSettings terminal = const TerminalSettings(),
    }) async {
      const defaults = AppSettings();
      final app = await openTerminal(
        tester,
        settings: defaults.copyWith(
          terminal: terminal,
          keyboard: defaults.keyboard.copyWith(defaultMode: InputMode.direct),
        ),
      );
      await app.tap(find.byType(TerminalViewport));
      return app;
    }

    testWidgets('a swipe scrolls a program with the arrow keys', (
      tester,
    ) async {
      final app = await openDirect(tester);
      await receive(app, '\x1b[?1049h');
      connector.last.clearSent();
      await tester.drag(find.byType(TerminalViewport), const Offset(0, 120));
      await app.settle();
      expect(connector.last.sent, startsWith('\x1b[A'));
    });

    testWidgets('sends every key at once', (tester) async {
      await openDirect(tester);
      SystemKeyboard(tester)
        ..insert('l')
        ..insert('å');
      expect(connector.last.sent, 'lå');
    });

    testWidgets('sends each key once when they come fast', (tester) async {
      await openDirect(tester);
      SystemKeyboard(tester, receivesResets: false)
        ..insert('r')
        ..insert('m')
        ..delete()
        ..insert('\n');
      expect(connector.last.sent, 'rm\x7f\r');
    });

    testWidgets('sends backspace and Enter', (tester) async {
      await openDirect(tester);
      SystemKeyboard(tester)
        ..delete()
        ..insert('\n');
      expect(connector.last.sent, '\x7f\r');
    });

    testWidgets('always has something to delete', (tester) async {
      await openDirect(tester);
      final keyboard = SystemKeyboard(tester);
      for (var i = 0; i < 10; i++) {
        keyboard.delete();
      }
      expect(connector.last.sent, '\x7f' * 10);
    });

    testWidgets('waits for composed text', (tester) async {
      await openDirect(tester);
      final keyboard = SystemKeyboard(tester)..compose('に');
      expect(connector.last.sent, isEmpty);
      keyboard.insert('日');
      expect(connector.last.sent, '日');
    });

    testWidgets('sends a composed word when it is finished', (tester) async {
      await openDirect(tester);
      SystemKeyboard(tester)
        ..compose('l')
        ..compose('ls')
        ..finishComposing()
        ..insert(' ');
      expect(connector.last.sent, 'ls ');
    });

    testWidgets('keeps a composed letter that crosses a reset', (tester) async {
      await openDirect(tester);
      final keyboard = SystemKeyboard(tester, receivesResets: false)
        ..insert('a')
        ..compose('b');
      keyboard
        ..receiveReset()
        ..insert('c');
      expect(connector.last.sent, 'abc');
    });

    testWidgets('Tab goes to the shell from every keyboard', (tester) async {
      final app = await openDirect(tester);
      final keyboard = SystemKeyboard(tester);
      'cat ~/no'.split('').forEach(keyboard.insert);
      connector.last.clearSent();
      await app.tap(key('Tab'));
      expect(connector.last.sent, '\t');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(connector.last.sent, '\t\t');
      keyboard.insert('\t');
      expect(connector.last.sent, '\t\t\t');
      expect(app.session.completer.state, isNull);
      expect(app.session.editor.text.text, isEmpty);
      expect(find.byType(CompletionBar), findsNothing);
    });

    testWidgets('an armed Ctrl applies to the system keyboard', (tester) async {
      final app = await openDirect(tester);
      await app.tap(key('Ctrl'));
      SystemKeyboard(tester)
        ..insert('r')
        ..insert('r');
      expect(connector.last.sent, '\x12r');
    });

    testWidgets('never runs what the keyboard pastes', (tester) async {
      final app = await openDirect(tester);
      final keyboard = SystemKeyboard(tester)..insert('cd /tmp\nrm -r x\n');
      await app.settle();
      expect(connector.last.sent, isEmpty);
      expect(find.text(app.l10n.pasteReviewTitle), findsOneWidget);

      await app.tapText(app.l10n.actionCancel);
      expect(connector.last.sent, isEmpty);
      keyboard.insert('l');
      expect(connector.last.sent, 'l');
    });

    testWidgets('reviews a paste that replaces composed text', (tester) async {
      final app = await openDirect(tester);
      SystemKeyboard(tester)
        ..compose('l')
        ..insert('reboot\n');
      await app.settle();
      expect(connector.last.sent, isEmpty);
      expect(find.text(app.l10n.pasteReviewTitle), findsOneWidget);
    });

    testWidgets('sends one clean line from the keyboard', (tester) async {
      await openDirect(tester);
      SystemKeyboard(tester).insert('git status');
      expect(connector.last.sent, 'git status');
    });

    testWidgets('shows every line when the user wants to', (tester) async {
      const defaults = AppSettings();
      final app = await openDirect(
        tester,
        terminal: defaults.terminal.copyWith(pasteReview: PasteReview.always),
      );
      SystemKeyboard(tester).insert('git status');
      await app.settle();
      expect(connector.last.sent, isEmpty);
      expect(find.text(app.l10n.pasteReviewTitle), findsOneWidget);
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

  testWidgets('text that a full-screen program has scrolled can be copied', (
    tester,
  ) async {
    final clipboard = FakeClipboard(tester);
    final app = await openTerminal(tester);
    await receive(app, '\x1b[?1049h');
    final lastRow = app.session.terminal.viewHeight;
    await receive(app, '\x1b[2;1Hcat /etc/hosts\x1b[$lastRow;1H\nnext');
    final start = tester.getTopLeft(find.byType(TerminalViewport));
    await tester.longPressAt(start + const Offset(70, 10));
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
