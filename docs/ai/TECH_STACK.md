# Technical inventory

Snapshot on 2026-12-27. Versions below are observed, not a new pinning policy. Sources include [manifest](../../pubspec.yaml), [lock](../../pubspec.lock), [Flutter metadata](../../.metadata) and [initial measurements](INITIAL_HEALTH_REPORT.md).

| Area | Evidence and scope |
| --- | --- |
| SDK | Flutter 3.44.1 stable, Dart 3.12.1, DevTools 2.57.0. Manifest Dart `^3.12.1`. Lock requires Dart ≥3.12.1 and <4, Flutter ≥3.44.0. No tracked FVM pin or workspace configuration found. |
| Composition | `flutter_riverpod` 3.5.0, `go_router` 18.2.1, Material widgets, Flutter localization, intl 0.20.2. See [app root](../../lib/app/shelltakt_app.dart). |
| Remote I/O | dartssh2 pinned at 4.5.0, crypto 3.0.8, xterm 4.0.0. [SSH connector](../../lib/features/ssh/data/ssh_connector.dart) opens a PTY, optionally via tmux. No identified first-party REST, GraphQL, WebSocket, Firebase, Supabase or Appwrite client. Transitive packages alone are insufficient evidence. |
| Storage | Drift 2.36.0, drift_flutter 0.3.1, shared_preferences 2.5.6, flutter_secure_storage 11.2.0. [Local tables](../../lib/core/storage/tables.dart), [platform store](../../lib/core/storage/secure_store.dart). |
| Platform | local_auth 3.0.4, file_selector 1.1.0, path 1.9.1, path_provider 2.1.6. SSH password, private key and keyboard-interactive plus separate device authentication. No evidence of OAuth, JWT, refresh or client-managed account roles. |
| Tooling | build_runner 2.15.1, drift_dev 2.36.0, flutter_lints 6.0.0, fake_async 1.3.3, flutter_test, integration_test and in-memory preferences. Generation instructions (`docs/DEVELOPMENT.md`). |

## Platforms

- Android `app.shelltakt.mobile` uses the Flutter Gradle plugin. [App Gradle](../../android/app/build.gradle.kts) delegates compile, target and minimum SDK to Flutter. Installed FlutterExtension.kt gives 36, 36 and 24. Recheck after SDK changes. Java and Kotlin bytecode target 17. [Settings](../../android/settings.gradle.kts) declare AGP 9.0.1 and Kotlin Android plugin 2.3.20. [Wrapper](../../android/gradle/wrapper/gradle-wrapper.properties) specifies Gradle 9.1.0. Release currently uses debug signing.
- [Manifest](../../android/app/src/main/AndroidManifest.xml) requests internet, biometrics, notification and foreground service permissions. The opt-in `specialUse` service provides a local notification. No push service was identified. [DeviceSync](../../lib/app/device_sync.dart) excludes demo sessions.
- iOS [Xcode project](../../ios/Runner.xcodeproj/project.pbxproj) has bundle ID `app.shelltakt.mobile`, deployment target 13.0, Swift language setting 5.0 and a local generated Swift package reference. No tracked Podfile identified. [DeviceService](../../lib/core/platform/device_service.dart) uses a no-op implementation outside Android. Verify Face ID, storage, plugins and signing on macOS.
- Debug, profile and release configuration exists. No tracked custom flavors, distinct dev/staging/prod environments, web or desktop targets identified. No tracked analytics, crash SDK, ads, payments, maps, camera, Bluetooth or AI backend integration found. External CI settings and account access are unknown.
