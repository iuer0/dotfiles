#!/usr/bin/env bash
# Copies config/ into ~/.config, backing up everything it overwrites.
set -euo pipefail
src="$(cd "$(dirname "$0")" && pwd)/config"
dst="$HOME/.config"
now="$(date +%Y%m%d-%H%M%S)"

read -rp "Smoked Glass will be installed into $dst. Continue? [y/N] " r
[[ "$r" == [yY]* ]] || exit 0

[ -d "$dst/hypr" ] && mv "$dst/hypr" "$dst/hypr.bak-$now"

while IFS= read -r -d '' f; do
    rel="${f#"$src"/}"
    out="$dst/$rel"
    mkdir -p "$(dirname "$out")"
    if [ -e "$out" ]; then mv "$out" "$out.bak-$now"; fi
    cp -P -p "$f" "$out"      # -P: the links stay links (icon theme @2x folders, Kvantum theme)
    if [ ! -L "$out" ] && grep -Iq '@HOME@' "$out"; then sed -i "s|@HOME@|$HOME|g" "$out"; fi
done < <(find "$src" \( -type f -o -type l \) -print0)

# Hybrid GPU: Hyprland splits AQ_DRM_DEVICES on ":" and by-path names contain colons
amd=/dev/dri/by-path/pci-0000:06:00.0-card
nvidia=/dev/dri/by-path/pci-0000:05:00.0-card
if [ -e "$amd" ] && [ -e "$nvidia" ]; then
    ln -sfn "$amd" "$dst/hypr/gpu-amd"
    ln -sfn "$nvidia" "$dst/hypr/gpu-nvidia"
else
    sed -i 's|^hl.env("AQ_DRM_DEVICES"|-- &|' "$dst/hypr/hyprland.lua"
    echo "This machine doesn't have the same two GPUs: AQ_DRM_DEVICES has been disabled."
fi
mkdir -p "$HOME/Imatges/Fons"
"$dst/hypr/rice/bin/cursor" || echo "The CromCursor theme could not be drawn (is librsvg installed?)."
echo "Done. Log out and back into Hyprland."
