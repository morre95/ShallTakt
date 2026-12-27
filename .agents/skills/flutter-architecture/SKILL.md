---
name: flutter-architecture
description: "Evaluate ShellTakt feature boundaries, repository contracts, Riverpod injection and modularization. Use for design decisions or architectural debt."
---

# Architecture and dependency boundaries

Start with the proposed responsibility, owners and import graph. Keep mechanical extractions in the refactoring workflow.

## ShellTakt context

For implementation details see [architecture](../../../docs/ai/ARCHITECTURE.md).
Trace [main.dart](../../../lib/main.dart), [session_manager.dart](../../../lib/features/sessions/application/session_manager.dart), [shell_transport.dart](../../../lib/features/ssh/domain/shell_transport.dart).

## Workflow

1. Trace a caller through its provider to the repository or platform adapter. Distinguish shared Drift row types from pure domain contracts. Document actual cross-feature imports.
2. Keep UI prompts behind ConnectionInteractor and transport behind ShellConnector. Wire implementations at provider boundaries and demonstrate a fake override. Avoid a layer for every method.
3. For structural changes compare costs, dependency direction, compatibility and test seams. Record the decision, incremental migration and rollback before moving ownership.

## Verification and output

Give a before/after dependency map, decision and smallest test proving the seam. Inspect imports with git grep and run the affected tests.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Bedöm om SessionManager ska äga anslutningshistoriken.”

Related guidance when needed — [flutter-apply-architecture-best-practices](../flutter-apply-architecture-best-practices/SKILL.md).
