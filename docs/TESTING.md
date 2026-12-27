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
  instead of a login shell.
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

Since then, 28 December 2026: `flutter test` 263 passed, and `tool/ssh_check.sh`
36 passed, now also with passwords and one-time codes.

By hand on the same emulator, against the local server: importing a key with a
passphrase through the file picker, Test connection, both input modes with Gboard,
rotation, the back button, the background service with its notification, a dropped
connection with automatic reconnect, and the app lock with a PIN.

## What has not been tested

Physical phones, Android versions other than 16, password login against OpenSSH,
tmux, IPv6, fingerprint and face, TalkBack, sessions that last for hours,
and iOS. [ROADMAP](ROADMAP.md) keeps track of them.

## To check by hand before a release

1. Sign in with a password on a server of your own.
2. Open `vim`, `htop`, `nano` and `less` in direct mode. Resize by rotating.
3. Turn Wi-Fi off and on with a session open.
4. Leave the app in the background for an hour with the notification on.
5. Go through connecting and running a command with TalkBack.
