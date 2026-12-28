# Components

Look here before you build a new widget. If one nearly fits, extend it.

## Shared: `lib/design_system/components`

| Widget | Use it for |
| --- | --- |
| `ShellTaktButton` | Every button with a text. Variants: primary, secondary, outline, danger |
| `ButtonPair` | Two buttons side by side, the main action to the right |
| `ShellTaktIconButton` | Icons that can be pressed. Always needs a label for screen readers |
| `ShellTaktTextField` | A field with a label above and an error below |
| `SecretField` | Passwords and passphrases. Hidden, and unknown to the keyboard's suggestions |
| `ShellTaktSearchField` | Searching a list |
| `FormActions` | The buttons at the bottom of a form |
| `SettingsGroup`, `SettingsRow`, `SettingsSwitchRow` | Everything that looks like a setting |
| `ShellTaktCard` | One item in a list |
| `IconTile` | An icon on a tinted square |
| `CodeBox` | Commands and fingerprints |
| `FilterChips` | A few choices above a list |
| `InlineBanner` | A message in a screen |
| `StateMessage` | A screen with nothing in it, with a way forward |
| `LoadingView`, `ErrorView` | Data that is on its way, or could not be read |
| `PulseIndicator` | The state of a session |
| `ContentWidth` | Keeps lines short on wide screens |
| `ShellTaktDialog` | Own dialogs |
| `confirmAction` | "Are you sure?" |
| `askForName` | A new name for something, or a name for something new |
| `showShellTaktSheet` | A sheet from the bottom |
| `pickOption` | Choosing one of a few values, with `action` for adding one that is missing |
| `showMessage` | A short message at the bottom. Call it on the `ScaffoldMessengerState` when the screen may be gone by then |

## In the features

| Widget | Where | Note |
| --- | --- | --- |
| `CommandEditor` | `editor/presentation` | One line that grows to five, then scrolls |
| `EditorField` | `editor/presentation` | The text field itself, shared with the full screen editor |
| `RunButton` | `editor/presentation` | The only button that sends a draft |
| `CompletionBar` | `editor/presentation` | What Tab found, over the end of the output. Takes no room when there is nothing to tell |
| `EditBar`, `InputModeSwitch` | `editor/presentation` | Between the editor and the keys |
| `KeyboardToolbar`, `TerminalKey` | `keyboard/presentation` | The rows of terminal keys |
| `TerminalViewport` | `terminal/presentation` | Output, cursor, selection |
| `DirectInput` | `terminal/presentation` | Sends keys straight to the shell |
| `TerminalHeader`, `TerminalMenu`, `TerminalNotice` | `terminal/presentation` | Around the terminal |
| `ConnectionCard`, `StatusBadge` | `connections/presentation` | |
| `SessionCard` | `sessions/presentation` | |
| `SnippetCard` | `snippets/presentation` | |
| `FileTile`, `TransferBar` | `files/presentation` | |

## Rules

- A widget that is pressed needs a name for screen readers.
- A key or tool next to the editor must not take focus. The keyboard would close.
- A form that saves shows that it is busy, ignores another tap, and leaves with
  `context.closeRoute()`. A plain `pop` could close the screen below it.
- Texts come from the `.arb` files, colors and sizes from the tokens.
