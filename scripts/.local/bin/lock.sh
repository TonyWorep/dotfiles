#!/bin/sh
# Locks the screen with the same look as the login screen.
# Usage: lock.sh          use the theme that the login screen uses
# If the lock screen can't start or crashes, swaylock takes over.

config="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell-lock"

# Do nothing if the screen is already locked
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/lock-screen.lock"
flock -n 9 || exit 0

# After a crash, go straight to swaylock instead of restarting
export QS_DISABLE_CRASH_HANDLER=1

[ -n "$1" ] && export LOCK_THEME="$1"

if command -v quickshell >/dev/null && [ -f "$config/shell.qml" ]; then
    quickshell -p "$config" 9>&-
    # 10 means it was unlocked with the right password
    [ $? -eq 10 ] && exit 0
fi

exec swaylock -f -c 1e1e2e
