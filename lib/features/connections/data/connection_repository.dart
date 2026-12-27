import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../../../core/utils/id_generator.dart';
import '../../ssh/data/credential_store.dart';

class ConnectionRepository {
  const ConnectionRepository(this._database, this._credentials);

  final AppDatabase _database;
  final CredentialStore _credentials;

  /// Favorites first, then the most recently used, then by name.
  Stream<List<ConnectionProfile>> watchAll() =>
      (_database.select(_database.connections)..orderBy([
            (t) => OrderingTerm.desc(t.isFavorite),
            (t) => OrderingTerm.desc(t.lastConnectedAt),
            (t) => OrderingTerm.asc(t.name),
          ]))
          .watch();

  Future<ConnectionProfile?> find(String id) => (_database.select(
    _database.connections,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> save(ConnectionProfile profile) => _database
      .into(_database.connections)
      .insertOnConflictUpdate(profile.copyWith(updatedAt: DateTime.now()));

  /// Copies everything except the saved password and the usage time.
  Future<ConnectionProfile> duplicate(
    ConnectionProfile profile, {
    required String name,
  }) async {
    final now = DateTime.now();
    final copy = profile.copyWith(
      id: generateId(),
      name: name,
      isFavorite: false,
      createdAt: now,
      updatedAt: now,
      lastConnectedAt: const Value(null),
    );
    await _database.into(_database.connections).insert(copy);
    return copy;
  }

  Future<void> delete(ConnectionProfile profile) async {
    await _credentials.deletePassword(profile.id);
    await _database.delete(_database.connections).delete(profile);
  }

  Future<void> setFavorite(String id, {required bool isFavorite}) =>
      _write(id, ConnectionsCompanion(isFavorite: Value(isFavorite)));

  Future<void> markConnected(String id) =>
      _write(id, ConnectionsCompanion(lastConnectedAt: Value(DateTime.now())));

  Future<void> _write(String id, ConnectionsCompanion values) => (_database
          .update(_database.connections)
        ..where((t) => t.id.equals(id)))
      .write(values);
}

final connectionRepositoryProvider = Provider<ConnectionRepository>(
  (ref) => ConnectionRepository(
    ref.watch(databaseProvider),
    ref.watch(credentialStoreProvider),
  ),
);

final connectionsProvider = StreamProvider<List<ConnectionProfile>>(
  (ref) => ref.watch(connectionRepositoryProvider).watchAll(),
);
