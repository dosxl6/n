
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera


local CatalogRemote
local CatalogRemoteFound = false

pcall(function()
    local BloxbizRemotes = ReplicatedStorage:WaitForChild("BloxbizRemotes", 10)

    if BloxbizRemotes then
        CatalogRemote = BloxbizRemotes:WaitForChild(
            "CatalogOnApplyOutfit",
            10
        )
    end

    CatalogRemoteFound = CatalogRemote ~= nil
end)

pcall(function()
    loadstring(
        game:HttpGet(
            "https://raw.githubusercontent.com/WxTqmv/OsQv14bs/refs/heads/main/han.lua"
        )
    )()
end)

local function notify(title, content, duration)
    pcall(function()
        if getgenv and getgenv().Notify then
            getgenv().Notify({
                Title = title,
                Content = content,
                Duration = duration or 3
            })
        end
    end)
end

if not CatalogRemoteFound then
    notify(
        "SIEXTHER AVATAR",
        "TERJADI KESALAHAN",
        5
    )
    return
end

local State = {
    Open = false,
    SelectedPlayer = nil,
    Viewing = false,
    OriginalCameraSubject = nil,
    Destroyed = false,
    SearchQuery = ""
}

--==================================================
-- COLORS
--==================================================

local COLORS = {
    Background = Color3.fromRGB(43, 62, 91),
    Surface = Color3.fromRGB(43, 62, 91),
    Surface2 = Color3.fromRGB(43, 62, 91),
    Hover = Color3.fromRGB(70, 130, 255),

    Primary = Color3.fromRGB(70, 130, 255),
    PrimaryHover = Color3.fromRGB(90, 150, 255),

    White = Color3.fromRGB(255, 255, 255),
    Gray = Color3.fromRGB(120, 120, 120),
    LightGray = Color3.fromRGB(180, 180, 180),

    Success = Color3.fromRGB(0, 255, 100),
    Warning = Color3.fromRGB(255, 200, 0),
    Error = Color3.fromRGB(255, 80, 80),
    Danger = Color3.fromRGB(255, 60, 70)
}

--==================================================
-- HELPERS
--==================================================

local function notifyStatus(text, color)
    if text then
        notify("SIEXTHER AVATAR", tostring(text), 3)
    end
end

local function resetStatus(delayTime)
    -- Status footer sudah dihapus.
end

local function makeCorner(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 6)
    corner.Parent = object
    return corner
end

local function makeStroke(object, color, thickness)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = thickness or 1
    stroke.Parent = object
    return stroke
end

local function makeDraggable(frame)
    local dragging = false
    local dragInput
    local dragStart
    local startPosition

    local function update(input)
        if not dragging then
            return
        end

        local delta = input.Position - dragStart

        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end

    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPosition = frame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then

            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            update(input)
        end
    end)
end

local function createButton(parent, name, text, position, size, color)
    local button = Instance.new("TextButton")

    button.Name = name
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = color or COLORS.Primary
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = COLORS.White
    button.Font = Enum.Font.GothamBold
    button.TextSize = 10
    button.AutoButtonColor = false
    button.Parent = parent

    makeCorner(button, 6)

    button.MouseEnter:Connect(function()
        TweenService:Create(
            button,
            TweenInfo.new(0.15),
            {
                BackgroundColor3 = COLORS.PrimaryHover
            }
        ):Play()
    end)

    button.MouseLeave:Connect(function()
        TweenService:Create(
            button,
            TweenInfo.new(0.15),
            {
                BackgroundColor3 = color or COLORS.Primary
            }
        ):Play()
    end)

    return button
end

--==================================================
-- AVATAR DATA
--==================================================

local function getAvatarDescription(player)
    if not player then
        return nil
    end

    if not player.Character then
        return nil
    end

    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")

    if not humanoid then
        return nil
    end

    local success, description = pcall(function()
        return humanoid:GetAppliedDescription()
    end)

    if success and description then
        return description
    end

    return nil
end

--==================================================
-- APPLY AVATAR
--==================================================

local function applyAvatarDescription(description)
    if not description then
        return false, "Avatar description tidak valid."
    end

    if not CatalogRemote then
        return false, "CatalogOnApplyOutfit tidak ditemukan."
    end

    local accessories = {}

    local successAccessories = pcall(function()
        for _, accessory in ipairs(description:GetAccessories(true)) do
            table.insert(accessories, {
                AccessoryType = accessory.AccessoryType,
                AssetId = accessory.AssetId,
                Order = accessory.Order,
                Puffiness = accessory.Puffiness
            })
        end
    end)

    if not successAccessories then
        return false, "Gagal membaca accessories avatar."
    end

    local outfit = {
        Accessories = accessories,

        BodyTypeScale = description.BodyTypeScale,
        HeadScale = description.HeadScale,
        ProportionScale = description.ProportionScale,

        Face = description.Face,
        GraphicTShirt = description.GraphicTShirt,
        Head = description.Head,

        HeadColor = description.HeadColor,
        HeightScale = description.HeightScale,

        LeftArm = description.LeftArm,
        LeftArmColor = description.LeftArmColor,

        LeftLeg = description.LeftLeg,
        LeftLegColor = description.LeftLegColor,

        Pants = description.Pants,

        RightArm = description.RightArm,
        RightArmColor = description.RightArmColor,

        RightLeg = description.RightLeg,
        RightLegColor = description.RightLegColor,

        Shirt = description.Shirt,

        Torso = description.Torso,
        TorsoColor = description.TorsoColor,

        WidthScale = description.WidthScale,
        DepthScale = description.DepthScale,

        ClimbAnimation = description.ClimbAnimation,
        FallAnimation = description.FallAnimation,
        IdleAnimation = description.IdleAnimation,
        JumpAnimation = description.JumpAnimation,
        RunAnimation = description.RunAnimation,
        SwimAnimation = description.SwimAnimation,
        WalkAnimation = description.WalkAnimation
    }

    local success, err = pcall(function()
        CatalogRemote:FireServer(outfit)
    end)

    if not success then
        return false, "Remote gagal dijalankan: " .. tostring(err)
    end

    return true
end

--==================================================
-- COPY PLAYER AVATAR
--==================================================

local function copyAvatar(player)
    if not player then
        return false, "Pilih pemain terlebih dahulu."
    end

    if player == LocalPlayer then
        return false, "Tidak dapat menyalin avatar sendiri."
    end

    if not player.Character then
        return false, "Character pemain tidak ditemukan."
    end

    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")

    if not humanoid then
        return false, "Humanoid pemain tidak ditemukan."
    end

    local description

    local success, result = pcall(function()
        return humanoid:GetAppliedDescription()
    end)

    if not success or not result then
        return false, "Gagal mengambil data avatar."
    end

    description = result

    local applied, errorMessage = applyAvatarDescription(description)

    if not applied then
        return false, errorMessage
    end

    return true, "Avatar copied from " .. player.Name
end

--==================================================
-- RESET AVATAR
--==================================================

local function resetAvatar()
    local success, description = pcall(function()
        return Players:GetHumanoidDescriptionFromUserId(
            LocalPlayer.UserId
        )
    end)

    if not success or not description then
        return false, "Gagal mengambil avatar default."
    end

    local applied, errorMessage = applyAvatarDescription(description)

    if not applied then
        return false, errorMessage
    end

    return true, "Avatar reset to default."
end

--==================================================
-- TELEPORT
--==================================================

local function teleportToPlayer(player)
    if not player then
        return false, "Pilih pemain terlebih dahulu."
    end

    if player == LocalPlayer then
        return false, "Kamu sudah berada di pemain sendiri."
    end

    local targetCharacter = player.Character
    local myCharacter = LocalPlayer.Character

    if not targetCharacter or not myCharacter then
        return false, "Character tidak ditemukan."
    end

    local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")

    if not targetRoot then
        return false, "HumanoidRootPart target tidak ditemukan."
    end

    local success, err = pcall(function()
        myCharacter:PivotTo(
            targetRoot.CFrame + Vector3.new(0, 3, 0)
        )
    end)

    if not success then
        return false, "Teleport gagal: " .. tostring(err)
    end

    return true, "Teleported to " .. player.Name
end

--==================================================
-- PLAYER LIST
--==================================================

local function getPlayers()
    local result = {}
    local query = State.SearchQuery:lower()

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if query == ""
                or player.Name:lower():find(query, 1, true)
                or player.DisplayName:lower():find(query, 1, true) then

                table.insert(result, player)
            end
        end
    end

    table.sort(result, function(a, b)
        return a.Name:lower() < b.Name:lower()
    end)

    return result
end

--==================================================
-- GUI
--==================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SiextherAvatar"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

--==================================================
-- TOGGLE / FLOATING BUTTON
--==================================================

local ToggleButton = Instance.new("TextButton")
ToggleButton.Name = "ToggleButton"
ToggleButton.Size = UDim2.new(0, 38, 0, 38)
ToggleButton.Position = UDim2.new(0, 12, 0.5, -19)
ToggleButton.BackgroundColor3 = COLORS.Surface
ToggleButton.BorderSizePixel = 0
ToggleButton.Text = "🎮"
ToggleButton.TextColor3 = COLORS.White
ToggleButton.TextScaled = true
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.AutoButtonColor = false
ToggleButton.ZIndex = 20
ToggleButton.Visible = true
ToggleButton.Parent = ScreenGui

makeCorner(ToggleButton, 10)
makeStroke(ToggleButton, COLORS.Primary, 1)
makeDraggable(ToggleButton)

--==================================================
-- MAIN FRAME
--==================================================

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 270, 0, 272)
MainFrame.Position = UDim2.new(0.5, -135, 0.5, -170)
MainFrame.BackgroundColor3 = COLORS.Background
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

makeCorner(MainFrame, 10)
makeStroke(MainFrame, COLORS.Primary, 2)
makeDraggable(MainFrame)

--==================================================
-- TITLE BAR
--==================================================

local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 32)
TitleBar.BackgroundColor3 = COLORS.Surface
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

makeCorner(TitleBar, 10)

local TitleText = Instance.new("TextLabel")
TitleText.Name = "TitleText"
TitleText.Size = UDim2.new(1, -88, 1, 0)
TitleText.Position = UDim2.new(0, 10, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "SIEXTHER AVATAR"
TitleText.TextColor3 = COLORS.Primary
TitleText.Font = Enum.Font.GothamBold
TitleText.TextSize = 13
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleBar

--==================================================
-- MINIMIZE BUTTON
--==================================================

local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "MinimizeButton"
MinimizeButton.Size = UDim2.new(0, 24, 0, 24)
MinimizeButton.Position = UDim2.new(1, -55, 0, 4)
MinimizeButton.BackgroundColor3 = COLORS.Surface2
MinimizeButton.BorderSizePixel = 0
MinimizeButton.Text = "–"
MinimizeButton.TextColor3 = COLORS.White
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.TextSize = 16
MinimizeButton.AutoButtonColor = false
MinimizeButton.Parent = TitleBar

makeCorner(MinimizeButton, 6)

MinimizeButton.MouseEnter:Connect(function()
    TweenService:Create(
        MinimizeButton,
        TweenInfo.new(0.15),
        {
            BackgroundColor3 = COLORS.Hover
        }
    ):Play()
end)

MinimizeButton.MouseLeave:Connect(function()
    TweenService:Create(
        MinimizeButton,
        TweenInfo.new(0.15),
        {
            BackgroundColor3 = COLORS.Surface2
        }
    ):Play()
end)

--==================================================
-- CLOSE BUTTON
--==================================================

local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.new(0, 24, 0, 24)
CloseButton.Position = UDim2.new(1, -28, 0, 4)
CloseButton.BackgroundColor3 = COLORS.Danger
CloseButton.BorderSizePixel = 0
CloseButton.Text = "X"
CloseButton.TextColor3 = COLORS.White
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 12
CloseButton.AutoButtonColor = false
CloseButton.Parent = TitleBar

makeCorner(CloseButton, 6)

--==================================================
-- SELECT LABEL
--==================================================

local SelectLabel = Instance.new("TextLabel")
SelectLabel.Name = "SelectLabel"
SelectLabel.Size = UDim2.new(1, -20, 0, 18)
SelectLabel.Position = UDim2.new(0, 10, 0, 39)
SelectLabel.BackgroundTransparency = 1
SelectLabel.Text = "SELECT PLAYER"
SelectLabel.TextColor3 = COLORS.Primary
SelectLabel.Font = Enum.Font.GothamBold
SelectLabel.TextSize = 10
SelectLabel.TextXAlignment = Enum.TextXAlignment.Left
SelectLabel.Parent = MainFrame

--==================================================
-- SEARCH BAR
--==================================================

local SearchBox = Instance.new("TextBox")
SearchBox.Name = "SearchBox"
SearchBox.Size = UDim2.new(1, -20, 0, 24)
SearchBox.Position = UDim2.new(0, 10, 0, 57)
SearchBox.BackgroundColor3 = COLORS.Surface
SearchBox.BorderSizePixel = 0
SearchBox.Text = ""
SearchBox.PlaceholderText = "Search player..."
SearchBox.PlaceholderColor3 = COLORS.Gray
SearchBox.TextColor3 = COLORS.White
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 9
SearchBox.TextXAlignment = Enum.TextXAlignment.Left
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = MainFrame

makeCorner(SearchBox, 6)
makeStroke(SearchBox, COLORS.Surface2, 1)

local SearchPadding = Instance.new("UIPadding")
SearchPadding.PaddingLeft = UDim.new(0, 8)
SearchPadding.PaddingRight = UDim.new(0, 8)
SearchPadding.Parent = SearchBox

--==================================================
-- PLAYER LIST
--==================================================

local PlayerScrollFrame = Instance.new("ScrollingFrame")
PlayerScrollFrame.Name = "PlayerScrollFrame"
PlayerScrollFrame.Size = UDim2.new(1, -20, 0, 103)
PlayerScrollFrame.Position = UDim2.new(0, 10, 0, 85)
PlayerScrollFrame.BackgroundColor3 = COLORS.Surface
PlayerScrollFrame.BorderSizePixel = 0
PlayerScrollFrame.ScrollBarThickness = 3
PlayerScrollFrame.ScrollBarImageColor3 = COLORS.Primary
PlayerScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
PlayerScrollFrame.Parent = MainFrame

makeCorner(PlayerScrollFrame, 7)

local PlayerLayout = Instance.new("UIListLayout")
PlayerLayout.SortOrder = Enum.SortOrder.Name
PlayerLayout.Padding = UDim.new(0, 3)
PlayerLayout.Parent = PlayerScrollFrame

local PlayerPadding = Instance.new("UIPadding")
PlayerPadding.PaddingTop = UDim.new(0, 3)
PlayerPadding.PaddingBottom = UDim.new(0, 3)
PlayerPadding.PaddingLeft = UDim.new(0, 3)
PlayerPadding.PaddingRight = UDim.new(0, 3)
PlayerPadding.Parent = PlayerScrollFrame

--==================================================
-- SELECTED PLAYER
--==================================================

local SelectedLabel = Instance.new("TextLabel")
SelectedLabel.Name = "SelectedLabel"
SelectedLabel.Size = UDim2.new(1, -20, 0, 18)
SelectedLabel.Position = UDim2.new(0, 10, 0, 191)
SelectedLabel.BackgroundTransparency = 1
SelectedLabel.Text = "Selected: None"
SelectedLabel.TextColor3 = COLORS.Primary
SelectedLabel.Font = Enum.Font.GothamBold
SelectedLabel.TextSize = 10
SelectedLabel.TextXAlignment = Enum.TextXAlignment.Left
SelectedLabel.TextTruncate = Enum.TextTruncate.AtEnd
SelectedLabel.Parent = MainFrame

--==================================================
-- BUTTON AREA
--==================================================

local ActionFrame = Instance.new("Frame")
ActionFrame.Name = "ActionFrame"
ActionFrame.Size = UDim2.new(1, -20, 0, 51)
ActionFrame.Position = UDim2.new(0, 10, 0, 213)
ActionFrame.BackgroundTransparency = 1
ActionFrame.Parent = MainFrame

local CopyButton = createButton(
    ActionFrame,
    "CopyButton",
    "COPY",
    UDim2.new(0, 0, 0, 0),
    UDim2.new(0.5, -3, 0, 23),
    COLORS.Primary
)

local ResetButton = createButton(
    ActionFrame,
    "ResetButton",
    "RESET",
    UDim2.new(0.5, 3, 0, 0),
    UDim2.new(0.5, -3, 0, 23),
    Color3.fromRGB(255, 80, 60)
)

local TeleportButton = createButton(
    ActionFrame,
    "TeleportButton",
    "TELEPORT",
    UDim2.new(0, 0, 0, 28),
    UDim2.new(0.5, -3, 0, 23),
    Color3.fromRGB(55, 115, 220)
)

local RefreshPlayerButton = createButton(
    ActionFrame,
    "RefreshPlayerButton",
    "REFRESH",
    UDim2.new(0.5, 3, 0, 28),
    UDim2.new(0.5, -3, 0, 23),
    Color3.fromRGB(55, 115, 220)
)

--==================================================
-- UPDATE CANVAS
--==================================================

local function updateCanvas()
    task.defer(function()
        if PlayerScrollFrame and PlayerScrollFrame.Parent then
            PlayerScrollFrame.CanvasSize = UDim2.new(
                0,
                0,
                0,
                PlayerLayout.AbsoluteContentSize.Y + 6
            )
        end
    end)
end

PlayerLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)

--==================================================
-- UPDATE PLAYER LIST
--==================================================

local function updatePlayerList()
    if State.Destroyed then
        return
    end

    for _, child in ipairs(PlayerScrollFrame:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    local playerList = getPlayers()

    if #playerList == 0 then
        local EmptyFrame = Instance.new("Frame")
        EmptyFrame.Size = UDim2.new(1, -6, 0, 38)
        EmptyFrame.BackgroundColor3 = COLORS.Surface2
        EmptyFrame.BorderSizePixel = 0
        EmptyFrame.Parent = PlayerScrollFrame

        makeCorner(EmptyFrame, 6)

        local EmptyText = Instance.new("TextLabel")
        EmptyText.Size = UDim2.new(1, 0, 1, 0)
        EmptyText.BackgroundTransparency = 1

        if State.SearchQuery ~= "" then
            EmptyText.Text = "No players found"
        else
            EmptyText.Text = "No other players"
        end

        EmptyText.TextColor3 = COLORS.Gray
        EmptyText.Font = Enum.Font.Gotham
        EmptyText.TextSize = 10
        EmptyText.Parent = EmptyFrame

        updateCanvas()
        return
    end

    for _, player in ipairs(playerList) do
        local PlayerContainer = Instance.new("Frame")
        PlayerContainer.Name = player.Name .. "_Container"
        PlayerContainer.Size = UDim2.new(1, -6, 0, 40)

        if State.SelectedPlayer == player then
            PlayerContainer.BackgroundColor3 = COLORS.Primary
            PlayerContainer.BackgroundTransparency = 0.78
        else
            PlayerContainer.BackgroundColor3 = COLORS.Surface2
            PlayerContainer.BackgroundTransparency = 0
        end

        PlayerContainer.BorderSizePixel = 0
        PlayerContainer.Parent = PlayerScrollFrame

        makeCorner(PlayerContainer, 6)

        local AvatarImage = Instance.new("ImageLabel")
        AvatarImage.Name = "AvatarImage"
        AvatarImage.Size = UDim2.new(0, 32, 0, 32)
        AvatarImage.Position = UDim2.new(0, 4, 0, 4)
        AvatarImage.BackgroundColor3 = Color3.fromRGB(219, 232, 255)
        AvatarImage.BorderSizePixel = 0
        AvatarImage.Image =
            "rbxthumb://type=AvatarHeadShot&id="
            .. tostring(player.UserId)
            .. "&w=48&h=48"
        AvatarImage.ScaleType = Enum.ScaleType.Fit
        AvatarImage.Parent = PlayerContainer

        makeCorner(AvatarImage, 6)

        -- DISPLAY NAME DI ATAS
        local DisplayName = Instance.new("TextLabel")
        DisplayName.Name = "DisplayName"
        DisplayName.Size = UDim2.new(1, -46, 0, 17)
        DisplayName.Position = UDim2.new(0, 42, 0, 4)
        DisplayName.BackgroundTransparency = 1
        DisplayName.Text = player.DisplayName
        DisplayName.TextColor3 = COLORS.White
        DisplayName.Font = Enum.Font.GothamBold
        DisplayName.TextSize = 10
        DisplayName.TextXAlignment = Enum.TextXAlignment.Left
        DisplayName.TextTruncate = Enum.TextTruncate.AtEnd
        DisplayName.Parent = PlayerContainer

        -- USERNAME DI BAWAH, TETAP MENGGUNAKAN @
        local PlayerName = Instance.new("TextLabel")
        PlayerName.Name = "PlayerName"
        PlayerName.Size = UDim2.new(1, -46, 0, 13)
        PlayerName.Position = UDim2.new(0, 42, 0, 21)
        PlayerName.BackgroundTransparency = 1
        PlayerName.Text = "@" .. player.Name
        PlayerName.TextColor3 = COLORS.Gray
        PlayerName.Font = Enum.Font.Gotham
        PlayerName.TextSize = 8
        PlayerName.TextXAlignment = Enum.TextXAlignment.Left
        PlayerName.TextTruncate = Enum.TextTruncate.AtEnd
        PlayerName.Parent = PlayerContainer

        local SelectButton = Instance.new("TextButton")
        SelectButton.Name = "SelectButton"
        SelectButton.Size = UDim2.new(1, 0, 1, 0)
        SelectButton.BackgroundTransparency = 1
        SelectButton.BorderSizePixel = 0
        SelectButton.Text = ""
        SelectButton.AutoButtonColor = false
        SelectButton.Parent = PlayerContainer

        SelectButton.MouseButton1Click:Connect(function()
            State.SelectedPlayer = player

            SelectedLabel.Text = "Selected: " .. player.Name
            SelectedLabel.TextColor3 = COLORS.Primary

            for _, container in ipairs(PlayerScrollFrame:GetChildren()) do
                if container:IsA("Frame") then
                    if container.Name == player.Name .. "_Container" then
                        container.BackgroundColor3 = COLORS.Primary
                        container.BackgroundTransparency = 0.78
                    else
                        container.BackgroundColor3 = COLORS.Surface2
                        container.BackgroundTransparency = 0
                    end
                end
            end
        end)

        SelectButton.MouseEnter:Connect(function()
            if State.SelectedPlayer == player then
                TweenService:Create(
                    PlayerContainer,
                    TweenInfo.new(0.15),
                    {
                        BackgroundColor3 = COLORS.Primary,
                        BackgroundTransparency = 0.68
                    }
                ):Play()
            else
                TweenService:Create(
                    PlayerContainer,
                    TweenInfo.new(0.15),
                    {
                        BackgroundColor3 = COLORS.Hover,
                        BackgroundTransparency = 0
                    }
                ):Play()
            end
        end)

        SelectButton.MouseLeave:Connect(function()
            if State.SelectedPlayer == player then
                TweenService:Create(
                    PlayerContainer,
                    TweenInfo.new(0.15),
                    {
                        BackgroundColor3 = COLORS.Primary,
                        BackgroundTransparency = 0.78
                    }
                ):Play()
            else
                TweenService:Create(
                    PlayerContainer,
                    TweenInfo.new(0.15),
                    {
                        BackgroundColor3 = COLORS.Surface2,
                        BackgroundTransparency = 0
                    }
                ):Play()
            end
        end)
    end

    updateCanvas()
end

--==================================================
-- SEARCH
--==================================================

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    State.SearchQuery = SearchBox.Text or ""
    updatePlayerList()
end)

--==================================================
-- COPY BUTTON
--==================================================

CopyButton.MouseButton1Click:Connect(function()
    local player = State.SelectedPlayer

    if not player or not player.Parent then
        notify(
            "SIEXTHER AVATAR",
            "Silakan pilih pemain terlebih dahulu.",
            3
        )
        return
    end

    local success, message = copyAvatar(player)

    if success then
        notify(
            "SIEXTHER AVATAR",
            "Berhasil! " .. tostring(message),
            3
        )
    else
        notify(
            "SIEXTHER AVATAR",
            "Gagal!" .. tostring(message),
            3
        )
    end

    resetStatus(3)
end)

--==================================================
-- RESET BUTTON
--==================================================

ResetButton.MouseButton1Click:Connect(function()
    local success, message = resetAvatar()

    if success then
        notify(
            "SIEXTHER AVATAR",
            "Berhasil! " .. tostring(message),
            3
        )
    else
        notify(
            "RESET AVATAR",
            "Gagal!" .. tostring(message),
            3
        )
    end

    resetStatus(3)
end)

--==================================================
-- TELEPORT BUTTON
--==================================================

TeleportButton.MouseButton1Click:Connect(function()
    local player = State.SelectedPlayer

    if not player or not player.Parent then
        notify(
            "SIEXTHER AVATAR",
            "Silakan pilih pemain terlebih dahulu.",
            3
        )
        return
    end

    local success, message = teleportToPlayer(player)

    if success then
        notify(
            "SIEXTHER TELEPORT",
            "Berhasil! " .. tostring(message),
            3
        )
    else
        notify(
            "SIEXTHER TELEPORT",
            "Gagal! " .. tostring(message),
            3
        )
    end

    resetStatus(3)
end)

--==================================================
-- REFRESH PLAYER
--==================================================

RefreshPlayerButton.MouseButton1Click:Connect(function()
    updatePlayerList()

    notify(
        "SIEXTHER AVATAR",
        "Daftar pemain telah diperbarui.",
        3
    )
end)

--==================================================
-- TOGGLE UI / FLOATING ICON
--==================================================

local function toggleUI()
    if State.Destroyed then
        return
    end

    State.Open = not State.Open
    MainFrame.Visible = State.Open

    if State.Open then
        ToggleButton.Visible = false
        ToggleButton.Text = "🎮"
        ToggleButton.BackgroundColor3 = COLORS.Surface

        updatePlayerList()
    else
        ToggleButton.Visible = true
        ToggleButton.Text = "🎮"
        ToggleButton.BackgroundColor3 = COLORS.Surface
    end
end

ToggleButton.MouseButton1Click:Connect(toggleUI)

ToggleButton.MouseEnter:Connect(function()
    ToggleButton.BackgroundColor3 = COLORS.Hover
end)

ToggleButton.MouseLeave:Connect(function()
    ToggleButton.BackgroundColor3 = COLORS.Surface
end)

--==================================================
-- MINIMIZE
--==================================================

MinimizeButton.MouseButton1Click:Connect(function()
    if State.Destroyed then
        return
    end

    State.Open = false
    MainFrame.Visible = false

    ToggleButton.Visible = true
    ToggleButton.Text = "🎮"
    ToggleButton.BackgroundColor3 = COLORS.Surface

    
end)

--==================================================
-- CLOSE
--==================================================

CloseButton.MouseButton1Click:Connect(function()
    if State.Destroyed then
        return
    end

    State.Destroyed = true
    ScreenGui:Destroy()
end)

CloseButton.MouseEnter:Connect(function()
    CloseButton.BackgroundColor3 = Color3.fromRGB(255, 80, 90)
end)

CloseButton.MouseLeave:Connect(function()
    CloseButton.BackgroundColor3 = COLORS.Danger
end)

--==================================================
-- F1 TOGGLE
--==================================================

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or State.Destroyed then
        return
    end

    if input.KeyCode == Enum.KeyCode.F1 then
        toggleUI()
    end
end)

--==================================================
-- PLAYER EVENTS
--==================================================

Players.PlayerAdded:Connect(function()
    task.wait(0.5)

    if not State.Destroyed then
        updatePlayerList()
    end
end)

Players.PlayerRemoving:Connect(function(player)
    if State.SelectedPlayer == player then
        State.SelectedPlayer = nil
        SelectedLabel.Text = "Selected: None"
        SelectedLabel.TextColor3 = COLORS.Primary
    end

    if not State.Destroyed then
        task.wait(0.1)
        updatePlayerList()
    end
end)

--==================================================
-- CHARACTER RESPAWN
--==================================================

LocalPlayer.CharacterAdded:Connect(function(character)
    task.wait(1)

    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if humanoid then
        Camera.CameraSubject = humanoid
    end
end)

--==================================================
-- ANTI AFK
--==================================================

LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:Button2Down(Vector2.new(0, 0))
        task.wait(0.1)
        VirtualUser:Button2Up(Vector2.new(0, 0))
    end)
end)

--==================================================
-- INITIALIZE
--==================================================

updatePlayerList()

-- ============================================================================
-- SIEXTHER VIPUNIV liquid-glass theme (visual only, appended block)
-- Logic/functions above are untouched; in the original body only
-- Color3.fromRGB literal values were remapped to the VIPUNIV palette.
-- This block only restyles the already-created GUI (transparency, gradients,
-- strokes, shadow, sheen; NO blur). It is pcall-wrapped: a theme error can
-- never break the script. Palette/values copied exactly from VIPUNIV glass:
-- primary 70,130,255 / accent 100,200,255 / bg 43,62,91 / button 219,232,255
-- panelTransparency 0.48 / cardTransparency 0.88. Blur removed per user.
-- File: n-main/i.lua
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
			{ Name = "SiextherAvatar", Mode = "full" },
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
