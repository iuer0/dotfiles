-- So quan una finestra canvia de mida (Super+ratolí dret, Super+F, Super+V, Super+Ctrl+1/2/3...).
-- Hyprland no avisa dels canvis de mida: es mira la finestra activa i sona quan la mida ja s'ha quedat quieta.
-- No sona quan el canvi ve d'obrir o tancar finestres, ni dins dels jocs.
local so = "qs -p " .. os.getenv("HOME") .. "/.config/hypr/rice/quickshell ipc call ui so "
local abans            -- { qui, quantes, ample, alt } de l'última mirada
local inici            -- superfície abans de començar a canviar
local calma = 0        -- mirades que s'ignoren després d'obrir, tancar o moure finestres

local function mira()
    local w = hl.get_active_window()
    if not w or not w.size or (w.class or ""):match("^steam_app_") or w.class == "gamescope" then abans, inici = nil, nil return end
    local ara = { qui = w.address, quantes = #hl.get_windows(), ample = w.size.x, alt = w.size.y }
    local a = abans
    abans = ara
    if not a or a.quantes ~= ara.quantes then calma, inici = 4, nil return end
    if a.qui ~= ara.qui then inici = nil return end
    if calma > 0 then calma = calma - 1 return end
    if a.ample ~= ara.ample or a.alt ~= ara.alt then
        inici = inici or a.ample * a.alt
    elseif inici then
        local ara_s = ara.ample * ara.alt
        hl.exec_cmd(so .. (ara_s > inici and "amplia" or ara_s < inici and "redueix" or "amplia"))
        inici = nil
    end
end

hl.timer(function() pcall(mira) end, { timeout = 150, type = "repeat" })
