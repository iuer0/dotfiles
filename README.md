# Smoked Glass — a Hyprland + Quickshell desktop

My Arch Linux desktop built on Hyprland (Lua config) and Quickshell: translucent black glass, white rims,
rounded corners, soft synthesised sounds and colour palettes that switch live.

> In the code it goes by its first name, *crom fosc* (Catalan for "dark chrome"): that's where `CromVidre`,
> `CromCursor` and `crom.qss` come from.

> The interface itself, palette names, script names and code comments are in Catalan.

![Desktop with folded widgets](docs/escriptori.jpg)

![Unfolded widgets and side panel](docs/ginys.jpg)

![Appearance menu](docs/aparenca.jpg)

## Contents

- [Features](#features)
- [Installation](#installation)
- [Repository layout](#repository-layout)
- [Quickshell](#quickshell)
- [Scripts](#scripts)
- [Wallpapers and palettes](#wallpapers-and-palettes)
- [Weather, calendar and other online widgets](#weather-calendar-and-other-online-widgets)
- [Gaming](#gaming)
- [Keybindings](#keybindings)
- [Troubleshooting](#troubleshooting)
- [Credits](#credits)

## Features

**Bar and desktop**

- Top bar in four blocks: launcher, workspaces (with the icons of their apps), status and session;
  system figures and notification count, optionally pending updates and network speed
- Desktop widgets folded into a square of tiles; Super + R unfolds them into a 4–6 column grid with a
  page-turn animation: clock, music, weather, gauges, calendar, notifications, class timetable, network,
  processes, disks, audio visualiser, GitHub contributions, synced song lyrics and more
- With a window open the widgets fly up and shrink into a strip of icons in the top bar (hover for the value);
  only what the bar doesn't already show is kept there
- No duplicate buttons in the bar: the logo is the only panel button. The tray shows every background app,
  and right-clicking a workspace opens the tray menu of the app on it
- Fake glass: the wallpaper is blurred once (`bin/fons-vidre`) and shown behind every panel, so Hyprland
  doesn't have to blur on every frame; real blur comes back when windows are open

**Side panel** (Super + Tab)

- Unrolls diagonally from the bar and stays open until you close it; type to search apps
- Quick tiles and sliders for Wi-Fi, Bluetooth, sound, brightness, battery and do-not-disturb
- Every tile, the clock and the music card open their own page *inside* the panel (notifications, music,
  calendar, weather, sound, network, Bluetooth, battery, clipboard), with a back arrow; the panel shrinks
  to fit the page. Super + Tab on a page goes back to the controls first
- Sound page with output and input devices, plus a volume slider and mute per application
- Notifications that slide away when dismissed, one after another when you clear them all
- Clipboard history with image thumbnails (cliphist)

**System**

- Appearance menu (Super + W): still or video wallpapers, plus pastel, matte and vivid palettes
- System settings window (Super + ,): displays, sound, network, Bluetooth, keyboard, mouse, power,
  sharing and capturing, updates and snapshots, and more
- Own screen-share picker for xdg-desktop-portal-hyprland: screens, windows (live thumbnails),
  workspaces or a region
- Screenshot editor (Print): freeze, crop, draw, circle and annotate, using a themed satty. If the editor ends
  up hidden (behind a fullscreen game), Print brings it to your workspace, and the panel still opens
- Minimal lock screen (Quickshell, with hyprlock as fallback) and matching SDDM login screen: sharp wallpaper,
  clock, date and one password field
- Typed passwords show as a row of small rounded shapes (circle, square, pentagon, heart…) instead of dots,
  on the lock screen, the login screen and the admin password prompt
- Spiral layout for workspaces that only hold terminals
- Self-synthesised sound effects (notifications, panel pages, switches, widgets, button hover,
  workspaces, terminals, window resizing, wallpaper and palette picker) that follow the volume of whatever
  is playing; switch them off or change their level in the sound settings
- Own cursor theme, drawn by `rice/bin/cursor` and recoloured with the active palette
- Matching themes for kitty, GTK, Qt, swaync, rofi, Obsidian and Spotify (spicetify)
- macOS-style app icons (WhiteSur) with the folders in the palette colour
- Qt apps (Dolphin and the rest) use an own Kvantum theme, CromVidre: translucent window background with
  Hyprland's blur behind, list rows and selections as rounded pills, pill-shaped text fields, and the same
  dark panels and cream bars as the rest of the desktop

![Settings](docs/configuracio.png)

## Installation

Made for **Arch Linux** with **Hyprland 0.55 or newer** (tested on 0.57), on an AMD + NVIDIA laptop with
a 2560×1600 display. Other hardware will need some tweaking.

```bash
sudo pacman -S --needed - < packages.txt
```

The interface font, Geist, and the icon theme, WhiteSur, come from the AUR (Geist Mono, for the terminal and
code, is in `packages.txt`); install them with your AUR helper, `paru` or `yay`:

```bash
paru -S otf-geist whitesur-icon-theme
```

```bash
./install.sh
```

The installer copies `config/` into `~/.config`, backs up whatever it overwrites (`*.bak-<date>`), fills
in your home directory where needed and links the two GPUs for Hyprland (or disables that line if your
machine has different ones). Then log out and back in.

Optional:

- Login screen (SDDM): `~/.config/hypr/rice/sddm/instalar.sh` asks for your password; run it again after
  changing palette or wallpaper. `instalar.sh treure` reverts it
- Cursor: the installer draws `CromCursor`; pick it in the settings window, under appearance
- The updates page uses your AUR helper (`paru` or `yay`, whichever is installed; with neither it updates
  the official repositories with `pacman`), plus `flatpak` and `snapper` if you have them
- Terminal prompt, at the end of `~/.bashrc`:
  `[ "$TERM" = xterm-kitty ] && . ~/.config/hypr/rice/kitty/prompt.sh`
- Spotify: `spicetify config current_theme CromFosc color_scheme night inject_theme_js 0 && spicetify backup apply`
- Obsidian: copy `~/.config/hypr/rice/obsidian/crom-fosc.css` into your vault's `.obsidian/snippets`
- Gaming tweaks: see [Gaming](#gaming)

## Repository layout

Everything lives under `config/` and is copied as is into `~/.config`.

```
config/
├── hypr/
│   ├── hyprland.lua           main config: monitors, GPUs, input, rules, keybindings, autostart
│   ├── hypridle.conf          dim, lock and suspend timers
│   ├── hyprlock.conf          fallback lock screen (the main one is rice/quickshell/Lock.qml)
│   ├── xdph.conf              screen sharing: own picker, 120 fps
│   ├── scripts/               keybinding help (Super + H) and small helpers
│   └── rice/                  everything the theme is made of
│       ├── quickshell/        bar, panel, widgets, menus and settings (QML)
│       ├── bin/               helper scripts, also on PATH inside the session
│       ├── paletes.json       colour palettes
│       ├── sons/              sound effects and the script that synthesises them
│       ├── *.lua              extra Hyprland pieces: terminal spiral layout, window sounds, zoom
│       ├── kitty/ gtk/ qt/ swaync/ rofi.rasi waybar/ obsidian/ fastfetch/
│       ├── kvantum/           Qt theme CromVidre and the script that generates it from KvFlat
│       │                      themes for other programs (waybar is only the fallback bar)
│       ├── sddm/              login screen theme and its installer
│       ├── xdg/ xdg-data/     portal and KDE settings, the icon theme (folders in the palette colour)
│       ├── walls/             one sample wallpaper and photo credits
│       └── optimitza-jocs.sh  one-off system tweaks for gaming (run with sudo)
├── gtk-3.0/ gtk-4.0/ qt6ct/   toolkit themes pointing at the rice
├── Kvantum/                   selects CromVidre (a link to rice/kvantum)
├── fontconfig/                Geist for the interface, Geist Mono for code
├── fastfetch/ spicetify/
├── spotify-launcher.conf      Spotify on native Wayland
└── systemd/user/              swaync drop-in
```

## Quickshell

`rice/quickshell/shell.qml` is the entry point. `St.qml` (a singleton) holds the shared state: what is
open, audio, network, battery, weather, notifications, media and the saved settings (`state.json`, not in
this repository). `Theme.qml` turns the colours written in the code into the active palette at run time,
so the files themselves always stay in the reference palette, `posta`.

| Files | What they are |
| --- | --- |
| `Bar.qml`, `Bars.qml`, `BarGroup.qml`, `Island.qml` | Top bar and its blocks |
| `Desk.qml`, `Widget.qml`, `Tile.qml`, `W*.qml`, `Weather.qml`, `Cal*.qml`, `Month.qml`, `Player.qml`, `Ring.qml`, `Spark.qml` | Desktop widgets |
| `Side.qml`, `Media.qml`, `Fader.qml`, `VFader.qml` | Side panel and its controls |
| `PanelPage.qml`, `*Page.qml`, `*Menu.qml`, `Notis.qml`, `Clip.qml` | Pages that open inside the panel |
| `Ajustos.qml`, `Aj.qml`, `P*.qml`, `S*.qml` | System settings window and its pages |
| `WallPicker.qml`, `Wall.qml`, `Paletes.qml`, `PaletteCard.qml` | Wallpaper and palette picker |
| `Session.qml`, `Auth.qml`, `Lock.qml`, `Toast.qml`, `TrayMenu.qml`, `Keys.qml` | Session menu, polkit prompt, lock screen, reload notice, tray menus, keybinding hints |
| `compartir.qml` | Screen-share picker (started by `bin/compartir`, not by the shell) |
| `Frame.qml`, `Glass.qml`, `Vidre.qml`, `Btn.qml`, `Entry.qml`, `PageSwitch.qml`, `Formes.qml`, `T.qml`, `Ic.qml`, … | Building blocks (`Formes.qml`: the password shapes) |

Everything can be driven from a terminal or a keybinding:

```bash
qs -p ~/.config/hypr/rice/quickshell ipc call ui toggle <name>
```

where `<name>` is `control`, `controls`, `ginys`, `music`, `walls`, `settings`, `ajustos`, `power`,
`notis` or `clip`. Other calls: `ui paleta <id>`, `ui wall <path>`, `ui temps` (refresh the weather),
`ui obre <settings page>`.

Quickshell reloads itself when a file is saved; if the new version doesn't load, it keeps the old one and
writes the error to its log (see [Troubleshooting](#troubleshooting)).

## Scripts

All in `config/hypr/rice/bin`.

| Script | What it does |
| --- | --- |
| `escriptori` | Starts Quickshell; the fallback bar (waybar + hyprpaper) only appears if it dies within 10 s |
| `paleta <id>` | Switches the palette of the whole desktop (Quickshell, GTK, Qt, kitty, swaync, cursor, fastfetch…) |
| `fons-vidre`, `fons-llista`, `fons-poster` | Blurred copy of the wallpaper for the fake glass, wallpaper list with thumbnails, first frame of video wallpapers |
| `fons-video` | Screen-sized copy of a video wallpaper (made once, on the AMD GPU), so a 4K video isn't scaled on every frame |
| `captura editar\|regio\|finestra\|pantalla` | Screenshots; `editar` freezes the screen and opens the editor. Saved to `<pictures>/Captures` and copied |
| `compartir` | Screen-share picker for the portal (`xdph.conf`); falls back to the stock picker if it fails |
| `bloqueja` | Locks with the Quickshell lock screen; if Quickshell doesn't answer, prepares the blurred card and uses hyprlock |
| `avisos` | Listens to notifications for the panel history and saves their images |
| `porta-retalls` | Clipboard history with thumbnails in rofi (the panel has its own) |
| `so <name> <volume>` | Plays a desktop sound, quieter when something else is playing |
| `cava-musica` | Audio visualiser fed only by the music player |
| `imatges` | Your pictures folder in your system's language (`xdg-user-dir PICTURES`: `~/Pictures`, `~/Imatges`…) |
| `actualitzacions` | Counts pending updates (repos, and AUR through `paru` or `yay`) without touching the system database |
| `on-soc`, `gps-mobil` | Where the computer is, for the weather: GeoClue with nearby Wi-Fi, or a phone's GPS over Bluetooth |
| `calendari` | Downloads your Google Calendar (secret iCal address) for the calendar |
| `cursor`, `cursor-posa` | Draws the cursor theme in the palette colour; applies a cursor everywhere |
| `fastfetch`, `fastfetch-logo` | fastfetch drawn in two boxes with icons next to the palette logo (data from `rice/fastfetch/dades.jsonc`); draws the logo |
| `steam`, `epic` | Steam and the Epic Games launcher on the NVIDIA GPU, with gaming settings |
| `discord` | Discord on the AMD GPU only, so it doesn't keep the NVIDIA one awake |
| `teclat` | Keyboard backlight in the palette colours (HP OMEN 4-zone, needs the `omen-rgb-keyboard` driver; does nothing without it) |
| `VirtualBox` | VirtualBox with the desktop theme |

## Wallpapers and palettes

Drop images or videos into a `Fons` folder inside your pictures folder (`~/Pictures/Fons` on an English
system; see `bin/imatges`). Only one sample photo is included.
Palettes live in `rice/paletes.json` (21 of them, from the soft `posta` to vivid ones); switch in the
appearance menu or with `~/.config/hypr/rice/bin/paleta <id>`. The files in this repository are written
in the `posta` palette, which is the reference one.

## Weather, calendar and other online widgets

Nothing is sent anywhere until you set it up.

- **Weather** (Open-Meteo): enter a city in the settings. If GeoClue knows precisely where you are
  (nearby Wi-Fi networks, or a phone's GPS through `bin/gps-mobil`), that position is used instead;
  a position known only from the IP address is ignored, since it is often another town. The reload
  button on the widget looks again.
- **Phone GPS**: an app that shares NMEA over Bluetooth (e.g. *Share GPS*); `bin/gps-mobil` bridges it to
  GeoClue (`/etc/geoclue/geoclue.conf`, `[network-nmea]` with `nmea-socket=/dev/shm/gps-mobil.sock`).
  Indoors the phone often has no fix; the last good one is reused for 6 hours.
- **Calendar**: copy the calendar's *Secret address in iCal format* (Google Calendar → Settings → your
  calendar → Integrate calendar) into `~/.config/crom-privat/google-calendar.url` (one address per line,
  `chmod 600`; it is a password, keep it out of any repository). `bin/calendari` downloads it every
  15 minutes and when the calendar opens; without the file the calendar just says how to set it up.
- **GitHub**: reads only the public contributions page, once you enter a username.
- **Lyrics**: the lyrics widget asks [LRCLIB](https://lrclib.net) (open, no account) for the playing
  song, sending only its title, artist, album and length. The current line is highlighted and a click
  seeks there; lyrics without timestamps are spread over the song and marked as approximate.
- **Class timetable**: a plain text file, `rice/quickshell/horari.txt` (one class per line).

## Gaming

- Games (`steam_app_*`, gamescope, Deadlock, CS2 and Unreal games such as Fortnite) get their own window
  rule: no blur, fully opaque, tearing allowed (`immediate`) and direct scanout, for lower latency
- `bin/steam` and `bin/epic` start the launchers through `prime-run` on the NVIDIA GPU, with a large
  shader cache, NVIDIA Reflex and DLSS updates for Proton games
- Video decoding in Quickshell stays on the AMD GPU, so the NVIDIA one is left to the game
- FPS overlay (MangoHud, `~/.config/MangoHud/MangoHud.conf`) on games started from `bin/steam` and
  `bin/epic`: FPS, frame time and 1 % low in the palette colours, toggled with Right Shift + F12. For 32-bit
  games also install `lib32-mangohud` (multilib). Epic's launcher overrides the Vulkan layer path, so
  `bin/epic` requests MangoHud as an explicit layer
- Discord, if it can see the NVIDIA GPU, opens a ~300 MiB CUDA context there and the card never sleeps
  (~24 W at idle). `bin/discord` hides it; point your launcher at it:
  `sed 's|^Exec=/usr/bin/discord|Exec='"$HOME"'/.config/hypr/rice/bin/discord|' /usr/share/applications/discord.desktop > ~/.local/share/applications/discord.desktop`
- `~/.config/spotify-launcher.conf` runs Spotify natively on Wayland: under XWayland it keeps drawing
  (~20 % CPU and GPU) even on a hidden workspace
- `sudo ~/.config/hypr/rice/optimitza-jocs.sh` (once): zram swap and ananicy-cpp with the CachyOS rules

## Keybindings

| Keys | Action |
| --- | --- |
| Super + Tab / Space | Side panel: controls and system (type to search apps) |
| Super + D | Side panel, controls |
| Super + N | Side panel, notifications |
| Super + R | Unfold and fold the desktop widgets |
| Super + M | Media player |
| Super + W | Appearance: wallpaper and palette |
| Super + I | Desktop edit mode |
| Super + , | System settings |
| Super + Shift + V | Clipboard history |
| Super + Esc | Session menu |
| Super + L | Lock |
| Super + H | Show keybindings |
| Super + Enter, Super + Q, Ctrl + Alt + T | Terminal |
| Super + B | Browser |
| Super + E | Files |
| Super + A | Claude Desktop |
| Super + C | Close window |
| Super + F | Fullscreen |
| Super + V | Toggle floating |
| Super + P | Pseudo-tile |
| Super + J | Make window the master |
| Super + Ctrl + 2 / 3 | Float the window over the right half / bottom-right quarter; Super + Ctrl + 1 puts it back |
| Super + arrows | Move focus |
| Super + Shift + arrows | Move window |
| Super + 1..0 | Switch workspace |
| Super + Shift + 1..0 | Send window to workspace |
| Super + scroll | Next / previous workspace |
| Super + mouse | Move (left) / resize (right) |
| Print Screen, Super + Shift + S | Capture and edit (saved to `<pictures>/Captures`, e.g. `~/Pictures/Captures`) |
| Ctrl + Print Screen | Quick region capture |
| Shift + Print Screen | Quick full-screen capture |
| Super + Shift + M | Quit Hyprland |

Volume, brightness and media keys work as usual, also on the lock screen.

## Troubleshooting

- **Stuck on the lock screen**: if Quickshell crashed while locked, Hyprland keeps the session locked.
  Switch to a console (Ctrl + Alt + F3), log in and run
  `HYPRLAND_INSTANCE_SIGNATURE=$(ls /run/user/$UID/hypr | head -1) hyprlock`, then go back (Ctrl + Alt + F1)
  and unlock there (`misc:allow_session_lock_restore` is on for this).
- **Two bars at once, or the old bar**: the fallback bar only appears if Quickshell couldn't start.
  Look at the Quickshell log: `ls -t /run/user/$UID/quickshell/by-id/*/log.log | head -1` is the newest.
- **A change to a QML file did nothing**: it probably failed to load; the log names the file and line.
- **Screen sharing**: if the own picker fails, the stock `hyprland-share-picker` opens instead.
- **Weather shows the wrong town**: set your city in the settings; see
  [Weather](#weather-calendar-and-other-online-widgets).

## Credits

- Icons: [WhiteSur](https://github.com/vinceliuice/WhiteSur-icon-theme) by vinceliuice, GPL-3.0; the folders in
  `rice/xdg-data/icons` are WhiteSur's, recoloured
- Qt theme (`rice/kvantum`): generated from KvFlat by Tsu Jan, part of [Kvantum](https://github.com/tsujan/Kvantum), GPL-3.0
- Photographs: see `config/hypr/rice/walls/CREDITS.txt`
