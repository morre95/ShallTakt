# ShellTakt

**Your terminal. Your rhythm.** A mobile SSH terminal for Android, built with
Flutter around a real command editor.

Version 0.1.0. An early version: see [what has not been verified yet](docs/ROADMAP.md).

## What it does

- **Two ways to type.** *Editor mode* lets you write, correct and paste a
  command, over several lines if you like. Nothing reaches the server until you
  press Run. Tab completes files on the server and commands you have run before.
  *Direct mode* sends every key straight to the shell, for `vim`, `htop`, `less`
  and `tmux`.
- **Terminal keys** above your own keyboard: Esc, Ctrl, Alt, Tab, arrows and
  symbols. Tap Ctrl for the next key, hold it to lock. The rows can be changed.
- **Real SSH** with password, private key, encrypted key and
  keyboard-interactive login. The host key is shown on the first connection and
  a changed key stops the connection.
- **Several sessions** with names of your own, automatic reconnect that never
  repeats a command, and an optional notification that keeps sessions alive in
  the background.
- **Files on the server** over the same connection: browse, download, upload,
  rename and delete.
- **Command history and snippets.** History stays in memory unless you choose to
  save it.
- **A demo connection** that needs no server and runs nothing on your phone.
- Swedish and English.

There is no account, no server of ours, no analytics and no ads.

## Try it

Needs Flutter 3.44 or later and the Android SDK.

```bash
flutter pub get
flutter run                 # on a phone or an emulator
flutter build apk --debug   # build/app/outputs/flutter-apk/app-debug.apk
```

Press **Try the demo connection** on the first screen to look around without a server.

## Documentation

| File | About |
| --- | --- |
| [AGENTS.md](AGENTS.md) | Rules for everyone who changes the code, people and AI alike |
| [ARCHITECTURE](docs/ARCHITECTURE.md) | How the code is divided, and why |
| [DEVELOPMENT](docs/DEVELOPMENT.md) | Setup, daily commands, release signing |
| [TESTING](docs/TESTING.md) | The kinds of tests and how to run them |
| [SECURITY](docs/SECURITY.md) | What is protected, how, and what is not |
| [DESIGN_SYSTEM](docs/DESIGN_SYSTEM.md) | Colors, type, spacing |
| [COMPONENTS](docs/COMPONENTS.md) | Shared widgets, and when to use which |
| [FIGMA](docs/FIGMA.md) | Links and ids for the design |
| [ROADMAP](docs/ROADMAP.md) | What is done, what is left, what is unverified |
| [CHANGELOG](CHANGELOG.md) | What changed in each version |

## Licenses

ShellTakt is released under the [MIT License](LICENSE).

The app bundles Inter and JetBrains Mono, both under the SIL Open Font License.
The skills in `skills-lock.json` come from others and keep their own licenses.
Licenses for all packages are shown in the app under Settings, About.
