---
name: flutter-code-review
description: "Review a ShellTakt patch or Git diff for concrete regressions, security, architecture, test, performance and platform risks."
---

# Review a bounded diff

Identify base, target, staged, unstaged and untracked scope. Keep review read-only unless fixes were requested. Avoid secrets in diff output.

## ShellTakt context

For implementation details see [coding standards](../../../docs/ai/CODING_STANDARDS.md).
Trace [features](../../../lib/features), [test](../../../test), [android](../../../android), [ios](../../../ios).

## Workflow

1. Trace changed behavior through call sites and tests. Check session ownership, trust and history, permissions, routing, data compatibility, rendering and localization only where affected.
2. For each candidate establish triggering inputs, reachability, consequence and evidence in changed lines. Separate pre-existing issues, unsupported guesses and style preferences.
3. Check applicable tests and analysis safely. State gaps when the patch cannot run. Avoid mechanical autofix during review.

## Verification and output

Lead with findings ordered Critical, High, Medium, Low, Improvement. Give file and line, scenario, impact, recommended solution and regression test. If none, state residual risks.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Granska diffen för sessionshanteringen och prioritera konkreta fel.”

Only if asked to add a regression test — [dart-add-unit-test](../dart-add-unit-test/SKILL.md).
