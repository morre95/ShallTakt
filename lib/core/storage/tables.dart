import 'package:drift/drift.dart';

/// How a connection signs in.
enum AuthMethod { password, privateKey }

/// Where typed text goes: to a local editor first, or straight to the server.
enum InputMode { editor, direct }

/// Saved servers. Never holds secrets: passwords live in [SecureStore].
@DataClassName('ConnectionProfile')
class Connections extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get host => text()();
  // drift reads this getter at build time; it is never called recursively.
  // ignore: recursive_getters
  IntColumn get port => integer().check(port.isBetweenValues(1, 65535))();
  TextColumn get username => text()();
  TextColumn get authMethod => textEnum<AuthMethod>()();
  TextColumn get keyId =>
      text().nullable().references(SshKeys, #id, onDelete: KeyAction.setNull)();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  IntColumn get keepAliveSeconds => integer().withDefault(const Constant(30))();
  IntColumn get timeoutSeconds => integer().withDefault(const Constant(15))();
  TextColumn get inputMode => textEnum<InputMode>().nullable()();
  BoolColumn get useTmux => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get lastConnectedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Metadata about imported keys. The key material lives in [SecureStore].
@DataClassName('SshKey')
class SshKeys extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  TextColumn get fingerprint => text().unique()();
  TextColumn get publicKey => text()();
  BoolColumn get isEncrypted => boolean()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Host keys the user has approved, one per host and port.
@DataClassName('TrustedHost')
class TrustedHosts extends Table {
  TextColumn get host => text()();
  IntColumn get port => integer()();
  TextColumn get keyType => text()();
  TextColumn get fingerprint => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {host, port};
}

@DataClassName('Snippet')
@TableIndex(name: 'ix_snippets_connection_id', columns: {#connectionId})
class Snippets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get command => text()();
  TextColumn get category => text().withDefault(const Constant(''))();

  /// Null when the snippet applies to every server.
  TextColumn get connectionId => text().nullable().references(
    Connections,
    #id,
    onDelete: KeyAction.setNull,
  )();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Commands run from the editor. Only written when the user has turned on
/// history between sessions.
@DataClassName('HistoryRow')
@TableIndex(
  name: 'ix_history_connection_id_executed_at',
  columns: {#connectionId, #executedAt},
)
class HistoryEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get connectionId =>
      text().references(Connections, #id, onDelete: KeyAction.cascade)();
  TextColumn get command => text()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get executedAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {connectionId, command},
  ];
}
