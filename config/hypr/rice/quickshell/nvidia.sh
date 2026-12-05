#!/bin/sh
# Prints "nv <state> <load %> <temperature>" for the NVIDIA card without waking it up.
#   off  = suspended          idle = powered but only the desktop holds it (not queried, so it can sleep)
#   on   = a program uses it  (queried with nvidia-smi)
for d in /sys/class/drm/card?/device; do
    [ "$(cat $d/vendor 2>/dev/null)" = 0x10de ] || continue
    [ "$(cat $d/power/runtime_status)" = active ] || { echo "nv off 0 0"; exit; }
    for p in /proc/[0-9]*; do
        ls -l $p/fd 2>/dev/null | grep -q '/dev/nvidia0$' || continue
        case "$(cat $p/comm 2>/dev/null)" in Hyprland|swaync|qs|quickshell|nvidia-smi|"") continue ;; esac
        q=$(timeout 2 nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader,nounits | head -1 | tr -d ,)
        echo "nv on ${q:-0 0}"; exit
    done
    echo "nv idle 0 0"; exit
done
echo "nv none 0 0"
