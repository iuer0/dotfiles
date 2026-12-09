# dotfiles · crom fosc

My Arch Linux desktop built on Hyprland (Lua config) and Quickshell: translucent black, white rims,
rounded corners and colour palettes that switch live.

> The interface itself, palette names and code comments are in Catalan.

![Desktop with folded widgets](docs/escriptori.jpg)

![Unfolded widgets and side panel](docs/ginys.jpg)

![Appearance menu](docs/aparenca.jpg)

## Features

- Top bar, side panel, menus and desktop widgets, all written in Quickshell
- Top bar in four blocks: launcher, workspaces (with the icons of their apps), status and session; system
  figures and notification count included, pending updates and network speed optional
- Desktop widgets folded into a square of tiles; Super + R unfolds them into a 4–6 column grid with a
  page-turn animation: clock, music, weather, gauges, calendar, notifications, class timetable, network,
  processes, disks, audio visualiser, GitHub contributions and more
- With a window open the widgets fly up and shrink into a strip of icons in the top bar (hover for the value)
- Side panel (Super + Tab) that unrolls diagonally and stays open until you close it
- Appearance menu (Super + W): still or video wallpapers, plus pastel, matte and vivid palettes
- System settings window (Super + ,): displays, sound, network, sharing and capturing, updates and snapshots
- Own screen-share picker with live window thumbnails, for xdg-desktop-portal-hyprland
- Screenshot editor (Print): freeze, crop, draw, circle and annotate, using a themed satty
- Minimal lock screen (hyprlock) and matching SDDM login screen: sharp wallpaper, clock, date and one password field
- Spiral layout for workspaces that only hold terminals
- Soft, self-synthesised sound effects (notifications, panel, widgets, button hover, workspaces,
  terminals, window resizing, wallpaper and palette picker) that follow the volume of whatever is playing;
  switch them off or change their level in the sound settings
- Own cursor theme, drawn by `rice/bin/cursor` and recoloured with the active palette
- Matching themes for kitty, GTK, Qt, swaync, Obsidian and Spotify (spicetify)
- Multi-colour ASCII fastfetch logo (a large "i0." with a small Arch "A" as its exponent) that follows
  the active palette

![Settings](docs/configuracio.png)

## Installation

Made for **Arch Linux** with **Hyprland 0.55 or newer** (tested on 0.57), on an AMD + NVIDIA laptop with
a 2560×1600 display. Other hardware will need some tweaking.

```bash
sudo pacman -S --needed - < packages.txt
```

The interface font, Geist, comes from the AUR (Geist Mono, for the terminal and code, is in `packages.txt`):

```bash
paru -S otf-geist
```

```bash
./install.sh
```

The installer copies `config/` into `~/.config`, backs up whatever it overwrites (`*.bak-<date>`) and
fills in your home directory where needed. Then log out and back in.

Optional:

- Login screen (SDDM): `~/.config/hypr/rice/sddm/instalar.sh` asks for your password; run it again after
  changing palette or wallpaper. `instalar.sh treure` reverts it
- Cursor: the installer draws `CromCursor`; pick it in the settings window, under appearance
- The updates page uses `paru`, `flatpak` and `snapper` if you have them
- Terminal prompt, at the end of `~/.bashrc`:
  `[ "$TERM" = xterm-kitty ] && . ~/.config/hypr/rice/kitty/prompt.sh`
- Spotify: `spicetify config current_theme CromFosc color_scheme night inject_theme_js 0 && spicetify backup apply`
- Obsidian: copy `~/.config/hypr/rice/obsidian/crom-fosc.css` into your vault's `.obsidian/snippets`
- Steam on the NVIDIA GPU: `rice/bin/steam` launches it through `prime-run` (package `nvidia-prime`)

## Wallpapers and palettes

Drop images or videos into `~/Imatges/Fons`. Only one sample photo is included.
Palettes live in `rice/paletes.json`; you can also switch with `~/.config/hypr/rice/bin/paleta <id>`.
The files in this repository are written in the `posta` palette, which is the reference one.

The weather widget (Open-Meteo) sends nothing until you enter a city in the settings. The GitHub widget
reads only the public contributions page, once you enter a username. The class timetable is a plain text
file, `rice/quickshell/horari.txt` (one class per line).

The calendar can show your Google Calendar events: copy the calendar's *Secret address in iCal format*
(Google Calendar → Settings → your calendar → Integrate calendar) into `~/.config/crom-privat/google-calendar.url`
(one address per line, `chmod 600`; it is a password, keep it out of any repository). `rice/bin/calendari`
downloads it every 15 minutes and when the calendar opens; without the file the calendar just says how to set it up.

## Keybindings

| Keys | Action |
| --- | --- |
| Super + Tab / Space | Side panel: controls and system (type to search apps) |
| Super + R | Unfold and fold the desktop widgets |
| Super + M | Media player |
| Super + W | Appearance: wallpaper and palette |
| Super + I | Desktop edit mode |
| Super + , | System settings |
| Super + Enter, Ctrl + Alt + T | Terminal |
| Super + B | Firefox (workspace 2) |
| Super + A | Claude Desktop (workspace 3) |
| Super + E | Files |
| Super + C | Close window |
| Super + F | Fullscreen |
| Super + V | Toggle floating |
| Super + J | Make window the master |
| Super + arrows | Move focus |
| Super + Shift + arrows | Move window |
| Super + 1..0 | Switch workspace |
| Super + Shift + 1..0 | Send window to workspace |
| Super + mouse | Move (left) / resize (right) |
| Super + L | Lock |
| Super + N | Notifications |
| Super + Shift + V | Clipboard history |
| Print Screen, Super + Shift + S | Capture and edit (saved to `Imatges/Captures`) |
| Ctrl + Print Screen | Quick region capture |
| Shift + Print Screen | Quick full-screen capture |
| Super + Esc | Session menu |
| Super + H | Show keybindings |

## Credits

- Folder icons (`rice/xdg-data/icons`): derived from
  [Tela circle](https://github.com/vinceliuice/Tela-circle-icon-theme) by vinceliuice, GPL-3.0
- Photographs: see `config/hypr/rice/walls/CREDITS.txt`
