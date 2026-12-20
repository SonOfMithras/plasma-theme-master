set -l fzf_theme_opts "\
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
set -l nl '
'
set -l fzf_base
if set -q FZF_DEFAULT_OPTS[1]
    set -l fzf_word
    set -l fzf_skip_next 0
    set -l fzf_state normal
    set -l fzf_resume normal
    set -l fzf_current (string join ' ' -- $FZF_DEFAULT_OPTS | string collect)
    for fzf_char in (string split '' -- $fzf_current)
        switch $fzf_state
            case normal
                switch $fzf_char
                    case "'"
                        set fzf_word "$fzf_word$fzf_char"
                        set fzf_state single
                    case '"'
                        set fzf_word "$fzf_word$fzf_char"
                        set fzf_state double
                    case "\\"
                        set fzf_word "$fzf_word$fzf_char"
                        set fzf_resume normal
                        set fzf_state escape
                    case '#'
                        if not set -q fzf_word[1]
                            set fzf_state comment
                        end
                        set fzf_word "$fzf_word$fzf_char"
                    case '*'
                        if test "$fzf_char" = " " -o "$fzf_char" = \t -o "$fzf_char" = \n
                            if set -q fzf_word[1]
                                set -l fzf_keep 1
                                if test $fzf_skip_next -eq 1
                                    set fzf_skip_next 0
                                    if not string match -q -r -- '^[-+]' "$fzf_word"
                                        set fzf_keep 0
                                    end
                                end
                                if test $fzf_keep -eq 1
                                    if test "$fzf_word" = "--color"
                                        set fzf_skip_next 1
                                    else if not string match -q -- '--color=*' "$fzf_word"
                                        set fzf_base $fzf_base "$fzf_word"
                                    end
                                end
                                set fzf_word
                            end
                        else
                            set fzf_word "$fzf_word$fzf_char"
                        end
                end
            case comment
                if test "$fzf_char" = \n
                    set fzf_base $fzf_base "$fzf_word"
                    set fzf_word
                    set fzf_state normal
                else
                    set fzf_word "$fzf_word$fzf_char"
                end
            case single
                set fzf_word "$fzf_word$fzf_char"
                if test "$fzf_char" = "'"
                    set fzf_state normal
                end
            case double
                set fzf_word "$fzf_word$fzf_char"
                if test "$fzf_char" = "\\"
                    set fzf_resume double
                    set fzf_state escape
                else if test "$fzf_char" = '"'
                    set fzf_state normal
                end
            case escape
                set fzf_word "$fzf_word$fzf_char"
                set fzf_state $fzf_resume
        end
    end
    if set -q fzf_word[1]
        if test "$fzf_state" = comment
            set fzf_base $fzf_base "$fzf_word"
        else
            set -l fzf_keep 1
            if test $fzf_skip_next -eq 1
                set fzf_skip_next 0
                if not string match -q -r -- '^[-+]' "$fzf_word"
                    set fzf_keep 0
                end
            end
            if test $fzf_keep -eq 1; and test "$fzf_word" != "--color"; and not string match -q -- '--color=*' "$fzf_word"
                set fzf_base $fzf_base "$fzf_word"
            end
        end
    end
end

set -l fzf_base_text (string join $nl -- $fzf_base | string collect)
if test -n "$fzf_base_text"
    set -gx FZF_DEFAULT_OPTS "$fzf_base_text$nl$fzf_theme_opts"
else
    set -gx FZF_DEFAULT_OPTS "$fzf_theme_opts"
end
