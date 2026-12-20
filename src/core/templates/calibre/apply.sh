#!/usr/bin/env bash
# shellcheck disable=SC2016 # $name and $p in the filters are jq variables
#
# Merge the rendered palette into calibre's gui.json and select it, or take it
# out again. Updates every install found: native, Flatpak or both.
#
# calibre keeps its interface palettes in gui.json together with all its other
# GUI settings, so the palette cannot be a file of its own.
#
# Usage: apply.sh [undo]
set -euo pipefail

name="ptm"
palette="${XDG_CACHE_HOME:-$HOME/.cache}/ptm/calibre/palette.json"
settings=(
    "${XDG_CONFIG_HOME:-$HOME/.config}/calibre/gui.json"
    "$HOME/.var/app/com.calibre_ebook.calibre/config/calibre/gui.json"
)

tmp=""
trap 'rm -f -- "$tmp"' EXIT

# Run jq over one gui.json and replace it only when the result differs.
# calibre writes sorted keys, two-space indent and no final newline.
update_gui() {
    local gui=$1
    shift
    tmp="$(mktemp "$gui.tmp.XXXXXX")"
    jq -jS --indent 2 --arg name "$name" "$@" "$gui" >"$tmp"
    if cmp -s "$gui" "$tmp"; then
        rm -f -- "$tmp"
    else
        chmod --reference="$gui" "$tmp"
        mv -- "$tmp" "$gui"
    fi
}

case "${1:-}" in
    "" | undo) ;;
    *)
        echo "Usage: $0 [undo]" >&2
        exit 2
        ;;
esac

if ! command -v jq >/dev/null 2>&1; then
    echo "Warning: the calibre template needs jq." >&2
    exit 1
fi

if [ "${1:-}" = undo ]; then
    for gui in "${settings[@]}"; do
        [ -f "$gui" ] || continue
        jq -e --arg name "$name" '
            .dark_palettes[$name] or .light_palettes[$name]
            or .dark_palette_name == $name or .light_palette_name == $name
        ' "$gui" >/dev/null || continue
        # "system" is calibre's default color_palette.
        update_gui "$gui" '
            del(.dark_palettes[$name], .light_palettes[$name])
            | if .dark_palette_name == $name or .light_palette_name == $name
              then .color_palette = "system" else . end
            | if .dark_palette_name == $name then .dark_palette_name = "" else . end
            | if .light_palette_name == $name then .light_palette_name = "" else . end
        '
    done
    rm -f -- "$palette"
    exit 0
fi

applied=0
for gui in "${settings[@]}"; do
    [ -f "$gui" ] || continue
    update_gui "$gui" --slurpfile p "$palette" '
        .dark_palettes[$name] = $p[0].dark
        | .light_palettes[$name] = $p[0].light
        | .dark_palette_name = $name
        | .light_palette_name = $name
        | .color_palette = $p[0].mode
    '
    applied=1
done

# PTM shows a failed hook's "Warning:" line in Settings.
if [ "$applied" = 0 ]; then
    echo "Warning: calibre settings not found. Launch calibre once, then apply the theme again." >&2
    exit 1
fi
