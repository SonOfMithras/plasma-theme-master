# tele

Themes [tele](https://github.com/sorokin-vladimir/tele), a terminal Telegram client, with the active PTM palette.

## What it themes

Renders all 62 tele theme tokens (surfaces, text, accents, status colors, borders, sender names, markup and the logo gradient) from the PTM Material palette. `background` and `text` are `none`, so the terminal's own background and foreground show through. Colors are picked against PTM's terminal background, so use a PTM-themed terminal in the same mode. In light mode each accent color is lowered by 10 points of lightness to gain contrast against a light background.

## Prerequisites

tele 2.1.3, with `~/.config/tele` present. PTM skips the template when that directory is missing.

## Setup

Enable **tele** in **PTM Settings -> Templates**. PTM writes `~/.config/tele/themes/ptm.yml`. tele reads `~/.config/tele` regardless of `XDG_CONFIG_HOME`, so the template writes there too. Select the theme once in `~/.config/tele/config.yml`:

```yaml
ui:
  theme:
    dark: ptm
    light: ptm
```

`tele theme check` lists 62 tokens from `ptm` in each slot. The template has no hook and does not edit your tele config.

## How changes take effect

PTM rewrites the file on every palette change, and tele reads it at startup. To apply a new palette without restarting, bind `reload_config` and press the key:

```yaml
keybindings:
  global:
    reload_config: ctrl+t
```

## Screenshots

The screenshots show tele 2.1.3 rendering a sample Linux chat with the generated theme. tele draws photos through the Kitty graphics protocol, so the two pictures are placed where tele reserves their cells. They are the PTM wallpaper from ptm-dev/ptm (MIT) and NASA's Apollo 8 Earthrise photo (public domain).

PTM dark palette:
![tele with the PTM dark palette](tele-ptm-dark.png)

PTM light palette:
![tele with the PTM light palette](tele-ptm-light.png)

Gruvbox dark palette:
![tele with the Gruvbox dark palette](tele-gruvbox-dark.png)

Gruvbox light palette:
![tele with the Gruvbox light palette](tele-gruvbox-light.png)

Palette generated from the PTM wallpaper, dark:
![tele with a palette generated from the PTM wallpaper, dark](tele-wallpaper-dark.png)

Palette generated from the PTM wallpaper, light:
![tele with a palette generated from the PTM wallpaper, light](tele-wallpaper-light.png)
