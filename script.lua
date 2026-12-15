-- Extensao independente de Auto Fire para o menu Polo Sniper Arena.
-- O codigo original permanece no repositorio de seu autor, referenciado por commit.
-- Teste somente em ambiente autorizado. Nao inclui evasao de anticheat.
local originalUrl = "https://raw.githubusercontent.com/polo242c/sniper-arena/df04c6e6b7b0b90c4072f3333a78333f97460d8d/snpar"
local ok, original = pcall(function()
    return game:HttpGet(originalUrl)
end)
if not ok or type(original) ~= "string" or #original == 0 then
    error("Nao foi possivel carregar o menu original: " .. tostring(original))
end
local extension = [==[
do
    local players = game:GetService("Players")
    local runService = game:GetService("RunService")
    local localPlayer = players.LocalPlayer
    local mouse = localPlayer:GetMouse()
    local enabled = false
    local teamCheck = true
    local centerAim = true
    local interval = 0.25
    local lastShot = -math.huge
    local tab = v1:CreateTab("AUTO FARM", 4483362458)
    tab:CreateLabel("Dispara quando um alvo vivo esta sob a mira.")
    tab:CreateToggle({
        Name = "Auto Fire / Farm",
        CurrentValue = false,
        Flag = "FarmAutoFire",
        Callback = function(value) enabled = value end
    })
    tab:CreateToggle({
        Name = "Ignorar aliados",
        CurrentValue = true,
        Flag = "FarmTeamCheck",
        Callback = function(value) teamCheck = value end
    })
    tab:CreateToggle({
        Name = "Usar centro da tela (mira FPS)",
        CurrentValue = true,
        Flag = "FarmCenterAim",
        Callback = function(value) centerAim = value end
    })
    tab:CreateSlider({
        Name = "Intervalo entre tiros (s)",
        Range = {0.15, 1.0},
        Increment = 0.05,
        CurrentValue = 0.25,
        Flag = "FarmInterval",
        Callback = function(value) interval = value end
    })
    local function playerFromPart(part)
        local node = part
        while node and node ~= workspace do
            if node:IsA("Model") then
                local target = players:GetPlayerFromCharacter(node)
                if target then return target end
            end
            node = node.Parent
        end
        return nil
    end
    local function getTarget(character)
        local part
        if centerAim then
            local camera = workspace.CurrentCamera
            if not camera then return nil end
            local center = camera.ViewportSize / 2
            local ray = camera:ViewportPointToRay(center.X, center.Y)
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = {character}
            local hit = workspace:Raycast(ray.Origin, ray.Direction * 2000, params)
            part = hit and hit.Instance
        else
            part = mouse.Target
        end
        local target = playerFromPart(part)
        if not target or target == localPlayer then return nil end
        if teamCheck and not localPlayer.Neutral and not target.Neutral
            and localPlayer.Team ~= nil and localPlayer.Team == target.Team then
            return nil
        end
        local humanoid = target.Character and target.Character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then return nil end
        return target
    end
    runService.Heartbeat:Connect(function()
        if not enabled then return end
        if os.clock() - lastShot < interval then return end
        local character = localPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then return end
        if not getTarget(character) then return end
        lastShot = os.clock()
        if type(mouse1click) == "function" then
            pcall(mouse1click)
        else
            local tool = character:FindFirstChildOfClass("Tool")
            if tool then pcall(function() tool:Activate() end) end
        end
    end)
    tab:CreateLabel("Retoma apos respawn normal sem reexecutar o menu.")
    tab:CreateLabel("Nao habilite o Trigger Assist original ao mesmo tempo.")
end
]==]
local combined, compileError = loadstring(original .. "\n" .. extension, "PoloSniperAutoFire")
if not combined then error(tostring(compileError)) end
combined()
