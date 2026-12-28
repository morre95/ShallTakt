import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../../../core/storage/tables.dart';
import '../../../core/utils/id_generator.dart';
import 'credential_store.dart';
import 'key_parser.dart';

/// Imported SSH keys: metadata in the database, key material in the secure
/// store.
class KeyRepository {
  const KeyRepository(this._database, this._credentials);

  final AppDatabase _database;
  final CredentialStore _credentials;

  Stream<List<SshKey>> watchAll() => (_database.select(
    _database.sshKeys,
  )..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();

  Future<SshKey?> find(String id) => (_database.select(
    _database.sshKeys,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Throws a [KeyImportException] when [text] cannot be used.
  Future<SshKey> import({
    required String name,
    required String text,
    String? passphrase,
    bool savePassphrase = false,
  }) async {
    final parsed = await parsePrivateKey(text, passphrase: passphrase);
    await _rejectDuplicate(parsed.fingerprint);
    final key = SshKey(
      id: generateId(),
      name: name.trim().isEmpty ? parsed.description : name.trim(),
      type: parsed.description,
      fingerprint: parsed.fingerprint,
      publicKey: parsed.publicKey,
      isEncrypted: parsed.isEncrypted,
      createdAt: DateTime.now(),
    );
    // Key material first: a row without a key would be unusable.
    await _credentials.savePrivateKey(key.id, normalizePem(text));
    try {
      if (parsed.isEncrypted && savePassphrase) {
        await _credentials.savePassphrase(key.id, passphrase!);
      }
      await _database.into(_database.sshKeys).insert(key);
    } catch (_) {
      // Without the row nobody could see the key, or delete it.
      await _credentials.deleteKey(key.id);
      rethrow;
    }
    return key;
  }

  /// Key material first: when that fails the key is still listed, so the user
  /// knows about it and can try again.
  Future<void> delete(SshKey key) async {
    await _credentials.deleteKey(key.id);
    await _database.delete(_database.sshKeys).delete(key);
  }

  /// How many connections use each key.
  Stream<Map<String, int>> watchUsage() {
    final keyId = _database.connections.keyId;
    final count = countAll();
    final query = _database.selectOnly(_database.connections)
      ..addColumns([keyId, count])
      ..where(
        keyId.isNotNull() &
            _database.connections.authMethod.equalsValue(AuthMethod.privateKey),
      )
      ..groupBy([keyId]);
    return query.watch().map(
      (rows) => {for (final row in rows) row.read(keyId)!: row.read(count)!},
    );
  }

  Future<void> _rejectDuplicate(String fingerprint) async {
    final existing = await (_database.select(
      _database.sshKeys,
    )..where((t) => t.fingerprint.equals(fingerprint))).getSingleOrNull();
    if (existing != null) {
      throw const KeyImportException(KeyImportError.duplicate);
    }
  }
}

final keyRepositoryProvider = Provider<KeyRepository>(
  (ref) => KeyRepository(
    ref.watch(databaseProvider),
    ref.watch(credentialStoreProvider),
  ),
);

final sshKeysProvider = StreamProvider<List<SshKey>>(
  (ref) => ref.watch(keyRepositoryProvider).watchAll(),
);

final keyUsageProvider = StreamProvider<Map<String, int>>(
  (ref) => ref.watch(keyRepositoryProvider).watchUsage(),
);
