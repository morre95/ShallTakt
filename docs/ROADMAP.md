# Roadmap

| Status | Means |
| --- | --- |
| Completed | Built, and tested in the way [TESTING](TESTING.md) describes |
| In progress | Partly built |
| Planned | Not started |
| Blocked | Waits for something outside the code |
| Requires manual verification | Built, but not yet tried for real |

## 0.1.0 Foundation: Completed

Design in Figma, design system, navigation, storage, localization, demo
connection, both input modes, terminal keys, debug APK.

## 0.2.0 Real SSH

| Part | Status |
| --- | --- |
| Private key login: Ed25519, RSA, ECDSA, with and without passphrase | Completed |
| Host key: first contact, unchanged, changed | Completed |
| Terminal type and size, resize, UTF-8, long output | Completed |
| Keepalive, timeout, cancel, lost connection, reconnect | Completed |
| Password login | Completed |
| A one-time code after the key | Completed |
| Password on servers that only allow keyboard-interactive. The right password is refused the first time, and a saved one never works | In progress |
| IPv6 and DNS names | Requires manual verification |
| tmux when it is installed on the server | Requires manual verification |

## 0.3.0 Editing and productivity

| Part | Status |
| --- | --- |
| Editor, full screen, undo, drafts | Completed |
| Selection, copying, paste review | Completed |
| Text that the keyboard inserts by itself in direct mode is reviewed like a paste | Completed |
| The same, tried with the clipboard of a real keyboard app | Requires manual verification |
| A note when the last command does not seem to have finished | Completed |
| History, snippets, private sessions | Completed |
| `vim`, `nano`, `htop`, `less` in daily use | Requires manual verification |

## 0.4.0 Several sessions

| Part | Status |
| --- | --- |
| Several sessions, switching, automatic reconnect | Completed |
| Own names for sessions | Completed |
| Background service and its notification, with a button that disconnects | Completed |
| Reconnect at once when the phone gets another network, and wait while it has none | Completed |
| Sessions that stay up for hours, in doze and on a changing network | Requires manual verification |

## 0.5.0 Customization

| Part | Status |
| --- | --- |
| AMOLED, terminal colors, fonts, cursor | Completed |
| Own key rows | Completed |
| Light theme. The color tokens allow for it | Planned |

## 0.6.0 Stability: In progress

| Part | Status |
| --- | --- |
| Layout in all sizes, landscape and large text | Completed |
| Labels and touch targets, checked by tests | Completed |
| TalkBack in real use | Requires manual verification |
| Physical phones, other keyboards than Gboard, hardware keyboards | Requires manual verification |
| Fingerprint and face for the app lock. The screen lock is verified | Requires manual verification |
| Android versions other than 16. The app allows 7 and later | Requires manual verification |
| Speed with very large output | Planned |

Known faults, in the order they should be corrected:

1. A saved connection that has been edited is not used by Try again.
2. A double tap on Save can leave an empty screen.
3. Undo does nothing in the full screen editor.
4. Errors from the storage are not shown. A key can be left behind, and a login
   stops if the password could not be saved.
5. Screen readers cannot read the output of the terminal.

## 0.7.0 Files: In progress

| Part | Status |
| --- | --- |
| Browse, details, new folder, rename, delete | Completed |
| Download and upload with progress and cancel | Completed |
| Editing a remote file in the app | Planned |
| Files from cloud storage in Android's file picker | Requires manual verification |

## 1.0.0 Release

| Part | Status |
| --- | --- |
| Signing key | Blocked: only the owner can create it |
| Store listing and privacy policy | Planned |
| Independent security review | Planned |
| iOS. The project exists but has never been built, and `Info.plist` lacks the text that Face ID requires | Blocked: needs a Mac |
| Automatic checks of every pull request on GitHub | Completed |

## After 1.0

In this order. None of it goes before the parts above.

1. Import and export of connections, without secrets, and encrypted backups made
   with an established library.
2. SSH tunnels.
3. Key rows for each server, and own terminal colors.
4. Shortcuts for Bluetooth keyboards, layouts for tablets, two terminals side by
   side.
5. Processor, memory and disk of a server, and shortcuts for Docker. Both run
   commands on the server, so the user has to turn them on.
6. Computers. iOS is listed above.
7. Help from an AI model. Off until the user turns it on. Nothing may be sent
   without the user seeing it first, and no suggestion may run by itself.
