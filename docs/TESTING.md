# Testing

## Four kinds

| Kind | Where | Needs | Run |
| --- | --- | --- | --- |
| Unit | `test/<feature>` | Nothing | `flutter test` |
| Whole app with a fake server | `test/screens` | Nothing | `flutter test` |
| SSH against real servers | `test_ssh` | OpenSSH and Python, see [DEVELOPMENT](DEVELOPMENT.md) | `tool/ssh_check.sh` |
| On a device | `integration_test` | An emulator | See below |

```bash
flutter test integration_test/app_test.dart -d emulator-5554
tool/ssh_check.sh --emulator emulator-5554
```

Use an emulator for the last two. They work in the app's real storage, and
Flutter may remove the app from the device afterwards.

`tool/ssh_check.sh` starts two servers that only listen on 127.0.0.1. It needs no
root and removes everything when it is done. No test ever connects to another
computer.

- **OpenSSH** accepts only keys made for that run, and runs a small fixed script
  instead of a login shell. SFTP goes to OpenSSH's own `sftp-server`, in a folder
  that is removed afterwards. With tmux on the computer, the app's tmux is tested
  too, apart from your own. Without it those tests are skipped.
- **`tool/ssh_login_server.py`**, built on AsyncSSH, takes a password, or a key
  and then a one-time code. OpenSSH cannot check those without root.

Everything except the tests on a device also runs on GitHub, for every pull
request.

## How the tests are built

- `test/support/app.dart` starts the whole app with everything outside it
  replaced: database in memory, fake SSH, fake fingerprint reader.
- `test/support/fakes.dart` has the fakes, `builders.dart` the test data. No real
  key or password is in the repository. Keys are made when a test needs them.
- `test/flutter_test_config.dart` loads the app's fonts. Flutter's test font is
  much wider and hides what really fits.
- `responsive_test.dart` opens every screen at 360 × 800, 390 × 844, 412 × 915,
  in landscape and with double text size, and checks touch targets and labels.

## What has been run

Version 0.1.0, 27 December 2026, on Linux with Flutter 3.44.1:

| Check | Result |
| --- | --- |
| `flutter analyze` | No issues |
| `flutter test` | 248 passed |
| `tool/ssh_check.sh` with OpenSSH 10.6 | 26 passed |
| Integration tests on an Android 16 emulator, demo and storage | 2 passed |
| Integration test on the same emulator against the local server | 1 passed |

Since then, 28 December 2026, not yet in a version:

| Check | Result |
| --- | --- |
| `flutter analyze` | No issues |
| `flutter test` | 420 passed |
| `tool/ssh_check.sh`, now also passwords, one-time codes and files | 67 passed |
| Integration tests on an Android 16 emulator: demo, several sessions, storage | 3 passed |
| Integration tests on the same emulator against the local server: commands, an interruption, files | 3 passed |

By hand on that emulator: downloading 315 MB with the app in the background and
comparing checksums, cancelling, uploading, replacing a file, 16 seconds in the
file picker with a session open, Disconnect in the notification, airplane mode and
the change from mobile data to Wi-Fi, typing with Gboard in direct mode, and the
files screens at 360 × 800, in landscape and with double text size.

Also by hand there: saving a file over a longer one, Disconnect in the notification
while the file picker is open, a password that the server asks for with a question
and that was saved, two taps on Save, and turning the phone after `clear` and 6000
lines. What a screen reader is given was read with `uiautomator`, not heard.

Tab in the editor came after that, the same day. It was checked on Linux with
Flutter 3.50.3, not on a device:

| Check | Result |
| --- | --- |
| `flutter analyze` | Only that this newer Flutter wants another package for Material, in every file that uses it |
| `flutter test`, together with the correction for selection | 514 passed |
| `tool/ssh_check.sh`, now also completing with names from the server | 68 passed |
| `flutter build apk --debug` | Fails before and after the change: Flutter 3.50 wants Gradle 9.3.1 and the project has 9.1.0. Built in a copy with `--android-skip-build-dependency-validation` |

By hand: bash 5.3 read 156 quoted names back unchanged, and tabs in a command were
sent to bash and to BusyBox with bracketed paste off. BusyBox completes them even
after Ctrl+V, which is why the app asks. The suggestions and the question were looked
at in pictures at 360 × 800, in landscape and with double text size, with the keyboard
open.

`OutputGuard` was compared with the terminal package alone on what bash, less, tmux,
Neovim, top and btop print. The screens were identical. After selection in
full-screen programs was corrected, the same was done with recordings of less, tmux
and Neovim, also on a screen that became lower. The screens were identical again, and
every row could be selected. The SSH tests have passed on GitHub since then.

tmux was tried on a phone with Android 17, against a server with tmux 3.6 and the
mouse off. Starting, turning the phone, selecting a word, 20 seconds without Wi-Fi,
and leaving tmux and connecting again worked. A swipe did not: it sent arrow keys.
That and two smaller faults were corrected the same day. The corrections have not
been on a phone, only on Linux with Flutter 3.44.1:

| Check | Result |
| --- | --- |
| `flutter analyze` | No issues |
| `flutter test` | 522 passed |
| `tool/ssh_check.sh` with tmux 3.8, now also its letters and coming back to it | 70 passed |
| `flutter build apk --debug` | Built |
| Integration tests on an Android 16 emulator against the local server, now also a swipe in tmux | 4 passed |

By hand on that emulator, in tmux with the keyboard open: swipes with `adb` followed by
a command, at 360 × 800, in landscape and with double text size.

`vim`, `nano`, `htop` and `less` were used in direct mode, the same day:

- On the phone, in tmux, with an app from before the corrections above: typing å, ä
  and ö with Samsung's keyboard, Esc, Ctrl, the arrows and the function keys in the
  app's rows, searching, saving, filtering, swiping in `less`, and turning the phone
  in `vim` and `htop`.
- On the emulator, without tmux, with the corrections: the same programs, selecting
  text in `less` after it had scrolled, and Tab, which the shell completed.

Tab in the editor was pressed as a key from `adb` on the emulator, against OpenSSH with
fish 4.0, zsh 5.9, ksh93 and bash 5.2 as login shells. Paths that start with `~/` or
`/` were completed in all four. Only fish says which folder it is in without being set
up for it, so in the others the app asks for a full path.

Seven shells read 812 quoted names back, from a script and typed in a terminal: bash,
zsh, fish, ksh93, mksh, dash and BusyBox. fish read 17 of them wrong, with a backslash
between single quotes, a backtick between double quotes, or `%self`. After the
correction all seven left every name unchanged.

By hand for 0.1.0, against the local server: importing a key with a
passphrase through the file picker, Test connection, both input modes with Gboard,
rotation, the back button, the background service with its notification, a dropped
connection with automatic reconnect, and the app lock with a PIN.

## What has not been tested

Physical phones beyond what is said above, Android versions other than 16 and 17,
text from the clipboard of a keyboard app, cloud storage in the file picker, password
login against OpenSSH, Tab in the editor with a physical keyboard, a swipe in tmux on
a phone, tmux with the mouse on, IPv6, fingerprint and face,
TalkBack, sessions that last for hours, and iOS. [ROADMAP](ROADMAP.md) keeps track of
them.

## To check by hand before a release

1. Sign in with a password on a server of your own.
2. Open `vim`, `htop`, `nano` and `less` in direct mode. Resize by rotating. Swipe in
   `less`, and then in tmux in editor mode, where nothing may be sent.
3. Turn Wi-Fi off and on with a session open.
4. Paste several lines from the keyboard's own clipboard in direct mode. The review
   must open.
5. Press Tab in the editor after part of a path, with a system keyboard and a
   hardware keyboard. Then do the same in direct mode, where the shell completes.
6. Leave the app in the background for an hour with the notification on.
7. Go through connecting and running a command with TalkBack.
