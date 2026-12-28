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
- **`OutputGuard`** (`features/terminal/domain`) stands between the server and the
  terminal. See [The terminal](#the-terminal).
- **`PromptTracker`** (`features/sessions/domain`) guesses whether the last
  command has finished, by comparing how the line ends now with how it ended the
  times the user ran something. It is a guess, so it only shows a note.
- **`DraftCompleter`** (`features/editor/application`) is what Tab does in the
  editor. See [Completing the draft](#completing-the-draft).
- **`ConnectionInteractor`** is how a connection asks the user something, such
  as whether to trust a host. The SSH code never shows a dialog itself.

## Completing the draft

```
Tab ──> DraftCompleter ──> CommandWord: what is the word at the cursor?
              │                 │
              │                 └──> RemoteFiles: what is in that folder?
              └──> Completion ──> the draft, and CompletionBar
```

Tab never asks the shell, because the shell must get nothing before Run.

- **`CommandWord`** reads the draft the way a shell does, with quotes and
  backslashes. A word with a variable or a pattern is left alone, since only the
  shell knows what it stands for.
- **`Completion`** puts only what every match agrees on in the draft, quoted like
  the word. The rest is offered in `CompletionBar`. Earlier commands are written
  out only when no file fits.
- **`ShellFolder`** (`features/sessions/domain`) knows the folder of the shell, for
  paths that start with neither `/` nor `~/`. It listens to OSC 7, which some
  shells send with every prompt, and forgets the folder as soon as something is
  run. Without a report the app says so instead of guessing.
- **`FilesLink`** opens SFTP the first time it is needed. `FilesController` uses it
  too.

The names are always those of the server that the app is connected to. After `ssh`
to another computer in the shell, a path that starts with `/` or `~/` is still
looked up on the first one.

A tab that is left in a draft must not make the shell complete anything either.
Bracketed paste takes care of that. Without it, `encodeCommand` sends Ctrl+V before
each tab, but BusyBox and some others do not know it, so
`TerminalActions.run` asks first.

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

## Staying connected

A ping goes out at the interval the user has set. The connection is lost when no
answer comes and nothing else has arrived either. The second part matters:
`WatchedSocket` measures the silence, because on a slow network the answer can
wait behind megabytes of a file.

`TerminalSession.recover` checks at once when the app is shown again or the phone
gets another network. While there is no network, a session uses up no attempts. It
still tries twice a minute, because a computer on the phone's own hotspot or cable
can be reached without one.

Try again and Reconnect read the saved connection first, so that a corrected
address is used. A reconnect that nobody asked for never does. If the account is
another one, what the user typed for the old one is forgotten.

## Files

```
FilesScreen ──> FilesController ──> RemoteFiles ──> server
                      │
                      └──> DocumentAccess ──> the phone's file picker
```

- **`RemoteFiles`** (`features/ssh/domain`) is the border, like `ShellTransport`.
  `SftpFiles` uses SFTP over the connection that is already open, so there is no
  second login. `DemoFiles` keeps everything in memory.
- **`FilesController`** owns a transfer. It outlives the screen until the transfer
  is done.
- **An upload** goes to a hidden file next to the target, which takes the target's
  place when everything has arrived. A transfer that breaks leaves the old file as
  it was. When the old file belongs to someone else, or its folder takes no new
  files, only its contents can be written. If that breaks, the user is told that
  the file is no longer whole.
- **One at a time.** `FilesController.exchange` covers everything from picking a
  file to the end of the transfer.
- **`DocumentAccess`** reads and writes 64 kB at a time. The `file_selector`
  package reads the whole file into memory on Android, and cannot save.

## The terminal

[xterm](https://pub.dev/packages/xterm) emulates the terminal and paints text
and selection. Everything else is ours, because the package's own version did
not do what the app needs:

| Ours | Why |
| --- | --- |
| `TerminalCursor` | Bar and underline were painted on the wrong row, a block hid its character, and nothing blinked |
| `encodeMouse` | The mouse wheel was reported as Shift and wheel |
| `BufferText` | Empty cells disappeared from copied text, and words ended at the edge of the screen |
| `DirectInput`, `encodeKey` | One-shot Ctrl and Alt, Swedish letters, text that is still being composed, and telling typed keys from a block of text |
| `OutputGuard` | Some output made the package throw or hang, rows were mixed up when the phone was turned after `clear` or a long output, and rows that had scrolled within the screen could not be selected |
| `TerminalSemantics`, `RecentOutput` | A screen reader found nothing, because the package only paints its text |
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

`MainActivity` has two channels:

| Channel | From Dart | To Dart |
| --- | --- | --- |
| `app.shelltakt.mobile/device` | Keep the screen on, block screenshots, start or stop `SessionService` | The network came or went (`NetworkMonitor`), Disconnect was pressed in the notification |
| `app.shelltakt.mobile/documents` | Pick, create, read and write a file (`Documents`) | |

`SessionService` only shows the notification that lets Android keep the process
alive. The connections stay in Dart. It runs when the user has asked for it, also
while a session reconnects, and always while a file is picked or transferred
(`BackgroundWork`). Without it Android closes the connections a few seconds after
another app, or its own file picker, has covered this one.

The back button on the first screen puts the app in the background instead of
closing it, so that sessions survive.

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
