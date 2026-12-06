#!/usr/bin/env bash
# Dreceres de teclat: les mostra el menú de Quickshell (Keys.qml), que llegeix la llista d'aquí sota.
# Les línies "## " són els títols de secció. Si Quickshell no hi és, surt la llista a rofi.
qs -p "$HOME/.config/hypr/rice/quickshell" ipc call ui toggle keys 2>/dev/null && exit
sed -n "/<<'L'$/,/^L$/{//!p}" "$0" | grep -v '^## ' | rofi -theme "$HOME/.config/hypr/rice/rofi.rasi" -dmenu -i -p 󰌌 >/dev/null
exit
: <<'L'
## panell i escriptori
Super + Tab / Espai    Panell lateral
Super + R              Desplega i plega els ginys
Super + M              Reproductor
Super + W              Aparença: fons i paleta
Super + I              Mode edició de l'escriptori
Super + ,              Configuració del sistema
Super + N              Notificacions
Super + Shift + V      Historial del porta-retalls
## aplicacions
Super + Enter          Terminal
Ctrl + Alt + T         Terminal
Super + B              Firefox (espai 2)
Super + A              Claude Desktop (espai 3)
Super + E              Fitxers
## finestres
Super + C              Tanca la finestra
Super + F              Pantalla completa
Super + V              Finestra flotant
Super + J              Fa principal la finestra
Super + fletxes        Canvia de finestra
Super + Shift + fletxes  Mou la finestra
Super + ratolí         Mou (esquerre) o redimensiona (dret)
## espais
Super + 1..0           Canvia d'espai
Super + Shift + 1..0   Envia la finestra a un espai
## captures
Impr Pant              Captura i edita (retallar, dibuixar)
Super + Shift + S      Captura i edita
Ctrl + Impr Pant       Captura ràpida d'una regió
Maj + Impr Pant        Captura ràpida de la pantalla
## sessió
Super + L              Bloqueja
Super + Esc            Menú de sessió
Super + H              Aquesta ajuda
L
