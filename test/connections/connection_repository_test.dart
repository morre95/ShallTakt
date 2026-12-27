import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/core/storage/app_database.dart';
import 'package:shelltakt/features/connections/data/connection_repository.dart';
import 'package:shelltakt/features/ssh/data/credential_store.dart';

import '../support/builders.dart';
import '../support/fakes.dart';

void main() {
  late AppDatabase database;
  late CredentialStore credentials;
  late ConnectionRepository repository;

  setUp(() {
    database = memoryDatabase();
    credentials = CredentialStore(MemorySecureStore());
    repository = ConnectionRepository(database, credentials);
  });
  tearDown(() => database.close());

  test('lists favorites first and then by name', () async {
    await repository.save(buildProfile(id: '1', name: 'B'));
    await repository.save(buildProfile(id: '2', name: 'A'));
    await repository.save(buildProfile(id: '3', name: 'C'));
    await repository.setFavorite('3', isFavorite: true);

    final names = (await repository.watchAll().first).map((p) => p.name);
    expect(names, ['C', 'A', 'B']);
  });

  test('saving again updates the same connection', () async {
    await repository.save(buildProfile());
    await repository.save(buildProfile(name: 'Nytt namn'));
    final all = await repository.watchAll().first;
    expect(all.single.name, 'Nytt namn');
  });

  test('deleting also removes the saved password', () async {
    final profile = buildProfile();
    await repository.save(profile);
    await credentials.savePassword(profile.id, 'secret');
    await repository.delete(profile);
    expect(await credentials.password(profile.id), isNull);
    expect(await repository.find(profile.id), isNull);
  });

  test('a copy has neither password nor favorite mark', () async {
    final profile = buildProfile().copyWith(isFavorite: true);
    await repository.save(profile);
    await credentials.savePassword(profile.id, 'secret');
    final copy = await repository.duplicate(profile, name: 'Kopia');
    expect(copy.id, isNot(profile.id));
    expect(copy.isFavorite, isFalse);
    expect(await credentials.password(copy.id), isNull);
  });
}
