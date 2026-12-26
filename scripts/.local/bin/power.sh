#!/bin/sh
# Power menu as a rofi mode.
# "Lock" only shows up when swaylock is installed.

entry() {
    printf '%s\0info\037%s\n' "$1" "$2"
}

main_list() {
    printf '\0no-custom\037true\n'
    command -v swaylock >/dev/null && entry "󰌾  Lås" lock
    entry "󰍃  Logg ut" logout
    entry "󰜉  Start på nytt" ask-reboot
    entry "󰐥  Slå av" ask-poweroff
}

# Actions run in the background after a short pause, so rofi
# can close first. Printing nothing makes rofi close.
later() {
    (sleep 0.3; "$@") >/dev/null 2>&1 &
}

case "$ROFI_INFO" in
    "")           main_list ;;
    ask-reboot)   printf '\0no-custom\037true\n'
                  entry "󰜉  Ja, start på nytt" reboot
                  entry "󰁍  Avbryt" cancel ;;
    ask-poweroff) printf '\0no-custom\037true\n'
                  entry "󰐥  Ja, slå av" poweroff
                  entry "󰁍  Avbryt" cancel ;;
    cancel)       main_list ;;
    lock)         later "$HOME/.local/bin/lock.sh" ;;
    logout)       later pkill -x mango ;;
    reboot)       later systemctl reboot ;;
    poweroff)     later systemctl poweroff ;;
esac
