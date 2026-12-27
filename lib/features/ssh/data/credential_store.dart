import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/secure_store.dart';

/// Names and reads the secrets in [SecureStore].
class CredentialStore {
  const CredentialStore(this._store);

  static const _password = 'password.';
  static const _passphrase = 'passphrase.';
  static const _privateKey = 'key.';

  final SecureStore _store;

  Future<String?> password(String connectionId) =>
      _store.read('$_password$connectionId');

  Future<void> savePassword(String connectionId, String value) =>
      _store.write('$_password$connectionId', value);

  Future<void> deletePassword(String connectionId) =>
      _store.delete('$_password$connectionId');

  Future<String?> passphrase(String keyId) => _store.read('$_passphrase$keyId');

  Future<void> savePassphrase(String keyId, String value) =>
      _store.write('$_passphrase$keyId', value);

  Future<String?> privateKey(String keyId) => _store.read('$_privateKey$keyId');

  Future<void> savePrivateKey(String keyId, String pem) =>
      _store.write('$_privateKey$keyId', pem);

  Future<void> deleteKey(String keyId) async {
    await _store.delete('$_privateKey$keyId');
    await _store.delete('$_passphrase$keyId');
  }

  /// Erases every saved password and passphrase. Private keys stay.
  Future<void> clearPasswords() async {
    for (final key in await _store.keys()) {
      if (key.startsWith(_password) || key.startsWith(_passphrase)) {
        await _store.delete(key);
      }
    }
  }
}

final credentialStoreProvider = Provider<CredentialStore>(
  (ref) => CredentialStore(ref.watch(secureStoreProvider)),
);
