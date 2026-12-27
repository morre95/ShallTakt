---
name: flutter-api-integration
description: "Work on ShellTakt network clients, SSH transport contracts, cancellation and error mapping or evaluate a proposed external API."
---

# Integrate a transport contract

Identify the actual endpoint, payload and side effects. Existing traffic is SSH. Establish an explicit need before adding REST, GraphQL or WebSockets.

## ShellTakt context

For implementation details see [architecture](../../../docs/ai/ARCHITECTURE.md).
Trace [shell_transport.dart](../../../lib/features/ssh/domain/shell_transport.dart), [ssh_connector.dart](../../../lib/features/ssh/data/ssh_connector.dart), [attempt_timer.dart](../../../lib/features/ssh/data/attempt_timer.dart), [failure_mapper.dart](../../../lib/features/ssh/data/failure_mapper.dart).

## Workflow

1. Model the request, response or stream and typed failures behind an interface. Validate input, bound waits, handle cancellation and late socket completion. Preserve host approval before remote auth.
2. For a new API only, define DTO and JSON validation, credential scope, rate limits, pagination cursor, offline behavior and disposal. Deduplicate requests and retry only proven safe operations with limits.
3. Simulate timeout, malformed data, cancellation and double submission with fakes. A timed-out shell write has unknown outcome. Never replay it.

## Verification and output

Deliver the contract, failure mapping and test evidence. Check test/ssh/failure_mapper_test.dart plus the touched adapter. Exclude real servers and credentials.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Kartlägg kontraktet för ShellTransport och hur timeout rapporteras.”

Only for a requested HTTP or JSON integration — [flutter-implement-json-serialization](../flutter-implement-json-serialization/SKILL.md), [flutter-use-http-package](../flutter-use-http-package/SKILL.md).
