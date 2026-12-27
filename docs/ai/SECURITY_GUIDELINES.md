# Defensive review checklist

Read the security model and limitations (`docs/SECURITY.md`). Use applicable [OWASP MASVS](https://mas.owasp.org/MASVS/) areas as review categories. Passing a subset is insufficient for a compliance claim.

| Area | Inspect and verify |
| --- | --- |
| NETWORK, AUTH | [SSH attempt](../../lib/features/ssh/data/ssh_connector.dart) and [host verification](../../lib/features/ssh/data/trusted_host_repository.dart). Check prior trust by normalized host and port. Unknown or changed keys require a user decision before sending credentials. A changed key requires comparison and deliberate replacement. Preserve algorithm preferences and the reviewed library pin. |
| AUTH, PLATFORM | [Device authentication](../../lib/core/platform/authenticator.dart), [app lock](../../lib/features/app_lock/app_lock_gate.dart) and [device service](../../lib/core/platform/device_service.dart). Test cancel, background and denied permissions. App lock hides UI, the SSH server authorizes remote access. No account tokens identified. |
| STORAGE, PRIVACY | [SecureStore](../../lib/core/storage/secure_store.dart) holds passwords, passphrases and private keys. Android reset on error is disabled. iOS Keychain uses first unlock on this device. Check failures across database and store separately. [Backup rules](../../android/app/src/main/res/xml/data_extraction_rules.xml) exclude Android data. Verify iOS separately. |
| CODE, PLATFORM | [Key import](../../lib/features/ssh/data/key_file.dart) limits size and checks resolved paths before deleting temporary copies. Check invalid UTF-8, cancellation and originals outside the cache with synthetic files. Never read a real private key for diagnostics. |
| PRIVACY | [Terminal text](../../lib/features/terminal/domain/terminal_text.dart) filters controls and detects possible secrets heuristically. Review risky pastes in direct mode and keep editor drafts unsent. Do not persist direct keystrokes or record private commands. Treat snippets, history, usernames and screen contents as sensitive. |
| Supply chain | Check signing, effective permissions, [dependency policy](DEPENDENCY_POLICY.md), generated code and installed skill sources. Preserve typed errors. No custom cryptography, hidden telemetry or live endpoint probes. |

Record severity, precondition, file and line, impact, recommended action, isolated verification and residual risk. Use redacted counts and failure kinds. No secrets, raw terminal streams, clipboard contents, device identifiers or live profiles in reports. Require explicit permission before destructive database work.
