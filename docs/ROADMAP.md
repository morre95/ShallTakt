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
| History, snippets, private sessions | Completed |
| `vim`, `nano`, `htop`, `less` in daily use | Requires manual verification |

## 0.4.0 Several sessions

| Part | Status |
| --- | --- |
| Several sessions, switching, automatic reconnect | Completed |
| Background service and its notification | Completed |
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

## 1.0.0 Release

| Part | Status |
| --- | --- |
| Signing key | Blocked: only the owner can create it |
| Store listing and privacy policy | Planned |
| Independent security review | Planned |
| iOS. The project exists but has never been built, and `Info.plist` lacks the text that Face ID requires | Blocked: needs a Mac |
| Automatic checks of every change on GitHub | Requires manual verification |
