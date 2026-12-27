---
name: flutter-release-manager
description: "Assess ShellTakt version and build numbers, signing, privacy, store readiness, release notes and rollback for Android and iOS."
---

# Prepare a mobile release

Identify target, candidate revision and last shipped version from evidence. Recheck current official store rules. Never publish or distribute without explicit approval.

## ShellTakt context

For implementation details see [release process](../../../docs/ai/RELEASE_PROCESS.md).
Trace [pubspec.yaml](../../../pubspec.yaml), [app_info.dart](../../../lib/app/app_info.dart), [app_info_test.dart](../../../test/app_info_test.dart), [build.gradle.kts](../../../android/app/build.gradle.kts), [Info.plist](../../../ios/Runner/Info.plist).

## Workflow

1. Reconcile semantic version, build number, About, store history, changelog and localized notes. Verify effective SDK targets, app IDs, signing identity without key material, Face ID purpose, background service and privacy disclosures.
2. Run dart tool/ai/check.dart release plus applicable analysis and tests. Block distribution with debug signing. Verify AAB and signed Archive on suitable hosts only when in scope.
3. Plan internal validation, Play Console and App Store Connect or TestFlight steps, staged rollout, stop criteria and compatible recovery build. Keep submission separate.

## Verification and output

Return a dated go/no-go checklist per platform, blockers, unknowns, rollback plan and draft release notes. Do not equate static checks with signed artifacts.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Bedöm om ShellTakt kan skickas till TestFlight.”

Related guidance when needed — [flutter-testing](../flutter-testing/SKILL.md).
