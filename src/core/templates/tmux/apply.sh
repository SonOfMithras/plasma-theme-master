#!/usr/bin/env bash
set -euo pipefail

xdg_config="${XDG_CONFIG_HOME:-$HOME/.config}"
theme_file="$xdg_config/tmux/themes/ptm.conf"

if ! command -v tmux >/dev/null 2>&1; then
  exit 0
fi

if [ ! -f "$theme_file" ]; then
  echo "Error: rendered tmux theme not found at $theme_file" >&2
  exit 1
fi

if [ -f "$HOME/.tmux.conf" ] || [ -L "$HOME/.tmux.conf" ]; then
  config_file="$HOME/.tmux.conf"
elif [ -f "$xdg_config/tmux/tmux.conf" ] || [ -L "$xdg_config/tmux/tmux.conf" ]; then
  config_file="$xdg_config/tmux/tmux.conf"
elif [ -f "$HOME/.config/tmux/tmux.conf" ] || [ -L "$HOME/.config/tmux/tmux.conf" ]; then
  config_file="$HOME/.config/tmux/tmux.conf"
else
  mkdir -p "$xdg_config/tmux"
  config_file="$xdg_config/tmux/tmux.conf"
  touch "$config_file"
fi

# Use ~-relative path when inside $HOME so tmux always resolves it even when
# XDG_CONFIG_HOME is not exported in the user's interactive shell.
case "$theme_file" in
  "$HOME"/*) source_path="~/${theme_file#"$HOME"/}" ;;
  *)         source_path="$theme_file" ;;
esac
source_line="source-file -q \"$source_path\""

tmp_file="$(mktemp "${config_file}.tmp.XXXXXX")"
trap 'rm -f "$tmp_file"' EXIT
awk '
  /^[[:space:]]*source(-file)?[[:space:]]/ && (index($0, "tmux/themes/ptm.conf") || index($0, "tmux/themes/noctalia.conf")) { next }
  { print }
' "$config_file" >"$tmp_file"
printf '%s\n' "$source_line" >>"$tmp_file"

if ! cmp -s "$config_file" "$tmp_file"; then
  cat "$tmp_file" >"$config_file"
fi

# Live-reload all running user tmux servers (including sessions started before
# tmux.conf existed or via symlinked dotfile configs).
uid="$(id -u)"
socket_dirs=()
[ -n "${TMUX_TMPDIR:-}" ] && socket_dirs+=("$TMUX_TMPDIR/tmux-$uid")
[ -n "${XDG_RUNTIME_DIR:-}" ] && socket_dirs+=("$XDG_RUNTIME_DIR/tmux-$uid")
socket_dirs+=("/tmp/tmux-$uid")

declare -A seen_sockets=()
reloaded=0
for sdir in "${socket_dirs[@]}"; do
  [ -d "$sdir" ] || continue
  for socket_path in "$sdir"/*; do
    [ -S "$socket_path" ] || continue
    real_sock="$(readlink -f "$socket_path" 2>/dev/null || printf '%s' "$socket_path")"
    [ -n "${seen_sockets[$real_sock]:-}" ] && continue
    seen_sockets["$real_sock"]=1

    config_files="$(tmux -N -S "$socket_path" display-message -p '#{config_files}' 2>/dev/null)" || continue
    # Skip isolated test servers started explicitly with -f /dev/null
    [ "$config_files" = "/dev/null" ] && continue

    tmux -N -S "$socket_path" source-file "$theme_file" 2>/dev/null || true
    tmux -N -S "$socket_path" refresh-client -S 2>/dev/null || true
    reloaded=1
  done
done

if [ "$reloaded" -eq 0 ]; then
  if config_files="$(tmux -N display-message -p '#{config_files}' 2>/dev/null)" && [ "$config_files" != "/dev/null" ]; then
    tmux -N source-file "$theme_file" 2>/dev/null || true
    tmux -N refresh-client -S 2>/dev/null || true
  fi
fi
