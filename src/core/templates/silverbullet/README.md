# SilverBullet — PTM Community Template

Applies PTM's palette and light or dark mode to SilverBullet's editor and interface.

## How it works

PTM generates `Library/PTM/PTM.md` in each eligible registered local space. It updates that page when the palette or mode changes, so the same theme stays selected.

## Space discovery

Discovery reads `~/.config/silverbullet/config.json` by default and honors `XDG_CONFIG_HOME` and `SB_CONFIG_DIR`. It includes closed local spaces and skips remote-only, read-only, missing, built-in, and temporary spaces. It also skips symlinked theme paths and existing pages it did not generate.

## Requirements

- SilverBullet Desktop 3.x
- Python 3 (`python3`) for reading the SilverBullet space registry

## Setup

After PTM first applies the palette, choose **PTM** from **Theme: Select** or **Workbench → Configuration → Appearance → Theme** in each space where you want the theme.

## Notes

- In an open space, run **System: Reload** if the theme is missing from the picker or the palette looks stale.
- Leave **Accent color** unset to use PTM's accent.
- If a Desktop space syncs to a server, its generated theme page can sync too. Select **PTM** in the browser to use it there.
- To remove the theme, switch themes, disable the template, and delete the generated page from each space.
