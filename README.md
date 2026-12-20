# Plasma Theme Master

**Version 2.1.5**

Plasma Theme Master (PTM) unifies KDE Plasma's native and third-party theming tools into a single lightweight Qt6/KF6 GUI, CLI, and background daemon (`~2 MB` RAM).

It extends KDE Plasma's Day/Night cycle across Global Themes, Kvantum, GTK 3/4 & Libadwaita, Flatpak, Klassy window decorations, Material You dynamic palettes, **135+ curated color schemes**, and **135+ external application templates**.

## Features

- **Synchronized Day/Night Switching**: Reads KDE Plasma's Night Color state via D-Bus (with a built-in latitude/longitude solar calculator fallback and independent sunrise/sunset minute offsets) to switch Global, Kvantum, GTK, Flatpak, Klassy, and color palettes automatically.
- **Color Schemes Catalog**: Browse and apply **135 bundled dark/light palettes** (10 official + 125 community palettes, plus custom user JSON palettes) with live preview swatches, native `ptm.colors` KDE ColorScheme generation, accent sync, and day/night Preview Sync Lock.
- **App Templates (135+ Applications)**: Material Design 3 / Matugen-compatible template engine with asynchronous hook execution and live reload across terminals, editors, browsers, chat clients, launchers, and media/gaming apps.
- **Native VS Code & Antigravity Extension**: Deploys an unpacked native theme extension (`Plasma Theme Master` / `Plasma Theme Master Light`) with `_watch: true` hot-reload and automatic `Preferred Dark` / `Preferred Light` theme configuration across VS Code, Antigravity IDE, VSCodium, Code-OSS, Cursor, and Windsurf—without polluting `workbench.colorCustomizations`.
- **Global Theme Editor**: Mix and match components of any Global Theme (Plasma Style, Window Decorations, Icons, Colors, Cursors) with automatic backups and one-click restore.
- **Material You Integration**: Optional wallpaper-driven palette generation via `kde-material-you-colors`.
- **Clean Reset Tooling**: `plasma-theme-master clean-templates` purges generated theme files, removes unpacked editor extensions, strips injected includes, and restores `.ptm.bak` backups.

## Screenshots

| Dashboard | Global Theme Editor |
| :---: | :---: |
| ![Dashboard](screenshots/dashboard-tab.png) | ![Global Theme Editor](screenshots/global-theme-editor-tab.png) |
| **Material You** | **App Templates** |
| ![Material You](screenshots/material-you-tab.png) | ![App Templates](screenshots/universal-sync-tab.png) |

## Installation

### Prerequisites
- KDE Plasma 6.5+, Qt 6 (`Core`, `Widgets`, `DBus`), KF6 (`Config`, `CoreAddons`, `ColorScheme`), CMake, Extra CMake Modules
- *Optional*: Kvantum, Klassy, Flatpak, `pipx` (for `kde-material-you-colors`), `jq` / `python3` (used by several app template hooks)

### Arch Linux (AUR)
```bash
yay -S plasma-theme-master
```

### Install Script (Arch & Debian/Ubuntu)
```bash
git clone https://github.com/SonOfMithras/plasma-theme-master.git
cd plasma-theme-master
./install.sh
```
Checks dependencies, builds and installs to `/usr`, and enables the `plasma-theme-master.service` user daemon.

If building manually on Debian/Ubuntu, install build dependencies first:
```bash
sudo apt update
sudo apt install build-essential cmake extra-cmake-modules qt6-base-dev \
  libkf6config-dev libkf6coreaddons-dev libkf6colorscheme-dev pipx
```

### NixOS / Home Manager (Flake)
Run directly:
```bash
nix run github:SonOfMithras/plasma-theme-master
```
Or import `nixosModules.default` (`programs.plasma-theme-master.enable = true;`) or `homeManagerModules.default` (`services.plasma-theme-master.enable = true;`) from `flake.nix` to install the package and configure the `plasma-theme-master` systemd user service automatically.

## Usage

### GUI
Launch `plasma-theme-master` from your application launcher or terminal:
- **Dashboard**: View active themes and solar schedule, configure Day/Night targets and offsets, or trigger temporary manual overrides.
- **Global Theme Editor**: Customize and clone Global Theme components or restore original defaults.
- **App Templates**: Filter and toggle 135+ bundled and custom application templates by category.
- **Color Schemes**: Preview and apply official, community, or custom palettes to Plasma and enabled apps.
- **Material You**: Configure chroma, tone, and scheme variant for `kde-material-you-colors`.
- **Logs**: Inspect daemon and hook execution logs (`Help` menu also manages Flatpak permissions, daemon status, and config reset).

### CLI Reference

```bash
plasma-theme-master <command> [args]
```

| Command | Description |
|---|---|
| `status` | Show active themes, Night Color / solar schedule, offsets, and Flatpak status. |
| `day` / `night` | Switch immediately to Day or Night mode (`set-static-light` / `set-static-dark`). |
| `set-auto <true\|false>` | Enable or disable automatic solar/Night Color switching. |
| `set-reenable-auto <true\|false>` | Auto-resume automatic mode at the next scheduled transition after a manual override. |
| `set-offset-day <min>` / `set-offset-night <min>` | Shift sunrise or sunset transition in minutes (negative values trigger earlier). |
| `set-global-light <theme>` / `set-global-dark <theme>` | Set preferred Global Theme for Day or Night mode. |
| `set-kvantum <theme>` | Apply a Kvantum theme immediately (`set-kvantum-day` / `set-kvantum-night` for defaults). |
| `set-gtk <theme>` | Apply a GTK theme immediately (`set-gtk-day` / `set-gtk-night` for defaults). |
| `set-flatpak <theme>` | Apply a Flatpak GTK theme (`set-flatpak-day`, `set-flatpak-night`, `set-flatpak-follow <bool>`). |
| `flatpak-status` / `flatpak-setup` | Check or grant Flatpak theme filesystem overrides. |
| `clone-global <src> <dest>` | Clone a Global Theme into `~/.local/share/plasma/look-and-feel/`. |
| `palette-list` | List all bundled and user color palettes. |
| `palette-apply <name> [current\|night\|day]` | Apply a color palette and sync enabled app templates. |
| `sync-list` | List all app templates and their enabled/disabled state. |
| `sync-enable <app>` / `sync-disable <app>` | Enable or disable template sync for an application. |
| `sync-universal` (or `sync-now`) | Render and apply all enabled app templates immediately. |
| `sync-restore <app>` | Restore an application's backed-up configuration. |
| `clean-templates` | Purge all generated template outputs/extensions and restore `.ptm.bak` backups. |
| `log [-n <lines>] [--errors]` | View recent application logs. |
| `daemon` | Run the background daemon (normally managed by `systemd --user`). |
| `uninstall` | Run the uninstallation script. |

## App Templates & Custom Manifests

Templates live in `/usr/share/plasma-theme-master/templates/<id>/template.toml` (bundled) and `~/.local/share/plasma-theme-master/templates/<id>/template.toml` (user custom). Enabled state is stored in `~/.config/plasma-theme-master/config.toml`.

### Creating a Custom Template
Create `~/.local/share/plasma-theme-master/templates/myapp/template.toml`:
```toml
[catalog.myapp]
name = "My App"
category = "misc" # terminal | editor | browser | chat | launcher | system | audio | gaming | ai | misc

[templates.myapp]
input_path = "myapp.conf"
output_path = "$XDG_CONFIG_HOME/myapp/themes/ptm.conf"
post_hook = "myapp --reload"
```
Place `myapp.conf` in the same folder using Matugen/MD3 tokens (e.g. `{{ colors.surface.default.hex }}`, `{{ colors.primary.default.hex }}`), then enable it in the **App Templates** tab or with `plasma-theme-master sync-enable myapp`.

### App-Specific Notes
- **Firefox / Zen Browser**: Set `toolkit.legacyUserProfileCustomizations.stylesheets` to `true` in `about:config`; browser restart is required for `userChrome.css` changes.
- **Discord Clients (Vencord / Vesktop / BetterDiscord / Equicord)**: Generates `ptm-material.theme.css`, `ptm-midnight.theme.css`, and `ptm-system24.theme.css` in each detected client's `themes/` folder—enable your preferred variant once in client settings.
- **Steam (Millennium)**: Requires [Millennium](https://steambrew.app/) with [Material-Theme](https://steambrew.app/theme?id=ipYjqODds05KMcvh7QJn) set to the **Matugen** color option.
- **Hermes Agent**: Select the generated skin once via `hermes config set display.skin ptm`.
- **Konsole**: Running Konsole windows reload profile updates on new tabs/restarts; Kitty live-reloads active sessions immediately.
- **Solar Fallback Location**: Ensure Latitude and Longitude are configured in KDE System Settings (`Night Light` / `Day-Night Cycle`) if relying on solar fallback calculations.
- **Systemd Service**: Manage manually if needed with `systemctl --user status plasma-theme-master.service`.

## Credits & Accreditations

**Author**: Ammar Al-Riyamy ([SonOfMithras](https://github.com/SonOfMithras))

Inspired by or integrating with:
- [Noctalia Community Templates](https://github.com/noctalia-dev/community-templates) & [Noctalia Community Palettes](https://github.com/noctalia-dev/community-palettes)
- [Matugen](https://github.com/InioX/matugen) & [kde-material-you-colors](https://github.com/luisbocanegra/kde-material-you-colors)
- [Kvantum](https://github.com/tsujan/Kvantum/tree/master/Kvantum) & [Klassy](https://github.com/paulmcauley/klassy)
- [Koi](https://github.com/baduhai/Koi), [Caelestia-dots](https://github.com/caelestia-dots/caelestia), & [ML4W Dotfiles](https://github.com/mylinuxforwork/dotfiles)
- [Vencord](https://vencord.dev/) & [BetterDiscord](https://betterdiscord.app/)

## License

MIT License
