#!/usr/bin/env bash
case $(printf '%s\n' Bloqueja Suspèn "Tanca sessió" Reinicia Apaga | rofi -theme "$HOME/.config/hypr/rice/rofi.rasi" -dmenu -i -p Sessió) in
    Bloqueja)       loginctl lock-session ;;
    Suspèn)         systemctl suspend ;;
    "Tanca sessió") uwsm stop ;;
    Reinicia)       systemctl reboot ;;
    Apaga)          systemctl poweroff ;;
esac
