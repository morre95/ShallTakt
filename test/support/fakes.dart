import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:shelltakt/core/platform/authenticator.dart';
import 'package:shelltakt/core/platform/device_service.dart';
import 'package:shelltakt/core/storage/app_database.dart';
import 'package:shelltakt/core/storage/secure_store.dart';
import 'package:shelltakt/features/ssh/domain/connection_interactor.dart';
import 'package:shelltakt/features/ssh/domain/host_key.dart';
import 'package:shelltakt/features/ssh/domain/shell_transport.dart';

/// A shell whose output the test decides and whose input the test reads.
class FakeTransport implements ShellTransport {
  final _output = StreamController<Uint8List>();
  final _done = Completer<ShellEnd>();
  final _input = <int>[];
  final sizes = <(int columns, int rows)>[];
  bool isClosed = false;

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
  FakeInteractor({this.trustsHost = false, this.passwords = const []});

  bool trustsHost;
  List<String?> passwords;
  final checks = <HostKeyCheck>[];
  final passwordRetries = <bool>[];

  @override
  Future<bool> confirmHostKey(HostKeyCheck check) async {
    checks.add(check);
    return trustsHost;
  }

  @override
  Future<SecretAnswer?> requestPassword(
    ConnectionProfile profile, {
    required bool isRetry,
  }) async {
    final index = passwordRetries.length;
    passwordRetries.add(isRetry);
    final value = index < passwords.length ? passwords[index] : null;
    return value == null ? null : SecretAnswer(value);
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
  ) async => null;
}

class MemorySecureStore implements SecureStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);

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

class FakeDeviceService implements DeviceService {
  bool isScreenKeptOn = false;
  bool isSecure = false;
  String? notificationTitle;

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
  }) async => notificationTitle = title;

  @override
  Future<void> stopSessionService() async => notificationTitle = null;
}
