# Karere

Themes the WhatsApp Web interface inside [Karere](https://github.com/tobagin/karere)
using the current PTM palette.

Requires Karere **4.4.0 or later**, which supports loading a custom `user.css`
stylesheet. Use the [Flatpak](https://flathub.org/apps/io.github.tobagin.karere)
or a native package such as `karere` or
[`karere-bin`](https://aur.archlinux.org/packages/karere-bin) from the AUR.

PTM generates the stylesheet at:

- Native: `$XDG_CONFIG_HOME/io.github.tobagin.karere/user.css`
  (normally `~/.config/io.github.tobagin.karere/user.css`).
- Flatpak: `~/.var/app/io.github.tobagin.karere/config/io.github.tobagin.karere/user.css`.

The path matches Karere's upstream `user_css_path()` implementation. Enable
Karere in PTM's community templates; no additional manual setup or hooks
are needed. The manifest checks for `/usr/bin/karere` so that the stylesheet
can be generated even before Karere has created its configuration directory.
For Flatpak, launch Karere once to create its per-app directory.

Karere **4.5.0 or later** reloads `user.css` when it changes. In Karere 4.4.x,
press **Ctrl+R** to reload WhatsApp Web after changing the PTM theme.

The template affects WhatsApp Web content, not Karere's native GTK interface,
and supports both light and dark PTM palettes.
