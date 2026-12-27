# Local command guide

Run from the root of a trusted ShellTakt checkout. The entry point is [check.dart](../../tool/ai/check.dart). The scripts install nothing and perform no automatic fixes, builds, publication or device operations. Flutter and Dart may write SDK metadata and ignored build caches. A prepared package configuration and compatible SDK are required for app checks. With concurrent edits, use an isolated copy and record its scope.

| Command | Behavior |
| --- | --- |
| `dart tool/ai/check.dart health` | Skills, docs, non-writing format check, static analysis, reviewed tests and dependency graph. Continues after a failed step. Excludes registry audit and release signals. |
| `dart tool/ai/check.dart analyze` | `flutter analyze --no-pub` with diagnostic counts. For details run locally and redact findings before sharing. |
| `dart tool/ai/check.dart test` | `flutter test --no-pub --reporter json` on an explicit file list. Review any omitted or changed tests before relying on totals. No integration, SSH daemon or screenshot export jobs. |
| `dart tool/ai/check.dart format` | `dart format --output=none --set-exit-if-changed` on Dart sources in lib, test, test_ssh, integration_test and tool/ai excluding generated localizations and .g.dart files. |
| `dart tool/ai/check.dart deps` | `flutter pub deps --json`. Prints package count including the root. |
| `dart tool/ai/check.dart outdated` | `flutter pub outdated --json`. Requires registry access. Columns are package, kind, current, upgradable, resolvable, latest. Preserve the lock. |
| `dart tool/ai/check.dart release` | Static version/About match, debug signing reference and Face ID purpose text signals. No assurance of signing validity, runtime support or store acceptance. |
| `dart tool/ai/check.dart skills` | Validate the skill inventory, YAML metadata, local links, Claude aliases, distinct descriptions and selected secret patterns. |
| `dart tool/ai/check.dart docs` | Validate required document titles, local links, guide, index and routing case coverage. |

The last two use [validate.py](../../tool/ai/validate.py) with Python 3.10+ and PyYAML. Set `AI_PYTHON` to a trusted interpreter path if needed. On this host `/usr/bin/python3` includes PyYAML and is the fallback when default python3 lacks it. Direct usage is `python3 -B tool/ai/validate.py skills` or `python3 -B tool/ai/validate.py docs`. No Dart package dependency is added.

Zero means that the selected checks passed. Nonzero signals failure, including 1 for failed checks, 64 for invalid mode, 66 for missing inputs and 69 for unavailable tools. External tool exit codes propagate. Health returns the first failure. Check individual results even when the summary is green. No script makes arbitrary test code safe.

## Smaller and broader checks

- Inspect `git status --short`, `git diff --stat` and `git diff --cached --stat`. Review actual diffs privately. Check `flutter --version`, `dart --version` and `flutter doctor -v` locally without forwarding identifiers.
- Example focused run — `flutter test --no-pub test/sessions/terminal_session_test.dart`. For a reviewed safe test directory use `flutter test --no-pub`. Coverage writes a report and requires a separate run. See [test selection](TESTING_STRATEGY.md).
- For future feature work follow setup and generation (`docs/DEVELOPMENT.md`). Dependency resolution, generation, automatic fixes, formatting entire trees and builds can modify files. Keep them out of read-only audits. Run `tool/ssh_check.sh` only for an appropriate isolated OpenSSH validation. See test environments (`docs/TESTING.md`).
