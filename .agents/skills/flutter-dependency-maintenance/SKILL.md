---
name: flutter-dependency-maintenance
description: "Audit or upgrade ShellTakt SDKs, Dart packages, native toolchains and deprecated APIs with compatibility and rollback checks."
---

# Plan a bounded upgrade

Identify the requested package, current constraints, lock, SDK and target platforms. Keep a check-only request read-only.

## ShellTakt context

For implementation details see [dependency policy](../../../docs/ai/DEPENDENCY_POLICY.md).
Trace [pubspec.yaml](../../../pubspec.yaml), [pubspec.lock](../../../pubspec.lock), [settings.gradle.kts](../../../android/settings.gradle.kts), [gradle-wrapper.properties](../../../android/gradle/wrapper/gradle-wrapper.properties), [project.pbxproj](../../../ios/Runner.xcodeproj/project.pbxproj).

## Workflow

1. Compare dart tool/ai/check.dart deps and outdated with official changelogs via Context7 and primary release notes. Separate resolvable, latest, transitive and deprecated APIs.
2. Map Android SDK, AGP, Gradle, Kotlin and JDK compatibility or Swift, SPM, deployment target and CocoaPods if present. Treat the exact dartssh2 pin as a separate review.
3. For an authorized upgrade group related changes narrowly. Plan migration and rollback including generated files, lock and data compatibility. Inspect diff before builds.

## Verification and output

Report a version matrix and breakage risks. Require relevant tests, analysis and platform evidence before claiming compatibility.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Inventera vilka beroenden som kan uppdateras utan nya versionskrav.”

Optional references only when applicable to the requested change — [dart-resolve-package-conflicts](../dart-resolve-package-conflicts/SKILL.md).
