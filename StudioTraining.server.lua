-- StudioTraining.server.lua
-- Instale como Script em ServerScriptService de uma experiencia propria.
-- Execute Play (F5). Este laboratorio funciona exclusivamente no Studio.
-- Nao usa executor, cliques simulados, remotes de terceiros ou armas de terceiros.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() or not RunService:IsServer() then return end

local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local folder = Instance.new("Folder")
folder.Name = "StudioTrainingDummies"
folder.Parent = workspace

local function defaultAttribute(name, value)
    if script:GetAttribute(name) == nil then script:SetAttribute(name, value) end
end
defaultAttribute("Enabled", true)
defaultAttribute("ShotsPerSecond", 30)
defaultAttribute("Range", 120)
defaultAttribute("Damage", 25)

-- Apenas os NPCs criados por este laboratorio podem receber dano.
local slots = {}
local owned = {}
local function spawnDummy(pos)
    local model = Instance.new("Model")
    model.Name = "TrainingDummy"
    local function part(name, size, offset)
        local p = Instance.new("Part")
        p.Name = name
        p.Size = size
        p.Position = pos + offset
        p.Anchored = true
        p.CanCollide = false
        p.Color = Color3.fromRGB(230, 110, 80)
        p.Parent = model
        return p
    end
    local root = part("HumanoidRootPart", Vector3.new(2,2,1), Vector3.new(0,3,0))
    root.Transparency = 1
    root.CanQuery = false
    local torso = part("Torso", Vector3.new(2,2,1), Vector3.new(0,3,0))
    local head = part("Head", Vector3.new(1.4,1.2,1.2), Vector3.new(0,4.6,0))
    part("Left Arm", Vector3.new(1,2,1), Vector3.new(-1.5,3,0))
    part("Right Arm", Vector3.new(1,2,1), Vector3.new(1.5,3,0))
    part("Left Leg", Vector3.new(1,2,1), Vector3.new(-0.5,1,0))
    part("Right Leg", Vector3.new(1,2,1), Vector3.new(0.5,1,0))
    local humanoid = Instance.new("Humanoid")
    humanoid.RequiresNeck = false
    humanoid.BreakJointsOnDeath = false
    humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    humanoid.Parent = model
    model.PrimaryPart = root
    model.Parent = folder
    owned[model] = true
    return model
end

local spawnLocation = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
local center = spawnLocation and (spawnLocation.Position + Vector3.new(0, spawnLocation.Size.Y / 2, 0)) or Vector3.new(0, 0, 0)
for i = 1, 8 do
    local angle = (i - 1) * math.pi / 4
    local pos = center + Vector3.new(math.cos(angle) * 24, 0, math.sin(angle) * 24)
    slots[i] = {position = pos, model = spawnDummy(pos)}
end

-- Simulacao de visibilidade por amostragem de pontos do NPC.
-- Nao promete deteccao exata de cada pixel; nao le a tela.
local samples = {
    Vector3.new(0,0,0),
    Vector3.new(-0.45,0.45,0), Vector3.new(0.45,0.45,0),
    Vector3.new(-0.45,-0.45,0), Vector3.new(0.45,-0.45,0),
    Vector3.new(0,0,0.45), Vector3.new(0,0,-0.45),
}
local function visiblePoint(character, origin, forward, model, range)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character}
    for _, part in ipairs(model:GetChildren()) do
        if part:IsA("BasePart") and part.CanQuery then
            for _, sample in ipairs(samples) do
                local point = part.CFrame:PointToWorldSpace(sample * part.Size)
                local direction = point - origin
                local distance = direction.Magnitude
                if distance > 0.01 and distance <= range
                    and forward:Dot(direction.Unit) > 0.5 then
                    local hit = workspace:Raycast(origin, direction, params)
                    if hit and hit.Instance:IsDescendantOf(model) then
                        return hit.Position
                    end
                end
            end
        end
    end
end

local lastShot = {}
local shots = 0
local hits = 0
local function tracer(origin, point)
    local length = (point - origin).Magnitude
    if length < 0.01 then return end
    local beam = Instance.new("Part")
    beam.Name = "TrainingTracer"
    beam.Anchored = true
    beam.CanCollide = false
    beam.CanQuery = false
    beam.CanTouch = false
    beam.Material = Enum.Material.Neon
    beam.Color = Color3.fromRGB(255, 220, 80)
    beam.Size = Vector3.new(0.04, 0.04, length)
    beam.CFrame = CFrame.lookAt((origin + point)/2, point)
    beam.Parent = folder
    Debris:AddItem(beam, 0.06)
end

Players.PlayerRemoving:Connect(function(player) lastShot[player] = nil end)
RunService.Heartbeat:Connect(function()
    if not script:GetAttribute("Enabled") then return end
    local now = os.clock()
    local rate = math.clamp(tonumber(script:GetAttribute("ShotsPerSecond")) or 30, 1, 60)
    local range = math.clamp(tonumber(script:GetAttribute("Range")) or 120, 5, 200)
    local damage = math.clamp(tonumber(script:GetAttribute("Damage")) or 25, 1, 100)
    for _, player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        local head = character and character:FindFirstChild("Head")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not head or not root or not humanoid or humanoid.Health <= 0 then continue end
        if now - (lastShot[player] or -math.huge) < 1/rate then continue end
        lastShot[player] = now
        shots += 1
        local best, bestPoint, bestDistance = nil, nil, math.huge
        for _, slot in ipairs(slots) do
            local model = slot.model
            if owned[model] and model.Parent == folder and not Players:GetPlayerFromCharacter(model) then
                local h = model:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 then
                    local point = visiblePoint(character, head.Position, root.CFrame.LookVector, model, range)
                    if point and (point - head.Position).Magnitude < bestDistance then
                        best, bestPoint, bestDistance = slot, point, (point - head.Position).Magnitude
                    end
                end
            end
        end
        if best then
            local model = best.model
            local h = model:FindFirstChildOfClass("Humanoid")
            if h and owned[model] and not Players:GetPlayerFromCharacter(model) then
                h:TakeDamage(damage)
                hits += 1
                tracer(head.Position, bestPoint)
                if h.Health <= 0 then
                    owned[model] = nil
                    model:Destroy()
                    best.model = nil
                    local slot = best
                    task.delay(0.75, function()
                        if folder.Parent and slot.model == nil then slot.model = spawnDummy(slot.position) end
                    end)
                end
            end
        else
            tracer(head.Position, head.Position + root.CFrame.LookVector * range)
        end
    end
end)
task.spawn(function()
    while script.Parent do
        task.wait(5)
        print(string.format("[StudioTraining] Disparos simulados: %d | Acertos em NPCs: %d", shots, hits))
    end
end)
