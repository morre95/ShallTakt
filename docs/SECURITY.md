# Security

## What is protected

| Threat | Protection |
| --- | --- |
| Someone poses as the server | The host key is shown on first contact with address, type and SHA-256 fingerprint, and must be approved. It is checked on every connection after that |
| A server's key has changed | The connection stops. Both fingerprints are shown, and replacing the key takes two separate steps |
| Someone reads the phone's storage | Passwords, passphrases and private keys are encrypted with keys in the Android Keystore. Backups are turned off for the whole app |
| Someone picks up an unlocked phone | App lock with fingerprint, face or screen lock |
| A command runs by mistake | Pasted text, snippets and history end up in the editor, or in a review when they have several lines or control characters. Only Run sends them. In direct mode, a block of text that the keyboard inserts by itself counts as pasted. A swipe sends keys in direct mode only |
| Tab completes something you have not seen | In the editor the app completes the draft itself, and the shell gets nothing before Run. Tabs that are left in a draft are sent so that the shell takes them as text. When it may not, the app asks first |
| A server sends harmful output | `OutputGuard` reads all output before the terminal does. Requests to set the clipboard, open links, or change titles or the size of the screen are thrown away, and so is what could stop or freeze the app. The one thing that is read is the shell's report of its folder. It only decides where Tab looks for names |
| A server sends harmful file names | Control characters and characters that change the direction of the text are shown as a sign. Names that hold a path are skipped, and are cleaned before they are suggested on the phone. Tab quotes names for the shell and leaves out those with such characters, so that a name cannot add a command to the draft |
| Another app presses Disconnect in the notification | The app always asks first |
| Secrets in the history | Raw keys in direct mode are never recorded. Answers to password prompts and commands that look like they hold a secret are left out. History stays in memory from the start |
| Another app sees the screen | Hide from screenshots, in Settings |

The app has no server of its own, no analytics and no log of what you do. It
asks for these permissions: network, whether there is a network, biometrics,
notifications, and foreground service for keeping sessions alive. It has no
permission to read the phone's files. It only reaches those that you pick in
Android's own dialog, one at a time.

## Rules for the code

- `HostKeyVerifier` is the only place that decides whether a host is trusted. It
  returns true only when the user has said so. Two connections to the same host
  are checked one after the other, so that the second is compared with what the
  user approved for the first.
- Host key algorithms have a fixed order in `SshConnector`. Otherwise an upgrade
  of the library could change which key a server shows, and make every known
  host look changed.
- `dartssh2` has a fixed version. Every new version is read before it is used.
- Errors are turned into `FailureKind`. Texts from libraries are not shown or
  logged.
- When secure storage fails, the user is told. A secret that could not be deleted
  keeps its row in the list, so that it can be deleted again.
- A key file from the file picker is a copy in the app's cache.
  `readKeyFile` deletes it, also when the file could not be used.

## Limits you should know about

- **Memory.** Dart cannot erase a string. A password can stay in the app's
  memory until the system reuses it.
- **App lock.** It locks when Android has stopped the app, a little over a second
  after you leave it. Come back faster than that and it stays open. It protects
  the screen, not the stored data, which has its own encryption.
- **The app switcher** shows a picture of the last screen, unless Hide from
  screenshots is on.
- **Secrets in the history** are found by pattern. Password prompts are known in
  English, Swedish and German. A prompt in another language, or a password
  written in an unusual way inside a command, can be missed. Use a private
  session, or do not write passwords in commands.
- **A rooted phone** or a harmful keyboard app can read what you type.
- **The first connection** is only as safe as your check of the fingerprint. On
  the server, this shows it:

  ```bash
  ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
  ```

- The app has not been reviewed by an outside security expert.

## Reporting a problem

Tell the owner directly. Do not open a public issue with details that could be
used against others.
