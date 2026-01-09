-- Script Optimizado para Delta Executor - MM2

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")

-- Configuración
local Settings = {
    Speed = 25,
    AutoResetHealth = 30,
    FarmRange = 150,
    FarmEnabled = true
}

-- 1. VELOCIDAD Y CARACTERÍSTICAS DE MOVIMIENTO
local function updateCharacter()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChild("Humanoid")
        if hum then
            hum.WalkSpeed = Settings.Speed
            hum.JumpPower = 50 -- Un salto moderado para ayudar a recoger monedas altas
        end
    end
end

-- Aplicar al iniciar y al reaparecer
updateCharacter()
LocalPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid")
    wait(0.5) -- Pequeña espera para asegurar que carga
    updateCharacter()
end)

-- 2. ANTI AFK
LocalPlayer.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0,0), Workspace.CurrentCamera.CFrame)
    wait(0.5)
    VirtualUser:Button2Up(Vector2.new(0,0), Workspace.CurrentCamera.CFrame)
    print("Anti-AFK activado")
end)

-- 3. AUTO RESET (Safety)
RunService.Heartbeat:Connect(function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        local hum = LocalPlayer.Character.Humanoid
        if hum.Health < Settings.AutoResetHealth then
            -- En lugar de matar al personaje bruscamente, reseteamos para evitar bugs visuales
            LocalPlayer.Character:BreakJoints()
        end
    end
end)

-- 4. AUTO FARM (Coin Collector)
spawn(function()
    while Settings.FarmEnabled and task.wait(0.4) do
        if not LocalPlayer.Character then continue end
        
        local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local hum = LocalPlayer.Character:FindFirstChild("Humanoid")

        if hrp and hum and hum.Health > 0 then
            local target = nil
            local minDist = Settings.FarmRange

            -- Búsqueda mejorada para encontrar monedas en diferentes estructuras de mapa
            for _, obj in ipairs(Workspace:GetDescendants()) do
                -- Verificamos si es una parte que podría ser una moneda
                if obj:IsA("BasePart") then
                    -- Filtro 1: Objetos con TouchTransmitter (son recolectables)
                    if obj:FindFirstChild("TouchTransmitter") then
                        local dist = (hrp.Position - obj.Position).Magnitude
                        if dist < minDist then
                            -- Filtro extra: Ignorar partes muy grandes (muros/suelos) y enfocarse en objetos pequeños
                            local size = obj.Size
                            if size.X < 10 and size.Y < 10 and size.Z < 10 then
                                minDist = dist
                                target = obj
                            end
                        end
                    end
                    
                    -- Filtro 2: Objetos con nombre específico común en MM2
                    local name = string.lower(obj.Name)
                    if name == "coin" or name == "money" or name == "gem" then
                         local dist = (hrp.Position - obj.Position).Magnitude
                         if dist < minDist then
                            minDist = dist
                            target = obj
                         end
                    end
                end
            end

            -- Moverse hacia el objetivo
            if target then
                hum:MoveTo(target.Position)
            end
        end
    end
end)

-- Notificación visual (Opcional, solo para confirmar carga en consola)
print("Delta MM2 Script Loaded: Farm, Speed 25, Anti-AFK Ready.")
