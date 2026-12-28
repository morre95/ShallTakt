import 'package:dartssh2/dartssh2.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:shelltakt/core/storage/app_database.dart';
import 'package:shelltakt/core/storage/tables.dart';
import 'package:shelltakt/features/sessions/application/terminal_session.dart';
import 'package:shelltakt/features/settings/domain/app_settings.dart';
import 'package:shelltakt/features/connections/domain/connection_profile_x.dart';
import 'package:shelltakt/features/ssh/domain/host_key.dart';

import 'fakes.dart';

AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

ConnectionProfile buildProfile({
  String id = 'home',
  String name = 'Hemservern',
  String host = 'home.example.org',
  String username = 'alex',
  int? port,
}) => newConnectionProfile(
  const ConnectionSettings(),
  id: id,
  name: name,
  host: host,
  username: username,
  port: port,
);

TerminalSession buildSession(
  FakeConnector connector, {
  ConnectionProfile? profile,
  ReconnectPolicy reconnect = (isEnabled: false, attempts: 0),
  bool isPrivate = false,
  Future<ConnectionProfile?> Function()? findSavedProfile,
  void Function(TerminalSession session, String command)? onCommand,
}) => TerminalSession(
  id: 'session',
  profile: profile ?? buildProfile(),
  label: 'Hemservern',
  connector: connector,
  interactor: FakeInteractor(),
  reconnectPolicy: () => reconnect,
  scrollbackLines: 1000,
  defaultMode: InputMode.editor,
  isPrivate: isPrivate,
  findSavedProfile: findSavedProfile,
  onCommand: onCommand,
);

HostKey buildHostKey({
  String host = 'home.example.org',
  String fingerprint = 'SHA256:first',
}) => HostKey(
  host: host,
  port: 22,
  type: 'ssh-ed25519',
  fingerprint: fingerprint,
);

/// A private key with the right format and no value: its bytes are counted, not
/// random.
String buildPrivateKey({int seed = 1}) => OpenSSHEd25519KeyPair(
  Uint8List.fromList(List.generate(32, (i) => i + seed)),
  Uint8List.fromList(List.generate(64, (i) => i + seed)),
  'test',
).toPem();

SshKey buildKey({String id = 'laptop', String name = 'Laptop'}) => SshKey(
  id: id,
  name: name,
  type: 'ED25519',
  fingerprint: 'SHA256:$id',
  publicKey: 'ssh-ed25519 AAAA',
  isEncrypted: false,
  createdAt: DateTime(2026),
);
