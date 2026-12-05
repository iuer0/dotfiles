#!/bin/bash
# Paquets i ajustos per jugar i per al micròfon.  Executa:  sudo bash ~/.config/hypr/scripts/joc-setup.sh
set -euo pipefail
[[ $EUID -eq 0 && -n ${SUDO_USER:-} ]] || { echo "Executa'l amb sudo des del teu usuari"; exit 1; }

echo "== Actualització del sistema i paquets nous =="
pacman -Syu --needed gamemode lib32-gamemode mangohud lib32-mangohud gamescope alsa-utils lib32-alsa-plugins

# no instal·lar rtkit: amb els G PRO X l'àudio sonava pixelat (queda emmascarat)

echo "== GameMode: permís per pujar la prioritat dels jocs =="
usermod -aG gamemode "$SUDO_USER"

echo "== Micròfon: Discord no pot canviar-ne el volum =="
install -d /etc/pipewire/pipewire-pulse.conf.d /etc/wireplumber/wireplumber.conf.d
cat > /etc/pipewire/pipewire-pulse.conf.d/90-microfon-estable.conf <<'C'
pulse.rules = [
    {
        matches = [ { application.process.binary = "Discord" } ]
        actions = { quirks = [ block-source-volume ] }
    }
]
C

echo "== Auriculars Bluetooth: no passar sols al mode de trucada (mala qualitat) =="
cat > /etc/wireplumber/wireplumber.conf.d/90-bluetooth-sense-canvi.conf <<'C'
wireplumber.settings = {
    bluetooth.autoswitch-to-headset-profile = false
}
C
echo
echo "FET. Torna a Claude i digues que ja està; reinicia l'ordinador quan acabi la baixada de la migració."
