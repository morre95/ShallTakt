---
name: flutter-ssh-trust
description: "Maintain ShellTakt host key approval, changed fingerprints, trusted host persistence and safe SSH identity prompts."
---

# Verify SSH server identity

Identify whether the issue concerns the server identity. User credentials and device unlock are separate flows. Use fictional hosts and synthetic fingerprints.

## ShellTakt context

For implementation details see [security guidelines](../../../docs/ai/SECURITY_GUIDELINES.md).
Trace [trusted_host_repository.dart](../../../lib/features/ssh/data/trusted_host_repository.dart), [ssh_connector.dart](../../../lib/features/ssh/data/ssh_connector.dart), [host_key_dialogs.dart](../../../lib/features/ssh/presentation/host_key_dialogs.dart), [host_key_verifier_test.dart](../../../test/ssh/host_key_verifier_test.dart).

## Workflow

1. Follow the verification callback to HostKeyVerifier. Confirm case-normalized host plus port, the type from the key blob and comparison with the saved fingerprint. Preserve the negotiated algorithm preference during unrelated changes.
2. Check first contact and changed identity separately. Preserve old and new identity display, independent verification and explicit acceptance. Rejection, dismissal or storage failure must not silently replace trust or proceed to authentication.
3. Exercise matching, changed, unknown, different port, declined and storage-error cases with in-memory storage. Check concurrent prompts for the same host. Never disable verification to make a connection succeed.

## Verification and output

Run test/ssh/host_key_verifier_test.dart and test/screens/host_key_dialogs_test.dart. Report each decision, mutation and whether authentication is allowed.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Beskriv vad som händer om serverns värdnyckel byts.”

Related guidance when needed — [dart-add-unit-test](../dart-add-unit-test/SKILL.md), [flutter-add-widget-test](../flutter-add-widget-test/SKILL.md).
