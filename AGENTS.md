# Working on ShellTakt

## Codex workflow

Communicate with the owner in Swedish. Keep code, comments, commit messages
and engineering instructions in English. ShellTakt is a Flutter SSH terminal
with a local command editor. Android is primary. Start with the
[project map](docs/ai/PROJECT_OVERVIEW.md) and [workflow](docs/ai/DEVELOPMENT_WORKFLOW.md).
Before edits, confirm scope and acceptance criteria, read applicable instructions,
check `git status --short` and both diffs, and identify affected consumers.
Pick only relevant [.agents skills](docs/ai/SKILLS_INDEX.md). Claude uses
relative links to the same files. Keep the installation separate from app work.

- For library, framework, SDK, API, CLI or cloud questions, use Context7 even
  for familiar tools. Resolve the name with the full question first unless
  given an exact `/org/project` ID. Prefer the relevant official source and
  matching version, then query its docs with the full question. Use official
  sources for gaps. Skip this for standalone scripts, ordinary refactors,
  business logic debugging, reviews and general concepts.
- Keep feature-first layers, Riverpod injection and local controller ownership.
  Use `Routes` and GoRouter. Keep Drift metadata, secure credentials and
  preferences separate. Preserve loading, empty, error and cancellation paths.
  Respect Android and iOS differences. Use lower_snake_case files, UpperCamelCase
  types and lowerCamelCase members. Avoid unrelated churn and dependencies.
- Use [shared components](docs/ai/DESIGN_SYSTEM.md) and both ARB locales.
  Keep drafts per session. Never replay input on reconnect, bypass host
  approval or include secrets or live terminal contents in diagnostics.
  Secrets belong in SecureStore. Use synthetic data for regression tests.
- For check-only tasks use [safe commands](docs/ai/COMMANDS.md). Format just
  the changed Dart sources in a shared tree. Check analysis, relevant tests,
  regressions and the scoped diff. Keep [project knowledge](docs/ai/PROJECT_STRUCTURE.md)
  current and report actual results and limits. Commit or push only on request,
  never directly to main. Preserve concurrent changes. Never publish or
  perform destructive data operations without explicit authorization.
