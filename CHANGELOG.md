# Changelog

Follows [Keep a Changelog](https://keepachangelog.com) and semantic versioning.

## [Unreleased]

### Added

- Files on the server over the open connection: browse, details, download,
  upload, new folder, rename and delete, with progress and cancel.
- Own names for sessions.
- Disconnect in the notification. The app always asks first.
- A note when the last command does not seem to have finished.
- A session reconnects as soon as the phone has a network again. Without one it
  tries twice a minute, for computers on the phone's own hotspot or cable.
- Tests that sign in with a password and with a one-time code.
- Checks on GitHub for every pull request.
- Screen readers find every line in the terminal, can scroll it, and read new
  output aloud.
- Tab in the editor completes the names of files and folders on the server, and
  commands that have been run before. When several fit, they are shown to tap on.
  At the start of a line Tab still indents. Nothing is sent to the shell. Tab in
  direct mode is unchanged.
- Import key in the list where a connection chooses its key. The new key is chosen
  at once, and the rest of the form is kept.

### Changed

- The note that a program has the screen is an icon next to the mode switch. A tap
  shows the text. The note used to take two rows from the program.

### Fixed

- Tab on a hardware keyboard stays in the editor. It used to move to the Run
  button, so that Enter ran a half-written command.
- Keys no longer go straight to the shell in editor mode after Edit in the paste
  review, or after leaving the editor with Shift and Tab.
- Two quick key presses in direct mode can no longer send a character twice, such
  as `rrm` for `rm`.
- The notification stays while a session reconnects. Android could end the app
  before it was done.
- A slow network that is busy with a lot of data is no longer taken for a lost
  connection.
- In landscape with the keyboard open, dialogs keep the field in view.
- Turning the phone after `clear`, or after more output than is kept, no longer
  brings back old text or mixes up the lines.
- Text can be selected in a full-screen program, such as `less` or tmux, after its
  contents have scrolled or the keyboard has opened. The same goes for the
  terminal after Clear the screen buffer in the menu.
- A swipe in editor mode no longer sends arrow keys to a program that has the
  screen. In tmux they put an old command on the shell's line, and Run ran it
  together with the draft. Direct mode still scrolls programs such as `less`.
- In the tmux that the app starts, the editor no longer says that a program has
  the screen. The note was wrong there and took most of the room.
- The app starts tmux with UTF-8, so å, ä and ö are shown on servers that do not
  set a locale.
- The note about a program that has the screen comes back after a reconnect.
- The right password is accepted the first time on servers that ask for it with
  keyboard-interactive, and a saved one works there.
- Try again and Reconnect use a connection that has been edited since.
- A cancelled attempt to connect can no longer disturb the next one.
- Two taps on Save, Connect or Import do it once, and leave no empty screen.
- Undo works in the full screen editor.
- The app says when a password could not be saved or a secret could not be
  deleted. Before, the login stopped, or a key was left behind unseen.

### Security

- Answers to password prompts that wrap to several rows, or that hold an address
  with a colon, are no longer recorded in the history.
- Text that the keyboard inserts by itself in direct mode, such as from its own
  clipboard, is reviewed like any other paste when it has several lines.
- A server can no longer stop or freeze the app, or change the size of the
  terminal, with what it prints.
- Two connections to a new server at the same time can no longer replace the host
  key that was approved first without a warning.
- A tab in a draft can no longer make the shell complete a word unseen when the
  draft is run. The app asks first when the shell could do that.

## [0.1.0]

First version that can be installed.

### Added

- Connections: add, edit, duplicate, delete, search, favorites, recents, quick
  connect and Test connection.
- SSH login with password, private key (OpenSSH and PEM, with or without a
  passphrase) and keyboard-interactive.
- Host key verification on the first connection, and a stop with both
  fingerprints when a key has changed.
- Terminal with selection, copying of wrapped lines, pinch to zoom, scrollback
  and mouse support in full-screen programs.
- Editor mode and direct mode, with a draft for each session.
- Terminal keys with one-shot and locked Ctrl and Alt, repeat and own layouts.
- Review of pasted text that has several lines or control characters.
- Command history, snippets and private sessions.
- Several sessions, automatic reconnect and an optional background service.
- App lock, hiding from screenshots, encrypted storage of secrets.
- AMOLED theme, terminal colors, fonts and sizes.
- A local demo connection.
- Swedish and English.

### Security

- The copy of a private key that the Android file picker leaves in the app's
  cache is deleted as soon as it has been read.
