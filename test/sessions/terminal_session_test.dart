import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/core/storage/tables.dart';
import 'package:shelltakt/features/keyboard/domain/toolbar_key.dart';
import 'package:shelltakt/features/sessions/application/terminal_session.dart';
import 'package:shelltakt/features/ssh/domain/connection_failure.dart';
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
      await session.disconnect();
      connector.gate!.complete();
      await attempt;
      expect(connector.last.isClosed, isTrue);
      expect(session.isConnected, isFalse);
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
