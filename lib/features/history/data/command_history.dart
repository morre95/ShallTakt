import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../../settings/application/settings_controller.dart';

@immutable
class HistoryItem {
  const HistoryItem({
    required this.command,
    required this.executedAt,
    this.isFavorite = false,
  });

  final String command;
  final DateTime executedAt;
  final bool isFavorite;
}

/// Commands submitted from the editor, per connection. Kept in memory unless
/// the user has chosen to save them between sessions.
abstract interface class CommandHistory {
  /// Newest first.
  Stream<List<HistoryItem>> watch(String connectionId);

  /// Adds [command], or moves it to the top if it is already there.
  Future<void> record(String connectionId, String command);
  Future<void> setFavorite(
    String connectionId,
    String command, {
    required bool isFavorite,
  });
  Future<void> remove(String connectionId, String command);

  /// Removes everything except favorites.
  Future<void> clear(String connectionId);
  Future<void> clearAll();
}

class MemoryCommandHistory implements CommandHistory {
  MemoryCommandHistory({required this.limit});

  final int limit;
  final _items = <String, List<HistoryItem>>{};
  final _changes = StreamController<String>.broadcast();

  @override
  Stream<List<HistoryItem>> watch(String connectionId) => Stream.multi((sink) {
    void emit() => sink.add(List.unmodifiable(_items[connectionId] ?? []));
    emit();
    final subscription = _changes.stream
        .where((id) => id == connectionId)
        .listen((_) => emit(), onDone: sink.close);
    sink.onCancel = subscription.cancel;
  });

  @override
  Future<void> record(String connectionId, String command) async =>
      _edit(connectionId, (items) {
        final known = items.where((i) => i.command == command).firstOrNull;
        return [
          HistoryItem(
            command: command,
            executedAt: DateTime.now(),
            isFavorite: known?.isFavorite ?? false,
          ),
          ...items.where((i) => i.command != command),
        ].take(limit).toList();
      });

  @override
  Future<void> setFavorite(
    String connectionId,
    String command, {
    required bool isFavorite,
  }) async => _edit(
    connectionId,
    (items) => [
      for (final item in items)
        item.command == command
            ? HistoryItem(
                command: command,
                executedAt: item.executedAt,
                isFavorite: isFavorite,
              )
            : item,
    ],
  );

  @override
  Future<void> remove(String connectionId, String command) async => _edit(
    connectionId,
    (items) => items.where((i) => i.command != command).toList(),
  );

  @override
  Future<void> clear(String connectionId) async =>
      _edit(connectionId, (items) => items.where((i) => i.isFavorite).toList());

  @override
  Future<void> clearAll() async {
    final ids = _items.keys.toList();
    _items.clear();
    ids.forEach(_changes.add);
  }

  /// Drops everything about a connection, when its last session is closed.
  void forget(String connectionId) {
    if (_items.remove(connectionId) != null) _changes.add(connectionId);
  }

  void dispose() => _changes.close();

  void _edit(
    String connectionId,
    List<HistoryItem> Function(List<HistoryItem> items) change,
  ) {
    _items[connectionId] = change(_items[connectionId] ?? const []);
    _changes.add(connectionId);
  }
}

class DatabaseCommandHistory implements CommandHistory {
  const DatabaseCommandHistory(this._database, {required this.limit});

  final AppDatabase _database;
  final int limit;

  $HistoryEntriesTable get _table => _database.historyEntries;

  @override
  Stream<List<HistoryItem>> watch(String connectionId) =>
      (_database.select(_table)
            ..where((t) => t.connectionId.equals(connectionId))
            ..orderBy([
              (t) => OrderingTerm.desc(t.executedAt),
              (t) => OrderingTerm.desc(t.id),
            ])
            ..limit(limit))
          .watch()
          .map(
            (rows) => [
              for (final row in rows)
                HistoryItem(
                  command: row.command,
                  executedAt: row.executedAt,
                  isFavorite: row.isFavorite,
                ),
            ],
          );

  @override
  Future<void> record(String connectionId, String command) =>
      _database.transaction(() async {
        final now = DateTime.now();
        await _database
            .into(_table)
            .insert(
              HistoryEntriesCompanion.insert(
                connectionId: connectionId,
                command: command,
                executedAt: now,
              ),
              onConflict: DoUpdate(
                (_) => HistoryEntriesCompanion(executedAt: Value(now)),
                target: [_table.connectionId, _table.command],
              ),
            );
        await _trim(connectionId);
      });

  @override
  Future<void> setFavorite(
    String connectionId,
    String command, {
    required bool isFavorite,
  }) => (_database.update(_table)..where((t) => _is(t, connectionId, command)))
      .write(HistoryEntriesCompanion(isFavorite: Value(isFavorite)));

  @override
  Future<void> remove(String connectionId, String command) => (_database.delete(
    _table,
  )..where((t) => _is(t, connectionId, command))).go();

  @override
  Future<void> clear(String connectionId) =>
      (_database.delete(_table)..where(
            (t) =>
                t.connectionId.equals(connectionId) &
                t.isFavorite.equals(false),
          ))
          .go();

  @override
  Future<void> clearAll() => _database.delete(_table).go();

  Expression<bool> _is(
    $HistoryEntriesTable t,
    String connectionId,
    String command,
  ) => t.connectionId.equals(connectionId) & t.command.equals(command);

  /// Deletes the oldest entries above [limit]. Favorites are never trimmed.
  Future<void> _trim(String connectionId) {
    final kept = _database.selectOnly(_table)
      ..addColumns([_table.id])
      ..where(_table.connectionId.equals(connectionId))
      ..orderBy([
        OrderingTerm.desc(_table.executedAt),
        OrderingTerm.desc(_table.id),
      ])
      ..limit(limit);
    return (_database.delete(_table)..where(
          (t) =>
              t.connectionId.equals(connectionId) &
              t.isFavorite.equals(false) &
              t.id.isNotInQuery(kept),
        ))
        .go();
  }
}

final memoryHistoryProvider = Provider<MemoryCommandHistory>((ref) {
  final limit = ref.watch(
    settingsProvider.select((s) => s.terminal.historyLimit),
  );
  final history = MemoryCommandHistory(limit: limit);
  ref.onDispose(history.dispose);
  return history;
});

final databaseHistoryProvider = Provider<DatabaseCommandHistory>(
  (ref) => DatabaseCommandHistory(
    ref.watch(databaseProvider),
    limit: ref.watch(settingsProvider.select((s) => s.terminal.historyLimit)),
  ),
);

/// The history to use for a connection. Connections that are not saved never
/// leave a trace on disk.
final commandHistoryProvider = Provider.family<CommandHistory, bool>((
  ref,
  isSavedConnection,
) {
  final persists = ref.watch(
    settingsProvider.select((s) => s.terminal.persistHistory),
  );
  return persists && isSavedConnection
      ? ref.watch(databaseHistoryProvider)
      : ref.watch(memoryHistoryProvider);
});
