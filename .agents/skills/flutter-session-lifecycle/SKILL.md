---
name: flutter-session-lifecycle
description: "Diagnose ShellTakt session opening, switching, PTY resize, keep-alive, cancellation, reconnect races and teardown."
---

# Own a remote session safely

Identify the session id, profile, demo flag, initiating event and transport generation. Separate route dismissal from explicit close.

## ShellTakt context

For implementation details see [architecture](../../../docs/ai/ARCHITECTURE.md).
Trace [session_manager.dart](../../../lib/features/sessions/application/session_manager.dart), [terminal_session.dart](../../../lib/features/sessions/application/terminal_session.dart), [ssh_shell_transport.dart](../../../lib/features/ssh/data/ssh_shell_transport.dart), [terminal_session_test.dart](../../../test/sessions/terminal_session_test.dart).

## Workflow

1. Trace manager ownership, active id, listener registration and credentials per session. Exercise two sessions for one profile. Forget memory history only after its last session closes.
2. Follow attempt cancellation, late transports, chunked output, delayed PTY resize, ping timeout and end reason. Preserve the distinction between lost, exited and requested disconnect. Never replay shell input.
3. Simulate loss during connect, close during backoff and stale completion after replacement. Check single completion, timer cancellation, secret clearing, controller disposal and no updates after close.

## Verification and output

Use fake_async and FakeTransport. Report transition sequence, transport count, emitted writes, remaining resources and the session test result.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Spåra hur en sen transport stängs efter att sessionen avbrutits.”

Related guidance when needed — [dart-add-unit-test](../dart-add-unit-test/SKILL.md).
