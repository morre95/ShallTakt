# Selecting the smallest useful test

Consult testing instructions and historical runs (`docs/TESTING.md`). Use [commands](COMMANDS.md) for the read-only installation workflow. Historical results cannot establish the state of a new checkout.

| Risk | Where and what to prove |
| --- | --- |
| Wrong trust or credential use | [Verifier](../../test/ssh/host_key_verifier_test.dart), [dialogs](../../test/screens/host_key_dialogs_test.dart), [key file](../../test/ssh/key_file_test.dart). Reject changes without consent, preserve originals and isolate temporary copies. |
| Timing and cancellation | [Connection tester](../../test/connections/connection_tester_test.dart) and [sessions](../../test/sessions/terminal_session_test.dart). Use fake time, late completion and transport counts. No replay. |
| Unexpected input | [Encoders](../../test/terminal), [editor](../../test/editor), [keyboard](../../test/keyboard), [screen](../../test/screens/terminal_test.dart). Assert exact synthetic bytes, no unintended writes, draft retention and modifier reset. |
| Storage and privacy | [Connection repository](../../test/connections/connection_repository_test.dart), [history](../../test/history) and [keys](../../test/ssh/key_repository_test.dart). Exercise relationships, retention and injected failures in memory. |
| UI and locales | [Screen tests](../../test/screens), [version and ARB parity](../../test/app_info_test.dart). Verify both rendered languages separately. Key parity alone cannot validate translations. |

[TestApp](../../test/support/app.dart) injects preferences, database and [fakes](../../test/support/fakes.dart) and starts in Swedish. Use `app.settle()` for a blinking cursor. [Font setup](../../test/flutter_test_config.dart) loads application fonts. Keep synthetic inputs and isolate test resources. No tracked golden comparisons or current coverage measurement identified. For a golden pin device, fonts, locale and scale, review images deliberately and never update baselines to conceal a failure.

Review new files before adding them to the explicit allowlist in [check.dart](../../tool/ai/check.dart). Exclude unreviewed output writers. [OpenSSH harness](../../tool/ssh_check.sh) starts a separate loopback daemon. [Device tests](../../integration_test) can touch device storage. Use a disposable emulator for native tests and separate these jobs from routine checks.
