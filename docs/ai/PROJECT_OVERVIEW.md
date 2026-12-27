# ShellTakt at a glance

ShellTakt is a mobile SSH terminal with a local command editor. Android is the primary target. A checked-in iOS project does not establish feature parity. Start with the [manifest](../../pubspec.yaml) and [Swedish guide](USER_GUIDE_SV.md).

## Behaviors to preserve

- Use the demo to exercise the editor without opening a socket. [DemoConnector](../../lib/features/demo/demo_connector.dart) and its local shell simulate the remote boundary.
- Saved profiles, quick connections and demo differ in persistence. Check [ConnectionProfileX](../../lib/features/connections/domain/connection_profile_x.dart) before adding storage or history.
- Each [session](../../lib/features/sessions/application/terminal_session.dart) owns its terminal, draft and modifiers. Editor mode separates composition from Run. Direct input is sent to the active shell. Reconnecting must never repeat an earlier command.
- Snippets and history may contain sensitive text. Keep them out of telemetry, logs, prompts, screenshots and automatic execution. Credentials use a separate store.
- The user chooses their own SSH endpoint. No first-party account, cloud sync or application backend was identified.

## Entry points for agents

Read [project instructions](../../AGENTS.md) first. Use the [skill index](SKILLS_INDEX.md) for ambiguous tasks, [code map](PROJECT_STRUCTURE.md) for ownership, [technical inventory](TECH_STACK.md) for platform limits and [workflow](DEVELOPMENT_WORKFLOW.md) for delivery. See [health](PROJECT_HEALTH.md) for evidence, [known issues](KNOWN_ISSUES.md) for confirmed constraints and [debt](TECHNICAL_DEBT.md) for proposed follow-up.

## Companion guides

The working tree also contains an expanded README, a changelog and engineering guides under `docs/`. These were contributed separately during installation. Where available, use them as the canonical product documentation. The paths in backticks refer to that companion set and may be absent from an isolated checkout of this package. The linked AI guides and code references work independently.
