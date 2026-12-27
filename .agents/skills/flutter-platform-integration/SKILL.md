---
name: flutter-platform-integration
description: "Handle ShellTakt MethodChannel, permissions, native Android foreground service, file picker, screen flags and iOS capability gaps."
---

# Bridge Flutter and mobile platforms

Identify target OS, lifecycle event, minimum version and capability. Check Flutter plugin support and current platform requirements before edits.

## ShellTakt context

For implementation details see [architecture and packages](../../../docs/ARCHITECTURE.md).
Trace [device_service.dart](../../../lib/core/platform/device_service.dart), [device_sync.dart](../../../lib/app/device_sync.dart), [AndroidManifest.xml](../../../android/app/src/main/AndroidManifest.xml), [mobile](../../../android/app/src/main/kotlin/app/shelltakt/mobile), [Info.plist](../../../ios/Runner/Info.plist).

## Workflow

1. Trace method name, argument types, result and errors through DeviceService and MainActivity. Preserve explicit unsupported behavior on iOS. Check Swift and Info.plist if expanding it.
2. Verify permission denial, opt-in and service stop at zero remote sessions. Keep demo sessions excluded. The foreground notification is local. Do not introduce push, GPS, camera or extra permissions speculatively.
3. For file access preserve original files and synthetic temporary-copy tests. Exercise background, resume and task removal. Keep backups excluded and notifications free of endpoint data.

## Verification and output

Return a platform matrix of implemented, denied, unsupported and device-verified cases. Pair FakeDeviceService tests with native evidence where possible.
For changes use the [development guide](../../../docs/DEVELOPMENT.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Kartlägg när Androids SessionService ska starta och stoppas.”

Related guidance when needed — [flutter-add-integration-test](../flutter-add-integration-test/SKILL.md).
