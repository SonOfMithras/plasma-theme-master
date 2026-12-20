#!/usr/bin/env bash
set -euo pipefail

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}"
config_file="$config_dir/fuzzel/fuzzel.ini"
# Home-relative when the config lives under $HOME: fuzzel expands `~`, and a
# fuzzel.ini tracked in a dotfiles repo must not record a machine path.
case "$config_dir" in
    "$HOME"/*) include_path="~/${config_dir#"$HOME"/}/fuzzel/themes/ptm" ;;
    *) include_path="$config_dir/fuzzel/themes/ptm" ;;
esac
include_line="include=$include_path"

mkdir -p "$(dirname "$config_file")"

write_if_changed() {
    local target="$1" tmp="$2"
    if [ ! -e "$target" ] && [ ! -L "$target" ]; then
        mv "$tmp" "$target"
        return
    fi
    if ! cmp -s "$target" "$tmp"; then
        cat "$tmp" >"$target"
    fi
    rm -f "$tmp"
}

if [ ! -f "$config_file" ]; then
    echo "$include_line" >"$config_file"
elif grep -q '^include=.*ptm' "$config_file"; then
    # Normalise an existing ptm include to the relative form; identical
    # content means no write, so repeated applications are free.
    tmp_file="$(mktemp "${config_file}.tmp.XXXXXX")"
    sed 's|^include=.*ptm.*|'"$include_line"'|' "$config_file" >"$tmp_file"
    write_if_changed "$config_file" "$tmp_file"
elif grep -q '^include=.*themes' "$config_file"; then
    tmp_file="$(mktemp "${config_file}.tmp.XXXXXX")"
    sed 's|^include=.*themes.*|'"$include_line"'|' "$config_file" >"$tmp_file"
    write_if_changed "$config_file" "$tmp_file"
else
    [ -s "$config_file" ] && [ -n "$(tail -c1 "$config_file")" ] && echo >>"$config_file"
    echo "$include_line" >>"$config_file"
fi
