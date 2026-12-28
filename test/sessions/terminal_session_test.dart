import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/core/storage/app_database.dart';
import 'package:shelltakt/core/storage/tables.dart';
import 'package:shelltakt/features/editor/application/draft_completer.dart';
import 'package:shelltakt/features/keyboard/domain/toolbar_key.dart';
import 'package:shelltakt/features/sessions/application/terminal_session.dart';
import 'package:shelltakt/features/ssh/domain/connection_failure.dart';
import 'package:shelltakt/features/ssh/domain/remote_files.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';

import '../support/builders.dart';
import '../support/fakes.dart';

void main() {
  late FakeConnector connector;

  setUp(() => connector = FakeConnector());

  Future<TerminalSession> connected({
    bool isPrivate = false,
    void Function(TerminalSession session, String command)? onCommand,
  }) async {
    final session = buildSession(
      connector,
      isPrivate: isPrivate,
      onCommand: onCommand,
    );
    addTearDown(session.dispose);
    await session.connect();
    return session;
  }

  /// Output is delivered in a later turn of the event loop.
  Future<void> receive(String text) async {
    connector.last.emit(text);
    await pumpEventQueue();
  }

  group('connecting', () {
    test('passes through every state', () async {
      final session = buildSession(connector);
      addTearDown(session.dispose);
      final states = <SessionStatus>{};
      session.addListener(() => states.add(session.status));
      await session.connect();
      expect(states, [
        SessionStatus.connecting,
        SessionStatus.verifyingHost,
        SessionStatus.authenticating,
        SessionStatus.connected,
      ]);
    });

    test('reports why it failed', () async {
      connector = FakeConnector([const ConnectionFailure(FailureKind.refused)]);
      final session = await connected();
      expect(session.status, SessionStatus.failed);
      expect(session.failure?.kind, FailureKind.refused);
    });

    test('closes a shell that opens after the user cancelled', () async {
      connector.gate = Completer();
      final session = buildSession(connector);
      addTearDown(session.dispose);
      final attempt = session.connect();
      await pumpEventQueue();
      await session.disconnect();
      connector.gate!.complete();
      await attempt;
      expect(connector.last.isClosed, isTrue);
      expect(session.isConnected, isFalse);
    });

    test('does not let a cancelled attempt disturb the next one', () async {
      connector = FakeConnector([
        FakeTransport(),
        const ConnectionFailure(FailureKind.refused),
      ]);
      final slow = connector.gate = Completer();
      final session = buildSession(connector);
      addTearDown(session.dispose);
      final first = session.connect();
      await pumpEventQueue();
      await session.disconnect();
      connector.gate = null;
      await session.connect();
      slow.complete();
      await first;
      expect(session.isConnected, isTrue);
      expect(session.failure, isNull);
      expect(connector.requests, hasLength(2));
    });
  });

  group('a connection that was edited', () {
    late ConnectionProfile saved;
    const refused = ConnectionFailure(FailureKind.refused);

    setUp(() => saved = buildProfile());

    TerminalSession build({ReconnectPolicy? reconnect}) => buildSession(
      connector,
      findSavedProfile: () async => saved,
      reconnect: reconnect ?? (isEnabled: false, attempts: 0),
    );

    test('is used when the user connects again', () async {
      connector = FakeConnector([refused]);
      final session = build();
      addTearDown(session.dispose);
      await session.connect();
      saved = buildProfile(name: 'Nya servern', host: 'new.example.org');
      await session.connect();
      expect(connector.requests.last.profile.host, 'new.example.org');
      expect(session.profile.host, 'new.example.org');
      expect(session.label, 'Nya servern');
    });

    test('never gets the password of the old address', () async {
      connector = FakeConnector([refused, refused]);
      final session = build();
      addTearDown(session.dispose);
      await session.connect();
      connector.requests.last.secrets.password = 'made up';

      saved = buildProfile(name: 'Only another name');
      await session.connect();
      expect(connector.requests.last.secrets.password, 'made up');

      saved = buildProfile(host: 'new.example.org');
      await session.connect();
      expect(connector.requests.last.secrets.password, isNull);
    });

    test('is left alone when the session reconnects by itself', () {
      fakeAsync((async) {
        final session = build(reconnect: (isEnabled: true, attempts: 3));
        unawaited(session.connect());
        async.flushMicrotasks();
        saved = buildProfile(host: 'new.example.org');
        connector.last.end(ShellEnd.lost);
        async.elapse(const Duration(seconds: 2));
        expect(session.isConnected, isTrue);
        expect(connector.requests, hasLength(2));
        expect(connector.requests.last.profile.host, 'home.example.org');
        session.dispose();
      });
    });

    test('that was deleted keeps working in an open session', () async {
      connector = FakeConnector([refused]);
      final session = buildSession(
        connector,
        findSavedProfile: () async => null,
      );
      addTearDown(session.dispose);
      await session.connect();
      await session.connect();
      expect(session.isConnected, isTrue);
      expect(connector.requests.last.profile.host, 'home.example.org');
    });

    test('is not connected to after the user cancelled', () async {
      final reading = Completer<ConnectionProfile?>();
      final session = buildSession(
        connector,
        findSavedProfile: () => reading.future,
      );
      addTearDown(session.dispose);
      final attempt = session.connect();
      await session.disconnect();
      reading.complete(saved);
      await attempt;
      expect(connector.requests, isEmpty);
      expect(session.status, SessionStatus.failed);
    });
  });

  group('output', () {
    test('joins a character that was split between packets', () async {
      final session = await connected();
      final bytes = utf8.encode('å🎉');
      for (final byte in bytes) {
        connector.last.emitBytes([byte]);
      }
      await pumpEventQueue();
      expect(session.lastLine, 'å🎉');
    });

    test('survives bytes that are not UTF-8', () async {
      final session = await connected();
      connector.last.emitBytes([0xff, 0x41]);
      await pumpEventQueue();
      expect(session.lastLine, endsWith('A'));
    });

    test('notices a password prompt', () async {
      final session = await connected();
      await receive('[sudo] password for alex: ');
      expect(session.isAtPasswordPrompt, isTrue);
    });

    test('notices a full-screen program', () async {
      final session = await connected();
      var notifications = 0;
      session.addListener(() => notifications++);
      await receive('\x1b[?1049h');
      expect(session.isFullScreenProgram, isTrue);
      expect(notifications, 1);
    });

    test('goes on after a color that is cut short', () async {
      final session = await connected();
      await receive('\x1b[38mstill here');
      expect(session.lastLine, 'still here');
    });

    test('never lets the server change the size', () async {
      final session = await connected();
      final width = session.terminal.viewWidth;
      await receive('\x1b[8;5;500t');
      expect(session.terminal.viewWidth, width);
    });

    test('never answers clipboard or title sequences', () async {
      await connected();
      connector.last.clearSent();
      await receive('\x1b]52;c;?\x07\x1b]0;title\x07\x1b]52;c;c2VjcmV0\x07');
      expect(connector.last.sent, isEmpty);
    });
  });

  group('running the draft', () {
    test('sends it to the open shell and empties the editor', () async {
      final session = await connected();
      session.editor.replaceAll('ls -lah');
      expect(session.runDraft(), isTrue);
      expect(connector.last.sent, 'ls -lah\r');
      expect(session.editor.text.text, isEmpty);
      expect(connector.requests, hasLength(1), reason: 'no new shell');
    });

    test('keeps the draft when there is no connection', () async {
      connector = FakeConnector([const ConnectionFailure(FailureKind.refused)]);
      final session = await connected();
      session.editor.replaceAll('ls');
      expect(session.runDraft(), isFalse);
      expect(session.editor.text.text, 'ls');
    });

    test('uses bracketed paste when the shell has turned it on', () async {
      final session = await connected();
      await receive('\x1b[?2004h');
      session.editor.replaceAll('a\nb');
      session.runDraft();
      expect(connector.last.sent, '\x1b[200~a\nb\x1b[201~\r');
    });
  });

  group('history', () {
    test('records what was run', () async {
      final commands = <String>[];
      final session = await connected(onCommand: (_, c) => commands.add(c));
      session.editor.replaceAll('uptime');
      session.runDraft();
      expect(commands, ['uptime']);
    });

    test('never records an answer to a password prompt', () async {
      final commands = <String>[];
      final session = await connected(onCommand: (_, c) => commands.add(c));
      await receive('Password: ');
      session.editor.replaceAll('hunter2');
      session.runDraft();
      expect(commands, isEmpty);
    });

    for (final columns in [40, 200]) {
      for (final prompt in [
        "Enter passphrase for key '/home/alex/.ssh/id_ed25519': ",
        "Password for 'https://alex@example.org': ",
        '[sudo] password for administrator@corp.example.org: ',
      ]) {
        test(
          'never records an answer to "$prompt" at $columns columns',
          () async {
            final commands = <String>[];
            final session = await connected(
              onCommand: (_, c) => commands.add(c),
            );
            session.terminal.resize(columns, 24);
            await receive('Welcome\r\n$prompt');
            session.editor.replaceAll('hunter2');
            expect(session.runDraft(), isTrue);
            expect(commands, isEmpty);
          },
        );
      }
    }

    test('still knows the prompt after the terminal became wider', () async {
      final commands = <String>[];
      final session = await connected(onCommand: (_, c) => commands.add(c));
      session.terminal.resize(40, 24);
      await receive('[sudo] password for administrator@example.org: ');
      session.terminal.resize(100, 24);
      session.editor.replaceAll('hunter2');
      session.runDraft();
      expect(commands, isEmpty);
    });

    test(
      'records commands after a password prompt has been answered',
      () async {
        final commands = <String>[];
        final session = await connected(onCommand: (_, c) => commands.add(c));
        await receive('Password: \r\nalex@home:~\$ ');
        session.editor.replaceAll('uptime');
        session.runDraft();
        expect(commands, ['uptime']);
      },
    );

    test('never records anything in a private session', () async {
      final commands = <String>[];
      final session = await connected(
        isPrivate: true,
        onCommand: (_, c) => commands.add(c),
      );
      session.editor.replaceAll('uptime');
      session.runDraft();
      expect(commands, isEmpty);
    });

    test('never records what is typed in direct mode', () async {
      final commands = <String>[];
      final session = await connected(onCommand: (_, c) => commands.add(c));
      session
        ..typeText('uptime')
        ..pressSpecial(SpecialKey.enter);
      expect(commands, isEmpty);
    });
  });

  group('direct mode', () {
    test('applies an armed Ctrl to one character', () async {
      final session = await connected();
      session.keyboard.toggle(KeyModifier.ctrl);
      session
        ..typeText('c')
        ..typeText('c');
      expect(connector.last.sent, '\x03c');
    });

    test('sends Swedish characters', () async {
      final session = await connected();
      session.typeText('åäö');
      expect(connector.last.sent, 'åäö');
    });

    test('sends application arrows when the program asked for them', () async {
      final session = await connected();
      await receive('\x1b[?1h');
      session.pressSpecial(SpecialKey.arrowUp);
      expect(connector.last.sent, '\x1bOA');
    });
  });

  test('switching mode keeps the draft', () async {
    final session = await connected();
    session.editor.replaceAll('half a comm');
    session
      ..mode = InputMode.direct
      ..mode = InputMode.editor;
    expect(session.editor.text.text, 'half a comm');
  });

  group('losing the connection', () {
    test('does not reconnect after a normal exit', () async {
      final session = buildSession(
        connector,
        reconnect: (isEnabled: true, attempts: 3),
      );
      addTearDown(session.dispose);
      await session.connect();
      connector.last.end(ShellEnd.exited);
      await pumpEventQueue();
      expect(session.status, SessionStatus.disconnected);
      expect(connector.requests, hasLength(1));
    });

    test('reconnects without sending old commands again', () {
      fakeAsync((async) {
        final session = buildSession(
          connector,
          reconnect: (isEnabled: true, attempts: 3),
        );
        unawaited(session.connect());
        async.flushMicrotasks();
        session.editor.replaceAll('rm -r build');
        session.runDraft();
        session.editor.replaceAll('draft');
        connector.last.end(ShellEnd.lost);
        async.flushMicrotasks();
        expect(session.status, SessionStatus.reconnecting);

        async.elapse(const Duration(seconds: 2));
        expect(session.isConnected, isTrue);
        expect(connector.transports, hasLength(2));
        expect(connector.last.sent, isEmpty);
        expect(session.editor.text.text, 'draft');
        session.dispose();
      });
    });

    test('notices a program that has the screen again', () {
      fakeAsync((async) {
        final session = buildSession(
          connector,
          reconnect: (isEnabled: true, attempts: 3),
        );
        unawaited(session.connect());
        async.flushMicrotasks();
        connector.last.emit('\x1b[?1049h');
        connector.last.end(ShellEnd.lost);
        async.elapse(const Duration(seconds: 2));
        expect(session.isConnected, isTrue);

        var changes = 0;
        session.addListener(() => changes++);
        connector.last.emit('\x1b[?1049h');
        async.elapse(const Duration(seconds: 1));
        expect(session.isFullScreenProgram, isTrue);
        expect(changes, 1);
        session.dispose();
      });
    });

    test('gives up after the chosen number of attempts', () {
      fakeAsync((async) {
        const refused = ConnectionFailure(FailureKind.refused);
        connector = FakeConnector([FakeTransport(), refused, refused]);
        final session = buildSession(
          connector,
          reconnect: (isEnabled: true, attempts: 2),
        );
        unawaited(session.connect());
        async.flushMicrotasks();
        connector.last.end(ShellEnd.lost);
        async.elapse(const Duration(minutes: 1));
        expect(session.status, SessionStatus.disconnected);
        expect(session.failure?.kind, FailureKind.refused);
        expect(connector.requests, hasLength(3));
        session.dispose();
      });
    });

    test('does not repeat an attempt the user has to act on', () {
      fakeAsync((async) {
        connector = FakeConnector([
          FakeTransport(),
          const ConnectionFailure(FailureKind.hostKeyRejected),
        ]);
        final session = buildSession(
          connector,
          reconnect: (isEnabled: true, attempts: 5),
        );
        unawaited(session.connect());
        async.flushMicrotasks();
        connector.last.end(ShellEnd.lost);
        async.elapse(const Duration(minutes: 1));
        expect(connector.requests, hasLength(2));
        session.dispose();
      });
    });

    test('leaves the modes of a program that was cut off', () async {
      final session = await connected();
      await receive('\x1b[?1049h\x1b[?1000h');
      connector.last.end(ShellEnd.exited);
      await pumpEventQueue();
      expect(session.isFullScreenProgram, isFalse);
      expect(session.wantsScrollEvents, isFalse);
    });
  });

  group('changing network', () {
    const keepTrying = (isEnabled: true, attempts: 2);
    const refused = ConnectionFailure(FailureKind.refused);

    /// Runs [body] with a session that is connected.
    void withSession(
      void Function(FakeAsync async, TerminalSession session) body, {
      ReconnectPolicy reconnect = keepTrying,
      List<ConnectionFailure> failures = const [],
    }) => fakeAsync((async) {
      connector = FakeConnector([FakeTransport(), ...failures]);
      final session = buildSession(connector, reconnect: reconnect);
      unawaited(session.connect());
      async.flushMicrotasks();
      body(async, session);
      session.dispose();
    });

    test('checks at once that the connection still works', () {
      withSession((async, session) {
        session.onNetworkChanged(isAvailable: false);
        expect(connector.last.aliveChecks, 0);
        session.onNetworkChanged(isAvailable: true);
        expect(connector.last.aliveChecks, 1);
        expect(session.isConnected, isTrue);
      });
    });

    test('waits for a network without using up attempts', () {
      withSession(failures: List.filled(120, refused), (async, session) {
        session.onNetworkChanged(isAvailable: false);
        connector.last.end(ShellEnd.lost);
        async.elapse(const Duration(hours: 1));
        expect(session.isWaitingForNetwork, isTrue);
        expect(connector.requests, hasLength(121));

        session.onNetworkChanged(isAvailable: true);
        async.flushMicrotasks();
        expect(session.isConnected, isTrue);
        expect(connector.last.sent, isEmpty);
      });
    });

    test('reaches a computer that needs no network', () {
      // On the phone's own hotspot, or at the other end of a cable.
      withSession((async, session) {
        session.onNetworkChanged(isAvailable: false);
        connector.last.end(ShellEnd.lost);
        async.elapse(const Duration(minutes: 1));
        expect(session.isConnected, isTrue);
      });
    });

    test('tries again after it had given up', () {
      withSession(failures: const [refused, refused], (async, session) {
        connector.last.end(ShellEnd.lost);
        async.elapse(const Duration(minutes: 1));
        expect(session.status, SessionStatus.disconnected);

        session.onNetworkChanged(isAvailable: true);
        async.elapse(const Duration(seconds: 2));
        expect(session.isConnected, isTrue);
      });
    });

    test('leaves a session alone that the user disconnected', () {
      withSession((async, session) {
        unawaited(session.disconnect());
        async.flushMicrotasks();
        session.onNetworkChanged(isAvailable: true);
        async.elapse(const Duration(minutes: 1));
        expect(session.status, SessionStatus.disconnected);
        expect(connector.requests, hasLength(1));
      });
    });

    test('can be cancelled while it waits', () {
      withSession((async, session) {
        session.onNetworkChanged(isAvailable: false);
        connector.last.end(ShellEnd.lost);
        async.flushMicrotasks();
        unawaited(session.disconnect());
        async.flushMicrotasks();
        session.onNetworkChanged(isAvailable: true);
        async.elapse(const Duration(minutes: 1));
        expect(session.status, SessionStatus.disconnected);
        expect(connector.requests, hasLength(1));
      });
    });

    test('does not reconnect when the user has turned that off', () {
      withSession(reconnect: (isEnabled: false, attempts: 5), (async, session) {
        connector.last.end(ShellEnd.lost);
        async.flushMicrotasks();
        session.onNetworkChanged(isAvailable: true);
        async.elapse(const Duration(minutes: 1));
        expect(connector.requests, hasLength(1));
      });
    });
  });

  group('a command that has not finished', () {
    void run(FakeAsync async, TerminalSession session, String command) {
      session.editor.replaceAll(command);
      session.runDraft();
      connector.last.emit('$command\r\n');
      async.flushMicrotasks();
    }

    void withPrompt(
      void Function(FakeAsync async, TerminalSession session) body,
    ) => fakeAsync((async) {
      final session = buildSession(connector);
      unawaited(session.connect());
      async.flushMicrotasks();
      connector.last.emit(r'alex@home:~$ ');
      async.flushMicrotasks();
      body(async, session);
      session.dispose();
    });

    test('is noticed after a while, and until the prompt is back', () {
      withPrompt((async, session) {
        run(async, session, 'make');
        expect(session.isBusy, isFalse);
        async.elapse(const Duration(seconds: 2));
        expect(session.isBusy, isTrue);

        connector.last.emit('done\r\nalex@home:~\$ ');
        async.flushMicrotasks();
        expect(session.isBusy, isFalse);
      });
    });

    test('never flickers for a quick command', () {
      withPrompt((async, session) {
        run(async, session, 'cd /tmp');
        connector.last.emit(r'alex@home:/tmp$ ');
        async.elapse(const Duration(seconds: 5));
        expect(session.isBusy, isFalse);
      });
    });

    test('is over when the prompt is back after a question', () {
      withPrompt((async, session) {
        run(async, session, 'apt upgrade');
        connector.last.emit('Continue? [Y/n] ');
        async.elapse(const Duration(seconds: 2));
        expect(session.isBusy, isTrue);

        run(async, session, 'y');
        connector.last.emit('done\r\nalex@home:~\$ ');
        async.elapse(const Duration(seconds: 2));
        expect(session.isBusy, isFalse);
      });
    });

    test('does not hold back what the user runs', () {
      withPrompt((async, session) {
        run(async, session, 'read name');
        async.elapse(const Duration(seconds: 2));
        connector.last.clearSent();
        session.editor.replaceAll('alex');
        expect(session.runDraft(), isTrue);
        expect(connector.last.sent, 'alex\r');
      });
    });
  });

  group('completing the draft', () {
    const prompt = '\x1b]7;file://home/home/demo\x07alex@home:~\$ ';

    Future<void> tab(TerminalSession session) =>
        session.completer.complete(() async => const []);

    test('sends nothing to the shell', () async {
      final session = await connected();
      session.editor.replaceAll('cat ~/no');
      await tab(session);
      expect(session.editor.text.text, 'cat ~/notes.txt ');
      expect(connector.last.sent, isEmpty);
    });

    test('follows the folder that the shell reports', () async {
      final session = await connected();
      await receive(prompt);
      session.editor.replaceAll('cat no');
      await tab(session);
      expect(session.editor.text.text, 'cat notes.txt ');

      // Nobody knows where the shell is until it says so again.
      session.runDraft();
      session.editor.replaceAll('cat no');
      await tab(session);
      expect(session.completer.state, isA<CompletionNeedsFolder>());
      await receive(prompt);
      await tab(session);
      expect(session.editor.text.text, 'cat notes.txt ');
    });

    test('forgets the folder of an earlier shell', () async {
      final session = await connected();
      await receive(prompt);
      connector.last.end(ShellEnd.exited);
      await pumpEventQueue();
      await session.connect();
      session.editor.replaceAll('cat no');
      await tab(session);
      expect(session.completer.state, isA<CompletionNeedsFolder>());
    });

    test('says so when there is no connection', () async {
      final session = await connected();
      connector.last.end(ShellEnd.exited);
      await pumpEventQueue();
      session.editor.replaceAll('cat ~/no');
      await tab(session);
      expect(
        session.completer.state,
        isA<CompletionFailed>().having(
          (state) => state.error,
          'error',
          FilesError.disconnected,
        ),
      );
    });

    test('is over when the mode changes', () async {
      final session = await connected();
      session.editor.replaceAll('ls ~/x');
      await tab(session);
      expect(session.completer.state, isNotNull);
      session.mode = InputMode.direct;
      expect(session.completer.state, isNull);
    });
  });

  test('Tab in direct mode always goes to the shell', () async {
    final session = await connected();
    session
      ..mode = InputMode.direct
      ..typeText('cat no')
      ..pressSpecial(SpecialKey.tab)
      ..pressSpecial(SpecialKey.tab, shift: true);
    expect(connector.last.sent, 'cat no\t\x1b[Z');
    expect(session.completer.state, isNull);
  });

  test('text can be selected after the terminal was cleared', () async {
    final session = await connected();
    await receive('line\r\n' * 100);
    session.clearBuffer();
    await receive('\x1b[H\x1b[2Jprompt');
    expect(session.terminal.buffer.createAnchor(0, 0).y, 0);
  });

  test('tells the server about the final size only', () {
    fakeAsync((async) {
      final session = buildSession(connector);
      unawaited(session.connect());
      async.flushMicrotasks();
      connector.last.sizes.clear();
      for (var rows = 30; rows > 15; rows--) {
        session.terminal.resize(50, rows);
        async.elapse(const Duration(milliseconds: 16));
      }
      async.elapse(const Duration(milliseconds: 200));
      expect(connector.last.sizes, [(50, 16)]);
      session.dispose();
    });
  });
}
