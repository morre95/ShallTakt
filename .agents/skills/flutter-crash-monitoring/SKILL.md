---
name: flutter-crash-monitoring
description: "Triage ShellTakt production crash reports, symbolication and trends or design privacy-safe diagnostics for Flutter and native errors."
---

# Triage sanitized failures

Use only sanitized stack frames, platform, build and occurrence counts. Verify installed handlers first. Baseline has no identified Sentry or Crashlytics pipeline.

## ShellTakt context

For implementation details see [security guidelines](../../../docs/ai/SECURITY_GUIDELINES.md).
Trace [main.dart](../../../lib/main.dart), [connection_failure.dart](../../../lib/features/ssh/domain/connection_failure.dart), [failure_mapper.dart](../../../lib/features/ssh/data/failure_mapper.dart), [secure_store.dart](../../../lib/core/storage/secure_store.dart).

## Workflow

1. Separate expected ConnectionFailure outcomes from unhandled FlutterError, asynchronous and platform exceptions. Group by first actionable frame, version and device class. Preserve existing error handlers.
2. Use matching symbol files locally if available. Rank by user impact, frequency and confidence. Avoid extrapolating rates without denominators.
3. For requested instrumentation whitelist fields such as failure kind and build. Exclude terminal output, host, user, key, clipboard and credentials. Check consent, retention and synthetic redaction before any collection.

## Verification and output

Report grouped incidents, reproduction leads, verified trend window, missing symbols and follow-up checks. Do not install telemetry as part of triage.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Gruppera anonymiserade krascher från terminalen per version.”

Related guidance when needed — [dart-fix-runtime-errors](../dart-fix-runtime-errors/SKILL.md).
