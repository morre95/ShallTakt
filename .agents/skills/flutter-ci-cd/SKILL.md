---
name: flutter-ci-cd
description: "Inspect or plan ShellTakt CI checks, pull request gates, mobile build jobs, caches and artifacts without deploying."
---

# Design safe verification jobs

Recheck tracked workflows and user constraints. No provider is established by the baseline. Offer a provider-neutral job plan when the target is unknown.

## ShellTakt context

For implementation details see [development workflow](../../../docs/ai/DEVELOPMENT_WORKFLOW.md).
Trace [check.dart](../../../tool/ai/check.dart), [pubspec.lock](../../../pubspec.lock), [build.gradle.kts](../../../android/app/build.gradle.kts), [project.pbxproj](../../../ios/Runner.xcodeproj/project.pbxproj).

## Workflow

1. Specify PR and branch triggers, least privilege and pinned SDK. In clean runners restore locked dependencies in a dedicated step and check for lock drift. Cache by OS, SDK and lock digest.
2. Separate analysis, reviewed tests and unsigned build verification. Use macOS for iOS. Exclude any manual screenshot exporters and SSH harnesses from the default job. Fail on missing prerequisites and preserve exit codes.
3. Keep signing, untrusted PRs and distribution separate. Never expose secrets to forks or cache user data, key files, SSH fixtures or raw logs. Limit sanitized artifact retention.

## Verification and output

Return a job graph, runner needs, commands and evidence from local checks. Distinguish proposed jobs from observed CI. No external activation or upload without authorization.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Föreslå ett leverantörsneutralt PR-flöde för ShellTakt.”

Related guidance when needed — [flutter-testing](../flutter-testing/SKILL.md).
