#!/bin/sh
# Optimitzacions del sistema per jugar que necessiten permisos d'administrador.
# Executa-ho tu:  sudo ~/.config/hypr/rice/optimitza-jocs.sh
set -e
[ "$(id -u)" = 0 ] || { echo "Executa-ho amb sudo"; exit 1; }

# 1) zram: memòria d'intercanvi comprimida a la RAM. Quan la memòria s'omple (Discord, navegador, Spotify
#    i el joc alhora), el sistema comprimeix a la RAM en lloc d'escriure al disc: sense estrebades.
#    La partició d'intercanvi del disc es queda (prioritat més baixa), també per hibernar.
pacman -S --needed --noconfirm zram-generator
cat > /etc/systemd/zram-generator.conf <<'EOF'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
swap-priority = 100
EOF
cat > /etc/sysctl.d/99-zram.conf <<'EOF'
# amb zram convé fer-lo servir abans; llegir d'un en un (no cal llegir pàgines veïnes)
vm.swappiness = 150
vm.page-cluster = 0
EOF
systemctl daemon-reload
systemctl start systemd-zram-setup@zram0.service
sysctl --system >/dev/null

# 2) ananicy-cpp amb les regles de CachyOS: dona prioritat als jocs i en treu als programes de fons
pacman -S --needed --noconfirm ananicy-cpp cachyos-ananicy-rules
systemctl enable --now ananicy-cpp.service

echo
swapon --show
systemctl is-active ananicy-cpp.service
echo "Fet."
