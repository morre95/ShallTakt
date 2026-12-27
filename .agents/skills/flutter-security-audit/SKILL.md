---
name: flutter-security-audit
description: "Audit ShellTakt privacy, secret handling, permissions, SSH trust, logging and release configuration against relevant OWASP MASVS controls."
---

# Defensive mobile review

Define the authorized code scope, assets and trust boundaries. Use synthetic fixtures only. Do not fetch credentials, connect to real hosts or inspect private logs.

## ShellTakt context

For implementation details see [security guidelines](../../../docs/ai/SECURITY_GUIDELINES.md).
Trace [secure_store.dart](../../../lib/core/storage/secure_store.dart), [data](../../../lib/features/ssh/data), [command_history.dart](../../../lib/features/history/data/command_history.dart), [AndroidManifest.xml](../../../android/app/src/main/AndroidManifest.xml), [Info.plist](../../../ios/Runner/Info.plist).

## Workflow

1. Map applicable MASVS storage, auth, network, platform, privacy and code controls to files. Trace credential import, biometric gate, host approval before authentication, app permissions, backups and release signing.
2. Check untrusted terminal data, paste, history, screenshots, error redaction and pinned dependencies. Distinguish local access from server authorization. Cover tokens only if an actual token flow exists.
3. Verify each credible exposure through safe code paths or isolated tests. Mark hypotheses separately. Avoid claiming compliance from static inspection.

## Verification and output

Prioritize findings by severity, file and line, precondition, consequence, mitigation and verification. Include untested boundaries and a sanitized regression plan.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Granska integritetsrisker i privatläge och historik mot MASVS.”

Related guidance when needed — [flutter-ssh-trust](../flutter-ssh-trust/SKILL.md).
