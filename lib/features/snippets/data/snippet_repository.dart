import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';

class SnippetRepository {
  const SnippetRepository(this._database);

  final AppDatabase _database;

  Stream<List<Snippet>> watchAll() =>
      (_database.select(_database.snippets)..orderBy([
            (t) => OrderingTerm.desc(t.isFavorite),
            (t) => OrderingTerm.asc(t.name),
          ]))
          .watch();

  Future<Snippet?> find(String id) => (_database.select(
    _database.snippets,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> save(Snippet snippet) => _database
      .into(_database.snippets)
      .insertOnConflictUpdate(snippet.copyWith(updatedAt: DateTime.now()));

  Future<void> delete(Snippet snippet) =>
      _database.delete(_database.snippets).delete(snippet);
}

extension SnippetX on Snippet {
  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    return needle.isEmpty ||
        [
          name,
          description,
          command,
          category,
        ].any((s) => s.toLowerCase().contains(needle));
  }

  /// Whether the snippet is meant for the server with [connectionId].
  bool appliesTo(String connectionId) =>
      this.connectionId == null || this.connectionId == connectionId;
}

final snippetRepositoryProvider = Provider<SnippetRepository>(
  (ref) => SnippetRepository(ref.watch(databaseProvider)),
);

final snippetsProvider = StreamProvider<List<Snippet>>(
  (ref) => ref.watch(snippetRepositoryProvider).watchAll(),
);
