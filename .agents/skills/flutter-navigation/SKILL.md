---
name: flutter-navigation
description: "Change ShellTakt go_router paths, tab stacks, back gestures, deep links, route state or guarded screens."
---

# Route screens without losing sessions

Identify source, destination, id lifetime and return path. Check native declarations before assuming app or universal links exist.

## ShellTakt context

For implementation details see [architecture](../../../docs/ai/ARCHITECTURE.md).
Trace [routes.dart](../../../lib/core/navigation/routes.dart), [router.dart](../../../lib/app/router.dart), [app_shell.dart](../../../lib/app/app_shell.dart), [app_lock_gate.dart](../../../lib/features/app_lock/app_lock_gate.dart).

## Workflow

1. Add locations to Routes and wire screens in routerProvider. Choose an indexed branch or a full-screen route. Pass ids and resolve current state. Avoid secrets in URLs and handle absent extras.
2. Preserve branch reselection and PopScope back to the first tab. Back exits full screen first. Popping TerminalScreen must not close the session. Validate invalid or expired IDs, locked UI and untrusted external input.
3. Test nested navigation, editor draft retention and not-found recovery. Check Android predictive back and iOS swipe on devices when available. Gate sensitive actions at the real authority.

## Verification and output

Supply a path and back-behavior matrix with widget and device evidence. Check [tab tests](../../../test/screens/settings_test.dart) and [terminal tests](../../../test/screens/terminal_test.dart).
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Förklara bakåtnavigeringen från terminalens historik till anslutningarna.”

Optional references only when applicable to the requested change — [flutter-setup-declarative-routing](../flutter-setup-declarative-routing/SKILL.md).
