-- StudioPreset.client.lua
-- LocalScript em StarterPlayer > StarterPlayerScripts, em uma experiencia propria.
-- Laboratorio isolado: todos os alvos e disparos sao simulados dentro da interface.
-- Nao modifica jogadores, armas, camera ou controles de outras experiencias.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() or not RunService:IsClient() then return end
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local cfg = {
    Aimbot = true, AimbotSmooth = 5, TriggerBot = false,
    Hitbox = true, HitboxSize = 10,
    ESP_Box = true, ESP_Skeleton = true, ESP_Line = true,
    ESP_Distance = true, VisCheck = true,
    NoRecoil = true, NoSpread = true, FastReload = true
}
local gui = Instance.new("ScreenGui")
gui.Name = "StudioPresetLab"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")
local function frame(parent, pos, size, color)
    local f = Instance.new("Frame")
    f.BorderSizePixel = 0
    f.Position = pos
    f.Size = size
    f.BackgroundColor3 = color
    f.Parent = parent
    return f
end
local function label(parent, pos, size, value)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Position = pos
    t.Size = size
    t.Text = value
    t.TextColor3 = Color3.fromRGB(235,240,247)
    t.TextSize = 14
    t.TextWrapped = true
    t.Parent = parent
    return t
end
local function button(parent,pos,size,value)
    local t = Instance.new("TextButton")
    t.Position = pos
    t.Size = size
    t.BackgroundColor3 = Color3.fromRGB(44,55,70)
    t.BorderSizePixel = 0
    t.TextColor3 = Color3.fromRGB(245,245,245)
    t.TextSize = 14
    t.TextWrapped = true
    t.Text = value
    t.Parent = parent
    return t
end
local panel = frame(gui,UDim2.fromScale(.025,.05),UDim2.fromScale(.34,.90),Color3.fromRGB(22,28,37))
label(panel,UDim2.fromScale(0,0),UDim2.fromScale(1,.08),"STUDIO • PRESET DE TESTE")
local menu = Instance.new("ScrollingFrame")
menu.Position = UDim2.fromScale(.04,.09)
menu.Size = UDim2.fromScale(.92,.89)
menu.BackgroundTransparency = 1
menu.BorderSizePixel = 0
menu.ScrollBarThickness = 4
menu.AutomaticCanvasSize = Enum.AutomaticSize.Y
menu.CanvasSize = UDim2.new()
menu.Parent = panel
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,4)
layout.Parent = menu
local function heading(name)
    local t = label(menu,UDim2.new(),UDim2.new(1,-5,0,24),name)
    t.TextColor3 = Color3.fromRGB(142,198,255)
end
local function toggle(name,key)
    local b = button(menu,UDim2.new(),UDim2.new(1,-5,0,32),"")
    local function refresh()
        b.Text = name .. (cfg[key] and "  [ON]" or "  [OFF]")
        b.BackgroundColor3 = cfg[key] and Color3.fromRGB(30,95,65) or Color3.fromRGB(44,55,70)
    end
    b.Activated:Connect(function() cfg[key] = not cfg[key]; refresh() end)
    refresh()
end
local function setting(name,key,max)
    local b = button(menu,UDim2.new(),UDim2.new(1,-5,0,32),"")
    local function refresh() b.Text = name .. ": " .. cfg[key] .. " / " .. max end
    b.Activated:Connect(function() cfg[key] = cfg[key] % max + 1; refresh() end)
    refresh()
end
heading("COMBAT")
toggle("Aimbot (Right Click)","Aimbot")
setting("Aimbot Smoothness","AimbotSmooth",5)
toggle("Trigger Assist","TriggerBot")
toggle("Hitbox Expand (Big Head)","Hitbox")
setting("Hitbox Size","HitboxSize",10)
heading("VISUALS")
toggle("Enemy ESP (Box)","ESP_Box")
toggle("Skeleton ESP","ESP_Skeleton")
toggle("Tracer ESP (Lines)","ESP_Line")
toggle("Distance ESP","ESP_Distance")
toggle("Visible Check","VisCheck")
heading("WEAPON")
toggle("No Recoil","NoRecoil")
toggle("No Spread","NoSpread")
toggle("Fast Reload","FastReload")

local range = frame(gui,UDim2.fromScale(.38,.05),UDim2.fromScale(.595,.74),Color3.fromRGB(30,42,53))
range.ClipsDescendants = true
local status = label(gui,UDim2.fromScale(.38,.79),UDim2.fromScale(.595,.05),"")
local aimButton = button(gui,UDim2.fromScale(.38,.85),UDim2.fromScale(.285,.10),"MIRA")
local fireButton = button(gui,UDim2.fromScale(.68,.85),UDim2.fromScale(.295,.10),"DISPARAR")
local reticle = label(range,UDim2.new(),UDim2.fromOffset(28,28),"+")
reticle.TextSize = 26
reticle.AnchorPoint = Vector2.new(.5,.5)
reticle.ZIndex = 20
local aim = Vector2.new(.5,.5)
local aiming = false
local touchAim = false
local ammo, hits, shots = 5,0,0
local nextShot, reloadAt = 0,0
local targets = {}
local function line(parent)
    local l = frame(parent,UDim2.new(),UDim2.fromOffset(1,1),Color3.fromRGB(255,193,86))
    l.AnchorPoint = Vector2.new(.5,.5)
    l.ZIndex = 3
    return l
end
local function drawLine(l,a,b)
    local d = b-a
    local p = (a+b)/2
    l.Position = UDim2.fromOffset(p.X,p.Y)
    l.Size = UDim2.fromOffset(d.Magnitude,1)
    l.Rotation = math.deg(math.atan2(d.Y,d.X))
end
for i,p in ipairs({Vector2.new(.22,.30),Vector2.new(.48,.48),Vector2.new(.75,.30),Vector2.new(.76,.68)}) do
    local model = frame(range,UDim2.fromScale(p.X,p.Y),UDim2.fromOffset(44,74),Color3.fromRGB(185,105,90))
    model.AnchorPoint = Vector2.new(.5,.5)
    model.ZIndex = 4
    local head = frame(model,UDim2.fromScale(.28,0),UDim2.fromScale(.44,.27),Color3.fromRGB(235,167,137))
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(105,235,155)
    stroke.Thickness = 2
    stroke.Parent = model
    local skeleton = label(model,UDim2.fromScale(0,0),UDim2.fromScale(1,1),"○\n│\n╱╲")
    skeleton.ZIndex = 6
    local dist = label(model,UDim2.fromScale(-.5,1),UDim2.fromScale(2,.35),tostring(20+i*10).." m")
    dist.ZIndex = 6
    targets[i] = {p=p, model=model, head=head, stroke=stroke, skeleton=skeleton, dist=dist, tracer=line(range), hidden=i==4, untilTime=0}
end
local cover = frame(range,UDim2.fromScale(.69,.57),UDim2.fromScale(.14,.20),Color3.fromRGB(86,90,100))
cover.ZIndex = 10
local function eligible(t,now)
    return now >= t.untilTime and (not cfg.VisCheck or not t.hidden)
end
local function fire()
    local now = os.clock()
    if now < nextShot or now < reloadAt then return end
    if ammo == 0 then
        reloadAt = now + (cfg.FastReload and .05 or 1.5)
        return
    end
    nextShot = now + .15
    ammo -= 1
    shots += 1
    local point = aim
    if not cfg.NoSpread then
        point += Vector2.new(math.random(-3,3),math.random(-3,3))*.005
    end
    local size = range.AbsoluteSize
    for _,t in ipairs(targets) do
        local delta = (t.p - point)*size
        local radius = cfg.Hitbox and (22+cfg.HitboxSize*2) or 12
        if eligible(t,now) and math.abs(delta.X)<=radius and math.abs(delta.Y)<=radius+15 then
            hits += 1
            t.untilTime = now + .7
            break
        end
    end
    if not cfg.NoRecoil then aim += Vector2.new(0,-.018) end
    if ammo == 0 then reloadAt = now + (cfg.FastReload and .05 or 1.5) end
end
aimButton.Activated:Connect(function()
    touchAim = not touchAim
    aimButton.Text = touchAim and "MIRA [ON]" or "MIRA"
end)
fireButton.Activated:Connect(fire)
UIS.InputBegan:Connect(function(input,processed)
    if processed then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then aiming = true end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then fire() end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then aiming = false end
end)
RunService.RenderStepped:Connect(function(dt)
    local now = os.clock()
    if reloadAt>0 and now>=reloadAt then ammo=5; reloadAt=0 end
    local size = range.AbsoluteSize
    if size.X<=0 or size.Y<=0 then return end
    if not touchAim and not aiming and UIS.MouseEnabled then
        local p = UIS:GetMouseLocation()-range.AbsolutePosition
        if p.X>=0 and p.Y>=0 and p.X<=size.X and p.Y<=size.Y then aim=p/size end
    end
    if cfg.Aimbot and (aiming or touchAim) then
        local best, distance
        for _,t in ipairs(targets) do
            if eligible(t,now) then
                local d = (t.p-aim).Magnitude
                if not distance or d<distance then best,distance=t,d end
            end
        end
        if best then aim=aim:Lerp(best.p,math.clamp(dt*24/cfg.AimbotSmooth,0,1)) end
    end
    aim=Vector2.new(math.clamp(aim.X,0,1),math.clamp(aim.Y,0,1))
    reticle.Position=UDim2.fromScale(aim.X,aim.Y)
    for _,t in ipairs(targets) do
        local alive=now>=t.untilTime
        t.model.Visible=alive
        t.stroke.Enabled=cfg.ESP_Box
        t.skeleton.Visible=cfg.ESP_Skeleton
        t.dist.Visible=cfg.ESP_Distance
        t.head.Size=cfg.Hitbox and UDim2.fromScale(.44+cfg.HitboxSize*.035,.27+cfg.HitboxSize*.02) or UDim2.fromScale(.44,.27)
        t.tracer.Visible=alive and cfg.ESP_Line and eligible(t,now)
        drawLine(t.tracer,Vector2.new(size.X/2,size.Y),t.p*size)
        if cfg.TriggerBot and eligible(t,now) and ((t.p-aim)*size).Magnitude<12 then fire() end
    end
    status.Text=string.format("Munição: %d/5  •  Disparos: %d  •  Acertos: %d",ammo,shots,hits)
end)
