#!/bin/sh
# Prepara el tema d'inici de sessió amb la paleta i el fons actuals i l'instal·la (demana la contrasenya).
#   instalar.sh            instal·la o actualitza
#   instalar.sh preparar DIR   només munta el tema a DIR, per provar-lo
#   instalar.sh treure     torna a la pantalla d'inici d'abans
set -e
here=$(dirname "$(readlink -f "$0")")
rice=$(dirname "$here")
dest=/usr/share/sddm/themes/crom-fosc
conf=/etc/sddm.conf.d/50-crom-fosc.conf

if [ "$1" = treure ]; then
    sudo rm -rf "$dest" "$conf"
    echo "Fet: torna la pantalla d'inici d'abans."
    exit 0
fi

if [ "$1" = preparar ]; then out=$2; else out=$(mktemp -d)/crom-fosc; trap 'rm -rf "$(dirname "$out")"' EXIT; fi
mkdir -p "$out"
cp "$here/crom-fosc/Main.qml" "$here/crom-fosc/Formes.qml" "$here/crom-fosc/metadata.desktop" "$out/"
# la lletra de la interfície (Geist): SDDM corre amb el seu usuari i no veu ~/.local/share/fonts
geist=$(fc-match -f '%{file}' 'Geist:weight=bold')
case "$geist" in *[Gg]eist*) cp "$geist" "$out/Geist.ttf" ;; esac

# fons: el que hi ha posat (d'un vídeo, el primer fotograma), nítid i a la mida de la pantalla
wall=$(python3 -I -c 'import json, sys; print(json.load(open(sys.argv[1])).get("wall", ""))' "$rice/quickshell/state.json" 2>/dev/null || true)
[ -f "$wall" ] || wall="$rice/walls/06-everest.jpg"
ffmpeg -v error -y -i "$wall" -frames:v 1 -vf "scale=2560:1600:force_original_aspect_ratio=increase:flags=lanczos,crop=2560:1600" -q:v 2 "$out/fons.jpg"

# vidre: el mateix fons, desenfocat com el vidre fals de l'escriptori, per a la targeta d'entrada
"$rice/bin/fons-vidre" "$out/fons.jpg" "$out/vidre.jpg" 2560 1600

# colors de la paleta posada
python3 -I - "$rice" > "$out/theme.conf" <<'PY'
import json, os, sys
rice = sys.argv[1]
try:
    actual = open(os.path.join(rice, "paletes-estat/actual")).read().strip()
except OSError:
    actual = "posta"
llista = json.load(open(os.path.join(rice, "paletes.json")))
c = next((p for p in llista if p["id"] == actual), llista[0])["colors"]
print("[General]\nbackground=fons.jpg\nvidre=vidre.jpg\nfons=%s\naccent=%s\nfosc=%s\ntext=%s\napagat=%s" % (c[0], c[1], c[2], c[3], c[5]))
PY
chmod -R a+rX "$out"
[ "$1" = preparar ] && exit 0

echo "S'instal·larà el tema a $dest i s'activarà a $conf."
sudo rm -rf "$dest"
sudo cp -r --no-preserve=ownership "$out" "$dest"
sudo mkdir -p /etc/sddm.conf.d
printf '[Theme]\nCurrent=crom-fosc\n' | sudo tee "$conf" >/dev/null
echo "Fet. Es veurà la propera vegada que tanquis la sessió o engeguis."
