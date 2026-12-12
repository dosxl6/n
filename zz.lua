

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

local Working_Scripts = 0
local UnWorking_Scripts = 0


local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SxthrUNC"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 220, 0, 280)
Main.Position = UDim2.new(0.5, -110, 0.5, -140)
Main.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(70, 130, 255)
MainStroke.Thickness = 1.5
MainStroke.Parent = Main

-- Title bar
local Title = Instance.new("Frame")
Title.Name = "Title"
Title.Size = UDim2.new(1, 0, 0, 28)
Title.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
Title.BorderSizePixel = 0
Title.Active = true
Title.Parent = Main

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = Title

local TitleFix = Instance.new("Frame")
TitleFix.Size = UDim2.new(1, 0, 0, 10)
TitleFix.Position = UDim2.new(0, 0, 1, -10)
TitleFix.BackgroundColor3 = Color3.fromRGB(43, 62, 91)
TitleFix.BorderSizePixel = 0
TitleFix.Parent = Title

local TitleLabel = Instance.new("TextLabel")
TitleLabel.BackgroundTransparency = 1
TitleLabel.Size = UDim2.new(1, -34, 1, 0)
TitleLabel.Position = UDim2.new(0, 10, 0, 0)
TitleLabel.Text = "Siexther UNC Checker"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Title

-- Close (X) button
local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.new(0, 22, 0, 22)
CloseButton.Position = UDim2.new(1, -26, 0, 3)
CloseButton.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 90, 90)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 13
CloseButton.AutoButtonColor = true
CloseButton.Parent = Title

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseButton

CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Status label (works/failed count)
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Name = "StatusLabel"
StatusLabel.BackgroundTransparency = 1
StatusLabel.Size = UDim2.new(1, -16, 0, 16)
StatusLabel.Position = UDim2.new(0, 8, 0, 32)
StatusLabel.Text = "Menjalankan tes..."
StatusLabel.TextColor3 = Color3.fromRGB(180, 191, 210)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 11
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = Main

-- Scrolling list of results
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Name = "ResultList"
ScrollFrame.Size = UDim2.new(1, -16, 1, -56)
ScrollFrame.Position = UDim2.new(0, 8, 0, 50)
ScrollFrame.BackgroundColor3 = Color3.fromRGB(50, 65, 90)
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 3
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(70, 130, 255)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
ScrollFrame.Parent = Main

local ScrollCorner = Instance.new("UICorner")
ScrollCorner.CornerRadius = UDim.new(0, 6)
ScrollCorner.Parent = ScrollFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 1)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Parent = ScrollFrame

local ListPadding = Instance.new("UIPadding")
ListPadding.PaddingTop = UDim.new(0, 4)
ListPadding.PaddingLeft = UDim.new(0, 4)
ListPadding.PaddingRight = UDim.new(0, 4)
ListPadding.Parent = ScrollFrame

-- ===== DRAGGING (seluruh Main, drag via Title) =====
local dragging = false
local dragStart = nil
local startPos = nil

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

-- ===== TEST FUNCTION (dengan GUI) =====
local order = 0
local function test(name, func)
    order = order + 1
    local row = Instance.new("Frame")
    row.Name = name
    row.Size = UDim2.new(1, 0, 0, 18)
    row.BackgroundTransparency = 1
    row.LayoutOrder = order
    row.Parent = ScrollFrame

    local icon = Instance.new("TextLabel")
    icon.BackgroundTransparency = 1
    icon.Size = UDim2.new(0, 18, 1, 0)
    icon.Font = Enum.Font.GothamBold
    icon.TextSize = 12
    icon.Parent = row

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, -20, 1, 0)
    label.Position = UDim2.new(0, 20, 0, 0)
    label.Text = name
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextColor3 = Color3.fromRGB(180, 191, 210)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    if func ~= nil then
        icon.Text = "✅"
        icon.TextColor3 = Color3.fromRGB(80, 220, 130)
        Working_Scripts = Working_Scripts + 1
    else
        icon.Text = "📛"
        icon.TextColor3 = Color3.fromRGB(255, 80, 90)
        UnWorking_Scripts = UnWorking_Scripts + 1
    end
end

game.StarterGui:SetCore("DevConsoleVisible", true)

task.spawn(function()
    -- synapse
    test("syn", syn)

    -- default luau
    test("game", game)
    test("game.CoreGui", game.CoreGui)
    test("workspace", workspace)
    test("task", task)
    test("table", table)
    test("string", string)

    -- teleport
    test("Teleport", Teleport)
    test("TeleportAsync", TeleportAsync)
    test("TeleportToPlaceInstance", TeleportToPlaceInstance)

    -- property
    test("sethiddenproperty", sethiddenproperty)
    test("gethiddenproperty", gethiddenproperty)
    test("set_hidden_property", set_hidden_property)
    test("get_hidden_property", get_hiddenp_roperty)
    test("setrenderproperty", setrenderproperty)
    test("getrenderproperty", getrenderproperty)
    test("setsimulationradius", setsimulationradius)
    test("set_simulation_radius", set_simulation_radius)
    test("set_render_property", set_render_property)
    test("get_render_property", get_render_property)

    -- clipboard
    test("setclipboard", setclipboard)
    test("setrbxclipboard", setrbxclipboard)
    test("getclipboard", getclipboard)
    test("toclipboard", toclipboard)
    test("writeclipboard", writeclipboard)
    test("messagebox", messagebox)

    -- files
    test("makefolder", makefolder)
    test("writefile", writefile)
    test("appendfile", appendfile)
    test("loadfile", loadfile)
    test("isfolder", isfolder)
    test("isfile", isfile)
    test("readfile", readfile)
    test("listfiles", listfiles)
    test("dofile", dofile)
    test("delfile", delfile)
    test("delfolder", delfolder)
    test("readprotectedfile", readprotectedfile)
    test("writeprotectedfile", writeprotectedfile)

    -- env
    test("getgenv", getgenv)
    test("getfenv", getfenv)
    test("getsenv", getsenv)
    test("getreg", getreg)
    test("getgc", getgc)
    test("getrenv", getrenv)
    test("setfenv", setfenv)

    -- instances
    test("getinstances", getinstances)
    test("getnilinstances", getnilinstances)
    test("gethiddeninstances", gethiddeninstances)
    test("sethiddeninstances", sethiddeninstances)
    test("compareinstances", compareinstances)

    -- instance
    test("Instance", Instance)
    test("dumpinstance", dumpinstance)
    test("dump_instance", dump_instance)
    test("spoofinstance", spoofinstance)
    test("unspoofinstance", unspoofinstance)
    test("spoof_instance", spoof_instance)
    test("unspoof_instance", unspoof_instance)
    test("hookinstance", hookinstance)
    test("unhookinstance", unhookinstance)
    test("hook_instance", hook_instance)
    test("unhook_instance", unhook_instance)
    test("saveinstance", saveinstance)
    test("save_instance", save_instance)
    test("protectinstance", protectinstance)
    test("unprotectinstance", unprotectinstance)
    test("protect_instance", protect_instance)
    test("unprotect_instance", protect_instance)

    -- console
    test("rconsolesettitle", rconsolesettitle)
    test("rconsoleprint", rconsoleprint)
    test("rconsoleerr", rconsoleerr)
    test("rconsolewarn", rconsolewarn)
    test("rconsolecreate", rconsolecreate)
    test("rconsoledestroy", rconsoledestroy)
    test("rconsoleclear", rconsoleclear)
    test("rconsoleinput", rconsoleinput)
    test("consolesettitle", consolesettitle)
    test("consoleprint", consoleprint)
    test("consoleerr", consoleerr)
    test("consolewarn", consolewarn)
    test("consolecreate", consolecreate)
    test("consoledestroy", consoledestroy)
    test("consoleclear", consoleclear)
    test("consoleinput", consoleinput)

    -- execute
    test("require", require)
    test("loadstring", loadstring)
    test("LoadString", LoadString)

    -- globals
    test("getglobals", getglobals)
    test("setglobals", setglobals)

    -- queue
    test("queueonteleport", queueonteleport)
    test("queue_on_teleport", queue_on_teleport)

    -- networkowner
    test("isnetworkowner", isnetworkowner)
    test("setnetworkowner", setnetworkowner)
    test("getnetworkowner", getnetworkowner)

    -- machine
    test("gethwid", gethwid)
    test("getmachineid", getmachineid)
    test("getfingerprint", getfingerprint)

    -- executor
    test("getexecutorname", getexecutorname)
    test("identifyexecutor", identifyexecutor)

    -- identify
    test("getidentify", getidentify)
    test("setidentify", setidentify)

    -- dump
    test("dumpstring", dumpstring)
    test("decompile", decompile)

    -- active
    test("isgameactive", isgameactive)
    test("isrbxactive", isrbxactive)

    -- threads
    test("getthreadcontext", getthreadcontext)
    test("getthreadidentity", getthreadidentity)
    test("setthreadidentity", setthreadidentity)

    -- asset
    test("getsynasset", getsynasset)
    test("getcustomasset", getcustomasset)
    test("getspecialinfo", getspecialinfo)

    -- modules
    test("getmodules", getmodules)
    test("getmoduleinfo", getmoduleinfo)
    test("getloadedmodules", getloadedmodules)
    test("getthreads", getthreads)

    -- fflag
    test("setfflag", setfflag)
    test("getfflag", getfflag)

    -- fps
    test("setfpscap", setfpscap)
    test("setfps", setfps)
    test("getfps", getfps)

    -- compress
    test("lz4compress", lz4compress)
    test("lz4decompress", lz4decompress)

    -- closure
    test("islclosure", islclosure)
    test("isourclosure", isourclosure)
    test("iscclosure", iscclosure)
    test("newcclosure", newcclosure)
    test("iskrnlclosure", iskrnlclosure)
    test("issynclosure", issynclosure)
    test("is_l_closure", is_l_closure)
    test("isexecclosure", isexecclosure)
    test("isexecutorclosure", isexecutorclosure)
    test("getscriptclosure", getscriptclosure)
    test("checkclosure", checkclosure)
    test("replacesclosure", replacesclosure)

    -- function
    test("hookfunc", hookfunc)
    test("hookfunction", hookfunction)
    test("ishooked", ishooked)
    test("isfunctionhooked", isfunctionhooked)
    test("clonefunction", clonefunction)
    test("clonefunc", clonefunc)
    test("restorefunction", restorefunction)
    test("is_exploit_function", is_exploit_function)
    test("is_synapse_function", is_synapse_function)
    test("getfunctionhash", getfunctionhash)

    -- script
    test("getscripts", getscripts)
    test("get_scripts", get_scripts)
    test("setscriptable", setscriptable)
    test("isscriptable", isscriptable)
    test("getcallingscript", getcallingscript)
    test("getrunningscripts", getrunningscripts)
    test("getscripthash", getscripthash)
    test("setscriptbytecode", setscriptbytecode)
    test("getscriptbytecode", getscriptbytecode)
    test("restorescriptbytecode", restorescriptbytecode)

    -- gui
    test("getprotectedguis", getprotectedguis)
    test("protectgui", protectgui)
    test("unprotectgui", unprotectgui)
    test("protect_gui", protect_gui)
    test("unprotect_gui", unprotect_gui)
    test("sethui", sethui)
    test("gethui", gethui)

    -- fire
    test("fireserver", fireserver)
    test("fireclient", fireclient)
    test("firesignal", firesignal)
    test("fireclickdetector", fireclickdetector)
    test("fireproximityprompt", fireproximityprompt)
    test("firetouchinterest", firetouchinterest)
    test("replicatesignal", replicatesignal)
    test("cansignalreplicate", cansignalreplicate)
    test("getsignalarguments", getsignalarguments)

    -- metatable
    test("getmetatable", getmetatable)
    test("setmetatable", setmetatable)
    test("checkmetatable", checkmetatable)
    test("spoofmetatable", spoofmetatable)
    test("getrawmetatable", getrawmetatable)
    test("setrawmetatable", setrawmetatable)
    test("readonly", readonly)
    test("setreadonly", setreadonly)
    test("isreadonly", isreadonly)
    test("hookmetamethod", hookmetamethod)
    test("unhookmetamethod", unhookmetamethod)

    -- Drawing
    test("Drawing", Drawing)
    test("Drawing.new", Drawing.Fonts)
    test("Drawing.Fonts", Drawing.Fonts)
    test("cleardrawcache", cleardrawcache)
    test("isrenderobj", isrenderobj)

    -- debug
    test("debug", debug)
    test("setupvalue", setupvalue)
    test("getupvalues", getupvalues)
    test("setproto", setproto)
    test("traceback", traceback)
    test("setstack", setstack)
    test("getstack", getstack)
    test("debug.getinfo", debug.getinfo)
    test("debug.setupvalue", debug.setupvalue)
    test("debug.getupvalues", debug.getupvalues)
    test("debug.setproto", debug.setproto)
    test("debug.setstack", debug.setstack)
    test("debug.getstack", debug.getstack)
    test("debug.traceback", debug.traceback)
    test("debug.getmetatable", debug.getmetatable)
    test("debug.setmetatable", debug.setmetatable)
    test("debug.getregistry", debug.getregistry)
    test("debug.getconstants", debug.getconstants)
    test("debug.setconstant", debug.setconstant)

    -- connections
    test("getconnections", getconnections)
    test("disableconnection", disableconnection)
    test("enableconnection", enableconnection)
    test("isconnectionenabled", isconnectionenabled)
    test("disconnect_all_connections", disconnect_all_connections)

    -- mouse
    test("mouse1press", mouse1press)
    test("mouse2press", mouse2press)
    test("mouse1click", mouse1press)
    test("mouse2click", mouse2press)
    test("mouse1release", mouse1release)
    test("mouse2release", mouse2release)
    test("mousescroll", mousescroll)
    test("keypress", keypress)
    test("keyrelease", keyrelease)
    test("mousemove", mousemove)
    test("mousemoveabs", mousemoveabs)
    test("mousemoverel", mousemoverel)

    -- cache
    test("cache", cache)
    test("cache.iscached", cache.iscached)
    test("cache.invalidate", cache.invalidate)
    test("cache.replace", cache.replace)

    -- crypt
    test("crypt", crypt)
    test("crypt.base64decode", crypt.base64decode)
    test("crypt.base64encode", crypt.base64encode)
    test("crypt.decrypt", crypt.decrypt)
    test("crypt.encrypt", crypt.encrypt)

    -- calls
    test("getcaller", getcaller)
    test("checkcaller", checkcaller)
    test("getnamecallmethod", getnamecallmethod)
    test("setnamecallmethod", setnamecallmethod)
    test("getcallbackvalue", getcallbackvalue)
    test("setcallbackvalue", setcallbackvalue)

    -- http
    test("request", request)
    test("http_request", http_request)
    test("HttpGet", HttpGet)
    test("HttpSpy", HttpSpy)
    test("httpget", httpget)
    test("httppost", httppost)
    test("WebSocket", WebSocket)
    test("WebSocket.Connect", WebSocket.Connect)

    StatusLabel.Text = string.format("✅ %d  |  📛 %d  (%.0f%%)", Working_Scripts, UnWorking_Scripts, (Working_Scripts/130)*100)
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
-- File: n-main/zz.lua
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
			{ Name = "SxthrUNC", Mode = "full" },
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
