# Working on ShellTakt

Rules for everyone who changes this code, people and AI agents alike.

**Talk to the owner in Swedish.** Code, comments, identifiers, commit messages
and these documents are in English.

## Before you change anything

1. Read the code you are about to change, and what uses it.
2. Read [ARCHITECTURE](docs/ARCHITECTURE.md) for where things belong.
3. For anything visible, look at the design in Figma first. Links and ids are in
   [FIGMA](docs/FIGMA.md).

## What must stay true

**The two input modes.** They are the point of the app.

- Editor mode sends nothing until the user presses Run, or a shortcut the user
  has chosen. Enter gives a new line by default. One exception: Tab may read
  folders on the server over SFTP. The shell still gets nothing.
- A command goes to the shell that is already open. Never open a new `exec` for
  it.
- Direct mode sends keys as they are typed and never records them.
- Each session has its own draft. Switching mode, losing the connection or
  leaving the screen must not lose it.
- The terminal keys never take focus from the editor.

**Security.** See [SECURITY](docs/SECURITY.md).

- Never accept a host key without the user. Never skip the check, not even in a
  debug build. A changed key stops the connection.
- Never run text from the clipboard, a snippet or the history by itself.
- Never replay commands after a reconnect.
- Never write a password, passphrase or private key to the database, a log, an
  error message or a file. They belong in `SecureStore`.
- Terminal output is untrusted. It must not reach the clipboard, open links or
  start anything.
- No analytics, no network calls except to the servers the user adds.
- No own cryptography.

## How to write code here

- Reuse the widgets in `lib/design_system`. See [COMPONENTS](docs/COMPONENTS.md).
- No colors, sizes or texts written directly in a widget. Colors come from
  `context.colors`, sizes from the tokens, texts from the `.arb` files in both
  languages.
- Logic goes in `application`, `domain` or `data`, not in widgets.
- Get dependencies from Riverpod and addresses from `Routes`.
- Keep the paths for loading, empty, error and cancelled when you change a screen.
- Do not add a package or change unrelated code without a reason you can name.
- Fix causes, not symptoms. Delete code that is no longer used.
- Add a test for what you change. A bug gets a test that fails without the fix.
  Use made-up data, never real hosts, keys or terminal output.

## Before you say it is done

```bash
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

- Changed anything in `features/ssh`? Run `tool/ssh_check.sh` too.
- Changed anything visible? Look at it at 360 × 800, in landscape with the
  keyboard open, and with large text. Tests do not see everything.
- Update Figma and [FIGMA](docs/FIGMA.md) so that design and code still match.
- Update the documents that your change affects, and [CHANGELOG](CHANGELOG.md).
- Say what you have tested and what you have not. Never call something tested
  because it compiles.

## Git

- Do not commit or push unless the owner asks. Never commit to `main` directly,
  rewrite history or force-push.
- Others may work in the same folder. Check `git status` first, leave changes
  that are not yours alone, and then format only your own files.
- Never commit keys, passwords, signing files or `local.properties`.

## Skills and library documentation

- The project's skills are in `.agents/skills`, and `.claude/skills` links to the
  same files. Pick only the ones the task needs. Change a skill in one place, and
  keep the links relative.
- `skills-lock.json` lists the skills that come from others. Do not edit those.
- Look up libraries, frameworks, SDKs, APIs and command line tools in Context7
  before you use them, even familiar ones, and in the version the project has.
  Use official sources for what it does not cover. This is not needed for
  ordinary refactoring, debugging of our own logic or reviews.
- `dart tool/ai/check.dart health` runs the checks that change nothing. It also
  finds broken links in the skills and in these documents.
