# Seanime

Applies the active PTM palette to [Seanime](https://seanime.app): the flat theme variables
and the two Tailwind colour scales its UI is built from (`--color-brand-*`, `--color-gray-*`).

![Seanime home with the PTM theme applied](screenshot.png)

![The same screen in light mode](light-screenshot.png)

## Prerequisites

- PTM with the template engine (Settings → Templates)
- **Seanime 3.10+**
- The **[PTM Theme plugin](https://github.com/Below-Z3R0/seanime-ptm-theme)** installed
  in Seanime, with the file-system permission it asks for granted

The template only writes a file. Without the plugin nothing changes in Seanime.

## Setup

1. Install the plugin in Seanime: Settings → Extensions → Marketplace → *PTM Theme* →
   Install, then **Grant** the permission.
2. Enable **Seanime** in **PTM Settings → Templates**.

No hook, no script and no post-processing is involved: the template writes one file and the
plugin reads it.

## Output

```
~/.local/state/ptm/seanime/palette.css
```

A flat list of `--nt-*` custom properties holding PTM's Material roles:

```css
--nt-mode: light;
--nt-primary: #d7827e;
--nt-surface: #fffaf3;
--nt-on-surface: #575279;
--nt-surface-container: #f2e9e1;
--nt-on-surface-variant: #797593;
```

`--nt-mode` carries the resolved theme mode (`light` or `dark`) for consumers that need it. The
plugin does not switch Seanime's colour scheme: the app ships one dark theme and its provider pins
the class, so the palette is applied through the `:root` variables alone. The file is regenerated
on every theme change; it is safe to read, diff or delete; the plugin goes inert until it comes
back.

## How changes take effect

The plugin polls the file every two seconds. Changing the PTM theme rewrites it and Seanime
repaints within a couple of seconds, without reloading. Nothing is written outside that path and
no existing configuration is overwritten.

## Seanime in Docker

The plugin reads the file **inside the Seanime container**, so the PTM state directory has to
be mounted there:

```yaml
volumes:
  - ${XDG_STATE_HOME:-$HOME/.local/state}/ptm:/home/seanime/.local/state/ptm:ro
```

Without it the plugin reports `Not found`.

## Tested against

Seanime 3.10.4 (desktop app and browser client), PTM Rosepine palette in light and dark,
including Seanime in Docker with the mount above.
