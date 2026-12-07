-- Lógica de escritorios: pasar al siguiente con ventanas y renumerar sin huecos.
local M = {}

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

-- Escritorios sin huecos: tras vaciar uno, los demás se renumeran a 1, 2, 3...
-- (así el punto N de la barra es siempre el escritorio N de Super+N).
-- Se renumera con change_id en orden ascendente; el activo cuenta aunque esté vacío.
local compactando = false
local function compactar()
    if compactando then return end
    compactando = true
    local activo = hl.get_active_workspace()
    local ids = {}
    for _, ws in ipairs(hl.get_workspaces()) do
        if ws.id and ws.id > 0 and (ws.windows > 0 or (activo and ws.id == activo.id)) then
            ids[#ids + 1] = ws
        end
    end
    table.sort(ids, function(a, b) return a.id < b.id end)
    for i, ws in ipairs(ids) do
        if ws.id ~= i then hl.dispatch(hl.dsp.workspace.change_id({ workspace = ws, id = i })) end
    end
    compactando = false
end

hl.on("workspace.removed", function() hl.timer(compactar, { timeout = 50, type = "oneshot" }) end)
hl.on("workspace.active",  function() hl.timer(compactar, { timeout = 50, type = "oneshot" }) end)

return M
