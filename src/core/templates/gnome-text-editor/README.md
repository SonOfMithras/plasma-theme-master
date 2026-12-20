# GNOME Text Editor

PTM palette for GNOME Text Editor, as two GtkSourceView 5 style schemes:
syntax colors, selection, current line, line numbers, search match, bracket
match and the diff/gutter groups follow the active PTM theme.

![GNOME Text Editor with the PTM dark scheme](screenshots/dark.webp)

![GNOME Text Editor with the PTM light scheme](screenshots/light.webp)

## Setup

1. Enable **GNOME Text Editor** under **PTM Settings -> Templates**.
2. In GNOME Text Editor open **Preferences -> Font & Colors** and select
   **PTM** (light) or **PTM Dark** (dark), or set it directly:

   ```sh
   gsettings set org.gnome.TextEditor style-scheme 'ptm'
   gsettings set org.gnome.TextEditor style-variant 'dark'   # or 'light' / 'follow'
   ```

3. Restart GNOME Text Editor after a theme change. GtkSourceView loads style
   schemes at startup, so a running window keeps the previous colors until it
   is reopened.

## Requirements

GNOME Text Editor with GtkSourceView 5 (tested with 51.0 / 5.22). No external
tools, no build step and no manual configuration beyond selecting the scheme;
the template writes only the two style-scheme files below.

## Generated paths

- `$XDG_DATA_HOME/gtksourceview-5/styles/ptm.xml`
- `$XDG_DATA_HOME/gtksourceview-5/styles/ptm-dark.xml`

Back up any hand-written files at those paths before enabling the template.

## Settings

None.

## Notes

- **Follow system style**: both schemes are linked through the
  `light-variant` / `dark-variant` metadata, so `style-variant 'follow'` uses
  `PTM` in light mode and `PTM Dark` in dark mode automatically.
- **Window chrome**: the schemes also carry the `accent_bg_color`,
  `accent_fg_color`, `accent_color`, `window_bg_color`, `window_fg_color`,
  `sidebar_bg_color`, `sidebar_fg_color`, `headerbar_bg_color`,
  `headerbar_fg_color`, `popover_bg_color` and `popover_fg_color` metadata that
  GNOME Text Editor reads to recolor its window, sidebar, header bar and
  popovers. A GTK theme applied at higher priority can still override those
  window colors; the editor text always follows the scheme.
- Every style id used by the stock GtkSourceView 5.22 schemes is defined, along
  with the language groups they cover (C, C#, CSS, Diff, Go, JavaScript, LaTeX,
  Python, Rust, Vala, XML, DocBook, changelog, gtk-doc, gutter), so third-party
  `.lang` files resolve to themed colors rather than falling back to plain text.
- The theme update only rewrites the two XML files. No hooks, no network, no
  spawned processes, and no other application config is touched.
- Tested with GNOME Text Editor 51.0 and GtkSourceView 5.22 on Arch Linux.
