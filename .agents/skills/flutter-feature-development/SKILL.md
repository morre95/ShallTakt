---
name: flutter-feature-development
description: "Implement a new ShellTakt feature across requirements, data, state, screens, routing and acceptance tests. Skip isolated fixes."
---

# Deliver a user-facing change

Identify the user goal and affected flows. Agree observable acceptance criteria for success, failure and cancellation from the request.

## ShellTakt context

For implementation details see [development workflow](../../../docs/ai/DEVELOPMENT_WORKFLOW.md).
Trace [snippets](../../../lib/features/snippets), [connections](../../../lib/features/connections), [router.dart](../../../lib/app/router.dart), [app.dart](../../../test/support/app.dart).

## Workflow

1. Follow the closest vertical slice. List touched models, storage or remote contracts, providers, routes, reusable UI and both ARBs. Mark layers that stay unchanged.
2. Plan and implement the smallest complete change. Keep local drafts separate from execution and saved profiles separate from quick connections. Account for loading, empty, error, retry and offline behavior.
3. Exercise the criteria with fakes and a neighboring flow. Review the scoped diff and update changed contracts and user guidance.

## Verification and output

Map each criterion to new behavior, test evidence or remaining gap. Use the targeted test command in the testing guide and report limitations.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Lägg till filtrering på favoriter bland sparade anslutningar.”

Related guidance when needed — [flutter-testing](../flutter-testing/SKILL.md).
