import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/core/storage/app_database.dart';
import 'package:shelltakt/core/storage/secure_store.dart';
import 'package:shelltakt/features/ssh/data/credential_store.dart';
import 'package:shelltakt/features/ssh/data/key_parser.dart';
import 'package:shelltakt/features/ssh/data/key_repository.dart';

import '../support/builders.dart';
import '../support/fakes.dart';

void main() {
  late AppDatabase database;
  late MemorySecureStore secureStore;
  late KeyRepository keys;

  setUp(() {
    database = memoryDatabase();
    secureStore = MemorySecureStore();
    keys = KeyRepository(database, CredentialStore(secureStore));
  });
  tearDown(() => database.close());

  Matcher failsWith(KeyImportError error) =>
      throwsA(isA<KeyImportException>().having((e) => e.error, 'error', error));

  test('keeps the private part only in the secure store', () async {
    final pem = buildPrivateKey();
    final key = await keys.import(name: 'Laptop', text: pem);

    expect(secureStore.values.values, [normalizePem(pem)]);
    final row = await database.select(database.sshKeys).getSingle();
    final secret = pem.split('\n')[2];
    expect(row.toString(), isNot(contains(secret)));
    expect(key.type, 'ED25519');
    expect(key.fingerprint, startsWith('SHA256:'));
    expect(key.publicKey, startsWith('ssh-ed25519 '));
  });

  test('names a key after its type when no name is given', () async {
    final key = await keys.import(name: '  ', text: buildPrivateKey());
    expect(key.name, 'ED25519');
  });

  test('accepts the line endings of Windows and stray margins', () async {
    final text = '\n  ${buildPrivateKey().replaceAll('\n', '\r\n')}  ';
    expect(await keys.import(name: 'a', text: text), isNotNull);
  });

  test('refuses the same key twice', () async {
    await keys.import(name: 'a', text: buildPrivateKey());
    await expectLater(
      keys.import(name: 'b', text: buildPrivateKey()),
      failsWith(KeyImportError.duplicate),
    );
    expect(secureStore.values, hasLength(1));
  });

  test('explains what is wrong with other input', () async {
    for (final (text, error) in [
      ('hello', KeyImportError.invalid),
      ('ssh-ed25519 AAAA me@home', KeyImportError.publicKey),
      ('A' * (maxPrivateKeyLength + 1), KeyImportError.tooLarge),
    ]) {
      await expectLater(keys.import(name: 'a', text: text), failsWith(error));
    }
    expect(secureStore.values, isEmpty);
  });

  test('deletes the private part with the key', () async {
    final key = await keys.import(name: 'a', text: buildPrivateKey());
    await keys.delete(key);
    expect(secureStore.values, isEmpty);
    expect(await keys.find(key.id), isNull);
  });

  test('still shows a key whose private part could not be deleted', () async {
    final key = await keys.import(name: 'a', text: buildPrivateKey());
    secureStore.refusesToDelete = true;
    await expectLater(keys.delete(key), throwsA(isA<SecureStoreException>()));
    expect(await keys.find(key.id), isNotNull);
  });
}
