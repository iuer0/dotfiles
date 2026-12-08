-- Disposició en espiral per als terminals: cada terminal nou parteix per la meitat el lloc de l'anterior.
--   +---------+----+----+
--   |         | 4  |    |
--   |    1    +--+-+ 3  |
--   |         |5 |6|    |
--   |         +--+-+----+
--   |         |    2    |
--   +---------+---------+
-- S'aplica sola als espais on totes les finestres en mosaic són terminals; la resta no canvia.

local terminals = { kitty = true }
-- finestres que no compten: passen per sobre de tot (l'editor de captures, que s'obre a pantalla completa).
-- Si comptessin, l'espai canviaria de disposició en obrir-se i la treuria de la pantalla completa
local apart = { ["org.satty.satty"] = true }

-- quina meitat es queda cada finestra: 1 = esquerra/dalt, 2 = dreta/baix
local queda = { 1, 2, 2, 1, 1 }

local function parteix(b, vertical)
    if vertical then
        local m = math.floor(b.w / 2)
        return { x = b.x, y = b.y, w = m, h = b.h }, { x = b.x + m, y = b.y, w = b.w - m, h = b.h }
    end
    local m = math.floor(b.h / 2)
    return { x = b.x, y = b.y, w = b.w, h = m }, { x = b.x, y = b.y + m, w = b.w, h = b.h - m }
end

hl.layout.register("terminals", {
    recalculate = function(ctx)
        local n = #ctx.targets
        if n == 0 then return end
        local resta = { x = ctx.area.x, y = ctx.area.y, w = ctx.area.w, h = ctx.area.h }
        for i = 1, n - 1 do
            local a, b = parteix(resta, i % 2 == 1)
            if (queda[i] or 1) == 2 then a, b = b, a end
            ctx.targets[i]:place(a)
            resta = b
        end
        ctx.targets[n]:place(resta)
    end,
})

local posada = {} -- disposició que té ara cada espai

local function revisa()
    local normal = hl.get_config("general.layout")
    local hi_ha = {} -- espai -> només terminals?
    for _, w in ipairs(hl.get_windows()) do
        local id = w.workspace and w.workspace.id
        if id and id >= 1 and w.mapped and not w.floating and not apart[w.class] and not (w.fullscreen and w.fullscreen ~= 0) then
            hi_ha[id] = (hi_ha[id] ~= false) and terminals[w.class] == true
        end
    end
    for id = 1, 10 do
        local vol = hi_ha[id] and "lua:terminals" or normal
        if (posada[id] or normal) ~= vol then
            posada[id] = vol
            hl.workspace_rule({ workspace = tostring(id), layout = vol })
        end
    end
end

-- els esdeveniments arriben abans que la finestra acabi d'entrar o sortir: es mira un instant després
local function aviat()
    hl.timer(function()
        local ok, err = pcall(revisa)
        if not ok then print("disposicio-terminals: " .. tostring(err)) end
    end, { timeout = 30, type = "oneshot" })
end

for _, e in ipairs({ "window.open", "window.destroy", "window.close", "window.move_to_workspace", "window.update_rules" }) do
    hl.on(e, aviat)
end
-- Super+V (flotant) no avisa: es repassa també de tant en tant
hl.timer(function() pcall(revisa) end, { timeout = 1000, type = "repeat" })
aviat()
