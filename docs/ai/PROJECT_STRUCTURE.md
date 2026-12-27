# Where changes belong

One tracked Flutter app at the repository root. No nested app manifest or monorepo manager was found. Follow actual neighbors before adding a folder.

| Start here | Responsibility |
| --- | --- |
| [main](../../lib/main.dart), [app](../../lib/app) | Bootstrap, license registration, router, shell, app version and device coordination |
| [core](../../lib/core) | Navigation paths, local storage, device contracts, IDs and date formatting |
| [design_system](../../lib/design_system) | AppTheme, tokens and shared widgets |
| [connections](../../lib/features/connections), [ssh](../../lib/features/ssh) | Address parsing, profiles, probe, authentication, host trust, key material and transport |
| [sessions](../../lib/features/sessions), [demo](../../lib/features/demo) | Session ownership, switching, simulated connector and shell |
| [terminal](../../lib/features/terminal), [editor](../../lib/features/editor), [keyboard](../../lib/features/keyboard) | Viewport, input safety, drafts, selection, gestures and modifier state |
| [history](../../lib/features/history), [snippets](../../lib/features/snippets) | Per-connection history, saved commands and picker |
| [app_lock](../../lib/features/app_lock), [settings](../../lib/features/settings) | Lock lifecycle and local preferences |
| [l10n](../../lib/l10n), [fonts](../../assets/fonts) | English and Swedish messages, font binaries and licenses |
| [Android](../../android/app/src/main), [iOS](../../ios/Runner) | App metadata, native integrations and platform assets |
| [test](../../test), [integration_test](../../integration_test), [test_ssh](../../test_ssh) | Local unit/widget tests, device tests and isolated OpenSSH harness |
| [tool](../../tool), [AI checks](../../tool/ai), [skills](../../.agents/skills), [links](../../.claude/skills) | Existing SSH runner, project checks, canonical skills and aliases |

Generated and tracked outputs include [Drift rows](../../lib/core/storage/app_database.g.dart) and [localizations](../../lib/l10n/generated). Change source definitions and review generated output only in relevant development tasks. Ignore build caches as project evidence.
