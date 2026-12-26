#!/bin/sh
# "Now playing" for waybar, using playerctl.

SEP='|::|'

# JSON-escape a string (backslashes and double quotes)
esc() {
    printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

# Waybar hides a module whose text is empty, so "empty" is an
# invisible music icon instead. The pill stays, but looks blank.
empty() {
    printf '{"text":"<span alpha='"'"'1%%'"'"'>󰎆</span>","class":"none","tooltip":"Nothing playing"}\n'
}

# Show the empty pill right away, before any player is found
empty

playerctl --follow metadata --format \
    "{{status}}${SEP}{{markup_escape(title)}}${SEP}{{markup_escape(artist)}}${SEP}{{playerName}}" \
    2>/dev/null |
while IFS= read -r line; do
    if [ -z "$line" ]; then
        empty
        continue
    fi

    status=${line%%"$SEP"*};  rest=${line#*"$SEP"}
    title=${rest%%"$SEP"*};   rest=${rest#*"$SEP"}
    artist=${rest%%"$SEP"*};  player=${rest#*"$SEP"}

    if [ "$status" = "Stopped" ] || [ -z "$title" ]; then
        empty
        continue
    fi

    case "$status" in
        Playing) icon="󰎆"; class="playing" ;;
        *)       icon="󰏤"; class="paused" ;;
    esac

    if [ -n "$artist" ]; then
        text="$icon $title · $artist"
    else
        text="$icon $title"
    fi

    printf '{"text":"%s","class":"%s","tooltip":"%s"}\n' \
        "$(esc "$text")" "$class" "$(esc "$player: $title")"
done
