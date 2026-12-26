#!/bin/sh
# Clipboard history as a rofi mode (uses cliphist).
# Rofi runs this with no argument to get the list, and runs it again
# with the chosen entry when you pick one.

if [ -z "$1" ]; then
    # List: show the text only, keep cliphist's id hidden in ROFI_INFO
    cliphist list | while IFS="$(printf '\t')" read -r id preview; do
        printf '%s\0info\037%s\n' "$preview" "$id"
    done
else
    # Picked: copy that entry again. Printing nothing makes rofi close.
    printf '%s\t%s\n' "$ROFI_INFO" "$1" | cliphist decode | wl-copy >/dev/null 2>&1
fi
