#!/bin/sh
# Audio visualizer for waybar.
# Runs cava in "raw" mode and turns its numbers (0-7) into bar characters.
# After a few seconds of silence it shows invisible bars, so the pill
# stays on the bar at the same width but looks empty.

BARS=12          # how many bars to show
FRAMERATE=30     # updates per second
HIDE_AFTER=3     # seconds of silence before the bars go blank

# One config file per running copy. Waybar starts one copy per monitor,
# so the copies must not share a file or stop each other.
config="/tmp/waybar_cava_$$"
trap 'rm -f "$config"' EXIT

cat > "$config" <<EOF
[general]
bars = $BARS
framerate = $FRAMERATE

[smoothing]
noise_reduction = 85

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
channels = mono
EOF

# Bars drawn fully transparent, used while silent
blank="<span alpha=\"1%\">$(printf '%*s' "$BARS" '' | sed 's/ /▁/g')</span>"

# Show the empty pill right away, before cava starts
echo "$blank"

cava -p "$config" | awk -v hide=$((HIDE_AFTER * FRAMERATE)) -v blank="$blank" '
{
    gsub(/;/, "")
    if ($0 ~ /^0*$/) silent++; else silent = 0

    if (silent > hide) {
        if (!hidden) { print blank; fflush(); hidden = 1 }
        next
    }
    hidden = 0

    gsub(/0/, "▁"); gsub(/1/, "▂"); gsub(/2/, "▃"); gsub(/3/, "▄")
    gsub(/4/, "▅"); gsub(/5/, "▆"); gsub(/6/, "▇"); gsub(/7/, "█")
    print
    fflush()
}'
