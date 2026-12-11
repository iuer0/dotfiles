-- Hyprland: HP OMEN 16, AMD 860M + RTX 5070. Ricing "crom fosc" (fitxers a ./rice).
-- Original sense ricing: ./backup-pre-ricing

-- ---- Pantalla ----
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- ---- GPU: la AMD integrada dibuixa l'escriptori; la NVIDIA, només amb prime-run ----
-- (els symlinks són perquè AQ_DRM_DEVICES separa amb ":" i els camins by-path en porten)
hl.env("AQ_DRM_DEVICES", "@HOME@/.config/hypr/gpu-amd:@HOME@/.config/hypr/gpu-nvidia")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("XDG_MENU_PREFIX", "arch-")
-- colors foscos per a les apps KDE (rice/xdg/kdeglobals)
hl.env("XDG_CONFIG_DIRS", os.getenv("HOME") .. "/.config/hypr/rice/xdg:/etc/xdg")
do
    local mine = os.getenv("HOME") .. "/.config/hypr/rice/xdg-data"
    local dirs = os.getenv("XDG_DATA_DIRS") or "/usr/local/share:/usr/share"
    if not dirs:find(mine, 1, true) then hl.env("XDG_DATA_DIRS", mine .. ":" .. dirs) end
end
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
-- vídeo (fons animat, apps Qt) descodificat per la gràfica AMD (VA-API): abans Quickshell obria CUDA
-- a la NVIDIA només pel fons de vídeo, li ocupava ~800 MB de memòria i no la deixava dormir
hl.env("QT_FFMPEG_DECODING_HW_DEVICE_TYPES", "vaapi")
hl.env("LIBVA_DRIVER_NAME", "radeonsi")
--- Steam (i tot el que llança) amb la NVIDIA: rice/bin/steam passa per prime-run
do
    local bin = os.getenv("HOME") .. "/.config/hypr/rice/bin"
    local path = os.getenv("PATH") or "/usr/local/bin:/usr/bin"
    if not path:find(bin, 1, true) then hl.env("PATH", bin .. ":" .. path) end
end

-- ---- Programes ----
local rice        = os.getenv("HOME") .. "/.config/hypr/rice"
hl.env("KITTY_CONFIG_DIRECTORY", rice .. "/kitty")

local terminal    = "kitty"
local fileManager = "dolphin"
local rofi        = "rofi -theme " .. rice .. "/rofi.rasi"
local menu        = rofi .. " -show drun -show-icons"
local browser     = "firefox"

-- ---- Autoarrencada ----
hl.on("hyprland.start", function()
    -- barra, dock, ginys i fons (Quickshell); si no arrenca, la barra antiga
    hl.exec_cmd(rice .. "/bin/escriptori")   -- Quickshell; waybar de reserva només si no arrenca
    -- swaync és el servei de systemd, amb la config i l'estil del rice (~/.config/systemd/user/swaync.service.d/crom.conf):
    -- així és igual si l'engega Hyprland, D-Bus en arribar una notificació o un client
    hl.exec_cmd("systemctl --user restart swaync.service")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("udiskie --tray --no-menu-checkbox-workaround")   -- caselles reals al menú (no imatges), les dibuixa Quickshell
    -- el diàleg de contrasenya d'administrador el dibuixa Quickshell (rice/quickshell/Auth.qml); hyprpolkitagent només si Quickshell no arrenca
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("hypridle")
    hl.exec_cmd(rice .. "/bin/teclat")   -- llums del teclat amb els colors de la paleta (si hi ha el controlador)
    hl.exec_cmd("/usr/lib/geoclue-2.0/demos/agent")   -- deixa que el temps de Quickshell pregunti a GeoClue on som (rice/bin/on-soc)
    hl.exec_cmd(rice .. "/bin/gps-mobil")   -- el GPS del mòbil per Bluetooth, cap a GeoClue (/dev/shm/gps-mobil.sock)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)

-- ---- Teclat i ratolí ----
hl.config({
    input = {
        kb_layout    = "es",
        follow_mouse = 1,
        sensitivity  = 0,
        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            disable_while_typing = true,
        },
    },
    -- ---- Aspecte: cantonades arrodonides, vora de crom, vidre blau ----
    general = {
        gaps_in = 5, gaps_out = 10, gaps_workspaces = 40, border_size = 1, layout = "master",
        col = {
            active_border   = { colors = { "rgba(ffffffe6)", "rgba(ffffff40)", "rgba(ffffff26)", "rgba(ffffffb3)" }, angle = 35 },
            inactive_border = "rgba(d8af8f1c)",
        },
    },
    decoration = {
        rounding = 14,  -- finestres arrodonides, com la resta
        active_opacity     = 1.0,
        inactive_opacity   = 1.0,
        fullscreen_opacity = 1.0,
        blur   = { enabled = true, size = 3, passes = 2, noise = 0.0, contrast = 1.0, brightness = 0.70, vibrancy = 0.2, popups = true },
        shadow = { enabled = true, range = 24, render_power = 3, color = "rgba(0a0706cc)" },
    },
    animations = { enabled = true },
    xwayland   = { force_zero_scaling = true },  -- sense text borrós a les apps X11
    dwindle    = { preserve_split = true },
    master     = { new_status = "slave", mfact = 0.5 },
    -- allow_session_lock_restore: si el bloqueig de Quickshell petés, es pot tornar a bloquejar amb hyprlock des d'una consola
    misc       = { force_default_wallpaper = 0, disable_hyprland_logo = true, background_color = "rgb(090605)", allow_session_lock_restore = true },
})

hl.curve("crom", { type = "bezier", points = { {0.16, 1}, {0.3, 1} } })
-- canvi d'escriptori: lliscament lateral sencer, sense fos, amb rebot al final
hl.curve("rebot", { type = "bezier", points = { {0.34, 1.45}, {0.64, 1} } })
hl.curve("lineal", { type = "bezier", points = { {0, 0}, {1, 1} } })
hl.animation({ leaf = "windows",     enabled = true, speed = 4,  bezier = "crom" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 4,  bezier = "crom", style = "popin 88%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 2,  bezier = "crom", style = "popin 92%" })
hl.animation({ leaf = "fade",        enabled = true, speed = 3,  bezier = "crom" })
hl.animation({ leaf = "layers",      enabled = true, speed = 3,  bezier = "crom", style = "fade" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 4.5, bezier = "rebot", style = "slide" })
hl.animation({ leaf = "border",      enabled = true, speed = 5,  bezier = "crom" })

-- Quickshell (qs-*) porta el seu propi vidre fals (Vidre.qml: el fons ja desenfocat), així la gràfica no el refà a cada fotograma
for _, ns in ipairs({ "waybar", "rofi", "swaync-control-center", "swaync-notification-window" }) do
    hl.layer_rule({ name = "vidre-" .. ns, match = { namespace = ns }, blur = true, ignore_alpha = 0.2 })
end

-- els menús i el panell lateral: el vidre fals només serveix sobre el fons; quan hi ha una finestra al darrere,
-- Vidre.qml s'amaga i aquest desenfocament real mostra la finestra (els píxels transparents no es desenfoquen)
for _, ns in ipairs({ "qs-menu", "qs-side" }) do
    hl.layer_rule({ name = "vidre-real-" .. ns, match = { namespace = ns }, blur = true, ignore_alpha = 0.2 })
end

-- el selector de fons porta les seves pròpies animacions
hl.layer_rule({ name = "selector-fons", match = { namespace = "qs-walls" }, no_anim = true })
-- el panell lateral es desenrotlla ell sol: sense l'animació de capa del compositor
hl.layer_rule({ name = "panell-pergami", match = { namespace = "qs-side" }, no_anim = true })

-- el terminal ja porta la seva transparència (només el fons, el text queda nítid)
hl.window_rule({ name = "kitty-nitid", match = { class = "^(kitty)$" }, opacity = "1.0 override 0.95 override 1.0 override" })
-- Spotify de vidre: es veu el fons desenfocat a través de la finestra
hl.window_rule({ name = "spotify-vidre", match = { class = "^([Ss]potify)$" }, opacity = "0.86 override 0.80 override 1.0 override" })
-- Obsidian de vidre, igual: el tema (rice/obsidian/crom-fosc.css) hi posa panells negres translúcids
hl.window_rule({ name = "obsidian-vidre", match = { class = "^(md\\.obsidian\\.Obsidian|obsidian)$" }, opacity = "0.88 override 0.82 override 1.0 override" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- ---- Dreceres ----
local mod = "SUPER"
local function run(keys, cmd, opts) hl.bind(keys, hl.dsp.exec_cmd(cmd), opts) end

run(mod .. " + Return", terminal)
run(mod .. " + Q", terminal)
run("CTRL + ALT + T", terminal)
run(mod .. " + E", fileManager)
run(mod .. " + B", browser)
run(mod .. " + A", "claude-desktop")
run(mod .. " + H", "~/.config/hypr/scripts/ajuda.sh")
local ui = "qs -p " .. rice .. "/quickshell ipc call ui toggle "
run(mod .. " + Escape", ui .. "power")  -- menú de sessió
run(mod .. " + Tab", ui .. "control")  -- panell lateral
run(mod .. " + Space", ui .. "control")
run(mod .. " + R", ui .. "ginys")      -- desplega i plega els ginys de l'escriptori
run(mod .. " + M", ui .. "music")
run(mod .. " + D", ui .. "controls")  -- panell lateral, controls
run(mod .. " + W", ui .. "walls")
run(mod .. " + I", ui .. "settings")
run(mod .. " + L", rice .. "/bin/bloqueja")      -- prepara el vidre de la targeta i bloqueja
run(mod .. " + N", ui .. "notis")      -- el panell amb les notificacions a tota l'alçada
-- porta-retalls: el menú de Quickshell (cerca, miniatures, arrossegar imatges); bin/porta-retalls encara l'obre amb rofi
run(mod .. " + SHIFT + V", ui .. "clip")
-- captures: es desen a <carpeta d'imatges>/Captures (bin/imatges) i queden al porta-retalls
-- Impr Pant obre l'editor (retallar, dibuixar, encerclar); amb Ctrl o Maj es fan directes
local captura = rice .. "/bin/captura "
run("Print", captura .. "editar")
run(mod .. " + SHIFT + S", captura .. "editar")
run("CTRL + Print", captura .. "regio")
run("SHIFT + Print", captura .. "pantalla")
hl.window_rule({ name = "editor-captures", match = { class = "^(org\\.satty\\.satty)$" }, no_anim = true, fullscreen = true })      -- sempre a tota la pantalla, també amb terminals a l'espai

hl.bind(mod .. " + C", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + M", hl.dsp.exit())
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + J", hl.dsp.layout("swapwithmaster"))

-- Moure el focus i les finestres
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
end

-- Super+Ctrl+2/3: la finestra flota al forat de la 2a (meitat dreta) o 3a (quart inferior dret)
-- Super+Ctrl+1: torna a la disposició normal
local function al_lloc(n)
    local w = hl.get_active_window()
    local m = hl.get_active_monitor()
    if not w or not m then return end
    if n == 1 then
        hl.dispatch(hl.dsp.window.float({ action = "disable", window = w }))
        return
    end
    local r = m.reserved
    local ample, alt = math.floor(m.width / m.scale + 0.5), math.floor(m.height / m.scale + 0.5)
    local util_x, util_y = r.left, r.top
    local util_w, util_h = ample - r.left - r.right, alt - r.top - r.bottom
    local fora, dins = 11, 6 -- gaps_out/gaps_in + vora
    local x = math.floor(util_x + util_w / 2 + dins)
    local y = math.floor(util_y + fora)
    if n == 3 then y = math.floor(util_y + util_h / 2 + dins) end
    local amplada = math.floor(util_x + util_w - fora - x)
    local alcada = math.floor(util_y + util_h - fora - y)
    if w.fullscreen and w.fullscreen ~= 0 then hl.dispatch(hl.dsp.window.fullscreen({ window = w })) end
    hl.dispatch(hl.dsp.window.float({ action = "enable", window = w }))
    hl.dispatch(hl.dsp.window.resize({ x = amplada, y = alcada, relative = false, window = w }))
    hl.dispatch(hl.dsp.window.move({ x = m.x + x, y = m.y + y, relative = false, window = w }))
end
for n = 1, 3 do
    hl.bind(mod .. " + CTRL + " .. n, function() al_lloc(n) end)
end

-- Espais de treball 1-10
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Tecles multimèdia, volum i brillantor
local held = { locked = true, repeating = true }
run("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", held)
run("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", held)
run("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", held)
run("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", held)
run("XF86MonBrightnessUp", "brightnessctl s 5%+", held)
run("XF86MonBrightnessDown", "brightnessctl s 5%-", held)
run("XF86AudioPlay", "playerctl play-pause", { locked = true })
run("XF86AudioNext", "playerctl next", { locked = true })
run("XF86AudioPrev", "playerctl previous", { locked = true })

-- ---- Regles ----
hl.window_rule({
    name  = "flotants",
    match = { class = "^(pavucontrol|blueman-manager|nm-connection-editor|org.pulseaudio.pavucontrol)$" },
    float = true,
    center = true,
    size = { 900, 640 },
})

-- Les apps no es poden maximitzar soles (kitty ho demana en obrir-se i tapava les altres)
hl.window_rule({ name = "no-auto-maximitzar", match = { class = ".*" }, suppress_event = "maximize" })

-- ---- Jocs: refresc variable a pantalla completa, sense efectes i sense bloqueig per inactivitat (també amb comandament) ----
-- tearing permès: als jocs (immediate) els fotogrames surten sense esperar el refresc, menys latència
hl.config({ misc = { vrr = 2 }, general = { allow_tearing = true } })
-- jocs a pantalla completa: la pantalla mostra directament el fotograma del joc, sense recompondre'l (2 = només contingut de joc)
hl.config({ render = { direct_scanout = 2 } })
local jocs = "^(steam_app_.*|gamescope|deadlock|cs2|.*-win64-shipping\\.exe)$"   -- l'últim: jocs Unreal d'Epic (Fortnite...)
hl.window_rule({ name = "jocs", match = { class = jocs }, idle_inhibit = "focus", no_blur = true, immediate = true, opacity = "1.0 override 1.0 override 1.0 override" })

-- diàlegs d'obrir i desar fitxers (portal GTK): centrats i prou grans perquè es vegin els botons
hl.window_rule({ name = "triar-fitxers", match = { class = "^(xdg-desktop-portal-gtk)$" }, float = true, center = true, size = { 1000, 700 } })

-- selector de compartir pantalla: finestra flotant, centrada i més petita
hl.window_rule({ name = "compartir", match = { class = "^(hyprland-share-picker)$" }, float = true, center = true, size = { 760, 520 } })

-- ---- Ajustos fets des de la finestra de configuració (han d'anar al final) ----
do
    local f = rice .. "/ajustos.lua"
    local h = io.open(f)
    if h then
        h:close()
        local ok, err = pcall(dofile, f)
        if not ok then print("ajustos.lua: " .. tostring(err)) end
    end
end
-- finestra de configuració del sistema (Quickshell)
hl.window_rule({ name = "ajustos", match = { title = "^(Configuració del sistema)$" }, float = true, center = true, size = { 1100, 780 },
    border_size = 0, rounding = 22, opacity = "1.0 override 1.0 override 1.0 override" })  -- la vora i el vidre els dibuixa ella
run(mod .. " + comma", ui .. "ajustos")

-- zoom de les apps proporcional a l'amplada de la finestra
dofile(rice .. "/zoom-proporcional.lua")

-- els espais només amb terminals fan servir la disposició en espiral
dofile(rice .. "/disposicio-terminals.lua")

-- so en canviar de mida les finestres
dofile(rice .. "/sons-finestres.lua")
