---
name: flutter-localization
description: "Change ShellTakt ARB translations, plurals, locale selection, date and number formatting or investigate missing localized text."
---

# Maintain Swedish and English UI

Identify the string, screen and locales. Follow English template keys, Swedish translations and nullable language preference.

## ShellTakt context

For implementation details see [coding standards](../../../docs/ai/CODING_STANDARDS.md).
Trace [l10n.yaml](../../../l10n.yaml), [app_en.arb](../../../lib/l10n/app_en.arb), [app_sv.arb](../../../lib/l10n/app_sv.arb), [time_format.dart](../../../lib/core/utils/time_format.dart), [app_info_test.dart](../../../test/app_info_test.dart).

## Workflow

1. Update both ARBs with matching message keys, placeholders and ICU plural semantics. Use AppLocalizations for visible UI, tooltips, errors and notifications. Keep commands and protocol bytes literal.
2. Use intl with the chosen locale for dates, numbers and currency where applicable. Test local midnight, year boundary and time zone conversion. Review long text and directionality without changing terminal data.
3. For authorized string edits run flutter gen-l10n and inspect generated diffs. Never hand-edit generated files. Check language fallback and translations on screen. RTL support requires separate verification.

## Verification and output

Run flutter test --no-pub test/app_info_test.dart and relevant widget tests. Return changed keys, locales, generation status and any untranslated cases.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Kontrollera pluralformerna för antalet anslutna sessioner på svenska och engelska.”

Optional references only when applicable to the requested change — [flutter-setup-localization](../flutter-setup-localization/SKILL.md).
