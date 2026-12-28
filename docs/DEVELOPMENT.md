# Development

## Setup

- Flutter 3.44 or later with Dart 3.12
- Android SDK 36. The app runs on Android 7 (API 24) and later
- OpenSSH and Python 3.10 or later, only for the scripts in `tool`

```bash
flutter pub get
flutter run
```

A Flutter newer than 3.44.1 changes `pubspec.lock`, `analysis_options.yaml` and the
generated texts. To use the version of the project next to another one, install
[FVM](https://fvm.app). It reads `.fvmrc`:

```bash
fvm install
fvm flutter run
```

Then write `fvm` in front of `flutter` and `dart` below, and `fvm exec` in front of the
scripts, such as `fvm exec tool/ssh_check.sh`.

The scripts need two Python packages. Git ignores the folder they end up in:

```bash
python3 -m venv .venv
.venv/bin/pip install -r tool/requirements.txt
```

## Daily commands

| Command | Does |
| --- | --- |
| `dart format .` | Formats |
| `flutter analyze` | Must report no issues |
| `flutter test` | Unit and widget tests, without a device |
| `tool/ssh_check.sh` | The SSH layer against real, temporary servers |
| `flutter build apk --debug` | `build/app/outputs/flutter-apk/app-debug.apk` |
| `dart tool/ai/check.dart health` | Formatting, analysis, tests, skills and links, without changing anything |

The last one also takes one part at a time, such as `docs` or `release`. Run it
without a name to see them all. It needs a `python3` with PyYAML, or the path to
one in `AI_PYTHON`, such as `.venv/bin/python`. A new test file has to be added
to the list in `tool/ai/check.dart`.

## Checks on GitHub

`.github/workflows/checks.yml` runs the same checks for every pull request and
for `main`: formatting, analysis, tests, SSH, skills and links in one job, and a
debug APK in another. It has no secrets, publishes nothing and can only read the
repository.

- The Flutter version is written in `.github/actions/flutter/action.yml` and in
  `.fvmrc`. Raise both together.
- Actions are pinned to a commit. To upgrade one, read what has changed, and
  replace both the commit and the version in the comment.

## Generated code

Generated files are committed, so the project builds right after a checkout.

- **Texts.** Edit `lib/l10n/app_en.arb` and `lib/l10n/app_sv.arb`, then run
  `flutter gen-l10n`. Every text must exist in both.
- **Database.** Edit `lib/core/storage/tables.dart`, then run
  `dart run build_runner build`. Once a version has been released, a change also
  needs a higher `schemaVersion` and a migration in `app_database.dart`.

## Version

The number is written in `pubspec.yaml` and in `lib/app/app_info.dart`. A test
fails when they differ.

## Upgrading packages

`dartssh2` has a fixed version. Read what has changed in it before you raise the
number, and run `tool/ssh_check.sh` afterwards. The other packages follow
`flutter pub upgrade`, with the full test suite after.

## Signing a release

`flutter build apk --release` signs with the debug key, which is fine for your
own phone and refused by app stores. No signing key belongs to the project yet.
The owner has to create one:

1. Create a key and keep a copy outside the computer. A lost key means that no
   update can ever be published.

   ```bash
   keytool -genkey -v -keystore ~/shelltakt.jks -keyalg RSA -keysize 4096 \
     -validity 10000 -alias shelltakt
   ```

2. Put the path and passwords in `android/key.properties`. Git ignores that
   file.
3. Read the file in `android/app/build.gradle.kts` and replace the debug signing
   config for `release`. Flutter's guide to Android deployment shows the lines.

## Things that surprise

- `pumpAndSettle` never finishes in a test with a terminal, because the cursor
  blinks for ever. Use `app.settle()`.
- The xterm package compares styles and themes by identity. Create them once and
  reuse them, or the terminal repaints all the time.
- A Riverpod notifier may not read `state` while it is disposed.
