#!/bin/sh
# Area screenshot: always copied to the clipboard.
# A notification with a preview pops up: click it to also save the file.
# Ignore it (or close it) and nothing is saved.

dir="$HOME/Bilder/Skjermbilder/"
name="Skjermbilde_$(date +%Y%m%d_%H%M%S).png"
tmp="$(mktemp --suffix=.png)"

# Pick an area (Esc cancels). Dark outside, clear inside, mauve border.
area=$(slurp -b '#00000088' -s '#00000000' -c '#cba6f7ff' -w 1) || { rm -f "$tmp"; exit 0; }

grim -g "$area" "$tmp" || { rm -f "$tmp"; exit 1; }
wl-copy < "$tmp"

# Waits until the notification is clicked or goes away (8 seconds)
action=$(notify-send -i "$tmp" -t 8000 -A "default=Save" \
    "Kopierte skjermbildet" "Trykk for å lagre det")

if [ "$action" = "default" ]; then
    mkdir -p "$dir"
    mv "$tmp" "$dir/$name"
    notify-send -i "$dir/$name" -t 3000 "Skjermbildet ble lagra" "$name"
else
    rm -f "$tmp"
fi
