import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:shelltakt/core/platform/authenticator.dart';
import 'package:shelltakt/core/platform/device_service.dart';
import 'package:shelltakt/core/platform/document_access.dart';
import 'package:shelltakt/core/storage/app_database.dart';
import 'package:shelltakt/core/storage/secure_store.dart';
import 'package:shelltakt/features/demo/demo_files.dart';
import 'package:shelltakt/features/ssh/domain/connection_interactor.dart';
import 'package:shelltakt/features/ssh/domain/host_key.dart';
import 'package:shelltakt/features/ssh/domain/remote_files.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';

/// A shell whose output the test decides and whose input the test reads.
class FakeTransport implements ShellTransport {
  final _output = StreamController<Uint8List>();
  final _done = Completer<ShellEnd>();
  final _input = <int>[];
  final sizes = <(int columns, int rows)>[];
  int aliveChecks = 0;
  bool isClosed = false;

  /// What the server answers when it is asked for files.
  Future<RemoteFiles> Function() files = () async => DemoFiles();

  /// Everything the app has sent.
  String get sent => utf8.decode(_input);

  void clearSent() => _input.clear();

  void emit(String text) => emitBytes(utf8.encode(text));
  void emitBytes(List<int> bytes) => _output.add(Uint8List.fromList(bytes));

  void end(ShellEnd end) {
    if (_done.isCompleted) return;
    _done.complete(end);
    unawaited(_output.close());
  }

  @override
  Stream<Uint8List> get output => _output.stream;

  @override
  Future<ShellEnd> get done => _done.future;

  @override
  void write(Uint8List data) => _input.addAll(data);

  @override
  void resize(int columns, int rows, int pixelWidth, int pixelHeight) =>
      sizes.add((columns, rows));

  @override
  void checkAlive() => aliveChecks++;

  @override
  Future<RemoteFiles> openFiles() => files();

  @override
  Future<void> close() async {
    isClosed = true;
    end(ShellEnd.exited);
  }
}

/// Answers each attempt with the next of [results]: a transport to hand out or
/// an exception to throw. Hands out new transports when they have run out.
class FakeConnector implements ShellConnector {
  FakeConnector([List<Object> results = const []]) : _results = [...results];

  final List<Object> _results;
  final requests = <ShellRequest>[];
  final transports = <FakeTransport>[];

  /// Holds every attempt until it completes.
  Completer<void>? gate;

  FakeTransport get last => transports.last;

  @override
  Future<ShellTransport> connect(ShellRequest request) async {
    requests.add(request);
    ConnectionStage.values.forEach(request.onStage);
    await gate?.future;
    final result = _results.isEmpty ? FakeTransport() : _results.removeAt(0);
    if (result is! FakeTransport) throw result;
    transports.add(result);
    return result;
  }
}

class FakeInteractor implements ConnectionInteractor {
  FakeInteractor({
    this.trustsHost = false,
    this.passwords = const [],
    this.codes = const [],
    this.remembersPassword = false,
  });

  bool trustsHost;
  bool remembersPassword;

  /// Holds the answer about a host key until it completes.
  Completer<void>? hostKeyGate;

  /// One answer for each question. No more answers means backing out.
  List<String> passwords;
  List<String> codes;
  final checks = <HostKeyCheck>[];
  final passwordRetries = <bool>[];
  final challenges = <AuthChallenge>[];
  int unsavedSecrets = 0;

  @override
  void reportUnsavedSecret() => unsavedSecrets++;

  @override
  Future<bool> confirmHostKey(HostKeyCheck check) async {
    checks.add(check);
    await hostKeyGate?.future;
    return trustsHost;
  }

  @override
  Future<SecretAnswer?> requestPassword(
    ConnectionProfile profile, {
    required bool isRetry,
  }) async {
    final value = passwords.elementAtOrNull(passwordRetries.length);
    passwordRetries.add(isRetry);
    return value == null
        ? null
        : SecretAnswer(value, remember: remembersPassword);
  }

  @override
  Future<SecretAnswer?> requestPassphrase(
    SshKey key, {
    required bool isRetry,
  }) async => null;

  @override
  Future<List<String>?> answerChallenge(
    ConnectionProfile profile,
    AuthChallenge challenge,
  ) async {
    final code = codes.elementAtOrNull(challenges.length);
    challenges.add(challenge);
    return code == null ? null : [code];
  }
}

class MemorySecureStore implements SecureStore {
  final values = <String, String>{};

  /// Refuses to write keys that start with this.
  String? refusesToWrite;
  bool refusesToDelete = false;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    if (refusesToWrite case final start? when key.startsWith(start)) {
      throw const SecureStoreException('write');
    }
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    if (refusesToDelete) throw const SecureStoreException('delete');
    values.remove(key);
  }

  @override
  Future<Set<String>> keys() async => values.keys.toSet();
}

class FakeAuthenticator implements Authenticator {
  FakeAuthenticator({this.isConfirmed = true, this.isSupported = true});

  bool isConfirmed;
  bool isSupported;
  int questions = 0;

  @override
  Future<bool> isAvailable() async => isSupported;

  @override
  Future<bool> authenticate(String reason) async {
    questions++;
    return isConfirmed;
  }
}

/// The files on the phone. [picked] is what the user picks, and everything
/// that is saved ends up in [saved].
class FakeDocumentAccess implements DocumentAccess {
  FakeDocument? picked;

  /// Holds the picker open until it completes.
  Completer<void>? pickGate;
  bool backsOut = false;

  /// Thrown when something is saved.
  Exception? writeError;
  final saved = <FakeDocument>[];

  @override
  Future<PickedDocument?> pick() async {
    await pickGate?.future;
    return picked;
  }

  @override
  Future<NewDocument?> create(String suggestedName) async {
    if (backsOut) return null;
    final document = FakeDocument(suggestedName)..writeError = writeError;
    saved.add(document);
    return document;
  }
}

class FakeDocument implements PickedDocument, NewDocument {
  FakeDocument(this.name, {List<String> parts = const []})
    : _parts = [for (final part in parts) utf8.encode(part)];

  @override
  final String name;
  final List<Uint8List> _parts;
  bool isClosed = false;
  bool isDiscarded = false;

  /// Holds every read until it completes.
  Completer<void>? gate;

  /// Thrown instead of taking more.
  Exception? writeError;

  String get text => utf8.decode([for (final part in _parts) ...part]);

  @override
  int get size => _parts.fold(0, (sum, part) => sum + part.length);

  @override
  Stream<Uint8List> read() async* {
    for (final part in _parts) {
      yield part;
      await gate?.future;
    }
  }

  @override
  Future<void> write(Uint8List bytes) async {
    if (writeError case final error?) throw error;
    _parts.add(bytes);
  }

  @override
  Future<void> close() async => isClosed = true;

  @override
  Future<void> discard() async => isDiscarded = true;
}

class FakeDeviceService implements DeviceService {
  late void Function(DeviceEvent event) emit;
  bool isScreenKeptOn = false;
  bool isSecure = false;
  String? notificationTitle;
  String? disconnectLabel;

  @override
  void listen(void Function(DeviceEvent event) onEvent) => emit = onEvent;

  @override
  Future<void> setKeepScreenOn({required bool enabled}) async =>
      isScreenKeptOn = enabled;

  @override
  Future<void> setSecureScreen({required bool enabled}) async =>
      isSecure = enabled;

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<void> startSessionService({
    required String title,
    required String body,
    required String channelName,
    required String disconnectLabel,
  }) async {
    notificationTitle = title;
    this.disconnectLabel = disconnectLabel;
  }

  @override
  Future<void> stopSessionService() async => notificationTitle = null;
}
