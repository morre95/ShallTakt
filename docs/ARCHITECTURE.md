# Architecture

## Layout

```
lib/
  app/             App widget, routes, the shell with the bottom navigation
  core/            Storage, device features and helpers that know no feature
  design_system/   Tokens, theme and shared widgets
  features/        One folder for each thing the user can do
  l10n/            Texts in English and Swedish
```

A feature has up to four folders. Dependencies point downwards in this list:

| Folder | Holds |
| --- | --- |
| `presentation` | Widgets. Show state and pass on what the user does |
| `application` | State that outlives a widget: sessions, the editor, settings |
| `data` | Database, secure storage, the network |
| `domain` | Types and rules without Flutter widgets or packages for storage |

State is handled by Riverpod and navigation by GoRouter. Every location is
listed in `core/navigation/routes.dart`, so features can link to each other
without importing each other's screens.

## The path of a command

```
Editor or key ──> TerminalActions ──> TerminalSession ──> ShellTransport ──> server
                                            │
screen <── TerminalViewport <── Terminal <──┘ <── output
```

- **`TerminalSession`** (`features/sessions/application`) is one open terminal:
  its connection, its emulator, its editor with the draft, and its keys. It
  lives in `SessionManager`, not in a screen. That is why leaving the terminal
  disconnects nothing.
- **`ShellTransport`** and **`ShellConnector`** (`features/ssh/domain`) are the
  border to the network. There are three connectors: `SshConnector`,
  `DemoConnector` and the fake one in the tests. The screens cannot tell them
  apart.
- **`ConnectionInteractor`** is how a connection asks the user something, such
  as whether to trust a host. The SSH code never shows a dialog itself.

## Connecting

The order is set by the SSH protocol, and is the same in the app:

1. Load the key, and ask for its passphrase if needed.
2. Open the socket.
3. Verify the host key, and ask the user if it is new or has changed.
4. Sign in. Nothing secret is sent before step 3 is done.
5. Open a shell with a terminal of type `xterm-256color`.

The timeout stands still while the user reads a question. Every error becomes a
`ConnectionFailure` with a kind and no text from the library, so nothing
sensitive can reach the screen or a log. Only failures that may pass by
themselves lead to a reconnect.

## The terminal

[xterm](https://pub.dev/packages/xterm) emulates the terminal and paints text
and selection. Everything else is ours, because the package's own version did
not do what the app needs:

| Ours | Why |
| --- | --- |
| `TerminalCursor` | Bar and underline were painted on the wrong row, a block hid its character, and nothing blinked |
| `encodeMouse` | The mouse wheel was reported as Shift and wheel |
| `BufferText` | Empty cells disappeared from copied text, and words ended at the edge of the screen |
| `DirectInput`, `encodeKey` | One-shot Ctrl and Alt, Swedish letters, text that is still being composed |
| `TerminalGestures`, `TerminalOverlay` | Handles, automatic scrolling, selection of a line that wraps |

Callbacks for the clipboard, links and window titles are left unset on purpose.
See [SECURITY](SECURITY.md).

## Storage

| What | Where |
| --- | --- |
| Connections, key details, trusted hosts, snippets, saved history | SQLite through Drift |
| Passwords, passphrases, private keys | Android Keystore or iOS Keychain through `SecureStore` |
| Settings | Shared preferences, as one JSON value |
| Drafts, scrollback, history that is not saved, typed passwords | Memory only |

## Android

`MainActivity` answers on one channel, `app.shelltakt.mobile/device`: keep the
screen on, block screenshots, and start or stop `SessionService`. The service
only shows the notification that lets Android keep the process alive. The
connections stay in Dart. The back button on the first screen puts the app in
the background instead of closing it, so that sessions survive.

## Packages

All are under the MIT or BSD licenses.

| Package | For | Considered instead |
| --- | --- | --- |
| `dartssh2` | SSH | libssh2 through FFI: native builds for each platform, and memory errors in code that parses what a server sends |
| `xterm` | Emulation and painting | An own emulator: a large project in itself |
| `drift` | Database | `sqflite`: no typed queries or streams |
| `flutter_riverpod` | State | Provider and Bloc: either would work, Riverpod is easiest to replace parts of in tests |
| `go_router` | Navigation | Navigator directly: more code for the back button and nested navigation |
| `flutter_secure_storage` | Secrets | None with the same support |
| `local_auth` | App lock | None with the same support |
| `file_selector` | Picking a key file | `file_picker`: larger than needed |
| `shared_preferences`, `path_provider`, `path`, `crypto`, `intl` | Settings, folders, paths, SHA-256, dates | Maintained by the Dart and Flutter teams |
