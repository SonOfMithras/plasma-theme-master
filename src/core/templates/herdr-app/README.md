# Herdr App

Synchronizes [Herdr App](https://github.com/herdrdev/herdr-app)'s terminal background, foreground, selection, cursor, and 16 ANSI colors with PTM's terminal palette. The sidebar and tabs instead use PTM's UI color roles, including separate surfaces for the active tab and selected rows. Herdr keeps its default separators. This is for Herdr App, not the separate `herdr` TUI.

## Setup

1. Install Herdr App and enable **Herdr App** in PTM Settings → Templates.
2. In Herdr App's theme picker, select `ptm` for each light and dark appearance you use. Theme choices are per layout, so repeat this for each layout you use.

PTM writes `$XDG_CONFIG_HOME/herdr-app/themes/ptm.json` (normally `~/.config/herdr-app/themes/ptm.json`). It overwrites that file whenever the template is rendered; back up any existing file at that path first. Herdr watches theme files and reloads changes while running. If needed, restart Herdr App after enabling the template.

The output path assumes the default Herdr App home. If `HERDR_APP_HOME` points elsewhere, this community template does not write there; use a PTM user template with an output path under `$HERDR_APP_HOME/themes/ptm.json` instead (specify the actual path, as community template paths do not expand `HERDR_APP_HOME`).

Tested with Herdr App v0.1.16.
