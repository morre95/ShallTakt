# Decision record

This index records observed choices. It does not assign invented authors or approval dates. Consult architecture (`docs/ARCHITECTURE.md`) for rationale.

| Choice | Evidence | Consequence for changes |
| --- | --- | --- |
| Per-session ownership | [SessionManager](../../lib/features/sessions/application/session_manager.dart) | Preserve drafts across screens. Dispose only on close or owner teardown. |
| Trust before remote authentication | [Connector](../../lib/features/ssh/data/ssh_connector.dart), [verifier](../../lib/features/ssh/data/trusted_host_repository.dart) | Keep explicit first trust and changed-key approval. Never accept silently. |
| Emulation and input separated | [TerminalSession](../../lib/features/sessions/application/terminal_session.dart), [terminal rules](../../lib/features/terminal/domain) | Test exact input and side effects independently from painting. |
| Secrets separate from local metadata | [Tables](../../lib/core/storage/tables.dart), [secure store](../../lib/core/storage/secure_store.dart) | Plan consistency across two storage systems. |
| Project skill sources under .agents | [Skills](../../.agents/skills), [Claude aliases](../../.claude/skills) | Maintain one source per skill and relative links. Leave official lock entries tied to upstream. |

For a new ADR record date, status, scope, evidence, options, chosen design, tradeoffs, migration, rollback, security and verification. Mark proposals explicitly. Link accepted decisions from affected guides.
