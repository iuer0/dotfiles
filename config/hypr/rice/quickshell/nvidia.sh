#!/bin/sh
# Prints "nv <state> <load %> <temperature>" for the NVIDIA card without waking it up.
#   off  = suspended          idle = powered but only the desktop holds it (not queried, so it can sleep)
#   on   = a program uses it  (queried with nvidia-smi)
# Qui la té oberta es mira amb un sol find (abans, un ls per procés: 0,5 s de CPU cada 2 s)
for d in /sys/class/drm/card?/device; do
    [ "$(cat $d/vendor 2>/dev/null)" = 0x10de ] || continue
    [ "$(cat $d/power/runtime_status)" = active ] || { echo "nv off 0 0"; exit; }
    # Sober no deixa llegir els seus fd: per a ell es mira la memòria mapada (maps)
    for p in $( { find /proc/[0-9]*/fd -maxdepth 1 -lname /dev/nvidia0 -printf '%h\n' 2>/dev/null
                  grep -ls /dev/nvidia0 /proc/[0-9]*/maps; } | cut -d/ -f3 | sort -u); do
        case "$(cat /proc/$p/comm 2>/dev/null)" in Hyprland|swaync|qs|quickshell|nvidia-smi|"") continue ;; esac
        q=$(timeout 2 nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader,nounits | head -1 | tr -d ,)
        echo "nv on ${q:-0 0}"; exit
    done
    echo "nv idle 0 0"; exit
done
echo "nv none 0 0"
