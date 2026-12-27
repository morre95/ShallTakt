# Changelog

Follows [Keep a Changelog](https://keepachangelog.com) and semantic versioning.

## [Unreleased]

### Added

- Tests that sign in with a password and with a one-time code.
- Checks on GitHub for every pull request.

### Fixed

- Tab on a hardware keyboard writes a tab in the editor. It used to move to the
  Run button, so that Enter ran a half-written command.
- Keys no longer go straight to the shell in editor mode after Edit in the paste
  review, or after leaving the editor with Shift and Tab.

### Security

- Answers to password prompts that wrap to several rows, or that hold an address
  with a colon, are no longer recorded in the history.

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
