# RAWmakase

Themes RAWmakase's window, panels, controls, text and accent colors using its native palette files. Both dark and light palettes are supported. This changes the interface, not image processing or exported photos.

Tested with RAWmakase 0.4.10 and PTM 5.2.1 on Linux.

## Setup

1. Enable the RAWmakase community template in PTM's template settings.
2. Apply your PTM theme to generate the palette.
3. In RAWmakase, open Preferences → Display and select **PTM** in the Theme dropdown.

RAWmakase watches its themes folder and reloads the selected palette when PTM updates it. No restart or hook is needed.

## Generated file

`$XDG_DATA_HOME/rawmakase/themes/PTM.json`, normally `~/.local/share/rawmakase/themes/PTM.json`.

The file is overwritten on each theme application. The template does not edit RAWmakase's session or catalog. Disabling it stops updates but leaves the generated palette and the app's theme selection in place. Select another theme in RAWmakase to stop using it.

For installations with a custom `RAWMAKASE_DATA_DIR`, use a PTM user template with an output path pointing to that directory's `themes/PTM.json` instead.

## Screenshots

Synthetic sample image, with the same PTM palette rendered in each mode.

### Dark

![RAWmakase with the dark PTM theme](dark.png)

### Light

![RAWmakase with the light PTM theme](light.png)
