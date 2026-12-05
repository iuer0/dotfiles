-- Zoom proporcional: quan una finestra s'estreny, l'app redueix el zoom (Ctrl+- / Ctrl+0).
-- El kitty no hi és: ja ho fa amb kitty/lletra_proporcional.py.
local apps = { ["firefox"] = true, ["discord"] = true, ["com.anthropic.Claude"] = true }

-- nivell = quantes vegades es prem Ctrl+- segons l'amplada respecte del monitor
local function nivell(r)
    if r >= 0.85 then return 0 end
    if r >= 0.65 then return 1 end
    if r >= 0.40 then return 2 end
    return 3
end

-- l'estat es desa perquè un "hyprctl reload" no perdi quin zoom té cada finestra
local desat = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/zoom-proporcional-" .. (os.getenv("HYPRLAND_INSTANCE_SIGNATURE") or "")
local fet, vist = {}, {}
do
    local h = io.open(desat)
    if h then
        for l in h:lines() do
            local a, n = l:match("^(%S+) (%d)$")
            if a then fet[a] = tonumber(n) end
        end
        h:close()
    end
end
local function desa()
    local h = io.open(desat, "w")
    if not h then return end
    for a, n in pairs(fet) do h:write(a, " ", n, "\n") end
    h:close()
end

local function tecla(w, key)
    hl.dispatch(hl.dsp.send_shortcut({ mods = "CTRL", key = key, window = w }))
end

local function revisa()
    for _, w in ipairs(hl.get_windows()) do
        local m = w.monitor
        if apps[w.class] and m and w.mapped then
            local ample = w.size.x or w.size[1]
            local a = w.address
            if vist[a] == ample then  -- mida estable (no s'està arrossegant)
                local n = nivell(ample / (m.width / m.scale))
                if n ~= (fet[a] or 0) then
                    tecla(w, "0")
                    for _ = 1, n do tecla(w, "minus") end
                    fet[a] = n
                    desa()
                end
            end
            vist[a] = ample
        end
    end
end

hl.timer(function()
    local ok, err = pcall(revisa)
    if not ok then print("zoom-proporcional: " .. tostring(err)) end
end, { timeout = 600, type = "repeat" })
