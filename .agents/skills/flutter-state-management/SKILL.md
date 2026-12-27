---
name: flutter-state-management
description: "Trace Riverpod providers, notifier lifetimes, local state, stale asynchronous updates or redundant rebuilds in ShellTakt."
---

# State ownership and updates

Find the event, visible state and owner. Use performance profiling separately for frame-time attribution.

## ShellTakt context

For implementation details see [architecture](../../../docs/ai/ARCHITECTURE.md).
Trace [main.dart](../../../lib/main.dart), [settings_controller.dart](../../../lib/features/settings/application/settings_controller.dart), [session_manager.dart](../../../lib/features/sessions/application/session_manager.dart), [device_sync.dart](../../../lib/app/device_sync.dart).

## Workflow

1. Classify widget-local draft, session ChangeNotifier, shared NotifierProvider or repository StreamProvider. Keep preferences injected and root retries disabled. Require an architectural rationale for any new state library.
2. Watch reactive values narrowly with select where helpful. Read for commands, listen for side effects and handle loading, empty, failure and success. Trace invalidation and late results after navigation or a second request.
3. Dispose owned listeners and containers. Check racing preference writes and rapid open/close with controlled futures. A screen must not dispose a shared session.

## Verification and output

List owner, transitions and teardown. Prove latest-state and isolation behavior with ProviderContainer overrides or TestApp, including a failure path.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Spåra varför antalet öppna sessioner visas fel efter stängning.”

Related guidance when needed — [flutter-add-widget-test](../flutter-add-widget-test/SKILL.md).
