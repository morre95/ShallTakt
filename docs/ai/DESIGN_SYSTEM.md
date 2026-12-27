# UI implementation checklist

Use the visual system (`docs/DESIGN_SYSTEM.md`), component catalog (`docs/COMPONENTS.md`) and design map (`docs/FIGMA.md`). Confirm implementation in [AppTheme](../../lib/design_system/app_theme.dart). Installed Flutter 3.44.1 defaults to Material 3. No explicit `useMaterial3` switch is set here.

| Decision | Reuse |
| --- | --- |
| Surfaces and accents | [AppColors](../../lib/design_system/tokens/app_colors.dart) via `context.colors`. Dark background #080B10, AMOLED #000000, primary #64F5BC, secondary #B49AFF. [App root](../../lib/app/shelltakt_app.dart) forces dark mode. Light remains planned. |
| Text and terminal | [AppTypography](../../lib/design_system/tokens/app_typography.dart) uses Inter and JetBrains Mono NL. Keep code glyphs literal. [Terminal palettes](../../lib/design_system/tokens/terminal_palettes.dart) distinguish default, high contrast and muted. |
| Geometry | [Dimensions](../../lib/design_system/tokens/app_dimensions.dart) define AppSpacing, AppRadius and AppSizes. General target 48, terminal key 40 with row 44, content width 640 and dialog width 400. Verify actual hit boxes separately. |
| Controls | [Buttons](../../lib/design_system/components/buttons.dart), [fields](../../lib/design_system/components/form_fields.dart) and [settings rows](../../lib/design_system/components/settings_rows.dart). Choose SecretField for credentials and localized labels for Material icons. |
| States and actions | [Surfaces](../../lib/design_system/components/surfaces.dart) provide ShellTaktCard, LoadingView, StateMessage and ErrorView. [Dialogs](../../lib/design_system/components/dialogs.dart) provide confirmation, sheets and option pickers. Use [PulseIndicator](../../lib/design_system/components/pulse_indicator.dart) for status and reduced motion. |

Check branch versus full-screen placement, keyboard insets, TalkBack and VoiceOver, hardware focus, large text, reduced motion and both locales. Run [responsive tests](../../test/screens/responsive_test.dart) and inspect real devices where available. Apply [WCAG 2.2](https://www.w3.org/TR/WCAG22/) as relevant to contrast, focus, names, motion and targets alongside [Flutter checks](https://docs.flutter.dev/ui/accessibility/accessibility-testing), [Android guidance](https://developer.android.com/guide/topics/ui/accessibility/principles) and [Apple guidance](https://developer.apple.com/design/human-interface-guidelines/accessibility). Record actual barriers and untested cases.
