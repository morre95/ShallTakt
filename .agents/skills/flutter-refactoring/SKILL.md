---
name: flutter-refactoring
description: "Simplify ShellTakt classes, large widgets, duplication, names or coupling while preserving observable behavior."
---

# Behavior-preserving cleanup

Identify the pain point and bounded files. Route changes to module ownership through an architecture decision.

## ShellTakt context

For implementation details see [coding standards](../../../docs/ai/CODING_STANDARDS.md).
Trace [presentation](../../../lib/features/editor/presentation), [presentation](../../../lib/features/terminal/presentation), [components](../../../lib/design_system/components), [screens](../../../test/screens).

## Workflow

1. List observable contracts including focus, keys, provider identity, route state, semantics, byte output and disposal. Characterize uncovered paths first.
2. Extract one coherent responsibility at a time. Check dynamic and generated consumers before removing code. Reuse existing components only when behavior matches.
3. Review the focused diff for changed timing, lost keys, broad rebuilds, analytics or new dependencies. Avoid unrelated formatting or regeneration.

## Verification and output

Run relevant tests before and after plus analysis. Explain the reduced complexity, preserved contracts and any uncovered behavior.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Dela upp den stora anslutningsvyn utan att ändra beteendet.”

Optional references only when applicable to the requested change — [dart-use-pattern-matching](../dart-use-pattern-matching/SKILL.md).
