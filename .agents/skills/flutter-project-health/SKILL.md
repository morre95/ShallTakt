---
name: flutter-project-health
description: "Measure ShellTakt project status and trends across analysis, tests, dependencies, architecture, builds, documentation and release readiness."
---

# Assess engineering health

Identify the revision, environment and comparison period. Use this for a snapshot. Periodic reporting has its own workflow.

## ShellTakt context

For implementation details see [project health](../../../docs/ai/PROJECT_HEALTH.md).
Trace [INITIAL_HEALTH_REPORT.md](../../../docs/ai/INITIAL_HEALTH_REPORT.md), [KNOWN_ISSUES.md](../../../docs/ai/KNOWN_ISSUES.md), [check.dart](../../../tool/ai/check.dart).

## Workflow

1. Run dart tool/ai/check.dart health after reviewing the test set. Check the separate release and dependency results when relevant. Record actual exit codes, totals, scope and omissions. Skip automatic fixes and configuration changes during checks.
2. Use Healthy, Warning, Critical or Not verified per metric with documented thresholds. Separate native readiness from Dart test results. Never invent coverage, compatibility or a composite score.
3. Compare only equivalent commands, platforms and test sets. Label unexplained changes for investigation. Keep dated baselines intact.

## Verification and output

Return evidence, status, changes since comparable run and ordered next actions. Mark unavailable checks explicitly even if other checks pass.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Ge mig en mätbar nulägesbild av ShellTakt utan att ändra appen.”

Optional references only when applicable to the requested change — [dart-run-static-analysis](../dart-run-static-analysis/SKILL.md).
