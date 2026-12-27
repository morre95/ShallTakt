# Task workflow

Use development setup (`docs/DEVELOPMENT.md`) and the [command guide](COMMANDS.md). Review working tree, index and nearby instructions first. Preserve concurrent edits. Pick the smallest matching set from the [skill index](SKILLS_INDEX.md).

## Feature

1. Read the requirement and closest existing flow. Define observable acceptance criteria, including failure, cancellation and offline behavior.
2. Select skills and map affected contracts, providers, routes, data, platform support, localized UI and tests.
3. Implement a focused slice. Reuse repository, theme and test overrides. Keep user intent explicit for commands.
4. Test each criterion, review the diff and relevant adjacent flows, update canonical docs and changelog, then report evidence and limits in Swedish.

## Bug

Reproduce with synthetic input. Trace the first incorrect state transition and establish the cause. Add a failing regression where possible. Apply a focused fix, rerun it and adjacent tests, check lifecycle and platform side effects and report the cause. Keep unreproduced hypotheses separate.

## Maintenance

Record date, toolchain, revision and worktree state. Run local analysis and tests, then inspect dependency currency, security, performance, native readiness and documentation drift. Prioritize evidence and write `docs/maintenance/YYYY-MM-DD.md` for a requested maintenance run. Report by default. Make requested fixes separately and recheck.

## Release

Check version, configuration, privacy and security. Run analysis, tests and relevant builds on suitable hosts. Draft notes and a checklist using the [release gates](RELEASE_PROCESS.md), report readiness per platform and obtain explicit authority before distribution.

## Keeping knowledge current

| If changing | Update in the same task |
| --- | --- |
| Feature, contract or data ownership | Canonical docs in `docs/`, affected map and [decisions](DECISIONS.md) |
| State, UI, locales or permissions | Relevant tests, component or security guide and applicable design references (`docs/FIGMA.md`) |
| Toolchain, dependencies, tests or release | [Inventory](TECH_STACK.md), [commands](COMMANDS.md), [test strategy](TESTING_STRATEGY.md), changelog (`CHANGELOG.md`) as applicable |
| Skill name, trigger, reference or helper | Symlink, index, handbook and [cases](SKILL_TEST_CASES.md). Run skills and docs validation. |

Keep dated reports as history. Link durable evidence. Omit chat, credentials, private logs and transient machine identifiers. Recheck the staged diff and exact paths before a requested commit. External changes require appropriate authorization.
