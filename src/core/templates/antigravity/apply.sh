#!/usr/bin/env bash
set -euo pipefail

# 1. Sync Antigravity Agent custom theme seeds (~/.gemini/config/config.json)
config_file="${HOME}/.gemini/config/config.json"
theme_file="${HOME}/.gemini/config/theme.json"

if [ -f "$theme_file" ]; then
    mkdir -p "$(dirname "$config_file")"
    if [ -f "$config_file" ] && command -v jq >/dev/null 2>&1; then
        tmp_file="$(mktemp "${config_file}.tmp.XXXXXX")"
        jq -s '
            .[0].userSettings.customThemeSeedsDark = .[1].userSettings.customThemeSeedsDark
            | .[0].userSettings.customThemeSeedsLight = .[1].userSettings.customThemeSeedsLight
            | .[0].userSettings.themeMode //= "THEME_MODE_INHERIT"
            | .[0]
        ' "$config_file" "$theme_file" >"$tmp_file"
        if ! cmp -s "$config_file" "$tmp_file"; then
            cat "$tmp_file" >"$config_file"
        fi
        rm -f "$tmp_file"
    elif [ ! -f "$config_file" ]; then
        cp "$theme_file" "$config_file"
    fi
fi

# 2. Deploy the native Plasma Theme Master extension and configure Antigravity IDE
#    (sets workbench.colorTheme, workbench.preferredDarkColorTheme, and
#    workbench.preferredLightColorTheme)
if command -v plasma-theme-master-helper-vscode >/dev/null 2>&1; then
    plasma-theme-master-helper-vscode || true
fi

if command -v python3 >/dev/null 2>&1; then
    python3 - <<'PY'
import json, os, re, shutil

home = os.path.expanduser("~")
xdg_config = os.environ.get("XDG_CONFIG_HOME") or os.path.join(home, ".config")

is_dark_env = os.environ.get("PTM_IS_DARK", "").strip().lower()
is_dark = (is_dark_env != "light") if is_dark_env else True
active_theme = "Plasma Theme Master" if is_dark else "Plasma Theme Master Light"

def strip_jsonc(raw: str) -> str:
    out, i, n = [], 0, len(raw)
    in_str = in_line = in_block = False
    while i < n:
        c = raw[i]
        if in_line:
            if c == "\n":
                in_line = False
                out.append(c)
            i += 1
        elif in_block:
            if c == "*" and i + 1 < n and raw[i + 1] == "/":
                in_block = False
                i += 2
            else:
                i += 1
        elif in_str:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(raw[i + 1])
                i += 2
            else:
                if c == '"':
                    in_str = False
                i += 1
        else:
            if c == '"':
                in_str = True
                out.append(c)
                i += 1
            elif c == "/" and i + 1 < n and raw[i + 1] == "/":
                in_line = True
                i += 2
            elif c == "/" and i + 1 < n and raw[i + 1] == "*":
                in_block = True
                i += 2
            else:
                out.append(c)
                i += 1
    cleaned = "".join(out)
    return re.sub(r",(\s*[}\]])", r"\1", cleaned)

# Deploy extension manifest if ~/.antigravity/extensions or ~/.antigravity-ide/extensions exists
for ext_base in (os.path.join(home, ".antigravity", "extensions"),
                 os.path.join(home, ".antigravity-ide", "extensions")):
    if not os.path.isdir(ext_base):
        continue
    for folder, pub, name, ver in (
        ("ptm.ptmtheme-0.0.5-universal", "ptm", "ptmtheme", "0.0.5"),
        ("ptm.ptmtheme-0.0.5", "ptm", "ptmtheme", "0.0.5"),
        ("plasma-theme-master.plasma-theme-master-1.0.0-universal", "plasma-theme-master", "plasma-theme-master", "1.0.0"),
        ("plasma-theme-master.plasma-theme-master-1.0.0", "plasma-theme-master", "plasma-theme-master", "1.0.0"),
    ):
        ext_dir = os.path.join(ext_base, folder)
        os.makedirs(os.path.join(ext_dir, "themes"), exist_ok=True)
        pkg_path = os.path.join(ext_dir, "package.json")
        if not os.path.isfile(pkg_path):
            pkg = {
                "name": name,
                "displayName": "Plasma Theme Master",
                "description": "Dynamic theme synchronized by Plasma Theme Master",
                "version": ver,
                "publisher": pub,
                "engines": {"vscode": "^1.60.0"},
                "categories": ["Themes"],
                "contributes": {
                    "themes": [
                        {"label": "Plasma Theme Master", "uiTheme": "vs-dark", "path": "./themes/PTMTheme-color-theme.json", "_watch": True},
                        {"label": "Plasma Theme Master Light", "uiTheme": "vs", "path": "./themes/PTMTheme-color-theme.json", "_watch": True},
                        {"label": "PTMTheme", "uiTheme": "vs-dark", "path": "./themes/PTMTheme-color-theme.json", "_watch": True},
                    ]
                },
            }
            with open(pkg_path, "w", encoding="utf-8") as f:
                json.dump(pkg, f, indent=2)

# Update Antigravity IDE User/settings.json
for app_dir in ("Antigravity", "Antigravity IDE"):
    user_dir = os.path.join(xdg_config, app_dir, "User")
    settings_path = os.path.join(user_dir, "settings.json")
    if not os.path.isdir(user_dir) and not os.path.isfile(settings_path):
        continue
    os.makedirs(user_dir, exist_ok=True)
    data = {}
    if os.path.isfile(settings_path):
        bak_path = settings_path + ".ptm.bak"
        if not os.path.exists(bak_path):
            shutil.copy2(settings_path, bak_path)
        raw = open(settings_path, "r", encoding="utf-8").read()
        if raw.strip():
            try:
                data = json.loads(strip_jsonc(raw))
            except Exception:
                continue
    changed = False
    for k, v in (
        ("workbench.colorTheme", active_theme),
        ("workbench.preferredDarkColorTheme", "Plasma Theme Master"),
        ("workbench.preferredLightColorTheme", "Plasma Theme Master Light"),
    ):
        if data.get(k) != v:
            data[k] = v
            changed = True
    if changed or not os.path.isfile(settings_path):
        tmp_path = settings_path + ".ptm.tmp"
        with open(tmp_path, "w", encoding="utf-8") as f:
            json.dump(data, f, indent=2)
            f.write("\n")
        os.replace(tmp_path, settings_path)
PY
fi
