---
name: flutter-accessibility
description: "Check ShellTakt semantics, TalkBack, VoiceOver, keyboard focus, contrast, target sizes, text scaling and reduced motion."
---

# Audit mobile interaction

Choose an interaction and platform. Obtain applicable WCAG 2.2 criteria and current Android and Apple guidance. A visual review alone cannot confirm assistive access.

## ShellTakt context

For implementation details see [design system](../../../docs/ai/DESIGN_SYSTEM.md).
Trace [terminal_key.dart](../../../lib/features/keyboard/presentation/terminal_key.dart), [pulse_indicator.dart](../../../lib/design_system/components/pulse_indicator.dart), [form_fields.dart](../../../lib/design_system/components/form_fields.dart), [app_lock_gate.dart](../../../lib/features/app_lock/app_lock_gate.dart).

## Workflow

1. Inspect labels, values, actions, errors and focus order. Ensure status has a non-color cue, app lock excludes underlying focus and secret fields never announce values.
2. Measure actual hit areas and contrast on dark and AMOLED. Exercise large text, landscape, external keyboard and disabled animations. Keep assistant navigation distinct from keys sent to the shell.
3. Use widget semantics and Flutter accessibility guidelines where supported. Walk the same flow with TalkBack and VoiceOver when devices are available.

## Verification and output

Report criterion, screen, observed barrier, correction, regression check and device gaps. Include test/screens/responsive_test.dart results where relevant.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Granska hur TalkBack läser upp modifierartangenterna.”

Related guidance when needed — [flutter-add-widget-test](../flutter-add-widget-test/SKILL.md), [flutter-build-responsive-layout](../flutter-build-responsive-layout/SKILL.md).
