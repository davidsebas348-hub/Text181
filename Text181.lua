-- ===============================
-- TRACERS (BOTTOM → ENEMIGOS) + TOGGLE INVISIBLE
-- ===============================

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- TOGGLE GLOBAL
_G.TracersESP = not _G.TracersESP

local Tracers = {}

-- CONFIG
local TRACER_COLOR = Color3.fromRGB(0, 255, 0)
local TRACER_THICKNESS = 1.5
local TRACER_TRANSPARENCY_ON = 1
local TRACER_TRANSPARENCY_OFF = 0

-- Crear tracer
local function crearTracer(plr)
    if Tracers[plr] then return end

    local line = Drawing.new("Line")
    line.Color = TRACER_COLOR
    line.Thickness = TRACER_THICKNESS
    line.Transparency = _G.TracersESP and TRACER_TRANSPARENCY_ON or TRACER_TRANSPARENCY_OFF
    line.Visible = false

    Tracers[plr] = line
end

-- Eliminar tracer (solo cuando sale del server)
local function eliminarTracer(plr)
    if Tracers[plr] then
        Tracers[plr]:Remove()
        Tracers[plr] = nil
    end
end

-- Render
RunService.RenderStepped:Connect(function()
    if not _G.TracersESP then
        for _, line in pairs(Tracers) do
            line.Visible = false
        end
        return
    end

    local viewportSize = Camera.ViewportSize
    local fromPos = Vector2.new(viewportSize.X / 2, viewportSize.Y)

    for plr, line in pairs(Tracers) do
        local char = plr.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChild("Humanoid")

        if hrp and hum and hum.Health > 0 then
            local screenPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)

            if onScreen then
                line.From = fromPos
                line.To = Vector2.new(screenPos.X, screenPos.Y)
                line.Visible = true
                line.Transparency = TRACER_TRANSPARENCY_ON
            else
                line.Visible = false
            end
        else
            line.Visible = false
        end
    end
end)

-- Jugadores actuales
for _, plr in pairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer then
        crearTracer(plr)
    end
end

-- Nuevos
Players.PlayerAdded:Connect(function(plr)
    if plr ~= LocalPlayer then
        crearTracer(plr)
    end
end)

-- Salen
Players.PlayerRemoving:Connect(eliminarTracer)

-- Toggle manual
function ToggleTracers()
    _G.TracersESP = not _G.TracersESP
    for _, line in pairs(Tracers) do
        line.Transparency = _G.TracersESP and TRACER_TRANSPARENCY_ON or TRACER_TRANSPARENCY_OFF
        line.Visible = false
    end
end

-- EJEMPLO:
-- ToggleTracers()
