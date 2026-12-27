---
name: flutter-terminal-input
description: "Change ShellTakt editor and direct input, paste review, xterm key or mouse encoding, selection and command history safety."
---

# Protect terminal input semantics

Identify input source, mode, selection, modifiers and terminal flags. Use synthetic text and a FakeTransport. Never send test input to a remote shell.

## ShellTakt context

For implementation details see [security guidelines](../../../docs/ai/SECURITY_GUIDELINES.md).
Trace [terminal_text.dart](../../../lib/features/terminal/domain/terminal_text.dart), [terminal_actions.dart](../../../lib/features/terminal/presentation/terminal_actions.dart), [command_editor_controller.dart](../../../lib/features/editor/application/command_editor_controller.dart), [terminal_session.dart](../../../lib/features/sessions/application/terminal_session.dart).

## Workflow

1. Trace editor insertion separately from direct input. Respect one-shot modifiers, application cursor and mouse mode. Preserve Unicode, line endings and bracketed paste rules across the encoder boundary.
2. Keep clipboard access user initiated. Review multiline, trailing break and stripped controls before direct paste. Preserve explicit Run or configured shortcut, draft retention when disconnected and privacy filters for history.
3. Assert exact bytes or zero writes for cancellation, review and editor-only operations. Check full-screen scrolling, modifier reset, focus and selection without logging payloads.

## Verification and output

Run test/terminal, test/editor and test/screens/terminal_test.dart. Report a mode-by-event table of visible change, write count and history effect.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Förklara varför en flerradig inklistring måste granskas i direktläge.”

Related guidance when needed — [dart-add-unit-test](../dart-add-unit-test/SKILL.md), [flutter-add-widget-test](../flutter-add-widget-test/SKILL.md).
