// Runs against a real OpenSSH server. Started by tool/ssh_check.sh, which
// makes the server and the keys.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:dartssh2/dartssh2.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/core/storage/secure_store.dart';
import 'package:shelltakt/features/ssh/data/key_parser.dart';
import 'package:shelltakt/features/ssh/data/ssh_connector.dart';
import 'package:shelltakt/features/ssh/domain/connection_failure.dart';
import 'package:shelltakt/features/ssh/domain/host_key.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';

import 'support.dart';

final directory = fromScript('SSH_CHECK_DIR');
final serverPort = int.parse(fromScript('SSH_CHECK_PORT'));
final user = fromScript('SSH_CHECK_USER');

final hasTmux = Process.runSync('sh', ['-c', 'command -v tmux']).exitCode == 0;

/// The fingerprint according to OpenSSH.
String fingerprintOfFile(String name) =>
    (Process.runSync('ssh-keygen', ['-lf', '$directory/$name.pub']).stdout
            as String)
        .split(' ')[1];

/// Passes bytes on until [freeze] is called, like a network that has gone
/// away without telling anyone.
class FreezingProxy {
  FreezingProxy._(this._server);

  static Future<FreezingProxy> start() async {
    final proxy = FreezingProxy._(await ServerSocket.bind('127.0.0.1', 0));
    proxy._server.listen((client) async {
      final target = await Socket.connect('127.0.0.1', serverPort);
      void pass(Socket from, Socket to) {
        late final StreamSubscription<Uint8List> source;
        source = from.listen(
          (data) {
            if (proxy._isFrozen) return;
            switch (proxy.bytesPerSecond) {
              case null:
                to.add(data);
              case final speed:
                source.pause(_trickle(data, to, speed));
            }
          },
          onError: (_) {},
          onDone: to.destroy,
        );
      }

      pass(client, target);
      pass(target, client);
    });
    return proxy;
  }

  /// One read from a local socket can hold a megabyte. A slow network never
  /// delivers that much at once.
  static Future<void> _trickle(Uint8List data, Socket to, int speed) async {
    const pieceSize = 16 * 1024;
    for (var start = 0; start < data.length; start += pieceSize) {
      final piece = data.sublist(start, min(start + pieceSize, data.length));
      to.add(piece);
      await Future<void>.delayed(
        Duration(microseconds: piece.length * 1000000 ~/ speed),
      );
    }
  }

  final ServerSocket _server;
  bool _isFrozen = false;

  /// As fast as it goes when null.
  int? bytesPerSecond;

  int get port => _server.port;
  void freeze() => _isFrozen = true;
  Future<void> stop() => _server.close();
}

void main() {
  late SshHarness ssh;

  setUp(() => ssh = SshHarness());
  tearDown(() => ssh.close());

  Future<ShellTransport> connect(
    String keyName, {
    String? passphrase,
    int? toPort,
    int keepAliveSeconds = 0,
    bool useTmux = false,
    CancelSignal? cancel,
    void Function(ConnectionStage stage)? onStage,
    SocketOpener openSocket = SSHSocket.connect,
  }) => ssh.connect(
    port: toPort ?? serverPort,
    username: user,
    keyName: keyName,
    passphrase: passphrase,
    keepAliveSeconds: keepAliveSeconds,
    useTmux: useTmux,
    cancel: cancel,
    onStage: onStage,
    openSocket: openSocket,
  );

  group('signing in', () {
    for (final name in ['ed25519', 'rsa', 'rsa_pem', 'ecdsa']) {
      test('works with a key of type $name', () async {
        await Reader(await connect(name)).until(r'check$ ');
      });
    }

    test('works with a key that has a passphrase', () async {
      final shell = await connect('encrypted', passphrase: 'correct horse');
      await Reader(shell).until(r'check$ ');
    });

    test('leaves no key behind when its passphrase cannot be saved', () async {
      ssh.secureStore.refusesToWrite = 'passphrase.';
      await expectLater(
        connect('encrypted', passphrase: 'correct horse'),
        throwsA(isA<SecureStoreException>()),
      );
      expect(ssh.secureStore.values, isEmpty);
      expect(await ssh.keys.watchAll().first, isEmpty);
    });

    test('is refused for a key the server does not know', () {
      expect(connect('stranger'), failsWith(FailureKind.authentication));
    });

    test('passes the stages in order', () async {
      final stages = <ConnectionStage>[];
      await connect('ed25519', onStage: stages.add);
      expect(stages, ConnectionStage.values);
    });
  });

  group('the host key', () {
    test('has the fingerprint OpenSSH shows', () async {
      await connect('ed25519');
      final check = ssh.interactor.checks.single as UnknownHostKey;
      expect(check.current.fingerprint, fingerprintOfFile('host'));
      expect(check.current.type, 'ssh-ed25519');
    });

    test('stops the connection when the user says no', () async {
      ssh.interactor.trustsHost = false;
      final stages = <ConnectionStage>[];
      await expectLater(
        connect('ed25519', onStage: stages.add),
        failsWith(FailureKind.hostKeyRejected),
      );
      expect(stages, isNot(contains(ConnectionStage.authenticating)));
    });

    test('that has changed is stopped and shown as changed', () async {
      ssh.interactor.trustsHost = false;
      await ssh.hosts.trust(
        HostKey(
          host: '127.0.0.1',
          port: serverPort,
          type: 'ssh-ed25519',
          fingerprint: 'SHA256:old',
        ),
      );
      await expectLater(
        connect('ed25519'),
        failsWith(FailureKind.hostKeyRejected),
      );
      expect(ssh.interactor.checks.single, isA<ChangedHostKey>());
    });
  });

  group('the shell', () {
    test('has a terminal of the right type and size', () async {
      final shell = Reader(await connect('ed25519'));
      await shell.until(r'check$ ');
      expect(await shell.run('term', r'check$ '), contains('xterm-256color'));
      expect(await shell.run('size', r'check$ '), contains('19 71'));
    });

    test('is told about a new size', () async {
      final transport = await connect('ed25519');
      final shell = Reader(transport);
      await shell.until(r'check$ ');
      transport.resize(100, 40, 0, 0);
      expect(await shell.run('size', r'check$ '), contains('40 100'));
    });

    test('carries UTF-8 both ways', () async {
      final shell = Reader(await connect('ed25519'));
      await shell.until(r'check$ ');
      expect(
        await shell.run('echo räksmörgås 漢字 🎉', '\nräksmörgås 漢字 🎉'),
        isNotEmpty,
      );
    });

    test('delivers long output in full', () async {
      final shell = Reader(await connect('ed25519'));
      await shell.until(r'check$ ');
      final output = await shell.run('long', '\n5000\r\n');
      expect('\n'.allMatches(output).length, greaterThanOrEqualTo(5000));
    });

    test('ends normally with exit, whatever the status', () async {
      for (final (key, command) in [('ed25519', 'exit'), ('ecdsa', 'fail')]) {
        final transport = await connect(key);
        final shell = Reader(transport);
        await shell.until(r'check$ ');
        transport.write(utf8.encode('$command\r'));
        expect(await transport.done, ShellEnd.exited);
      }
    });
  });

  group('tmux', skip: hasTmux ? false : 'tmux is not installed', () {
    // tmux moves the cursor instead of writing the space after it.
    const prompt = r'check$';

    test('shows letters that the server has no setting for', () async {
      final shell = Reader(await connect('ed25519', useTmux: true));
      await shell.until(prompt);
      await shell.run('echo räksmörgås', 'räksmörgås');
    });

    test('is still there after the connection was lost', () async {
      final first = await connect('ed25519', useTmux: true);
      final shell = Reader(first);
      await shell.until(prompt);
      await shell.run('echo remembered', 'remembered');
      await first.close();
      final again = Reader(await connect('ecdsa', useTmux: true));
      await again.until('remembered');
    });
  });

  group('trouble', () {
    test('a dropped connection is reported as lost', () async {
      late SSHSocket socket;
      final transport = await connect(
        'ed25519',
        openSocket: (host, port, {timeout}) async =>
            socket = await SSHSocket.connect(host, port, timeout: timeout),
      );
      await Reader(transport).until(r'check$ ');
      socket.destroy();
      expect(await transport.done, ShellEnd.lost);
    });

    test('a network that went silent is noticed by keepalive', () async {
      final proxy = await FreezingProxy.start();
      addTearDown(proxy.stop);
      final transport = await connect(
        'ed25519',
        toPort: proxy.port,
        keepAliveSeconds: 1,
      );
      await Reader(transport).until(r'check$ ');
      await Future<void>.delayed(const Duration(milliseconds: 2500));
      proxy.freeze();
      expect(
        await transport.done.timeout(const Duration(seconds: 6)),
        ShellEnd.lost,
      );
    });

    test('a slow network that delivers a large file is not silent', () async {
      final file = File('$directory/large')
        ..writeAsBytesSync(Uint8List(4 << 20));
      addTearDown(file.deleteSync);
      final proxy = await FreezingProxy.start();
      addTearDown(proxy.stop);
      final transport = await connect(
        'ed25519',
        toPort: proxy.port,
        keepAliveSeconds: 1,
      );
      final files = await transport.openFiles();
      // The answer to a ping now waits behind seconds of data.
      proxy.bytesPerSecond = 700 * 1024;
      final parts = await files.read(file.path).toList();
      expect(parts.fold(0, (sum, part) => sum + part.length), 4 << 20);
    });

    test('a closed port is reported as refused', () async {
      final free = await ServerSocket.bind('127.0.0.1', 0);
      final closedPort = free.port;
      await free.close();
      await expectLater(
        connect('ed25519', toPort: closedPort),
        failsWith(FailureKind.refused),
      );
    });

    test('a server that never answers times out', () async {
      final silent = await ServerSocket.bind('127.0.0.1', 0);
      addTearDown(silent.close);
      silent.listen((_) {});
      await expectLater(
        connect('ed25519', toPort: silent.port),
        failsWith(FailureKind.timeout),
      );
    });

    test('the user can cancel while it connects', () async {
      final silent = await ServerSocket.bind('127.0.0.1', 0);
      addTearDown(silent.close);
      silent.listen((_) {});
      final cancel = CancelSignal();
      Timer(const Duration(milliseconds: 300), cancel.cancel);
      await expectLater(
        connect('ed25519', toPort: silent.port, cancel: cancel),
        failsWith(FailureKind.cancelled),
      );
    });
  });

  group('importing keys', () {
    for (final name in ['ed25519', 'rsa', 'rsa_pem', 'ecdsa']) {
      test('reads $name like OpenSSH does', () async {
        final key = await parsePrivateKey(readKey(name));
        expect(key.fingerprint, fingerprintOfFile(name));
        expect(readKey('$name.pub'), startsWith(key.publicKey));
        expect(key.isEncrypted, isFalse);
      });
    }

    test('asks for a passphrase and checks it', () async {
      final text = readKey('encrypted');
      Matcher needsPassphrase() => throwsA(
        isA<KeyImportException>().having(
          (e) => e.error,
          'error',
          KeyImportError.passphrase,
        ),
      );
      await expectLater(parsePrivateKey(text), needsPassphrase());
      await expectLater(
        parsePrivateKey(text, passphrase: 'wrong'),
        needsPassphrase(),
      );
      final key = await parsePrivateKey(text, passphrase: 'correct horse');
      expect(key.isEncrypted, isTrue);
    });

    test('says so when the public half was chosen', () {
      expect(
        parsePrivateKey(readKey('ed25519.pub')),
        throwsA(
          isA<KeyImportException>().having(
            (e) => e.error,
            'error',
            KeyImportError.publicKey,
          ),
        ),
      );
    });
  });
}
