import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Thrown when the platform key store refuses an operation, for example after
/// the device keys were invalidated. Never carries the secret itself.
class SecureStoreException implements Exception {
  const SecureStoreException(this.operation);

  final String operation;

  @override
  String toString() => 'SecureStoreException: $operation failed';
}

/// Encrypted key-value storage for passwords, passphrases and private keys.
abstract interface class SecureStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<Set<String>> keys();
}

/// [SecureStore] backed by the Android Keystore or the iOS Keychain.
class PlatformSecureStore implements SecureStore {
  const PlatformSecureStore();

  static const _storage = FlutterSecureStorage(
    // The default erases everything on the first error. Losing SSH keys
    // silently is worse than an error the user can act on.
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  @override
  Future<String?> read(String key) =>
      _guard('read', () => _storage.read(key: key));

  @override
  Future<void> write(String key, String value) =>
      _guard('write', () => _storage.write(key: key, value: value));

  @override
  Future<void> delete(String key) =>
      _guard('delete', () => _storage.delete(key: key));

  @override
  Future<Set<String>> keys() => _guard(
    'list',
    () async => (await _storage.readAll()).keys.toSet(),
  );

  Future<T> _guard<T>(String operation, Future<T> Function() action) async {
    try {
      return await action();
    } on PlatformException {
      // The platform message may describe the stored value. Drop it.
      throw SecureStoreException(operation);
    }
  }
}

final secureStoreProvider = Provider<SecureStore>(
  (ref) => const PlatformSecureStore(),
);
