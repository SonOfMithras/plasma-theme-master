#!/usr/bin/env bash
set -euo pipefail

xdg_config="${XDG_CONFIG_HOME:-$HOME/.config}"
theme_file="$xdg_config/tmux/themes/ptm.conf"

for config_file in "$HOME/.tmux.conf" "$xdg_config/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"; do
  [ -f "$config_file" ] || continue
  tmp_file="$(mktemp "${config_file}.tmp.XXXXXX")"
  awk '
    /^[[:space:]]*source(-file)?[[:space:]]/ && (index($0, "tmux/themes/ptm.conf") || index($0, "tmux/themes/noctalia.conf")) { next }
    { print }
  ' "$config_file" >"$tmp_file"
  if ! cmp -s "$config_file" "$tmp_file"; then
    cat "$tmp_file" >"$config_file"
  fi
  rm -f "$tmp_file"
done

rm -f "$theme_file"
rmdir "$xdg_config/tmux/themes" "$xdg_config/tmux" 2>/dev/null || true
