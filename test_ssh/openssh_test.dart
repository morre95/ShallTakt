// Runs against a real OpenSSH server. Started by tool/ssh_check.sh, which
// makes the server and the keys.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dartssh2/dartssh2.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/core/storage/app_database.dart';
import 'package:shelltakt/core/storage/tables.dart';
import 'package:shelltakt/features/ssh/data/credential_store.dart';
import 'package:shelltakt/features/ssh/data/key_parser.dart';
import 'package:shelltakt/features/ssh/data/key_repository.dart';
import 'package:shelltakt/features/ssh/data/ssh_connector.dart';
import 'package:shelltakt/features/ssh/data/trusted_host_repository.dart';
import 'package:shelltakt/features/ssh/domain/connection_failure.dart';
import 'package:shelltakt/features/ssh/domain/host_key.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';

import '../test/support/builders.dart';
import '../test/support/fakes.dart';

final directory = Platform.environment['SSH_CHECK_DIR']!;
final serverPort = int.parse(Platform.environment['SSH_CHECK_PORT']!);
final user = Platform.environment['SSH_CHECK_USER']!;

String readKey(String name) => File('$directory/$name').readAsStringSync();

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
      void pass(Socket from, Socket to) => from.listen(
        (data) {
          if (!proxy._isFrozen) to.add(data);
        },
        onError: (_) {},
        onDone: to.destroy,
      );
      pass(client, target);
      pass(target, client);
    });
    return proxy;
  }

  final ServerSocket _server;
  bool _isFrozen = false;

  int get port => _server.port;
  void freeze() => _isFrozen = true;
  Future<void> stop() => _server.close();
}

/// Collects output and waits for text in it.
class Reader {
  Reader(this.transport) {
    transport.output
        .cast<List<int>>()
        .transform(const Utf8Decoder(allowMalformed: true))
        .listen((text) {
          _text.write(text);
          _changes.add(null);
        });
  }

  final ShellTransport transport;
  final _text = StringBuffer();
  final _changes = StreamController<void>.broadcast();

  Future<String> until(String expected) async {
    while (!_text.toString().contains(expected)) {
      await _changes.stream.first.timeout(const Duration(seconds: 10));
    }
    final text = _text.toString();
    _text.clear();
    return text;
  }

  Future<String> run(String command, String expected) {
    transport.write(utf8.encode('$command\r'));
    return until(expected);
  }
}

void main() {
  late AppDatabase database;
  late CredentialStore credentials;
  late KeyRepository keys;
  late TrustedHostRepository hosts;
  late FakeInteractor interactor;

  setUp(() {
    database = memoryDatabase();
    credentials = CredentialStore(MemorySecureStore());
    keys = KeyRepository(database, credentials);
    hosts = TrustedHostRepository(database);
    interactor = FakeInteractor(trustsHost: true);
  });
  tearDown(() => database.close());

  Future<ShellTransport> connect(
    String keyName, {
    String? passphrase,
    int? toPort,
    String? username,
    int keepAliveSeconds = 0,
    CancelSignal? cancel,
    void Function(ConnectionStage stage)? onStage,
    SocketOpener openSocket = SSHSocket.connect,
  }) async {
    final key = await keys.import(
      name: keyName,
      text: readKey(keyName),
      passphrase: passphrase,
      savePassphrase: passphrase != null,
    );
    final transport =
        await SshConnector(
          verifier: HostKeyVerifier(hosts),
          keys: keys,
          credentials: credentials,
          openSocket: openSocket,
        ).connect(
          ShellRequest(
            profile:
                buildProfile(
                  host: '127.0.0.1',
                  port: toPort ?? serverPort,
                  username: username ?? user,
                ).copyWith(
                  authMethod: AuthMethod.privateKey,
                  keyId: Value(key.id),
                  keepAliveSeconds: keepAliveSeconds,
                  timeoutSeconds: 5,
                ),
            columns: 71,
            rows: 19,
            secrets: SessionSecrets(),
            interactor: interactor,
            onStage: onStage ?? (_) {},
            cancel: cancel ?? CancelSignal(),
          ),
        );
    addTearDown(transport.close);
    return transport;
  }

  Matcher failsWith(FailureKind kind) =>
      throwsA(isA<ConnectionFailure>().having((f) => f.kind, 'kind', kind));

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
      final check = interactor.checks.single as UnknownHostKey;
      expect(check.current.fingerprint, fingerprintOfFile('host'));
      expect(check.current.type, 'ssh-ed25519');
    });

    test('stops the connection when the user says no', () async {
      interactor.trustsHost = false;
      final stages = <ConnectionStage>[];
      await expectLater(
        connect('ed25519', onStage: stages.add),
        failsWith(FailureKind.hostKeyRejected),
      );
      expect(stages, isNot(contains(ConnectionStage.authenticating)));
    });

    test('that has changed is stopped and shown as changed', () async {
      interactor.trustsHost = false;
      await hosts.trust(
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
      expect(interactor.checks.single, isA<ChangedHostKey>());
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
