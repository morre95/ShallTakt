import 'package:flutter_test/flutter_test.dart';
import 'package:shelltakt/core/storage/app_database.dart';
import 'package:shelltakt/features/history/data/command_history.dart';

import '../support/builders.dart';

void main() {
  late AppDatabase database;

  setUp(() async {
    database = memoryDatabase();
    for (final id in ['home', 'work']) {
      await database
          .into(database.connections)
          .insert(buildProfile(id: id, name: id));
    }
  });
  tearDown(() => database.close());

  final implementations = <String, CommandHistory Function()>{
    'in memory': () => MemoryCommandHistory(limit: 3),
    'in the database': () => DatabaseCommandHistory(database, limit: 3),
  };

  for (final MapEntry(key: name, value: create) in implementations.entries) {
    group(name, () {
      late CommandHistory history;
      setUp(() => history = create());

      Future<List<String>> commands([String id = 'home']) async =>
          (await history.watch(id).first).map((i) => i.command).toList();

      Future<void> record(List<String> commands) async {
        for (final command in commands) {
          await history.record('home', command);
        }
      }

      test('lists the newest first and every command once', () async {
        await record(['ls', 'pwd', 'ls']);
        expect(await commands(), unorderedEquals(['ls', 'pwd']));
      });

      test('keeps servers apart', () async {
        await record(['ls']);
        expect(await commands('work'), isEmpty);
      });

      test('drops the oldest above the limit', () async {
        await record(['1', '2', '3', '4']);
        expect(await commands(), ['4', '3', '2']);
      });

      test('clearing keeps favorites', () async {
        await record(['ls', 'pwd']);
        await history.setFavorite('home', 'ls', isFavorite: true);
        await history.clear('home');
        expect(await commands(), ['ls']);
      });

      test('removes one command', () async {
        await record(['ls', 'pwd']);
        await history.remove('home', 'pwd');
        expect(await commands(), ['ls']);
      });

      test('clearing everything also removes favorites', () async {
        await record(['ls']);
        await history.setFavorite('home', 'ls', isFavorite: true);
        await history.clearAll();
        expect(await commands(), isEmpty);
      });
    });
  }
}
