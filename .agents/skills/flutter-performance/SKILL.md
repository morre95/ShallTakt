---
name: flutter-performance
description: "Profile ShellTakt startup, scroll jank, excessive rebuilds, latency, memory, CPU, battery or package size and verify improvements."
---

# Measure terminal performance

Record the symptom, hardware, build mode, workload and baseline. Separate network waits and user prompts from render latency.

## ShellTakt context

For implementation details see [project health](../../../docs/ai/PROJECT_HEALTH.md).
Trace [terminal_viewport.dart](../../../lib/features/terminal/presentation/terminal_viewport.dart), [terminal_session.dart](../../../lib/features/sessions/application/terminal_session.dart), [key_parser.dart](../../../lib/features/ssh/data/key_parser.dart), [device_sync.dart](../../../lib/app/device_sync.dart).

## Workflow

1. Use profile mode and Flutter DevTools when possible. Replay synthetic output with fixed scrollback and session counts. Measure frame durations, rebuilds and retained objects after close. For startup or size, compare the same artifact type.
2. Inspect resize timers, listeners, decoding, key parsing isolates and keep-alive cost. For other screens inspect list layout, image sizes and cache lifetimes. Optimize only the measured bottleneck.
3. Repeat under identical conditions with warm-up and multiple runs. Verify input bytes, final output, accessibility and battery tradeoffs. Never capture live shell contents.

## Verification and output

Return a before/after table with units, workload, spread and test results. Label estimates and missing device traces explicitly.
For changes use the [local command guide](../../../docs/ai/COMMANDS.md). For explanation or planning alone, cite inspected evidence and label proposed checks.

Example request in Swedish — “Mät scrollprestandan med 25 000 rader i demoterminalen.”

Optional references only when applicable to the requested change — [flutter-build-responsive-layout](../flutter-build-responsive-layout/SKILL.md).
