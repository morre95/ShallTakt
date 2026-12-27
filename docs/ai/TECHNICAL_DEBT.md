# Technical debt hypotheses

These are review candidates, separate from [confirmed limitations](KNOWN_ISSUES.md). Keep roadmap (`docs/ROADMAP.md`) authoritative for product priorities.

| Priority | Evidence | Next decision and verification |
| --- | --- | --- |
| High | [KeyRepository](../../lib/features/ssh/data/key_repository.dart) writes key material before the metadata insert and removes the row before secret cleanup. [ConnectionRepository](../../lib/features/connections/data/connection_repository.dart) removes a password before deleting a profile. Separate stores cannot share a Drift transaction. | Inject each failure in memory. Check for orphaned records or partial removal and design idempotent recovery using synthetic fixtures. No destructive cleanup by default. |
| Medium | [SettingsController](../../lib/features/settings/application/settings_controller.dart) updates state before the preferences write finishes. [DeviceSync](../../lib/app/device_sync.dart) ignores platform Future errors. | Verify storage failures and service state divergence through fakes. Decide which failures need user-visible retry. |
| Medium | [TerminalSession](../../lib/features/sessions/application/terminal_session.dart) coordinates transport, timers, decoding, input and controllers. | Characterize races and measure scrollback cost first. Extract a boundary only with demonstrated benefit and lifecycle tests. |
| Medium | No tracked CI pipeline or verified coverage baseline found. | Define PR analysis and safe test jobs with pinned SDK and protected runner boundaries. Confirm provider and external configuration before enabling. |

For each accepted item record responsible module, reproduction, decision and outcome. Move reproduced defects into the issue list with a failing test or other concrete evidence.
