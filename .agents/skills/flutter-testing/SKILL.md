---
name: flutter-testing
description: "Design ShellTakt regression, unit, widget, integration, coverage and visual tests with isolated fixtures and fakes."
---

# Choose and implement tests

Name the behavior and failure that would catch a regression. Select the lowest layer that observes it.

## ShellTakt context

For implementation details see [testing strategy](../../../docs/ai/TESTING_STRATEGY.md).
Trace [app.dart](../../../test/support/app.dart), [fakes.dart](../../../test/support/fakes.dart), [builders.dart](../../../test/support/builders.dart), [flutter_test_config.dart](../../../test/flutter_test_config.dart).

## Workflow

1. Use pure Dart assertions for encoders, in-memory Drift for repositories and TestApp for UI. Override connector, authenticator, storage and device boundaries. Prefer existing fakes to new mocking dependencies.
2. Cover cancellation, duplicate actions, network loss and empty/error states. Control time for retry paths and dispose resources. Keep fixtures synthetic. For a golden, pin fonts, device and locale and review the image.
3. Inspect new tests before running. Exclude any screenshot exporters with hardcoded output paths from automated suites and isolate emulator and SSH harnesses. Never weaken assertions to silence failures.

## Verification and output

Run the focused file with flutter test --no-pub, then the safe subset. Report pass/fail/skip and evidence. Only quote coverage from measured reports.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Skriv ett regressionstest för favoritsorteringen i anslutningslistan.”

Related guidance when needed — [dart-add-unit-test](../dart-add-unit-test/SKILL.md), [flutter-add-widget-test](../flutter-add-widget-test/SKILL.md), [flutter-add-integration-test](../flutter-add-integration-test/SKILL.md), [dart-collect-coverage](../dart-collect-coverage/SKILL.md).
