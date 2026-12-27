---
name: flutter-maintenance
description: "Run or plan a periodic ShellTakt maintenance review and write a dated, prioritized report. Defaults to analysis and reporting."
---

# Coordinate scheduled maintenance

Establish date, revision, worktree state, environment and last report. Keep fixes separate until requested.

## ShellTakt context

For implementation details see [development workflow](../../../docs/ai/DEVELOPMENT_WORKFLOW.md).
Trace [PROJECT_HEALTH.md](../../../docs/ai/PROJECT_HEALTH.md), [TECHNICAL_DEBT.md](../../../docs/ai/TECHNICAL_DEBT.md), [check.dart](../../../tool/ai/check.dart).

## Workflow

1. Run health checks and inspect dependency results. Run the separate online audit when suitable. Review relevant security, platform readiness, performance evidence, technical debt and documentation drift.
2. Use specialists only for affected areas. Rank by evidence, impact and urgency. Distinguish test failure, blocked tooling and unmeasured categories.
3. Create docs/maintenance/YYYY-MM-DD.md with real date, scope, commands, results, trend, action owner if known and next verification. Append a labeled run if it exists. Preserve existing content.

## Verification and output

Report the file and highest risks. For requested fixes verify changes independently and add outcomes without rewriting the baseline.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Genomför månadens underhåll och skriv en daterad rapport utan kodändringar.”

Related guidance when needed — [flutter-project-health](../flutter-project-health/SKILL.md), [flutter-dependency-maintenance](../flutter-dependency-maintenance/SKILL.md).
