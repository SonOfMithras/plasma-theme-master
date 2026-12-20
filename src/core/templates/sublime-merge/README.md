# Sublime Merge

Adds a PTM **UI theme** (header, side bar, commit list and graph, tabs, buttons, dialogs, quick panel,
branch and tag labels, file headers) and a PTM **color scheme** for every text view (diffs, the commit
message box, file and blame views, git output, input fields) to Sublime Merge.

Enable **Sublime Merge** in **PTM Settings -> Templates**. The template only renders when
`~/.config/sublime-merge` exists. Dark and light mode are both supported: the files are re-rendered on every
PTM theme or mode change.

## Prerequisites

A **licensed** copy of Sublime Merge. Unlicensed (evaluation) Merge is limited to its stock light theme and
ignores custom themes, so neither the theme nor the per-view color schemes below take effect without a
license.

## Setup

Merge's theme picker only offers its built-in Light and Dark themes, so select the theme once by editing
`~/.config/sublime-merge/Packages/User/Preferences.sublime-settings` (**Preferences -> Edit Settings…**):

```json
{
    "theme": "PTM.sublime-theme"
}
```

No color scheme setting is needed: while the PTM theme is selected, Merge reads the per-view settings
files below and uses the PTM color scheme everywhere.

Sublime Merge with the PTM dark theme:
![Sublime Merge with the PTM dark theme](smerge-ptm-dark.png)

Sublime Merge with the PTM light theme:
![Sublime Merge with the PTM light theme](smerge-ptm-light.png)

Sublime Merge with the Gruvbox dark theme:
![Sublime Merge with the Gruvbox dark theme](smerge-gruvbox-dark.png)

Sublime Merge with the Gruvbox light theme:
![Sublime Merge with the Gruvbox light theme](smerge-gruvbox-light.png)

## Generated files

All are written to `~/.config/sublime-merge/Packages/User/`:

- `PTM.sublime-theme` — extends the stock `Merge.sublime-theme` and recolors it through its variables
- `PTM.sublime-color-scheme` — syntax highlighting and diff colors
- `Diff - PTM.sublime-settings`, `Commit Message - PTM.sublime-settings`,
  `File Mode - PTM.sublime-settings`, `Git Output - PTM.sublime-settings` and
  `Widget - PTM.sublime-settings` — route each view to the PTM color scheme

Diff additions, deletions and the commit graph lanes need fixed hues (green for added, red for removed, six
distinct lane colors), which PTM's color tokens do not guarantee: apart from `error`, a token can be any
hue the palette gives it. These hues are derived from the palette's `error` color with only the hue changed.
Where such a hue is drawn as text or as a line (graph lanes, branch labels, signature status), Sublime's
`min-contrast()` adjusts its lightness to stay readable on the panel behind it, in dark and light mode alike.
The diff background tints use the hue unchanged.

No hooks are used; the template only writes the files listed here and never touches your preferences.
Disabling the template stops updates — remove the generated files and the `theme` setting to fully revert.
