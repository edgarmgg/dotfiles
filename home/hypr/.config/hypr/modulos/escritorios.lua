-- Lógica de escritorios: 10 fijos, pasar al siguiente con ventanas y rellenar huecos.
local M = {}

local TOTAL = 10

-- Los 10 escritorios existen siempre (persistentes), aunque estén vacíos.
for i = 1, TOTAL do
    hl.workspace_rule({ workspace = tostring(i), persistent = true })
end

-- Pasa al siguiente (paso = 1) o anterior (paso = -1) escritorio con ventanas, dando la vuelta.
function M.mover(paso)
    local actual = hl.get_active_workspace().id
    local ids, pos = {}, 1
    for _, ws in ipairs(hl.get_workspaces()) do
        if ws.id and ws.id > 0 and (ws.windows > 0 or ws.id == actual) then
            ids[#ids + 1] = ws.id
        end
    end
    table.sort(ids)
    for i, id in ipairs(ids) do
        if id == actual then pos = i end
    end
    hl.dispatch(hl.dsp.focus({ workspace = ids[(pos - 1 + paso) % #ids + 1] }))
end

-- Rellena huecos: los escritorios con ventanas pasan a ocupar los primeros números.
-- Solo ocurre al cambiar de escritorio. El activo conserva siempre su sitio (esté vacío
-- o no): si no, una ventana mandada a un escritorio con hueco delante se colaba en el hueco.
local compactando = false
local function compactar()
    if compactando then return end
    compactando = true
    local activo = hl.get_active_workspace()
    local ocupados = {}
    for _, ws in ipairs(hl.get_workspaces()) do
        if ws.id and ws.id > 0 and ws.windows > 0 and not (activo and ws.id == activo.id) then
            ocupados[#ocupados + 1] = ws
        end
    end
    table.sort(ocupados, function(a, b) return a.id < b.id end)

    local slot = 0
    for _, ws in ipairs(ocupados) do
        slot = slot + 1
        if activo and slot == activo.id then slot = slot + 1 end
        if ws.id ~= slot then
            for _, w in ipairs(ws:get_windows()) do
                hl.dispatch(hl.dsp.window.move({ workspace = slot, window = w, follow = false }))
            end
        end
    end
    compactando = false
end

hl.on("workspace.active", function() hl.timer(compactar, { timeout = 50, type = "oneshot" }) end)

return M
