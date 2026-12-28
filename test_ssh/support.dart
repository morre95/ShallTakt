import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dartssh2/dartssh2.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/core/storage/tables.dart';
import 'package:shelltakt/features/ssh/data/credential_store.dart';
import 'package:shelltakt/features/ssh/data/key_repository.dart';
import 'package:shelltakt/features/ssh/data/ssh_connector.dart';
import 'package:shelltakt/features/ssh/data/trusted_host_repository.dart';
import 'package:shelltakt/features/ssh/domain/connection_failure.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';

import '../test/support/builders.dart';
import '../test/support/fakes.dart';

/// Set by tool/ssh_check.sh, which makes the servers and the keys.
String fromScript(String name) =>
    Platform.environment[name] ??
    (throw StateError('$name is not set. Run tool/ssh_check.sh.'));

String readKey(String name) =>
    File('${fromScript('SSH_CHECK_DIR')}/$name').readAsStringSync();

Matcher failsWith(FailureKind kind) =>
    throwsA(isA<ConnectionFailure>().having((f) => f.kind, 'kind', kind));

/// The app's own SSH layer with empty storage, and a user who trusts the
/// server.
class SshHarness {
  final database = memoryDatabase();
  final secureStore = MemorySecureStore();
  late final credentials = CredentialStore(secureStore);
  final interactor = FakeInteractor(trustsHost: true);
  late final keys = KeyRepository(database, credentials);
  late final hosts = TrustedHostRepository(database);

  /// Signs in with the key [keyName], or with a password when it is null.
  Future<ShellTransport> connect({
    required int port,
    required String username,
    String? keyName,
    String? passphrase,
    int keepAliveSeconds = 0,
    bool useTmux = false,
    CancelSignal? cancel,
    void Function(ConnectionStage stage)? onStage,
    SocketOpener openSocket = SSHSocket.connect,
  }) async {
    final key = keyName == null
        ? null
        : await keys.import(
            name: keyName,
            text: readKey(keyName),
            passphrase: passphrase,
            savePassphrase: passphrase != null,
          );
    final profile =
        buildProfile(
          host: '127.0.0.1',
          port: port,
          username: username,
        ).copyWith(
          authMethod: key == null ? AuthMethod.password : AuthMethod.privateKey,
          keyId: Value(key?.id),
          keepAliveSeconds: keepAliveSeconds,
          timeoutSeconds: 5,
          useTmux: useTmux,
        );
    final transport =
        await SshConnector(
          verifier: HostKeyVerifier(hosts),
          keys: keys,
          credentials: credentials,
          openSocket: openSocket,
        ).connect(
          ShellRequest(
            profile: profile,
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

  Future<void> close() => database.close();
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
