fzf_theme_opts="\
--color=bg+:{{colors.surface_variant.default.hex}}
--color=bg:{{colors.surface.default.hex}}
--color=spinner:{{colors.terminal_cursor.default.hex}}
--color=hl:{{colors.error.default.hex}}
--color=fg:{{colors.terminal_foreground.default.hex}}
--color=header:{{colors.error.default.hex}}
--color=info:{{colors.primary.default.hex}}
--color=pointer:{{colors.terminal_cursor.default.hex}}
--color=marker:{{colors.on_surface_variant.default.hex}}
--color=fg+:{{colors.on_surface.default.hex}}
--color=prompt:{{colors.primary.default.hex}}
--color=hl+:{{colors.error.default.hex}}
--color=selected-bg:{{colors.terminal_normal_black.default.hex}}
--color=border:{{colors.terminal_selection_bg.default.hex}}
--color=label:{{colors.on_surface.default.hex}}"

# Split FZF_DEFAULT_OPTS into shell words and drop previous --color
# options, keeping every other user option. Quoted values and # comments
# stay verbatim, so e.g. --preview 'bat --color=always {}' is not
# mistaken for a color option. The current palette is appended last,
# keeping FZF_DEFAULT_OPTS bounded on re-source or across nested shells.
fzf_base=""
if [ -n "${FZF_DEFAULT_OPTS:-}" ]; then
    fzf_word=""
    fzf_skip_next=0
    fzf_state=normal
    fzf_resume=normal
    fzf_flush() {
        [ -z "$fzf_word" ] && return
        if [ "$fzf_skip_next" -eq 1 ]; then
            fzf_skip_next=0
            case "$fzf_word" in
                -*|+*) ;;
                *)
                    fzf_word=""
                    return
                    ;;
            esac
        fi
        case "$fzf_word" in
            --color=*) ;;
            --color) fzf_skip_next=1 ;;
            *) fzf_base="${fzf_base:+$fzf_base
}$fzf_word" ;;
        esac
        fzf_word=""
    }
    while IFS= read -r -n1 -d '' fzf_char; do
        case "$fzf_state" in
            normal)
                case "$fzf_char" in
                    "'") fzf_word="$fzf_word$fzf_char"; fzf_state=single ;;
                    '"') fzf_word="$fzf_word$fzf_char"; fzf_state=double ;;
                    "\\") fzf_word="$fzf_word$fzf_char"; fzf_resume=normal; fzf_state=escape ;;
                    "#")
                        if [ -z "$fzf_word" ]; then
                            fzf_state=comment
                        fi
                        fzf_word="$fzf_word$fzf_char"
                        ;;
                    ' '|$'\t'|$'\n') fzf_flush ;;
                    *) fzf_word="$fzf_word$fzf_char" ;;
                esac
                ;;
            comment)
                if [ "$fzf_char" = $'\n' ]; then
                    fzf_base="${fzf_base:+$fzf_base
}$fzf_word"
                    fzf_word=""
                    fzf_state=normal
                else
                    fzf_word="$fzf_word$fzf_char"
                fi
                ;;
            single)
                fzf_word="$fzf_word$fzf_char"
                [ "$fzf_char" = "'" ] && fzf_state=normal
                ;;
            double)
                fzf_word="$fzf_word$fzf_char"
                if [ "$fzf_char" = "\\" ]; then
                    fzf_resume=double
                    fzf_state=escape
                elif [ "$fzf_char" = '"' ]; then
                    fzf_state=normal
                fi
                ;;
            escape)
                fzf_word="$fzf_word$fzf_char"
                fzf_state=$fzf_resume
                ;;
        esac
    done <<< "$FZF_DEFAULT_OPTS"
    fzf_flush
    unset -f fzf_flush
    unset fzf_word fzf_char fzf_skip_next fzf_state fzf_resume
fi
if [ -n "$fzf_base" ]; then
    export FZF_DEFAULT_OPTS="$fzf_base
$fzf_theme_opts"
else
    export FZF_DEFAULT_OPTS="$fzf_theme_opts"
fi
unset fzf_theme_opts fzf_base
