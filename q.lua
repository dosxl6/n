-- [SIEXTHER] VIP UNIV Liquid Glass theme v4 (compact fix).
-- Theme values/functions are copied from VIPUNIV.lua (settings palette,
-- settings.Glass.surface / .card, GlassTint, LiquidInnerRim, LiquidSheen,
-- GlassShadow, Blur "Ilhan"), but applied compact-safely:
--  * Rim/Sheen frames are only added to panels WITHOUT a UI layout object
--    (in VIPUNIV the panel has none; adding Frames to a layout panel would
--    scramble its layout), and only to ONE main panel per ScreenGui.
--  * Tiny/thin elements (bars, dots, dividers, slider fills) are skipped;
--    small elements are only recolored, no corner/stroke/gradient added.
--  * Corner radius scales with element size instead of forcing 11/22.
--  * ScrollingFrame backgrounds are left as authored.
-- Singleton: only the first loaded copy runs; everything is pcall-guarded.
if getgenv and getgenv().SIEXTHER_VIP_GLASS_V4 then return end
if getgenv then getgenv().SIEXTHER_VIP_GLASS_V4 = true end
task.spawn(function()
    local TweenService = game:GetService("TweenService")
    local Lighting = game:GetService("Lighting")

    -- ===== copied from VIPUNIV.lua: palette + Glass =====
    local settings = {
        primaryColor = Color3.fromRGB(70, 130, 255),
        accentColor = Color3.fromRGB(100, 200, 255),
        bgColor = Color3.fromRGB(43, 62, 91),
        buttonColor = Color3.fromRGB(219, 232, 255),
        textColor = Color3.fromRGB(255, 255, 255)
    }
    settings.Glass = {
        panelTransparency = 0.48,
        cardTransparency = 0.88,
        blurSize = 18,
    }
    function settings.Glass.surface(object, transparency, radius, edge)
        object.BackgroundTransparency = transparency
        object.BorderSizePixel = 0
        local corner = object:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", object)
        corner.CornerRadius = UDim.new(0, radius)
        local stroke = object:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke", object)
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Color = settings.primaryColor
        stroke.Thickness = radius >= 20 and 1.6 or 1
        stroke.Transparency = edge or 0.78
        if not stroke:FindFirstChild("GlassEdge") then
            local shine = Instance.new("UIGradient")
            shine.Name = "GlassEdge"
            shine.Rotation = 125
            shine.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 184, 255)),
                ColorSequenceKeypoint.new(0.35, settings.primaryColor),
                ColorSequenceKeypoint.new(0.75, Color3.fromRGB(55, 108, 211)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(139, 194, 255)),
            })
            shine.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(0.38, 0.36),
                NumberSequenceKeypoint.new(0.72, 0.78),
                NumberSequenceKeypoint.new(1, 0.12),
            })
            shine.Parent = stroke
        end
    end
    -- settings.Glass.card from VIPUNIV, with the corner radius passed in so
    -- small elements stay compact (VIPUNIV calls it with 11 for its cards).
    local function glassCard(object, radius)
        if not object:IsA("GuiObject") or object.BackgroundTransparency == 1 then return end
        object.BackgroundColor3 = settings.buttonColor
        settings.Glass.surface(object, settings.Glass.cardTransparency, radius, 0.62)
        if not object:FindFirstChild("GlassFill") then
            local fill = Instance.new("UIGradient")
            fill.Name = "GlassFill"
            fill.Rotation = 105
            fill.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(0.48, Color3.fromRGB(183, 207, 243)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 244, 255)),
            })
            fill.Parent = object
        end
        if object:IsA("TextButton") then
            object.AutoButtonColor = false
            object.MouseEnter:Connect(function()
                TweenService:Create(object, TweenInfo.new(0.16), {BackgroundTransparency = 0.84}):Play()
            end)
            object.MouseLeave:Connect(function()
                TweenService:Create(object, TweenInfo.new(0.2), {BackgroundTransparency = settings.Glass.cardTransparency}):Play()
            end)
        end
    end
    -- ===== end of copied theme code =====

    local function spread(c)
        return (math.max(c.R, math.max(c.G, c.B)) - math.min(c.R, math.min(c.G, c.B))) * 255
    end
    local function isBlue(c)
        return c.B > c.G + 0.08 and c.B > c.R + 0.08
    end
    local function isSemantic(c)
        return spread(c) > 60 and not isBlue(c)
    end
    local function absSize(obj)
        local ok, size = pcall(function() return obj.AbsoluteSize end)
        if ok and size then return size end
        return Vector2.new(0, 0)
    end
    local function compactRadius(size, maxRadius)
        local m = math.min(size.X, size.Y)
        if m <= 0 then return maxRadius end
        return math.max(4, math.min(maxRadius, math.floor(m / 3)))
    end

    local panels = {}     -- [panel] = ScreenGui, for the blur loop
    local mainPanels = {} -- [ScreenGui] = panel that gets the full treatment

    -- Panel block copied from VIPUNIV (GlassTint / LiquidInnerRim /
    -- LiquidSheen / GlassShadow). `full` adds rim+sheen+shadow; light
    -- panels only get surface + tint.
    local function stylePanel(panel, gui, full)
        local size = absSize(panel)
        local radius = compactRadius(size, 22)
        if panel:GetAttribute("VIPGlassPanel") then
            panel.BackgroundColor3 = settings.bgColor
            settings.Glass.surface(panel, settings.Glass.panelTransparency, radius, 0.18)
            return
        end
        panel:SetAttribute("VIPGlassPanel", true)
        panel.BackgroundColor3 = settings.bgColor
        panel.BorderSizePixel = 0
        settings.Glass.surface(panel, settings.Glass.panelTransparency, radius, 0.18)
        panels[panel] = gui

        local tint = Instance.new("UIGradient")
        tint.Name = "GlassTint"
        tint.Rotation = 100
        tint.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 244, 255)),
            ColorSequenceKeypoint.new(0.42, Color3.fromRGB(148, 185, 233)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(209, 231, 255)),
        })
        tint.Parent = panel
        if not full then return end

        panel.ClipsDescendants = true
        local innerRim = Instance.new("Frame")
        innerRim.Name = "LiquidInnerRim"
        innerRim.Active = false
        innerRim.Size = UDim2.new(1, -6, 1, -6)
        innerRim.Position = UDim2.new(0, 3, 0, 3)
        innerRim.BackgroundTransparency = 1
        innerRim.ZIndex = panel.ZIndex
        innerRim.Parent = panel
        Instance.new("UICorner", innerRim).CornerRadius = UDim.new(0, 19)
        local rimStroke = Instance.new("UIStroke", innerRim)
        rimStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        rimStroke.Color = Color3.fromRGB(146, 193, 255)
        rimStroke.Transparency = 0.77
        rimStroke.Thickness = 1
        local rimShine = Instance.new("UIGradient", rimStroke)
        rimShine.Rotation = 105
        rimShine.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.08),
            NumberSequenceKeypoint.new(0.48, 0.85),
            NumberSequenceKeypoint.new(1, 0.26),
        })

        local sheen = Instance.new("Frame")
        sheen.Name = "LiquidSheen"
        sheen.Active = false
        sheen.Position = UDim2.new(0, -90, 0, 0)
        sheen.Size = UDim2.new(0, 92, 1, 0)
        sheen.Rotation = -12
        sheen.BackgroundColor3 = Color3.fromRGB(178, 219, 255)
        sheen.BackgroundTransparency = 0.95
        sheen.BorderSizePixel = 0
        sheen.ZIndex = panel.ZIndex
        sheen.Parent = panel
        local sheenFade = Instance.new("UIGradient", sheen)
        sheenFade.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.45, 0.18),
            NumberSequenceKeypoint.new(0.55, 0.18),
            NumberSequenceKeypoint.new(1, 1),
        })
        task.spawn(function()
            while panel.Parent do
                if panel.Visible and gui.Enabled then
                    sheen.Position = UDim2.new(0, -90, 0, 0)
                    local sweep = TweenService:Create(sheen,
                        TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                        {Position = UDim2.new(1, 60, 0, 0)})
                    sweep:Play()
                    sweep.Completed:Wait()
                end
                task.wait(7)
            end
        end)
        -- Exterior soft shadow is a sibling so it cannot cover or intercept controls.
        local shadow = Instance.new("Frame")
        shadow.Name = "GlassShadow"
        shadow.AnchorPoint = panel.AnchorPoint
        shadow.BackgroundTransparency = 1
        shadow.ZIndex = math.max(1, panel.ZIndex - 1)
        shadow.Visible = false
        shadow.Parent = gui
        for i = 1, 5 do
            local layer = Instance.new("Frame")
            layer.Name = "ShadowLayer"
            layer.AnchorPoint = Vector2.new(0.5, 0.5)
            layer.Position = UDim2.new(0.5, 0, 0.5, 5)
            layer.Size = UDim2.new(1, i * 5, 1, i * 5)
            layer.BackgroundColor3 = Color3.fromRGB(4, 8, 18)
            layer.BackgroundTransparency = 0.96
            layer.BorderSizePixel = 0
            layer.ZIndex = shadow.ZIndex
            layer.Parent = shadow
            Instance.new("UICorner", layer).CornerRadius = UDim.new(0, 22 + i * 2)
        end
        local function syncShadow()
            shadow.Position = panel.Position
            shadow.Size = panel.Size
            shadow.Visible = panel.Visible and gui.Enabled
        end
        panel:GetPropertyChangedSignal("Position"):Connect(syncShadow)
        panel:GetPropertyChangedSignal("Size"):Connect(syncShadow)
        panel:GetPropertyChangedSignal("Visible"):Connect(syncShadow)
        gui:GetPropertyChangedSignal("Enabled"):Connect(syncShadow)
        syncShadow()
    end

    local function styleCard(obj)
        if obj.BackgroundTransparency >= 0.99 then return end
        local c = obj.BackgroundColor3
        if isSemantic(c) then return end
        local size = absSize(obj)
        local minDim = math.min(size.X, size.Y)
        if size.X > 0 and minDim < 12 then return end -- bars, dots, dividers, fills
        if isBlue(c) then
            -- Active/primary element: keep its blue, give it the glass edge.
            settings.Glass.surface(obj, math.max(obj.BackgroundTransparency, 0.15), compactRadius(size, 11), 0.62)
            obj.BackgroundColor3 = c
            obj:SetAttribute("VIPGlassed", true)
            return
        end
        if size.Y > 0 and size.Y < 22 then
            -- Small element: recolor only, no added corner/stroke/gradient.
            obj.BackgroundColor3 = settings.buttonColor
            obj.BackgroundTransparency = math.max(obj.BackgroundTransparency, settings.Glass.cardTransparency)
            obj:SetAttribute("VIPGlassed", true)
            return
        end
        glassCard(obj, compactRadius(size, 11))
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            local tc = obj.TextColor3
            if spread(tc) <= 45 and tc ~= settings.textColor then
                obj.TextColor3 = settings.textColor
            end
        end
        obj:SetAttribute("VIPGlassed", true)
    end

    local styleObject
    styleObject = function(obj, gui)
        if not (obj:IsA("Frame") or obj:IsA("TextButton") or obj:IsA("TextLabel")
            or obj:IsA("TextBox")) then return end
        if obj.Name == "LiquidInnerRim" or obj.Name == "LiquidSheen"
            or obj.Name == "GlassShadow" or obj.Name == "ShadowLayer" then return end
        local parent = obj.Parent
        local isPanel = false
        if obj:IsA("Frame") and parent and parent:IsA("ScreenGui") then
            local size = absSize(obj)
            if size.X >= 110 and size.Y >= 55 then
                isPanel = true
            elseif not obj:GetAttribute("VIPGlassRetry") then
                obj:SetAttribute("VIPGlassRetry", true)
                task.delay(1, function()
                    if obj.Parent then pcall(styleObject, obj, gui) end
                end)
            end
        end
        if isPanel then
            if not mainPanels[gui] then
                local hasLayout = obj:FindFirstChildOfClass("UIListLayout")
                    or obj:FindFirstChildOfClass("UIGridLayout")
                    or obj:FindFirstChildOfClass("UIPageLayout")
                mainPanels[gui] = obj
                pcall(stylePanel, obj, gui, not hasLayout)
            else
                pcall(stylePanel, obj, gui, false)
            end
        else
            pcall(styleCard, obj)
        end
        if not obj:GetAttribute("VIPGlassWatchObj") then
            obj:SetAttribute("VIPGlassWatchObj", true)
            obj:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
                local c = obj.BackgroundColor3
                if isSemantic(c) or isBlue(c) then return end
                if c == settings.buttonColor or c == settings.bgColor then return end
                if obj:GetAttribute("VIPGlassPanel") then
                    pcall(stylePanel, obj, gui, mainPanels[gui] == obj)
                elseif obj:GetAttribute("VIPGlassed") then
                    pcall(styleCard, obj)
                end
            end)
        end
    end

    local function rescan(gui)
        -- Pick the largest direct-child frame as the main panel first, so
        -- the full treatment lands on the real window, not a random frame.
        if not mainPanels[gui] then
            local best, bestArea = nil, 0
            for _, child in ipairs(gui:GetChildren()) do
                if child:IsA("Frame") then
                    local s = absSize(child)
                    if s.X >= 110 and s.Y >= 55 and s.X * s.Y > bestArea then
                        best, bestArea = child, s.X * s.Y
                    end
                end
            end
            if best then
                local hasLayout = best:FindFirstChildOfClass("UIListLayout")
                    or best:FindFirstChildOfClass("UIGridLayout")
                    or best:FindFirstChildOfClass("UIPageLayout")
                mainPanels[gui] = best
                pcall(stylePanel, best, gui, not hasLayout)
            end
        end
        for _, desc in ipairs(gui:GetDescendants()) do
            styleObject(desc, gui)
        end
    end

    local function watchGui(gui)
        if gui:GetAttribute("VIPGlassWatch") then return end
        gui:SetAttribute("VIPGlassWatch", true)
        rescan(gui)
        gui.DescendantAdded:Connect(function(desc)
            task.wait(0.05)
            styleObject(desc, gui)
        end)
    end

    local function isTarget(gui)
        return gui:IsA("ScreenGui") and gui.Name ~= "SiextherIlhan"
            and string.find(string.upper(gui.Name), "SIEXTHER", 1, true) ~= nil
    end

    local function sweep(root)
        if not root then return end
        for _, child in ipairs(root:GetChildren()) do
            if isTarget(child) then
                pcall(watchGui, child)
                if child:GetAttribute("VIPGlassWatch") then pcall(rescan, child) end
            end
        end
    end

    local function hookRoot(root)
        if not root then return end
        sweep(root)
        root.ChildAdded:Connect(function(child)
            if isTarget(child) then
                task.wait(0.1)
                pcall(watchGui, child)
            end
        end)
    end

    local roots = {}
    pcall(function()
        local plr = game:GetService("Players").LocalPlayer
        if plr then roots[#roots + 1] = plr:WaitForChild("PlayerGui") end
    end)
    pcall(function() roots[#roots + 1] = game:GetService("CoreGui") end)
    pcall(function() if gethui then roots[#roots + 1] = gethui() end end)
    for _, root in ipairs(roots) do
        pcall(hookRoot, root)
    end
    for _ = 1, 5 do
        task.wait(2)
        for _, root in ipairs(roots) do
            pcall(sweep, root)
        end
    end

    -- Blur "Ilhan" like VIPUNIV (blurSize 18 while a glass panel is open).
    -- If the main VIPUNIV GUI's own blur is already on, don't stack.
    local blurEffect = Instance.new("BlurEffect")
    blurEffect.Name = "IlhanGlassSub"
    blurEffect.Size = 0
    blurEffect.Parent = Lighting
    task.spawn(function()
        while true do
            task.wait(0.5)
            local want = 0
            local mainBlur = Lighting:FindFirstChild("Ilhan")
            if not (mainBlur and mainBlur.Size and mainBlur.Size > 0) then
                for panel, gui in pairs(panels) do
                    if not panel.Parent or not gui.Parent then
                        panels[panel] = nil
                    elseif panel.Visible and gui.Enabled then
                        want = settings.Glass.blurSize
                        break
                    end
                end
            end
            if blurEffect.Size ~= want then
                blurEffect.Size = want
            end
        end
    end)
end)

-- Wally West Be like 
if not game.Players.LocalPlayer:FindFirstChild("WallyWestScript") then
local WallyWestScript = Instance.new("IntValue", game.Players.LocalPlayer)
WallyWestScript.Name = "WallyWestScript"

local Settings = Instance.new("Folder", WallyWestScript)
Settings.Name = "WallyWestScriptSettings"

local SAS = Instance.new("BoolValue", Settings)
SAS.Name = "StopAfterStun"
SAS.Value = true

local IR = Instance.new("BoolValue", Settings)
IR.Name = "InstantRace"
IR.Value = false

local SCOA = Instance.new("BoolValue", Settings)
SCOA.Name = "ShakeCharacterOnAcceleration"
SCOA.Value = true

local DCFIM = Instance.new("BoolValue", Settings)
DCFIM.Name = "DisableCollisionOnFastMode"
DCFIM.Value = true

local Scren = Instance.new("ScreenGui", game.CoreGui)
Scren.ResetOnSpawn = false

local Button = Instance.new("TextButton")
Button.Size = UDim2.new(0.04, 0.04, 0.04, 4)
Button.Position = UDim2.new(0.73, 0, 0.5, 0)
Button.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
Button.TextColor3 = Color3.fromRGB(255, 255, 255)
Button.TextScaled = true
Button.FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
Button.Text = "END"
Button.Parent = Scren

local RGBColor = Instance.new("UIGradient", Button)
RGBColor.Color = ColorSequence.new(Color3.new(1, 0, 0), Color3.new(1, 0.5, 0), Color3.new(1, 1, 0), Color3.new(0, 1, 0), Color3.new(0, 1, 1), Color3.new(0, 0, 1), Color3.new(1, 0, 1))



Button.MouseButton1Click:Connect(function()
  WallyWestScript:Destroy()
  Scren:Destroy()
  game.Players.LocalPlayer.Character:BreakJoints()
end)

local function MakeCameraShake(lifetime, strength, mode)
  task.spawn(function()
local past = os.clock()
local i = 0
repeat game:GetService("RunService").PreSimulation:Wait()
i = i + 1
 local shakeIntensity = (strength or 10) * (1 - (i - 1) / ((mode:lower() == "def" and 25) or (mode:lower() == "dim" and 25 * (lifetime or 1)) or 25))
  local shakeOffset = Vector3.new(math.random(-shakeIntensity, shakeIntensity) / 10, math.random(-shakeIntensity, shakeIntensity) / 10, math.random(-shakeIntensity, shakeIntensity) / 10)
 local originalOffset = game.Players.LocalPlayer.Character.Humanoid.CameraOffset
 local currentTime = 0
 while currentTime < 0.01 do
     local delta = currentTime / 0.01
     game.Players.LocalPlayer.Character.Humanoid.CameraOffset = Vector3.new(0, 0, 0) + shakeOffset * (1 - delta)
     currentTime = currentTime + task.wait(0.025)
 end
 game.Players.LocalPlayer.Character.Humanoid.CameraOffset = Vector3.new(0, 0, 0)
until os.clock() - past >= (lifetime or 1)
  end)
end

hue = game.Players.LocalPlayer.CharacterAdded:Connect(function(char)
  task.spawn(function()
   repeat task.wait()
    for _, part in next, char:GetDescendants() do
      if part:IsA("BasePart") then
       part.CustomPhysicalProperties = PhysicalProperties.new(math.huge, 0, 0, 0, 0)
       part.EnableFluidForces = false
        pcall(function()
         sethiddenproperty(part, "Friction", -math.huge)
        end)
       part.Massless = false
     end
   end
  until not char
end)
  
   local OrigJump, OrigFall = char:WaitForChild("Animate"):WaitForChild("jump").JumpAnim.AnimationId, char:WaitForChild("Animate"):WaitForChild("fall").FallAnim.AnimationId
   local attribute = Instance.new("NumberValue", char)
   attribute.Name = "SelectedSpeed"
   attribute.Value = 82
   
   local accel = Instance.new("BoolValue", char)
   accel.Name = "IsAccelerated"
   accel.Value = false
   
   accel:GetPropertyChangedSignal("Value"):Connect(function()
     if accel.Value == true then
       char.Animate.jump.JumpAnim.AnimationId = "rbxassetid://120335479030239"
       char.Animate.fall.FallAnim.AnimationId = "rbxassetid://120335479030239"
     else
       char.Animate.jump.JumpAnim.AnimationId = OrigJump
       char.Animate.fall.FallAnim.AnimationId = OrigFall
     end
     
     if accel.Value == true then
       task.spawn(function() repeat task.wait()
   if char.Humanoid:GetState() ~= "Running" and char.Humanoid:GetState() ~= "RunningNoPhysics" and char.Humanoid.MoveDirection.Magnitude <= 0 and SCOA.Value == true then
      local pos = char.HumanoidRootPart.CFrame
      char.HumanoidRootPart.CFrame *= CFrame.new(math.min(math.random(), math.random()) / 4, math.min(math.random(), math.random()) / 4, math.min(math.random(), math.random()) / 4)
       task.wait()
      char.HumanoidRootPart.CFrame = pos
   end
until not char or accel.Value == false end)
     end
   end)
   
   char:WaitForChild("Humanoid").WalkSpeed = attribute.Value or 82
   char.Humanoid.AutoJumpEnabled = false
   
   pcall(function()
   char:WaitForChild("Animate"):WaitForChild("walk").WalkAnim.AnimationId = "rbxassetid://10921244891"
   char.Animate.idle.Animation1.AnimationId = "rbxassetid://10921301576"
   char.Animate.jump.JumpAnim.AnimationId = "rbxassetid://10921263860"
   char.Animate.run.RunAnim.AnimationId = "rbxassetid://82598234841035"
   char.Animate.fall.FallAnim.AnimationId = "rbxassetid://10921262864"
   end)
   
   char.Humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
     char.Humanoid.WalkSpeed = attribute.Value or 82
   end)
   
for i = 1, 2 do
  local fireParticles = Instance.new("ParticleEmitter")
  fireParticles.Name = "FireLine"
  fireParticles.Enabled = true
  fireParticles.Lifetime = NumberRange.new(0.5, 1)
  fireParticles.Rate = 50
  fireParticles.Rotation = NumberRange.new(0, 360)
  fireParticles.RotSpeed = NumberRange.new(-180, 180)
  fireParticles.Size = NumberSequence.new(1, 0)
  fireParticles.Speed = NumberRange.new(5, 10)
  fireParticles.SpreadAngle = Vector2.new(-20, 20)
  fireParticles.Texture = "rbxassetid://257173628"
  fireParticles.Parent = (i == 1 and char:WaitForChild("RightHand") or char:WaitForChild("LeftHand"))
  
  local particle = fireParticles:Clone()
  particle.Parent = fireParticles.Parent
  particle.Name = "FireLine2"
  particle.Size = NumberSequence.new(1, 1)
  particle.Speed = NumberRange.new(0, 0)
  particle.Lifetime = NumberRange.new(0.05, 0.05)
end

   local eff = Instance.new("ParticleEmitter", char.HumanoidRootPart)
   eff.RotSpeed = NumberRange.new(-90, 90)
   eff.Enabled = false
   eff.Rate = 50
   eff.Rotation = NumberRange.new(-360, 360)
   eff.Lifetime = NumberRange.new(0.15, 0.3)
   eff.Size = NumberSequence.new(4, 8, 0)
   eff.Transparency = NumberSequence.new(0, 1)
   eff.ZOffset -= 1
   eff.Texture = "rbxassetid://257173628"
   eff.SpreadAngle = Vector2.new(-360, 360)
   eff.Speed = NumberRange.new(3, 6)
   eff.LockedToPart = false
   
   local eld = eff:Clone()
   eld.Name = "FireLine2"
   eld.Enabled = true
   eld.Parent = eff.Parent
   eld.Speed = NumberRange.new(0, 0)
   eld.LockedToPart = true
   eld.Rate = 6
   eld.Lifetime = NumberRange.new(0.075, 0.075)
   
  local Doo = Instance.new("ParticleEmitter")
  Doo.Name = "FireLine"
  Doo.Enabled = false
  Doo.Lifetime = NumberRange.new(0.5, 1)
  Doo.Rate = 1000
  Doo.Rotation = NumberRange.new(0, 360)
  Doo.RotSpeed = NumberRange.new(-180, 180)
  Doo.Size = NumberSequence.new(3.25, 0.5)
  Doo.Speed = NumberRange.new(75, 75)
  Doo.SpreadAngle = Vector2.new(-15, 15)
  Doo.EmissionDirection = Enum.NormalId.Back
  Doo.Texture = "rbxassetid://257173628"
  Doo.Parent = char.HumanoidRootPart
  
  local LD1 = Doo:Clone()
  LD1.Parent = char:FindFirstChild("LeftFoot")
  local LD2 = Doo:Clone()
  LD2.Parent = char:FindFirstChild("RightFoot")
  
  Doo:GetPropertyChangedSignal("Enabled"):Connect(function()
    LD1.Enabled = Doo.Enabled
    LD2.Enabled = Doo.Enabled
  end)
  
  local Platf = Instance.new("Part", Workspace)
  Platf.Anchored = true
  Platf.CanCollide = false
  Platf.Position = Vector3.new(31, -9, 527)
  Platf.Size = Vector3.new(10, 1, 10)
  Platf.Transparency = 1
  
  local colo = Instance.new("ColorCorrectionEffect", game.Lighting)
  colo.TintColor = Color3.new(0, 0.8, 0.8)
  colo.Saturation = 0
  colo.Enabled = false
  
   task.spawn(function() repeat task.wait()
     Doo.Enabled = (char:WaitForChild("HumanoidRootPart").Velocity.Magnitude >= 1000)
     Platf.CanCollide = (char.HumanoidRootPart.Velocity.Magnitude >= 450)
     Platf.Position = Vector3.new(char.HumanoidRootPart.Position.X, -10, char.HumanoidRootPart.Position.Z)
     
     if char.HumanoidRootPart.Velocity.Y >= 300 then
       char.HumanoidRootPart.Velocity += Vector3.new(0, -200, 0)
     end
     if char.HumanoidRootPart.Velocity.Magnitude >= 15000 then
       colo.Enabled = true
      else
       colo.Enabled = false
     end
   until not Doo end)

   local light = Instance.new("PointLight", char.HumanoidRootPart)
   light.Range = 12
   light.Brightness = 1
   light.Color = Color3.new(0, 1, 1)
   
   local ScreenGui = Instance.new("ScreenGui", game.Players.LocalPlayer.PlayerGui)
   ScreenGui.ResetOnSpawn = true
   ScreenGui.Enabled = true
   
   char.Humanoid.Died:Connect(function()
     ScreenGui:Destroy()
     colo:Destroy()
     Platf:Destroy()
   end)
   
   for _, part in next, char:GetChildren() do
     if part:IsA("BasePart") then
       local particle = Instance.new("ParticleEmitter", part)
       particle.Rate = 1000
       particle.LockedToPart = true
       particle.Texture = "rbxassetid://11745241946"
       particle.Lifetime = NumberRange.new(0.375, 0.375) -- 0.2 0.2
       particle.Size = NumberSequence.new(0.435, 0.435) -- 0.5 0.5
       particle.ZOffset -= 1
       particle.Speed = NumberRange.new(0, 0)
       particle.LightEmission = 1 
       particle.Color = ColorSequence.new(Color3.new(0.4, 0.4, 1), Color3.new(0.4, 0.4, 1)) -- 0.3
     end
   end
   
   local Button = Instance.new("TextButton", ScreenGui)
   Button.Size = UDim2.new(0.04, 0.04, 0.04, 4)
   Button.Parent = Scren
Button.Position = UDim2.new(0.79, 0, 0.5, 0)
   Button.BackgroundColor3 = Color3.fromRGB(52, 74, 108)
   Button.TextColor3 = Color3.fromRGB(255, 255, 255)
   Button.TextScaled = true
   Button.FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
   Button.Visible = true
   Button.Text = "AURA"
   
   local Button2 = Button:Clone()
   Button2.Parent = ScreenGui
   Button2.Visible = true
   Button2.TextScaled = false
   Button2.Position = UDim2.new(0.76, 0, 0.6, 0)
   Button2.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
   Button2.Text = "WALK"
   Button.Parent = ScreenGui
   
   local walki = false
   Button2.MouseButton1Click:Connect(function()
    walki = not walki
    Button2.Text = (walki == true and "RUN" or "Walk")
     if walki == true then
       attribute.Value = 20
       char.Humanoid.WalkSpeed = 20
      char:WaitForChild("Animate"):WaitForChild("walk").WalkAnim.AnimationId = "rbxassetid://10921244891"
   char.Animate.idle.Animation1.AnimationId = "rbxassetid://18538150608"
   char.Animate.jump.JumpAnim.AnimationId = "rbxassetid://10921263860"
   char.Animate.run.RunAnim.AnimationId = "rbxassetid://82598234841035"
   char.Animate.fall.FallAnim.AnimationId = "rbxassetid://10921262864"
       char.LeftHand.FireLine.Enabled = (accel.Value == false and false or true)
       char.RightHand.FireLine.Enabled = (accel.Value == false and false or true)
     else
       attribute.Value = (accel.Value == true and 82 or 82)
       char.Humanoid.WalkSpeed = attribute.Value
       char.Animate.run.RunAnim.AnimationId = "rbxassetid://82598234841035"
       
       char.LeftHand.FireLine.Enabled = true
       char.RightHand.FireLine.Enabled = true
       
       local sound = Instance.new("Sound", char.HumanoidRootPart)
       sound.SoundId = "rbxassetid://379557765"
       sound.Volume = 1
       sound.PlaybackSpeed = 1
       sound:Play()
       game.Debris:AddItem(sound, 4)
     end
   end)
   
   local last = 0
   Button.MouseButton1Click:Connect(function()
     local currentTime = tick()
      if currentTime - last >= 15 then
        last = currentTime
        
        light.Brightness = 2.3
        light.Range *= 1.5
        eff.Enabled = true
        
        char:FindFirstChild("RightHand").FireLine:Emit(100)
        char:FindFirstChild("LeftHand").FireLine:Emit(100)
        char.Animate.run.RunAnim.AnimationId = "rbxassetid://82598234841035"
        
        local sound = Instance.new("Sound", char.HumanoidRootPart)
        sound.SoundId = "rbxassetid://8060079174"
        sound.Volume = 1
        sound.PlaybackSpeed = 0.9
        sound:Play()
        game.Debris:AddItem(sound, 10)
        
        local sound2 = sound:Clone()
        sound2.Parent = sound.Parent
        sound2.Looped = true
        sound2.SoundId = "rbxassetid://5509750509"
        sound2:Play()
        game.Debris:AddItem(sound2, 10)
        
        local tween = game:GetService("TweenService"):Create(game.Workspace.CurrentCamera, TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0), {
            FieldOfView = 100
          })
        tween:Play()
        
        task.spawn(function()
          char.Humanoid.Running:Wait()
          local explosion = Instance.new("Part", Workspace)
          explosion.Anchored = true
          explosion.Size = Vector3.zero
          explosion.Material = "Neon"
          explosion.Shape = "Ball"
          explosion.CanCollide = false
          explosion.CanTouch = false
          explosion.Position = char.HumanoidRootPart.Position
          explosion.Color = Color3.new(0, 1, 1)
          game.Debris:AddItem(explosion, 4)
          
          task.delay(0.075, function()
            char.HumanoidRootPart.Velocity = char.HumanoidRootPart.Velocity.Unit * (100 + 2 * char.HumanoidRootPart.Velocity.Magnitude)
          end)
          
          local sound = Instance.new("Sound", Workspace)
          sound.SoundId = "rbxassetid://91191741418347"
          sound.Volume = 1
          sound.PlaybackSpeed = 1
          sound:Play()
          game.Debris:AddItem(sound, 5)
          
          local sound2 = sound:Clone()
          sound2.Parent = sound
          sound.SoundId = "rbxassetid://127621297686566"
          sound:Play()
          
          local tween = game:GetService("TweenService"):Create(explosion, TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out, 0, false, 0), {
               Size = Vector3.new(85, 85, 85),
               Color = Color3.new(0, 0, 0),
               Transparency = 1
            })
          tween:Play()
          MakeCameraShake(3, 15, "def")
        end)
        
        local Highlight = Instance.new("Highlight", char)
        Highlight.Adornee = char
        Highlight.FillTransparency = 0.875
        Highlight.FillColor = Color3.new(0, 1, 1)
        Highlight.OutlineColor = Color3.fromRGB(0, 250, 250)
        Highlight.OutlineTransparency = 0.65
        Highlight.DepthMode = "Occluded"
        game.Debris:AddItem(Highlight, 10)
        
        accel.Value = true
        attribute.Value = 100
        char.Humanoid.WalkSpeed = 100
        
        task.spawn(function()
          repeat task.wait()
            for _, part in next, char:GetDescendants() do
              if part:IsA("BasePart") then
                part.CanCollide = (DCFIM.Value == true and false or true)
              end
            end
          until accel.Value == false
          
          for _, part in next, char:GetDescendants() do
            if part:IsA("BasePart") then
              part.CanCollide = true
            end
          end
        end)
        
        task.delay(10, function()
          accel.Value = false
          light.Range = 12
          light.Brightness = 1
          attribute.Value = (attribute.Value == 82 and 82 or attribute.Value)
          char.Humanoid.WalkSpeed = attribute.Value
          eff.Enabled = false
          
          local tween = game:GetService("TweenService"):Create(game.Workspace.CurrentCamera, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0), {
              FieldOfView = 70
            })
          tween:Play()
        end)
      end
   end)

   local RGBColor = Instance.new("UIGradient", Button)
   RGBColor.Color = ColorSequence.new(Color3.new(0, 0.8, 0.8), Color3.new(0, 1, 1), Color3.new(1, 1, 1))
  
  char.Humanoid.FallingDown:Connect(function()
    char.Humanoid:ChangeState("GettingUp")
     if SAS.Value == true then
       char.HumanoidRootPart.Velocity = Vector3.zero
       char.HumanoidRootPart.AssemblyAngularVelocity = Vector3.zero
       char.HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
     end
  end)
end)
firesignal(game.Players.LocalPlayer.CharacterAdded, game.Players.LocalPlayer.Character or game.Players.LocalPlayer.CharacterAdded:Wait())

  WallyWestScript.Destroying:Connect(function()
    hue:Disconnect()
    road:Destroy()
    pcall(function() Ihe:Disconnect() end)
  end)

local ButtonGui = Instance.new("ScreenGui", game.CoreGui)
ButtonGui.ResetOnSpawn = false
ButtonGui.IgnoreGuiInset = true
ButtonGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ButtonGui.DisplayOrder = -25

local Frame = Instance.new("Frame", ButtonGui)
Frame.Active = true
Frame.Draggable = false
Frame.BorderSizePixel = 0
Frame.Visible = false
Frame.Size = UDim2.new(0, 250, 0, 250)
Frame.BackgroundTransparency = 0.1
Frame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
Frame.Position = UDim2.new(0.35, 0, 0.2, 0)

  WallyWestScript.Destroying:Connect(function()
    hue:Disconnect()
    road:Destroy()
    pcall(function() Ihe:Disconnect() end)
    ButtonGui:Destroy()
  end)
end
