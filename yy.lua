local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local Players          = game:GetService("Players")
local LP               = Players.LocalPlayer


local BG     = Color3.fromRGB(43, 62, 91)
local DARK   = Color3.fromRGB(43, 62, 91)
local ACCENT = Color3.fromRGB(70, 130, 255)
local BTN    = Color3.fromRGB(219, 232, 255)
local BTN_ON = Color3.fromRGB(26, 45, 85)
local TEXT   = Color3.fromRGB(210, 215, 255)
local MUTED  = Color3.fromRGB(110, 115, 165)

-- ── Lighting helpers ─────────────────────────
local origLight = {
    Ambient    = Lighting.Ambient,
    Brightness = Lighting.Brightness,
    ClockTime  = Lighting.ClockTime,
    FogColor   = Lighting.FogColor,
    FogEnd     = Lighting.FogEnd,
}

local function getEff(cls, name)
    local e = Lighting:FindFirstChild(name)
    if e then return e end
    e = Instance.new(cls)
    e.Name = name
    e.Parent = Lighting
    return e
end

local function remEff(list)
    for _, n in pairs(list) do
        local e = Lighting:FindFirstChild(n)
        if e then e:Destroy() end
    end
end

-- ── Shader definitions ───────────────────────
local SHADERS = {
    {
        name  = "RTX SHADER",
        color = Color3.fromRGB(100, 180, 255),
        on = function()
            local b = getEff("BloomEffect","SX_B1")
            b.Intensity = 1.5; b.Size = 24; b.Threshold = 0.85
            local c = getEff("ColorCorrectionEffect","SX_C1")
            c.Brightness = 0.05; c.Contrast = 0.2; c.Saturation = 0.3
            c.TintColor = Color3.fromRGB(240,248,255)
            local s = getEff("SunRaysEffect","SX_S1")
            s.Intensity = 0.25; s.Spread = 0.5
            Lighting.Ambient = Color3.fromRGB(80,90,120)
            Lighting.Brightness = 3
        end,
        off = function() remEff({"SX_B1","SX_C1","SX_S1"}) end,
    },
    {
        name  = "SHADER FULL MAX FPS",
        color = Color3.fromRGB(80, 255, 150),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C2")
            c.Brightness = 0.08; c.Contrast = 0.15; c.Saturation = -0.1
            c.TintColor = Color3.fromRGB(255,255,255)
            Lighting.Brightness = 2
            Lighting.Ambient = Color3.fromRGB(120,120,120)
        end,
        off = function() remEff({"SX_C2"}) end,
    },
    {
        name  = "REALISTIC SHADER",
        color = Color3.fromRGB(255, 200, 100),
        on = function()
            local b = getEff("BloomEffect","SX_B3")
            b.Intensity = 0.8; b.Size = 16; b.Threshold = 0.9
            local c = getEff("ColorCorrectionEffect","SX_C3")
            c.Brightness = 0.02; c.Contrast = 0.25; c.Saturation = 0.4
            c.TintColor = Color3.fromRGB(255,248,235)
            local s = getEff("SunRaysEffect","SX_S3")
            s.Intensity = 0.2; s.Spread = 0.4
            Lighting.Ambient = Color3.fromRGB(90,85,75)
            Lighting.Brightness = 2.5; Lighting.ClockTime = 14
        end,
        off = function() remEff({"SX_B3","SX_C3","SX_S3"}) end,
    },
    {
        name  = "ULTRA GRAPHICS SHADER",
        color = Color3.fromRGB(200, 100, 255),
        on = function()
            local b = getEff("BloomEffect","SX_B4")
            b.Intensity = 2.5; b.Size = 28; b.Threshold = 0.75
            local c = getEff("ColorCorrectionEffect","SX_C4")
            c.Brightness = 0.1; c.Contrast = 0.35; c.Saturation = 0.5
            c.TintColor = Color3.fromRGB(235,245,255)
            local s = getEff("SunRaysEffect","SX_S4")
            s.Intensity = 0.35; s.Spread = 0.7
            local d = getEff("DepthOfFieldEffect","SX_D4")
            d.FocusDistance = 50; d.InFocusRadius = 30
            d.NearIntensity = 0.05; d.FarIntensity = 0.3
            Lighting.Ambient = Color3.fromRGB(60,65,90); Lighting.Brightness = 3.5
        end,
        off = function() remEff({"SX_B4","SX_C4","SX_S4","SX_D4"}) end,
    },
    {
        name  = "CINEMATIC SHADER",
        color = Color3.fromRGB(255, 140, 100),
        on = function()
            local b = getEff("BloomEffect","SX_B5")
            b.Intensity = 1.2; b.Size = 20; b.Threshold = 0.88
            local c = getEff("ColorCorrectionEffect","SX_C5")
            c.Brightness = -0.05; c.Contrast = 0.4; c.Saturation = 0.2
            c.TintColor = Color3.fromRGB(255,235,210)
            local d = getEff("DepthOfFieldEffect","SX_D5")
            d.FocusDistance = 40; d.InFocusRadius = 20
            d.NearIntensity = 0.2; d.FarIntensity = 0.6
            local s = getEff("SunRaysEffect","SX_S5")
            s.Intensity = 0.15; s.Spread = 0.3
            Lighting.Ambient = Color3.fromRGB(70,55,45); Lighting.Brightness = 2.8
        end,
        off = function() remEff({"SX_B5","SX_C5","SX_D5","SX_S5"}) end,
    },
    {
        name  = "NIGHT SHADERS",
        color = Color3.fromRGB(80, 100, 220),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C6")
            c.Brightness = -0.2; c.Contrast = 0.3; c.Saturation = -0.15
            c.TintColor = Color3.fromRGB(180,190,255)
            local b = getEff("BloomEffect","SX_B6")
            b.Intensity = 2.0; b.Size = 22; b.Threshold = 0.7
            Lighting.Ambient    = Color3.fromRGB(20,25,60)
            Lighting.Brightness = 0.5
            Lighting.ClockTime  = 0
            Lighting.FogColor   = Color3.fromRGB(10,15,40)
            Lighting.FogEnd     = 500
        end,
        off = function()
            remEff({"SX_C6","SX_B6"})
            Lighting.ClockTime = origLight.ClockTime
            Lighting.FogColor  = origLight.FogColor
            Lighting.FogEnd    = origLight.FogEnd
        end,
    },
    {
        name  = "8 BIT SHADERS",
        color = Color3.fromRGB(255, 100, 150),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C7")
            c.Brightness = 0.15; c.Contrast = 0.6; c.Saturation = 0.8
            c.TintColor = Color3.fromRGB(255,240,255)
            Lighting.Brightness = 2
            Lighting.Ambient    = Color3.fromRGB(80,80,80)
        end,
        off = function() remEff({"SX_C7"}) end,
    },
    {
        name  = "SUNRISE SHADERS",
        color = Color3.fromRGB(255, 175, 80),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C8")
            c.Brightness = 0.14; c.Contrast = 0.22; c.Saturation = 0.45
            c.TintColor = Color3.fromRGB(255, 235, 180)
            local b = getEff("BloomEffect","SX_B8")
            b.Intensity = 1.4; b.Size = 22; b.Threshold = 0.82
            local s = getEff("SunRaysEffect","SX_S8")
            s.Intensity = 0.45; s.Spread = 0.75
            Lighting.Ambient    = Color3.fromRGB(130, 90, 55)
            Lighting.Brightness = 3.2
            Lighting.ClockTime  = 6.5
        end,
        off = function()
            remEff({"SX_C8","SX_B8","SX_S8"})
            Lighting.ClockTime = origLight.ClockTime
        end,
    },
    {
        name  = "SUNSET SHADERS",
        color = Color3.fromRGB(255, 110, 70),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C10")
            c.Brightness = 0.06; c.Contrast = 0.3; c.Saturation = 0.55
            c.TintColor = Color3.fromRGB(255, 190, 150)
            local b = getEff("BloomEffect","SX_B10")
            b.Intensity = 1.6; b.Size = 26; b.Threshold = 0.78
            local s = getEff("SunRaysEffect","SX_S10")
            s.Intensity = 0.5; s.Spread = 0.85
            Lighting.Ambient    = Color3.fromRGB(140, 70, 60)
            Lighting.Brightness = 2.4
            Lighting.ClockTime  = 18.5
        end,
        off = function()
            remEff({"SX_C10","SX_B10","SX_S10"})
            Lighting.ClockTime = origLight.ClockTime
        end,
    },
    {
        name  = "SNOW SHADERS",
        color = Color3.fromRGB(200, 225, 255),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C11")
            c.Brightness = 0.18; c.Contrast = 0.1; c.Saturation = -0.35
            c.TintColor = Color3.fromRGB(225, 240, 255)
            local b = getEff("BloomEffect","SX_B11")
            b.Intensity = 1.0; b.Size = 20; b.Threshold = 0.85
            Lighting.Ambient    = Color3.fromRGB(160, 175, 195)
            Lighting.Brightness = 3.4
            Lighting.FogColor   = Color3.fromRGB(210, 225, 240)
            Lighting.FogEnd     = 700
        end,
        off = function()
            remEff({"SX_C11","SX_B11"})
            Lighting.FogColor = origLight.FogColor
            Lighting.FogEnd   = origLight.FogEnd
        end,
    },
    {
        name  = "THUNDER SHADERS",
        color = Color3.fromRGB(176, 189, 211),
        on = function()
            local c = getEff("ColorCorrectionEffect","SX_C12")
            c.Brightness = -0.15; c.Contrast = 0.5; c.Saturation = -0.4
            c.TintColor = Color3.fromRGB(190, 200, 220)
            local b = getEff("BloomEffect","SX_B12")
            b.Intensity = 0.6; b.Size = 14; b.Threshold = 0.95
            Lighting.Ambient    = Color3.fromRGB(45, 48, 60)
            Lighting.Brightness = 1.1
            Lighting.FogColor   = Color3.fromRGB(60, 63, 75)
            Lighting.FogEnd     = 350
        end,
        off = function()
            remEff({"SX_C12","SX_B12"})
            Lighting.FogColor = origLight.FogColor
            Lighting.FogEnd   = origLight.FogEnd
        end,
    },
    {
        name  = "VERY ULTRA HIGH GRAPHICS",
        color = Color3.fromRGB(255, 60, 180),
        on = function()
            local b = getEff("BloomEffect","SX_B13")
            b.Intensity = 3.2; b.Size = 32; b.Threshold = 0.6
            local c = getEff("ColorCorrectionEffect","SX_C13")
            c.Brightness = 0.12; c.Contrast = 0.5; c.Saturation = 0.55
            c.TintColor = Color3.fromRGB(250,250,255)
            local s = getEff("SunRaysEffect","SX_S13")
            s.Intensity = 0.5; s.Spread = 0.9
            local d = getEff("DepthOfFieldEffect","SX_D13")
            d.FocusDistance = 55; d.InFocusRadius = 35
            d.NearIntensity = 0.1; d.FarIntensity = 0.35
            Lighting.Ambient    = Color3.fromRGB(90,95,130)
            Lighting.Brightness = 4.2
        end,
        off = function() remEff({"SX_B13","SX_C13","SX_S13","SX_D13"}) end,
    },
    {
        name  = "ROBLOX 4K GRAPHIC SHADER",
        color = Color3.fromRGB(60, 220, 255),
        on = function()
            local b = getEff("BloomEffect","SX_B14")
            b.Intensity = 1.1; b.Size = 12; b.Threshold = 0.92
            local c = getEff("ColorCorrectionEffect","SX_C14")
            c.Brightness = 0.05; c.Contrast = 0.42; c.Saturation = 0.35
            c.TintColor = Color3.fromRGB(245,250,255)
            local s = getEff("SunRaysEffect","SX_S14")
            s.Intensity = 0.2; s.Spread = 0.35
            Lighting.Ambient    = Color3.fromRGB(100,105,120)
            Lighting.Brightness = 3
        end,
        off = function() remEff({"SX_B14","SX_C14","SX_S14"}) end,
    },
    {
        name  = "HDR GRAPHICS SHADERS",
        color = Color3.fromRGB(255, 220, 50),
        on = function()
            local b = getEff("BloomEffect","SX_B9")
            b.Intensity = 3.0; b.Size = 30; b.Threshold = 0.65
            local c = getEff("ColorCorrectionEffect","SX_C9")
            c.Brightness = 0.12; c.Contrast = 0.45; c.Saturation = 0.6
            c.TintColor = Color3.fromRGB(255,250,240)
            local s = getEff("SunRaysEffect","SX_S9")
            s.Intensity = 0.4; s.Spread = 0.8
            local d = getEff("DepthOfFieldEffect","SX_D9")
            d.FocusDistance = 60; d.InFocusRadius = 40
            d.NearIntensity = 0.08; d.FarIntensity = 0.25
            Lighting.Ambient    = Color3.fromRGB(85,90,115)
            Lighting.Brightness = 4.0
        end,
        off = function() remEff({"SX_B9","SX_C9","SX_S9","SX_D9"}) end,
    },
}

-- ── GUI parent (executor safe) ────────────────
local guiParent = (gethui and gethui()) or LP:WaitForChild("PlayerGui")

-- ── ScreenGui ─────────────────────────────────
local SG = Instance.new("ScreenGui")
SG.Name           = "SIEXTHERShaders"
SG.ResetOnSpawn   = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.IgnoreGuiInset = true
SG.DisplayOrder   = 999
SG.Parent         = guiParent

-- ── Tiny helpers ──────────────────────────────
local function mk(cls, props, par)
    local o = Instance.new(cls)
    for k, v in pairs(props) do o[k] = v end
    if par then o.Parent = par end
    return o
end
local function rnd(r, p)
    mk("UICorner", {CornerRadius = UDim.new(0, r)}, p)
end
local function strk(col, thk, tr, p)
    mk("UIStroke", {Color = col, Thickness = thk, Transparency = tr}, p)
end
local TI = function(t, s, d)
    return TweenInfo.new(t, s or Enum.EasingStyle.Quad, d or Enum.EasingDirection.Out)
end


local Main = mk("Frame", {
    Name             = "Main",
    Size             = UDim2.new(0, 188, 0, 316),
    Position         = UDim2.new(0.5, -94, 0.5, -158),
    BackgroundColor3 = BG,
    BorderSizePixel  = 0,
    ClipsDescendants = true,
    ZIndex           = 2,
}, SG)
rnd(10, Main)
strk(ACCENT, 1.5, 0.25, Main)

-- subtle inner gradient
mk("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(219, 232, 255)),
        ColorSequenceKeypoint.new(1, BG),
    }),
    Rotation = 135,
}, Main)

-- ══════════════════════════════════════════════
--   TITLE BAR
-- ══════════════════════════════════════════════
local TBar = mk("Frame", {
    Size             = UDim2.new(1, 0, 0, 36),
    BackgroundColor3 = DARK,
    BorderSizePixel  = 0,
    ZIndex           = 3,
}, Main)
rnd(10, TBar)

-- fill bottom corners of titlebar
mk("Frame", {
    Size             = UDim2.new(1, 0, 0, 12),
    Position         = UDim2.new(0, 0, 1, -12),
    BackgroundColor3 = DARK,
    BorderSizePixel  = 0,
    ZIndex           = 3,
}, TBar)

-- bottom border line
mk("Frame", {
    Size             = UDim2.new(1, 0, 0, 1),
    Position         = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = ACCENT,
    BorderSizePixel  = 0,
    ZIndex           = 4,
    BackgroundTransparency = 0.65,
}, TBar)

-- icon + title
mk("TextLabel", {
    Size                 = UDim2.new(1, -78, 1, 0),
    Position             = UDim2.new(0, 10, 0, 0),
    BackgroundTransparency = 1,
    Text                 = "SIEXTHER SHADER",
    TextColor3           = ACCENT,
    TextSize             = 11,
    Font                 = Enum.Font.GothamBold,
    TextXAlignment       = Enum.TextXAlignment.Left,
    ZIndex               = 5,
}, TBar)

mk("TextLabel", {
    Size                 = UDim2.new(0, 60, 0, 10),
    Position             = UDim2.new(0, 10, 0, 23),
    BackgroundTransparency = 1,
    Text                 = "Made By Hann.Siexther",
    TextColor3           = MUTED,
    TextSize             = 6,
    Font                 = Enum.Font.GothamBold,
    TextXAlignment       = Enum.TextXAlignment.Left,
    ZIndex               = 5,
}, TBar)

-- ── Minimize button ───────────────────────────
local MinBtn = mk("TextButton", {
    Size             = UDim2.new(0, 23, 0, 23),
    Position         = UDim2.new(1, -50, 0.5, -11),
    BackgroundColor3 = Color3.fromRGB(219, 232, 255),
    BorderSizePixel  = 0,
    Text             = "–",
    TextColor3       = Color3.fromRGB(180, 185, 255),
    TextSize         = 14,
    Font             = Enum.Font.GothamBold,
    ZIndex           = 6,
    AutoButtonColor  = false,
}, TBar)
rnd(6, MinBtn)

-- ── Close button ──────────────────────────────
local CloseBtn = mk("TextButton", {
    Size             = UDim2.new(0, 23, 0, 23),
    Position         = UDim2.new(1, -25, 0.5, -11),
    BackgroundColor3 = Color3.fromRGB(219, 232, 255),
    BorderSizePixel  = 0,
    Text             = "X",
    TextColor3       = Color3.fromRGB(255, 85, 85),
    TextSize         = 10,
    Font             = Enum.Font.GothamBold,
    ZIndex           = 6,
    AutoButtonColor  = false,
}, TBar)
rnd(6, CloseBtn)

-- button hover effects
for _, b in pairs({MinBtn, CloseBtn}) do
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TI(0.12), {BackgroundColor3 = Color3.fromRGB(70, 130, 255)}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TI(0.12), {BackgroundColor3 = Color3.fromRGB(219, 232, 255)}):Play()
    end)
end

-- ── Section label ─────────────────────────────
mk("TextLabel", {
    Size                 = UDim2.new(1, -14, 0, 13),
    Position             = UDim2.new(0, 8, 0, 41),
    BackgroundTransparency = 1,
    Text                 = "——— PILIH SHADER ———",
    TextColor3           = MUTED,
    TextSize             = 7,
    Font                 = Enum.Font.GothamBold,
    TextXAlignment       = Enum.TextXAlignment.Left,
    ZIndex               = 3,
}, Main)

-- divider
mk("Frame", {
    Size             = UDim2.new(1, -16, 0, 1),
    Position         = UDim2.new(0, 8, 0, 54),
    BackgroundColor3 = ACCENT,
    BackgroundTransparency = 0.8,
    BorderSizePixel  = 0,
    ZIndex           = 3,
}, Main)

-- ══════════════════════════════════════════════
--   SCROLL FRAME
-- ══════════════════════════════════════════════
local Scroll = mk("ScrollingFrame", {
    Size                 = UDim2.new(1, -10, 1, -62),
    Position             = UDim2.new(0, 5, 0, 58),
    BackgroundTransparency = 1,
    BorderSizePixel      = 0,
    ScrollBarThickness   = 2,
    ScrollBarImageColor3 = ACCENT,
    ScrollBarImageTransparency = 0.45,
    CanvasSize           = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize  = Enum.AutomaticSize.Y,
    ZIndex               = 3,
}, Main)

mk("UIListLayout", {
    Padding                  = UDim.new(0, 4),
    SortOrder                = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment      = Enum.HorizontalAlignment.Center,
}, Scroll)

mk("UIPadding", {
    PaddingTop    = UDim.new(0, 2),
    PaddingBottom = UDim.new(0, 5),
    PaddingLeft   = UDim.new(0, 2),
    PaddingRight  = UDim.new(0, 2),
}, Scroll)

-- ══════════════════════════════════════════════
--   SHADER BUTTONS  (icon dihapus, hanya teks)
-- ══════════════════════════════════════════════
local activeState = {}
local btnRefs     = {}

local function refreshBtn(data)
    local isOn = activeState[data.name]
    local btn  = btnRefs[data.name]
    if not btn then return end

    local pill = btn:FindFirstChild("Pill")
    local ind  = pill and pill:FindFirstChild("Ind")
    local plbl = pill and pill:FindFirstChild("Lbl")
    local pst  = pill and pill:FindFirstChildOfClass("UIStroke")
    local bst  = btn:FindFirstChildOfClass("UIStroke")
    local glow = btn:FindFirstChild("Glow")
    local tw   = TI(0.18)

    TweenService:Create(btn, tw, {
        BackgroundColor3 = isOn and BTN_ON or BTN
    }):Play()

    if bst then
        TweenService:Create(bst, tw, {
            Color        = isOn and ACCENT or Color3.fromRGB(70, 130, 255),
            Transparency = isOn and 0.05 or 0.72,
        }):Play()
    end
    if glow then
        TweenService:Create(glow, tw, {
            BackgroundTransparency = isOn and 0.82 or 1,
        }):Play()
    end
    if pill then
        TweenService:Create(pill, tw, {
            BackgroundColor3 = isOn and Color3.fromRGB(18, 35, 68) or Color3.fromRGB(219, 232, 255)
        }):Play()
    end
    if pst then
        TweenService:Create(pst, tw, {
            Color        = isOn and ACCENT or Color3.fromRGB(70, 130, 255),
            Transparency = isOn and 0.1 or 0.72,
        }):Play()
    end
    if ind then
        TweenService:Create(ind, tw, {
            Position         = isOn and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
            BackgroundColor3 = isOn and ACCENT or Color3.fromRGB(70, 130, 255),
        }):Play()
    end
    if plbl then
        plbl.Text      = isOn and "ON" or "OFF"
        plbl.TextColor3 = isOn and ACCENT or MUTED
    end
end

for i, data in ipairs(SHADERS) do
    -- main button
    local Btn = mk("TextButton", {
        Name             = data.name,
        Size             = UDim2.new(1, -4, 0, 32),
        BackgroundColor3 = BTN,
        BorderSizePixel  = 0,
        Text             = "",
        LayoutOrder      = i,
        AutoButtonColor  = false,
        ZIndex           = 4,
    }, Scroll)
    rnd(8, Btn)
    strk(Color3.fromRGB(70, 130, 255), 1, 0.72, Btn)

    -- accent glow (visible when ON)
    local Glow = mk("Frame", {
        Name                 = "Glow",
        Size                 = UDim2.new(1, 0, 1, 0),
        BackgroundColor3     = data.color,
        BackgroundTransparency = 1,
        BorderSizePixel      = 0,
        ZIndex               = 4,
    }, Btn)
    rnd(8, Glow)

    -- left color stripe (menggantikan ikon)
    local stripe = mk("Frame", {
        Size             = UDim2.new(0, 3, 0.52, 0),
        Position         = UDim2.new(0, 8, 0.24, 0),
        BackgroundColor3 = data.color,
        BorderSizePixel  = 0,
        ZIndex           = 5,
    }, Btn)
    rnd(3, stripe)

    -- shader name (mulai lebih ke kiri karena tidak ada ikon)
    mk("TextLabel", {
        Size                 = UDim2.new(1, -68, 1, 0),
        Position             = UDim2.new(0, 16, 0, 0),
        BackgroundTransparency = 1,
        Text                 = data.name,
        TextColor3           = TEXT,
        TextSize             = 9,
        Font                 = Enum.Font.GothamBold,
        TextXAlignment       = Enum.TextXAlignment.Left,
        TextTruncate         = Enum.TextTruncate.AtEnd,
        ZIndex               = 5,
    }, Btn)

    -- toggle pill background
    local Pill = mk("Frame", {
        Name             = "Pill",
        Size             = UDim2.new(0, 40, 0, 20),
        Position         = UDim2.new(1, -46, 0.5, -10),
        BackgroundColor3 = Color3.fromRGB(219, 232, 255),
        BorderSizePixel  = 0,
        ZIndex           = 5,
    }, Btn)
    rnd(10, Pill)
    strk(Color3.fromRGB(70, 130, 255), 1, 0.72, Pill)

    -- sliding circle
    local Ind = mk("Frame", {
        Name             = "Ind",
        Size             = UDim2.new(0, 12, 0, 12),
        Position         = UDim2.new(0, 3, 0.5, -6),
        BackgroundColor3 = Color3.fromRGB(70, 130, 255),
        BorderSizePixel  = 0,
        ZIndex           = 6,
    }, Pill)
    rnd(6, Ind)

    -- ON/OFF label
    mk("TextLabel", {
        Name                 = "Lbl",
        Size                 = UDim2.new(1, -14, 1, 0),
        Position             = UDim2.new(0, 15, 0, 0),
        BackgroundTransparency = 1,
        Text                 = "OFF",
        TextColor3           = MUTED,
        TextSize             = 6,
        Font                 = Enum.Font.GothamBold,
        ZIndex               = 6,
    }, Pill)

    btnRefs[data.name] = Btn

    -- hover
    Btn.MouseEnter:Connect(function()
        if not activeState[data.name] then
            TweenService:Create(Btn, TI(0.12), {BackgroundColor3 = Color3.fromRGB(219, 232, 255)}):Play()
        end
    end)
    Btn.MouseLeave:Connect(function()
        if not activeState[data.name] then
            TweenService:Create(Btn, TI(0.12), {BackgroundColor3 = BTN}):Play()
        end
    end)

    -- click toggle
    Btn.MouseButton1Click:Connect(function()
        activeState[data.name] = not activeState[data.name]
        if activeState[data.name] then data.on() else data.off() end
        refreshBtn(data)
    end)
end

-- ══════════════════════════════════════════════
--   FLOATING BUTTON (minimized state)
-- ══════════════════════════════════════════════
local FloatBtn = mk("TextButton", {
    Name             = "FloatBtn",
    Size             = UDim2.new(0, 40, 0, 40),
    Position         = UDim2.new(0, 18, 0.5, -22),
    BackgroundColor3 = Color3.fromRGB(43, 62, 91),
    BorderSizePixel  = 0,
    Text             = "🪐",
    TextSize         = 20,
    Visible          = false,
    ZIndex           = 10,
    AutoButtonColor  = false,
}, SG)
rnd(12, FloatBtn)

do
    local drag, ds, sp = false, nil, nil
    TBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            drag = true; ds = i.Position; sp = Main.Position
        end
    end)
    TBar.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement
                  or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - ds
            Main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X,
                                      sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then drag = false end
    end)
end

-- Float button drag (with click detection)
local fbDrag, fbDS, fbSP, fbMoved = false, nil, nil, false
FloatBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
    or i.UserInputType == Enum.UserInputType.Touch then
        fbDrag = true; fbMoved = false
        fbDS = i.Position; fbSP = FloatBtn.Position
    end
end)
FloatBtn.InputChanged:Connect(function(i)
    if fbDrag and (i.UserInputType == Enum.UserInputType.MouseMovement
               or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - fbDS
        if math.abs(d.X) > 5 or math.abs(d.Y) > 5 then fbMoved = true end
        FloatBtn.Position = UDim2.new(fbSP.X.Scale, fbSP.X.Offset + d.X,
                                      fbSP.Y.Scale,  fbSP.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
    or i.UserInputType == Enum.UserInputType.Touch then fbDrag = false end
end)

-- ══════════════════════════════════════════════
--   MINIMIZE  →  floating 🩷
-- ══════════════════════════════════════════════
MinBtn.MouseButton1Click:Connect(function()
    TweenService:Create(Main, TI(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 188, 0, 0),
    }):Play()
    task.wait(0.22)
    Main.Visible    = false
    FloatBtn.Visible = true
    FloatBtn.Size   = UDim2.new(0, 0, 0, 0)
    TweenService:Create(FloatBtn, TI(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 44, 0, 44),
    }):Play()
end)

-- ══════════════════════════════════════════════
--   RESTORE from floating
-- ══════════════════════════════════════════════
FloatBtn.MouseButton1Click:Connect(function()
    if fbMoved then return end
    FloatBtn.Visible = false
    Main.Visible     = true
    Main.Size        = UDim2.new(0, 188, 0, 0)
    TweenService:Create(Main, TI(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 188, 0, 316),
    }):Play()
end)

-- ══════════════════════════════════════════════
--   CLOSE  →  destroy script
-- ══════════════════════════════════════════════
CloseBtn.MouseButton1Click:Connect(function()
    -- disable all active shaders first
    for _, d in ipairs(SHADERS) do
        if activeState[d.name] then
            pcall(d.off)
        end
    end
    -- restore original lighting
    Lighting.Ambient    = origLight.Ambient
    Lighting.Brightness = origLight.Brightness
    Lighting.ClockTime  = origLight.ClockTime
    Lighting.FogColor   = origLight.FogColor
    Lighting.FogEnd     = origLight.FogEnd

    TweenService:Create(Main, TI(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size                 = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
    }):Play()
    task.wait(0.22)
    SG:Destroy()
end)

-- ============================================================================
-- SIEXTHER VIPUNIV liquid-glass theme (visual only, appended block)
-- Logic/functions above are untouched; in the original body only
-- Color3.fromRGB literal values were remapped to the VIPUNIV palette.
-- This block only restyles the already-created GUI (transparency, gradients,
-- strokes, shadow, sheen; NO blur). It is pcall-wrapped: a theme error can
-- never break the script. Palette/values copied exactly from VIPUNIV glass:
-- primary 70,130,255 / accent 100,200,255 / bg 43,62,91 / button 219,232,255
-- panelTransparency 0.48 / cardTransparency 0.88. Blur removed per user.
-- File: n-main/yy.lua
-- ============================================================================
task.spawn(function()
	local ok, err = pcall(function()
		local Players = game:GetService("Players")
		local Lighting = game:GetService("Lighting")
		local TweenService = game:GetService("TweenService")
		local LocalPlayer = Players.LocalPlayer
		if not LocalPlayer then
			return
		end

		local GUI_CONFIG = {
			{ Name = "SIEXTHERShaders", Mode = "full" },
		}
		local RUNTIME_NEUTRAL = false

		local PRIMARY = Color3.fromRGB(70, 130, 255)
		local BG = Color3.fromRGB(43, 62, 91)
		local CARD = Color3.fromRGB(219, 232, 255)
		local CONTAINER = Color3.fromRGB(50, 65, 90)
		local STROKE_BLUE = Color3.fromRGB(55, 108, 211)
		local MUTED = Color3.fromRGB(176, 189, 211)
		local PANEL_TRANS = 0.48
		local CARD_TRANS = 0.88

		-- Global duplicate guard: several themed files (or re-executing the
		-- same file) must never stack watchers/decorations on one GUI.
		local env = (type(getgenv) == "function" and getgenv()) or _G
		local registry = env.__SIEXTHER_VIPUNIV_GLASS
		if type(registry) ~= "table" then
			registry = { themed = setmetatable({}, { __mode = "k" }), watching = {} }
			env.__SIEXTHER_VIPUNIV_GLASS = registry
		end

		local function colorEq(a, b)
			return math.abs(a.R - b.R) < 0.004
				and math.abs(a.G - b.G) < 0.004
				and math.abs(a.B - b.B) < 0.004
		end

		local function addGlassEdge(stroke)
			if stroke:FindFirstChild("GlassEdge") then
				return
			end
			local shine = Instance.new("UIGradient")
			shine.Name = "GlassEdge"
			shine.Rotation = 125
			shine.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(133, 184, 255)),
				ColorSequenceKeypoint.new(0.35, PRIMARY),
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

		local function addGlassFill(object)
			if object:FindFirstChild("GlassFill") then
				return
			end
			if object:FindFirstChildOfClass("UIGradient") then
				return
			end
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

		local function removeGlassFill(object)
			local fill = object:FindFirstChild("GlassFill")
			if fill then
				fill:Destroy()
			end
		end

		-- VIPUNIV Glass.surface: transparency + corner + primary stroke + edge.
		local function glassSurface(object, transparency, radius, edge)
			object.BackgroundTransparency = transparency
			object.BorderSizePixel = 0
			local corner = object:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", object)
			corner.CornerRadius = UDim.new(0, radius)
			local stroke = object:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke", object)
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Color = PRIMARY
			stroke.Thickness = radius >= 20 and 1.6 or 1
			stroke.Transparency = edge or 0.78
			addGlassEdge(stroke)
			return stroke
		end

		local function animateStroke(gui, stroke)
			task.spawn(function()
				local edge = stroke:FindFirstChild("GlassEdge")
				if not edge then
					return
				end
				edge.Offset = Vector2.new(-1, 0)
				while gui.Parent and edge.Parent do
					local forth = TweenService:Create(
						edge,
						TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{ Offset = Vector2.new(1, 0) }
					)
					forth:Play()
					forth.Completed:Wait()
					if not (gui.Parent and edge.Parent) then
						break
					end
					local back = TweenService:Create(
						edge,
						TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
						{ Offset = Vector2.new(-1, 0) }
					)
					back:Play()
					back.Completed:Wait()
				end
			end)
		end

		local containers = {}
		local function addContainer(inst)
			if inst and not table.find(containers, inst) then
				table.insert(containers, inst)
			end
		end
		pcall(function()
			if gethui then
				addContainer(gethui())
			end
		end)
		pcall(function()
			addContainer(game:GetService("CoreGui"))
		end)
		pcall(function()
			addContainer(LocalPlayer:WaitForChild("PlayerGui", 5))
		end)

		local function guiMatches(gui, cfg)
			if not gui:IsA("ScreenGui") or gui.Name ~= cfg.Name then
				return false
			end
			if gui:GetAttribute("VIPGlassIgnore") then
				return false
			end
			if cfg.Require then
				local found = false
				for _, d in ipairs(gui:GetDescendants()) do
					if d.Name == cfg.Require then
						found = true
						break
					end
				end
				if not found then
					return false
				end
			end
			if cfg.RequireText then
				local found = false
				for _, d in ipairs(gui:GetDescendants()) do
					if d:IsA("TextButton") and d.Text == cfg.RequireText then
						found = true
						break
					end
				end
				if not found then
					return false
				end
			end
			return true
		end

		local function depthOf(gui, inst)
			local depth = 0
			local cur = inst
			while cur and cur ~= gui do
				depth += 1
				cur = cur.Parent
			end
			return depth
		end

		local function findPanel(gui)
			local camera = workspace.CurrentCamera
			local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
			local best, bestArea = nil, 0
			for _, d in ipairs(gui:GetDescendants()) do
				if (d:IsA("Frame") or d:IsA("CanvasGroup")) and depthOf(gui, d) <= 4 then
					if d.BackgroundTransparency < 0.9 then
						local w = math.max(d.AbsoluteSize.X, d.Size.X.Offset)
						local h = math.max(d.AbsoluteSize.Y, d.Size.Y.Offset)
						local fullScreen = w >= viewport.X * 0.98 and h >= viewport.Y * 0.98
						if w >= 140 and h >= 70 and not fullScreen and w * h > bestArea then
							bestArea = w * h
							best = d
						end
					end
				end
			end
			return best
		end

		local function themeGui(gui, cfg, attempt)
			if registry.themed[gui] or gui:GetAttribute("SIEXTHERGlassVIPUNIV") then
				return
			end
			if gui:GetAttribute("VIPGlassIgnore") then
				return
			end
			-- Wait briefly for children/layout (and for GUIs that start
			-- disabled until their modern UI is ready).
			if (attempt or 0) < 24 and (#gui:GetChildren() == 0 or (cfg.Mode == "full" and not gui.Enabled)) then
				task.delay(0.25, themeGui, gui, cfg, (attempt or 0) + 1)
				return
			end
			registry.themed[gui] = true
			gui:SetAttribute("SIEXTHERGlassVIPUNIV", true)

			local connections = {}
			local function connect(signal, fn)
				local c = signal:Connect(fn)
				table.insert(connections, c)
				return c
			end

			-- No blur: destroy a leftover "Ilhan" blur from a previous
			-- execute so re-running in the same session removes it.
			local leftoverBlur = Lighting:FindFirstChild("Ilhan")
			if leftoverBlur and leftoverBlur:IsA("BlurEffect") then
				leftoverBlur:Destroy()
			end

			local panel = nil
			local shadow = nil
			local overlay = nil
			if cfg.Mode == "full" then
				panel = findPanel(gui)
			end

			if panel then
				panel.BackgroundColor3 = BG
				local panelStroke = glassSurface(panel, PANEL_TRANS, 22, 0.18)
				if not panel:FindFirstChild("GlassTint") then
					local tint = Instance.new("UIGradient")
					tint.Name = "GlassTint"
					tint.Rotation = 100
					tint.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 244, 255)),
						ColorSequenceKeypoint.new(0.42, Color3.fromRGB(148, 185, 233)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(209, 231, 255)),
					})
					tint.Parent = panel
				end
				animateStroke(gui, panelStroke)

				-- Rim + sheen in a clipping overlay; the panel's own
				-- ClipsDescendants is left exactly as the script set it.
				overlay = Instance.new("Frame")
				overlay.Name = "SIEXTHERGlassOverlay"
				overlay.Active = false
				overlay.BackgroundTransparency = 1
				overlay.BorderSizePixel = 0
				overlay.Size = UDim2.fromScale(1, 1)
				overlay.ZIndex = panel.ZIndex
				overlay.ClipsDescendants = true
				Instance.new("UICorner", overlay).CornerRadius = UDim.new(0, 22)
				overlay.Parent = panel

				local innerRim = Instance.new("Frame")
				innerRim.Name = "LiquidInnerRim"
				innerRim.Active = false
				innerRim.Size = UDim2.new(1, -6, 1, -6)
				innerRim.Position = UDim2.new(0, 3, 0, 3)
				innerRim.BackgroundTransparency = 1
				innerRim.ZIndex = panel.ZIndex
				innerRim.Parent = overlay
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
				sheen.Parent = overlay
				local sheenFade = Instance.new("UIGradient", sheen)
				sheenFade.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.45, 0.18),
					NumberSequenceKeypoint.new(0.55, 0.18),
					NumberSequenceKeypoint.new(1, 1),
				})
				task.spawn(function()
					while gui.Parent and sheen.Parent do
						if panel.Visible and gui.Enabled then
							sheen.Position = UDim2.new(0, -90, 0, 0)
							local sweep = TweenService:Create(
								sheen,
								TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
								{ Position = UDim2.new(1, 60, 0, 0) }
							)
							sweep:Play()
							sweep.Completed:Wait()
						end
						task.wait(7)
					end
				end)

				-- Exterior soft shadow (sibling of the panel, 5 layers).
				if panel.Parent then
					shadow = Instance.new("Frame")
					shadow.Name = "GlassShadow"
					shadow.Active = false
					shadow.AnchorPoint = panel.AnchorPoint
					shadow.BackgroundTransparency = 1
					shadow.BorderSizePixel = 0
					shadow.ZIndex = panel.ZIndex - 1
					shadow.Visible = false
					shadow.Parent = panel.Parent
					for i = 1, 5 do
						local layer = Instance.new("Frame")
						layer.Name = "ShadowLayer"
						layer.Active = false
						layer.AnchorPoint = Vector2.new(0.5, 0.5)
						layer.Position = UDim2.new(0.5, 0, 0.5, 5)
						layer.Size = UDim2.new(1, i * 5, 1, i * 5)
						layer.BackgroundColor3 = Color3.fromRGB(4, 8, 18)
						layer.BackgroundTransparency = 0.96
						layer.BorderSizePixel = 0
						layer.Parent = shadow
						Instance.new("UICorner", layer).CornerRadius = UDim.new(0, 22 + i * 2)
					end
					local function syncShadow()
						if not shadow.Parent then
							return
						end
						shadow.AnchorPoint = panel.AnchorPoint
						shadow.Position = panel.Position
						shadow.Size = panel.Size
						shadow.Visible = panel.Visible and gui.Enabled
					end
					connect(panel:GetPropertyChangedSignal("Position"), syncShadow)
					connect(panel:GetPropertyChangedSignal("Size"), syncShadow)
					connect(panel:GetPropertyChangedSignal("Visible"), syncShadow)
					connect(gui:GetPropertyChangedSignal("Enabled"), syncShadow)
					syncShadow()
				end
			end

			-- Floating/minimized buttons: glass + animated stroke, like the
			-- Cobalt floating button. Size/position are never touched.
			local floated = setmetatable({}, { __mode = "k" })
			local function maybeFloat(object)
				if floated[object] or cfg.Mode == "overlay" then
					return
				end
				if not object:IsA("GuiButton") then
					return
				end
				if panel and object:IsDescendantOf(panel) then
					local n = object.Name:lower()
					if not (n:find("float") or n:find("open") or n:find("show")) then
						return
					end
				end
				if depthOf(gui, object) > 3 then
					return
				end
				local w = math.max(object.AbsoluteSize.X, object.Size.X.Offset)
				local h = math.max(object.AbsoluteSize.Y, object.Size.Y.Offset)
				local n = object.Name:lower()
				local named = n:find("float") or n:find("open") or n:find("show") or n:find("mini")
				if not named and object.Parent ~= gui then
					return
				end
				if w > 110 or h > 110 then
					return
				end
				if object.BackgroundTransparency >= 0.95 and not named then
					return
				end
				floated[object] = true
				object.BackgroundColor3 = BG
				local stroke = glassSurface(object, PANEL_TRANS, 11, 0.18)
				addGlassFill(object)
				animateStroke(gui, stroke)
			end

			-- Card/container watcher. Only touches BackgroundTransparency
			-- when the script left it at 0 (or at our value); disabled/fade/
			-- overlay state values are never fought.
			local ourTrans = setmetatable({}, { __mode = "k" })
			local applying = setmetatable({}, { __mode = "k" })

			local function glassTransFor(object)
				local c = object.BackgroundColor3
				local size = object.AbsoluteSize
				local large = size.X >= 200 and size.Y >= 80
				if colorEq(c, CARD) then
					return CARD_TRANS
				elseif colorEq(c, CONTAINER) then
					return large and 0.55 or 0.7
				elseif colorEq(c, BG) then
					return large and 0.55 or 0.7
				elseif colorEq(c, PRIMARY) then
					if size.X >= 24 and size.Y >= 16 then
						return 0.28
					end
					return nil
				elseif colorEq(c, MUTED) then
					if size.X >= 24 and size.Y >= 12 and size.Y <= 40 then
						return 0.7
					end
					return nil
				end
				return nil
			end


			-- Seamless bars: a full-width header/footer bar (or sidebar)
			-- that is a direct child of the panel must not render as a
			-- solid strip over the glass panel (black TitleBar bug).
			-- Make its background fully transparent so the panel glass
			-- shows through; title/buttons on it stay untouched. Cover
			-- frames inside such a bar go transparent too.
			local bars = setmetatable({}, { __mode = "k" })
			local function isBar(object)
				if not panel or not object:IsA("Frame") then
					return false
				end
				local size = object.AbsoluteSize
				local psize = panel.AbsoluteSize
				if psize.X <= 0 or psize.Y <= 0 or size.X <= 0 then
					return false
				end
				if bars[object.Parent] and size.X >= psize.X * 0.9 then
					return true
				end
				if object.Parent ~= panel then
					return false
				end
				local pos = object.AbsolutePosition
				local ppos = panel.AbsolutePosition
				if size.X >= psize.X * 0.9 and size.Y <= 64 and size.Y >= 8 then
					local top = math.abs(pos.Y - ppos.Y) <= 3
					local bottom = math.abs((pos.Y + size.Y) - (ppos.Y + psize.Y)) <= 3
					if top or bottom then
						return true
					end
				end
				if size.Y >= psize.Y * 0.9 and size.X <= 72 and size.X >= 24 then
					return true
				end
				return false
			end

			local applyObject
			applyObject = function(object)
				if applying[object] or not object.Parent or cfg.Mode == "overlay" then
					return
				end
				if object == panel or object == shadow or floated[object] then
					return
				end
				if shadow and object:IsDescendantOf(shadow) then
					return
				end
				if overlay and object:IsDescendantOf(overlay) then
					return
				end
				if isBar(object) then
					bars[object] = true
					local cur = object.BackgroundTransparency
					if cur == 0 or cur == ourTrans[object] then
						object.BackgroundTransparency = 1
						ourTrans[object] = 1
						removeGlassFill(object)
					end
					return
				end
				applying[object] = true
				-- dex-style serialized GUIs use Color3.new floats; remap
				-- neutral dark surfaces at runtime (visual only).
				if RUNTIME_NEUTRAL and object.BackgroundTransparency == 0 then
					local c = object.BackgroundColor3
					local mx = math.max(c.R, c.G, c.B)
					local mn = math.min(c.R, c.G, c.B)
					if mx - mn < 0.14 and mx < 0.32 and not colorEq(c, BG) and not colorEq(c, CONTAINER) then
						object.BackgroundColor3 = mx <= 0.18 and BG or CONTAINER
					end
				end
				local target = glassTransFor(object)
				local current = object.BackgroundTransparency
				if target then
					if current == 0 or current == ourTrans[object] then
						if current ~= target then
							object.BackgroundTransparency = target
						end
						ourTrans[object] = target
						addGlassFill(object)
						local size = object.AbsoluteSize
						if size.X >= 48 and size.Y >= 22 then
							local corner = object:FindFirstChildOfClass("UICorner")
							if corner and corner.CornerRadius.Scale == 0 and corner.CornerRadius.Offset < 11 then
								corner.CornerRadius = UDim.new(0, 11)
							end
							local stroke = object:FindFirstChildOfClass("UIStroke")
							if stroke and (colorEq(stroke.Color, CARD) or colorEq(stroke.Color, STROKE_BLUE)) then
								stroke.Color = PRIMARY
								stroke.Transparency = 0.62
								addGlassEdge(stroke)
							end
						end
					end
				else
					if ourTrans[object] ~= nil and current == ourTrans[object] then
						object.BackgroundTransparency = 0
					end
					ourTrans[object] = nil
					removeGlassFill(object)
				end
				applying[object] = nil
			end

			local function applyStroke(stroke)
				if cfg.Mode == "overlay" then
					return
				end
				local parent = stroke.Parent
				if not parent or parent == panel or floated[parent] then
					return
				end
				if shadow and stroke:IsDescendantOf(shadow) then
					return
				end
				if overlay and stroke:IsDescendantOf(overlay) then
					return
				end
				local c = stroke.Color
				local mx = math.max(c.R, c.G, c.B)
				local mn = math.min(c.R, c.G, c.B)
				local neutral = mx - mn < 0.14
				if colorEq(c, CARD) or colorEq(c, STROKE_BLUE) or (neutral and mx < 0.6) or colorEq(c, Color3.new(1, 1, 1)) then
					stroke.Color = PRIMARY
					if stroke.Transparency == 0 then
						stroke.Transparency = 0.62
					end
					addGlassEdge(stroke)
				elseif not colorEq(c, PRIMARY) then
					local edge = stroke:FindFirstChild("GlassEdge")
					if edge then
						edge:Destroy()
					end
				end
			end

			local watched = setmetatable({}, { __mode = "k" })
			local function watch(inst)
				if watched[inst] then
					return
				end
				if inst:IsA("GuiObject") then
					watched[inst] = true
					connect(inst:GetPropertyChangedSignal("BackgroundColor3"), function()
						applyObject(inst)
					end)
					connect(inst:GetPropertyChangedSignal("BackgroundTransparency"), function()
						if inst.BackgroundTransparency == 0 then
							applyObject(inst)
						end
					end)
					connect(inst:GetPropertyChangedSignal("AbsoluteSize"), function()
						applyObject(inst)
						maybeFloat(inst)
					end)
					connect(inst.ChildAdded, function(child)
						if child:IsA("UIGradient") and child.Name ~= "GlassFill" then
							removeGlassFill(inst)
						end
					end)
					maybeFloat(inst)
					applyObject(inst)
					task.defer(function()
						maybeFloat(inst)
						applyObject(inst)
					end)
				elseif inst:IsA("UIStroke") then
					watched[inst] = true
					connect(inst:GetPropertyChangedSignal("Color"), function()
						applyStroke(inst)
					end)
					applyStroke(inst)
				end
			end

			for _, inst in ipairs(gui:GetDescendants()) do
				watch(inst)
			end
			connect(gui.DescendantAdded, watch)

			connect(gui.Destroying, function()
				registry.themed[gui] = nil
				for _, c in ipairs(connections) do
					pcall(function()
						c:Disconnect()
					end)
				end
				if shadow then
					shadow:Destroy()
				end
			end)

		end

		-- Theme IMMEDIATELY (no startup delay): card literals are light
		-- (219,232,255) and only become glass once transparency is applied,
		-- so any wait shows white buttons on first execute. The container
		-- watcher below catches GUIs created later / replacements in the
		-- same frame they are parented.
		for _, cfg in ipairs(GUI_CONFIG) do
			for _, container in ipairs(containers) do
				for _, child in ipairs(container:GetChildren()) do
					if guiMatches(child, cfg) then
						pcall(themeGui, child, cfg)
					end
				end
			end
			if not registry.watching[cfg.Name] then
				registry.watching[cfg.Name] = true
				for _, container in ipairs(containers) do
					container.DescendantAdded:Connect(function(inst)
						if guiMatches(inst, cfg) then
							pcall(themeGui, inst, cfg)
						end
					end)
				end
			end
		end
	end)
	-- Silent on failure by user request: no print/warn theme messages.
	local _ = ok
end)
