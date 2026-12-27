# Architecture for change planning

Use the architecture guide (`docs/ARCHITECTURE.md`) for the application model. This page maps the seams to check before a change.

## Ownership and dependencies

The app is feature-first with optional presentation, application, domain and data areas. It uses repositories, typed services and direct provider injection. The code does not enforce a separate use-case class per operation or a strict Clean Architecture boundary. For example [profile extensions](../../lib/features/connections/domain/connection_profile_x.dart) use a generated Drift row, and [SessionManager](../../lib/features/sessions/application/session_manager.dart) composes settings, connectors and history.

| Boundary | Invariant to test |
| --- | --- |
| [Bootstrap](../../lib/main.dart) → [settings](../../lib/features/settings/application/settings_controller.dart) | Inject SharedPreferencesWithCache, disable implicit retries, decode `settings.v1` with fallbacks. State changes before persistence completes. |
| [Router](../../lib/app/router.dart) → [shell](../../lib/app/app_shell.dart) | `StatefulShellRoute.indexedStack` preserves four branches. Connections is initial. Back selects branch zero from other tabs. Full-screen routes use [Routes](../../lib/core/navigation/routes.dart). Resolve session ids at use time. No dedicated deep-link association or route guard was identified in the native files and router. |
| [DeviceSync](../../lib/app/device_sync.dart) → [AppLockGate](../../lib/features/app_lock/app_lock_gate.dart) | Lifecycle lock hides and excludes focus from children while sessions continue. Native effects observe selected settings and remote count. |
| [SessionManager](../../lib/features/sessions/application/session_manager.dart) → [TerminalSession](../../lib/features/sessions/application/terminal_session.dart) | Notifier publishes session list snapshots. Each session is a ChangeNotifier with editor and keyboard controllers. Screen disposal differs from closing the session. Close releases resources and forgets memory history after the last related session. |
| [ShellConnector](../../lib/features/ssh/domain/shell_transport.dart) → [SSH](../../lib/features/ssh/data/ssh_connector.dart) | Choose demo or SSH with a provider family. Pass prompts through ConnectionInteractor. [AttemptTimer](../../lib/features/ssh/data/attempt_timer.dart) pauses during user questions. Map errors to [failure kinds](../../lib/features/ssh/domain/connection_failure.dart). |
| [Transport](../../lib/features/ssh/data/ssh_shell_transport.dart) → session | Drain output, decode UTF-8 across chunks, distinguish lost from exited, reject stale completions. Reconnect with limited exponential delay up to 15 seconds only as allowed by policy. No input replay. |
| [Storage](../../lib/core/storage/app_database.dart) → [history](../../lib/features/history/data/command_history.dart) | Drift schema 1 with foreign keys on. One host trust record per normalized host and port. Deleting a profile cascades history and detaches snippets. Deleting a key nulls profile references. Saved history requires both a saved connection and opt-in. |

Prefer repository streams and narrow Riverpod listeners. Widget-local state is appropriate for ephemeral controls. Use the [decision record](DECISIONS.md) before adding a framework, cross-feature service or new persistence boundary.
