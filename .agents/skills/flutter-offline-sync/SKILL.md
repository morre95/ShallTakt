---
name: flutter-offline-sync
description: "Assess ShellTakt offline access, local drafts, reconnect policy, data conflicts and requests for synchronization."
---

# Handle disconnected use

Classify local metadata, memory-only draft, remote shell operation or proposed cloud record. No cloud synchronization service is established.

## ShellTakt context

For implementation details see [architecture](../../../docs/ai/ARCHITECTURE.md).
Trace [demo_connector.dart](../../../lib/features/demo/demo_connector.dart), [command_history.dart](../../../lib/features/history/data/command_history.dart), [terminal_session.dart](../../../lib/features/sessions/application/terminal_session.dart), [connection_failure.dart](../../../lib/features/ssh/domain/connection_failure.dart).

## Workflow

1. Map what survives screen changes, session close and process restart. Exercise demo, saved profiles, snippets and history without network. Preserve unsaved and private boundaries.
2. Use connection outcomes for reachability. Respect transient classification, bounded reconnect and cancellation. Never queue terminal input, replay commands or infer success from reconnection.
3. For requested sync define source of truth, consent, idempotency, conflicts, deletion and recovery before adding background work. Keep secrets and live terminal state out.

## Verification and output

Deliver a persistence and disconnect matrix. Verify loss, retry, manual disconnect and recovery with test/sessions/terminal_session_test.dart and history tests.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Lista vad som fungerar i ShellTakt utan uppkoppling.”

Related guidance when needed — [flutter-session-lifecycle](../flutter-session-lifecycle/SKILL.md).
