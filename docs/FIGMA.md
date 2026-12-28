# Figma

**[ShellTakt — Mobile SSH Terminal](https://www.figma.com/design/43nMfoTNwNday0C9ju5MP1)**

File key `43nMfoTNwNday0C9ju5MP1`, in the owner's own team. The file is private.
Do not publish it or change who can see it.

To open anything below, add its id to the address with a dash instead of the
colon: `…/43nMfoTNwNday0C9ju5MP1?node-id=8-194`.

## Pages

| Page | Id |
| --- | --- |
| 00 Cover | `0:1` |
| 01 Brand | `2:2` |
| 02 Design System | `2:3` |
| 03 Components | `2:4` |
| 04 Connections | `2:5` |
| 05 Terminal | `2:6` |
| 06 Command Editor | `2:7` |
| 07 Keyboard | `2:8` |
| 08 Sessions | `2:9` |
| 09 Settings | `2:10` |
| 10 Dialogs | `2:11` |
| 11 Prototype | `2:12` |
| 12 Developer Handoff | `2:13` |
| 13 Files | `22:700` |

## Prototype

[Open the prototype page](https://www.figma.com/design/43nMfoTNwNday0C9ju5MP1?node-id=2-12)
and press Present. It has five starting points:

| Flow | Starts at |
| --- | --- |
| 1 Anslut till en server | `16:323` |
| 2 och 5 Redigera, kör och byt session | `16:402` |
| 3 Kopiera och klistra in | `16:413` |
| 4 och 7 Direktläge, Ctrl+C och flerradig inklistring | `16:473` |
| 6 Anpassa tangentbordet | `16:531` |

## Screens

| Area | Screens, in the order of their numbers |
| --- | --- |
| Connections 01–10 | `9:1691` `9:1881` `9:1991` `9:2136` `9:2236` `9:2322` `9:2495` `9:2808` `9:3123` `9:3210` |
| Terminal 11–21 | `8:194` `8:400` `8:607` `8:747` `8:869` `8:1082` `8:1340` `8:1423` `8:1760` `8:1877` `8:1997` |
| Editor 22–30 | `10:1301` `10:1511` `10:1734` `10:1986` `10:2216` `10:2402` `10:2484` `10:2575` `10:2673` |
| Keyboard 31–36 | `10:2885` `10:3110` `10:3308` `10:3729` `10:3841` `10:3929` |
| Sessions 37–39 | `11:75` `11:327` `11:328` |
| Settings 40–47 | `11:544` `11:691` `11:819` `11:955` `11:1082` `11:1204` `11:1249` `11:1299` |
| Dialogs D1–D6 | `11:1301` `11:1384` `11:1434` `11:1481` `22:1535` `28:2675` |
| Files 48–51 | `22:702` `22:795` `22:937` `22:1034` |
| Terminal 52–53 | command still running `23:3016`, waiting for the network `23:3026` |
| Editor 54 | suggestions from Tab `28:1953` |
| 360 × 800 | editor `16:5098`, direct `16:5289`, connections `16:5463` |
| 412 × 915 | editor `16:5516`, direct `16:5707`, connections `16:5881` |
| Landscape 844 × 390 | `16:5934` |

## Components and code

| Figma | Id | Code |
| --- | --- | --- |
| Button | `3:120` | `ShellTaktButton` |
| Icon Button | `3:133` | `ShellTaktIconButton` |
| Text Field | `3:166` | `ShellTaktTextField`, `SecretField` |
| Search Field | `3:170` | `ShellTaktSearchField` |
| List Row | `3:225` | `SettingsRow`, `SettingsSwitchRow` |
| Bottom Navigation | `3:316` | `AppShell` |
| Status/Pulse | `3:19` | `PulseIndicator` |
| Status Badge | `5:81` | `StatusBadge` |
| Connection Card | `5:184` | `ConnectionCard` |
| Session Card | `5:327` | `SessionCard` |
| Snippet Card | `6:213` | `SnippetCard` |
| File Row | `22:689` | `FileTile` |
| Transfer Bar | `22:690` | `TransferBar` |
| History Item | `6:204` | `HistoryScreen` |
| Host Key Fingerprint | `5:333` | `CodeBox` |
| Banner | `5:360` | `InlineBanner` |
| Dialog | `5:423` | `ShellTaktDialog` |
| Bottom Sheet | `5:428` | `showShellTaktSheet` |
| Snackbar | `5:434` | `showMessage` |
| State Message | `5:449` | `StateMessage` |
| Terminal Header | `5:278` | `TerminalHeader` |
| Terminal/Cursor | `6:171` | `TerminalCursor` |
| Terminal/Selection Handle, Context Menu, Scroll To Bottom | `6:176` `6:193` `6:197` | `TerminalOverlay`, `TerminalViewport` |
| Command Editor | `6:351` | `CommandEditor` |
| Completion Bar, Completion Chip | `28:698` `28:682` | `CompletionBar` |
| Run Button | `6:262` | `RunButton` |
| Input Mode Switch | `6:245` | `InputModeSwitch` |
| Edit Bar | `6:479` | `EditBar` |
| Keyboard/Key | `6:496` | `TerminalKey` |
| Keyboard/Toolbar | `6:751` | `KeyboardToolbar` |

| Figma variables and styles | Code |
| --- | --- |
| Collection "Color", modes Dark and AMOLED | `AppColors` |
| Collection "Dimension" | `AppSpacing`, `AppRadius` |
| Text styles | `AppTypography` |

## Where the app differs from the design

- **Host key before login.** The prototype shows the login first in flow 1. SSH
  checks the host first, and so does the app.
- **Landscape with the keyboard open** has no picture. It is described in the
  handoff page, under "Beteenden som inte syns i bild".
- **On narrow screens** the run button says "Kör" instead of "Kör kommando".
- **While it reconnects** the design has Avbryt in the banner. In the app it is
  Disconnect in the menu.
- Some icons differ between Figma's set and the Material icons in the app.
