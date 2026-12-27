---
name: flutter-debugging
description: "Reproduce and isolate a ShellTakt crash, incorrect output, lifecycle bug, race or platform-specific regression and verify a focused fix."
---

# Diagnose a reproducible failure

Capture expected and actual behavior, build, platform and shortest synthetic reproduction. Use crash monitoring for aggregation across reports.

## ShellTakt context

For implementation details see [testing strategy](../../../docs/ai/TESTING_STRATEGY.md).
Trace [fakes.dart](../../../test/support/fakes.dart), [failure_mapper.dart](../../../lib/features/ssh/data/failure_mapper.dart), [terminal_session.dart](../../../lib/features/sessions/application/terminal_session.dart).

## Workflow

1. Minimize the failing case. Read sanitized stack frames to the first owned call, follow async boundaries, nullability, cancellation and BuildContext validity. Compare platform adapters with fakes.
2. Form a falsifiable hypothesis and change one variable at a time. Add a failing test where possible before fixing the responsible boundary. Preserve typed failures and cleanup.
3. Re-run the reproduction, nearby flows and analysis. Avoid arbitrary delays, swallowed exceptions, blanket null assertions and retries that hide the fault.

## Verification and output

Report root cause with path and line, trigger, evidence before/after and remaining uncertainty. If unreproduced, give the next discriminating check.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Felsök att terminalen fryser efter skärmrotation.”

Related guidance when needed — [dart-fix-runtime-errors](../dart-fix-runtime-errors/SKILL.md).
