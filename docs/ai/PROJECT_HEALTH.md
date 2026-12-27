# Health reporting protocol

[Initial baseline](INITIAL_HEALTH_REPORT.md) · [Known limits](KNOWN_ISSUES.md) · [Debt](TECHNICAL_DEBT.md) · [Release](RELEASE_PROCESS.md)

Report each dimension separately. These thresholds guide maintenance and do not replace evidence.

| Status | Threshold |
| --- | --- |
| Healthy | Named check ran, met its stated expectation and has evidence for the given scope. |
| Warning | Verified gap, drift, stale dependency, incomplete coverage of a known risk or a toolchain issue with a workaround. |
| Critical | Reproduced failure of a required flow, confirmed material exposure or a hard gate blocking the requested release. Specify the affected scope. |
| Not verified | No adequate measurement, access, environment, baseline or applicable run. Document the reason. |

Record date, revision and local changes, OS, SDK, target, command, status, exit, metric with denominator, exclusions, source and next action. Compare like-for-like checks only. Track analysis errors/warnings/info, reviewed files and passed/failed/skipped tests, measured coverage if available, dependencies by type, cross-module risks, docs and link validity, release signing and build evidence. Track frame times and memory only with device, workload, mode and repeat count.

Use [commands](COMMANDS.md) for reproduction. Put a new maintenance report at `docs/maintenance/YYYY-MM-DD.md` with separate entries for same-day reruns. Preserve historical snapshots. Never compute an unsupported overall score.
