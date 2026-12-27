---
name: flutter-ci-cd
description: "Inspect or plan ShellTakt CI checks, pull request gates, mobile build jobs, caches and artifacts without deploying."
---

# Design safe verification jobs

Recheck tracked workflows and user constraints. The project uses GitHub Actions, and every change is checked by [checks.yml](../../../.github/workflows/checks.yml).

## ShellTakt context

For implementation details see [project rules](../../../AGENTS.md).
Trace [action.yml](../../../.github/actions/flutter/action.yml), [ssh_check.sh](../../../tool/ssh_check.sh), [check.dart](../../../tool/ai/check.dart), [pubspec.lock](../../../pubspec.lock), [build.gradle.kts](../../../android/app/build.gradle.kts), [project.pbxproj](../../../ios/Runner.xcodeproj/project.pbxproj).

## Workflow

1. Specify PR and branch triggers, least privilege, a pinned SDK and actions pinned to a commit. In clean runners restore locked dependencies in a dedicated step and check for lock drift. Cache by OS, SDK and lock digest.
2. Separate analysis, reviewed tests and unsigned build verification. Use macOS for iOS. The SSH check only talks to its own servers on the runner and belongs in the default job. Keep manual screenshot exporters and emulators out of it. Fail on missing prerequisites and preserve exit codes.
3. Keep signing, untrusted PRs and distribution separate. Never expose secrets to forks or cache user data, key files, SSH fixtures or raw logs. Limit sanitized artifact retention.

## Verification and output

Return a job graph, runner needs, commands and evidence from local checks. Distinguish proposed jobs from observed CI. No external activation or upload without authorization.
For changes use the [development guide](../../../docs/DEVELOPMENT.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Lägg till en kontroll av genererad kod i PR-flödet för ShellTakt.”

Related guidance when needed — [flutter-testing](../flutter-testing/SKILL.md).
