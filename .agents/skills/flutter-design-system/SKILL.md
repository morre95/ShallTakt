---
name: flutter-design-system
description: "Build or adjust ShellTakt components, dark and AMOLED themes, typography, spacing, motion and responsive layouts."
---

# Compose a ShellTakt screen

Identify screen, states, reference and viewport. Preserve existing dark modes. Treat light mode as separate design work.

## ShellTakt context

For implementation details see [design system](../../../docs/ai/DESIGN_SYSTEM.md).
Trace [app_theme.dart](../../../lib/design_system/app_theme.dart), [components](../../../lib/design_system/components), [tokens](../../../lib/design_system/tokens), [shelltakt_app.dart](../../../lib/app/shelltakt_app.dart).

## Workflow

1. Map surfaces and status to context.colors, typography to AppTypography and space to AppSpacing. Keep commands in JetBrains Mono NL. Reuse ShellTaktButton, SecretField, SettingsGroup, ShellTaktCard and ShellTaktDialog where appropriate.
2. Check Material icons, navigation placement, platform insets, keyboard and safe areas. Limit content width and follow PulseIndicator for reduced motion. Avoid global token changes for a single screen.
3. Exercise both palettes with Swedish and English text, large text and landscape. Check pressed, focused, disabled and error states.

## Verification and output

Report reused components and visual checks with sizes. Run test/screens/responsive_test.dart and flag device-only checks.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Anpassa anslutningskorten till AMOLED-temat.”

Related guidance when needed — [flutter-build-responsive-layout](../flutter-build-responsive-layout/SKILL.md), [flutter-fix-layout-issues](../flutter-fix-layout-issues/SKILL.md).
