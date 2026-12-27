---
name: flutter-authentication
description: "Work on ShellTakt app lock, biometrics, SSH password, private-key or interactive authentication and secret lifetime."
---

# Device and SSH authentication

Distinguish local device verification, remote authentication and host identity. There is no established application account service or token refresh.

## ShellTakt context

For implementation details see [security guidelines](../../../docs/ai/SECURITY_GUIDELINES.md).
Trace [app_lock_gate.dart](../../../lib/features/app_lock/app_lock_gate.dart), [authenticator.dart](../../../lib/core/platform/authenticator.dart), [ssh_connector.dart](../../../lib/features/ssh/data/ssh_connector.dart), [credential_store.dart](../../../lib/features/ssh/data/credential_store.dart).

## Workflow

1. Trace hide, show, cancellation, lockout, retry and focus through AppLockGate. Preserve sessions behind the lock. Verify platform setup and the screen-lock fallback.
2. Trace key selection, passphrase, password and challenge through the interactor. Require host verification before sending credentials. Preserve limited password questions and remember choices. Clear stale secrets after failure.
3. Use fakes for unavailable, cancelled, failed and successful paths. If accounts are explicitly requested, design registration, recovery, OAuth, token rotation, revocation, roles and deletion with server-side enforcement first.

## Verification and output

Provide a state and credential-lifetime table, redacted failure mapping and tests. Run test/screens/settings_test.dart and relevant SSH tests.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Kartlägg hur applåset beter sig när biometrin avbryts.”

Optional references only when applicable to the requested change — [flutter-ssh-trust](../flutter-ssh-trust/SKILL.md).
