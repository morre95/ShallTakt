---
name: flutter-documentation
description: "Update ShellTakt onboarding, README, Dartdoc, API contracts, ADRs, changelog and durable project references after verified changes."
---

# Keep engineering knowledge current

Identify the reader, changed contract and canonical source. Confirm the spelling ShellTakt from localization and package metadata.

## ShellTakt context

For implementation details see [development workflow](../../../docs/ai/DEVELOPMENT_WORKFLOW.md).
Trace [README.md](../../../README.md), [AGENTS.md](../../../AGENTS.md), [DECISIONS.md](../../../docs/ai/DECISIONS.md), [PROJECT_STRUCTURE.md](../../../docs/ai/PROJECT_STRUCTURE.md).

## Workflow

1. Trace behavior in code and tests. Link to existing guidance, keep setup commands scoped and label proposals or unknowns. Separate historical observations from current policy.
2. For a decision capture context, alternatives, consequences, migration and verification. For API documentation explain ownership, errors and cancellation using synthetic examples.
3. Update affected indexes or onboarding and validate links. Never paste chat, raw device output or credentials. Keep dated health reports historical.

## Verification and output

Run dart tool/ai/check.dart docs. Return updated paths, evidence and unresolved documentation gaps.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Dokumentera hur DemoConnector fungerar för nya utvecklare.”

Related guidance when needed — [dart-write-documentation](../dart-write-documentation/SKILL.md), [dart-use-doc-examples](../dart-use-doc-examples/SKILL.md).
