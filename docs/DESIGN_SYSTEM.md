# Design system

Figma and the code share the same names. The values live in
`lib/design_system/tokens`; this page explains how to use them.

## Colors

`context.colors` gives the colors of the current theme.

| Token | Dark | AMOLED | For |
| --- | --- | --- | --- |
| `backgroundPrimary` | `#080B10` | `#000000` | Screens |
| `backgroundTerminal` | `#05080D` | `#000000` | Terminal, editor, code |
| `backgroundSurface` | `#151A22` | `#0D1117` | Cards, fields, bars |
| `backgroundElevated` | `#202630` | `#151A22` | Menus, dialogs, keys |

The rest are the same in both themes.

| Token | Value | For |
| --- | --- | --- |
| `accentPrimary` | `#64F5BC` | The main action, focus, connected |
| `accentSecondary` | `#B49AFF` | Favorites, private sessions |
| `textPrimary` | `#F2F4F8` | Text |
| `textSecondary` | `#98A2B3` | Supporting text, icons |
| `textDisabled` | `#687080` | What cannot be used |
| `borderDefault` | `#303745` | Borders |
| `statusError` | `#FF647C` | Errors, deleting |
| `statusWarning` | `#FFCA65` | Connecting, warnings |
| `statusInfo` | `#70B7FF` | Information |

A color with the ending `Subtle` is the same color as a faint background.

Color never says something alone. A status also has a text and its own shape in
`PulseIndicator`.

The terminal has its own palettes in `terminal_palettes.dart`, which the user
chooses under Appearance.

## Type

Inter for the interface, JetBrains Mono for everything that is code. Both are
bundled. The styles are in `AppTypography`: `display`, `heading`, `title`,
`body`, `label`, `caption`, `button`, `terminalSmall`, `commandEditor` and
`keyboardKey`. The terminal starts at 14 sp and is set by the user.

## Measurements

- Spacing: 4, 8, 12, 16, 20, 24, 32, 40, 48 (`AppSpacing`)
- Corners: 6, 10, 16, 24 and fully round (`AppRadius`)
- Touch targets: 48 dp. The terminal keys and the tools next to them are 40 dp
  wide and 44 dp high, because eight of them have to fit side by side.

## Large text and small screens

Text follows the size set in the phone. These have a fixed height, so their text
stops growing: the terminal header, the terminal keys and the name of the input
mode. The terminal itself has its own size setting.

In landscape with the keyboard open there is little height left. The terminal
hides its header and the row with the input mode. If that is not enough the
terminal keys go too, but the text you are writing always stays.

## Motion

`PulseIndicator` moves while something is going on, and stands still when the
phone asks for less motion. So does the cursor.
