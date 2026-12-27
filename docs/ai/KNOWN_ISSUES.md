# Confirmed limits

See [initial report](INITIAL_HEALTH_REPORT.md) for measurement scope and roadmap (`docs/ROADMAP.md`) for manual testing. Re-evaluate these entries after platform changes.

| Scope | Observation | Exit condition |
| --- | --- | --- |
| Android distribution | The [release build type](../../android/app/build.gradle.kts) uses the debug key. | Inspect signed distribution artifact and verify correct certificate without exposing it. |
| iOS feature parity | [DeviceService](../../lib/core/platform/device_service.dart) selects UnsupportedDeviceService outside Android. Screen protection, wake behavior and service control have no equivalent through this bridge. | Document supported capabilities and verify actual behavior on device. |
| iOS authentication | [Info.plist](../../ios/Runner/Info.plist) has no NSFaceIDUsageDescription. [Plugin instructions](https://pub.dev/packages/local_auth_darwin) require it for Face ID. | Confirm target support, localized purpose and device behavior on a suitable iPhone. No crash was reproduced here. |
| History | [Secret recognition](../../lib/features/terminal/domain/terminal_text.dart) is heuristic. Unusual sensitive strings may escape detection. | Keep private sessions and conservative defaults. Extend synthetic regression coverage as needed. |
| Design | [App root](../../lib/app/shelltakt_app.dart) selects dark mode. No completed light mode identified. | Treat a light theme as new design work. |

Do not turn untested iOS, device performance, accessibility or CI status into confirmed bugs.
