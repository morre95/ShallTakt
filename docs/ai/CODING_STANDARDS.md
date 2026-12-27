# Coding conventions

Follow the [project rules](../../AGENTS.md) and [analysis configuration](../../analysis_options.yaml). The analyzer includes `package:flutter_lints/flutter.yaml`. Check the current file before assuming custom rules.

- Match neighboring imports and naming. Files use lower_snake_case. Types use UpperCamelCase. Members use lowerCamelCase and providers use a `Provider` suffix. Tests end in `_test.dart`.
- Keep effects out of build. Select narrow state for display, read at event time and use an owned listener for side effects. Check mounted state after asynchronous gaps. Cancel resources where they are owned.
- Represent transport failures with [ConnectionFailure](../../lib/features/ssh/domain/connection_failure.dart). Keep sensitive raw exceptions out of text, reports and logs. Preserve user cancellation as its own outcome.
- Prefer existing theme components and [localization configuration](../../l10n.yaml). Match ICU placeholder names and meanings in [English](../../lib/l10n/app_en.arb) and [Swedish](../../lib/l10n/app_sv.arb). Use [time helpers](../../lib/core/utils/time_format.dart) for calendar boundaries. Check locale selection, long text and plural forms.
- Edit the sources of tracked generated code. Follow generation instructions (`docs/DEVELOPMENT.md`) only for changes that need them. Review diffs of generated outputs.
- Keep code and technical documentation in English. Use Swedish for owner communication, the handbook and requested reports. Never include machine credentials or private server details.
