---
name: flutter-database
description: "Review or change ShellTakt Drift schemas, queries, indexes, migrations, retention and repository consistency."
---

# Maintain local Drift data

Identify the starting schema and populated-device cases. Require explicit approval before destructive database operations. Use disposable synthetic databases.

## ShellTakt context

For implementation details see [architecture](../../../docs/ai/ARCHITECTURE.md).
Trace [tables.dart](../../../lib/core/storage/tables.dart), [app_database.dart](../../../lib/core/storage/app_database.dart), [connection_repository.dart](../../../lib/features/connections/data/connection_repository.dart), [command_history.dart](../../../lib/features/history/data/command_history.dart).

## Workflow

1. Trace affected rows, indexes and watches. Check foreign keys, set-null and cascade behavior, history uniqueness and global scope of detached snippets. Keep secrets in SecureStore.
2. Plan forward migration, transaction boundaries, schema version, safe backup and tested recovery. Account for separate secure-store failures. Never assume a cloud copy or that reinstall is a migration.
3. For authorized schema edits regenerate Drift from sources and review output. Test old-to-new and fresh open, rollback strategy, duplicate records, interrupted writes and representative query plans.

## Verification and output

Supply a schema and data impact table, migration evidence and residual recovery risks. Run test/connections and test/history on fixtures.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Kontrollera vad som händer med historik och snippets när en profil tas bort.”

Related guidance when needed — [dart-add-unit-test](../dart-add-unit-test/SKILL.md).
