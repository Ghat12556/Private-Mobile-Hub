-- Private Mobile Hub v0.2.0
-- Mobile UI utilities and controls for experiences you own or are authorized to manage.
-- External dependency: RayVinzUI. See THIRD_PARTY.md.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- =========================
-- Personal customization
-- =========================
local FLOAT_TEXT = "OPEN HUB"
local FLOAT_SIZE = Vector2.new(126, 44)
local FLOAT_POSITION = UDim2.new(1, -82, 0.72, 0)
local MUSIC_FLOAT_TEXT = "MUSIC"
local DEFAULT_VOLUME = 0.35

local SOURCE = "https://raw.githubusercontent.com/RayVinz/library/main/RayVinzUI.lua"
local UI = loadstring(game:HttpGet(SOURCE))()
UI:LoadLucide()

local Window = UI:CreateWindow({
    Title = "Private Mobile Hub",
    Author = "Private Project",
    Version = "0.4.0",
    Logo = "layout-dashboard",
    Width = 680,
    Height = 500,
    Resizable = true,
    Search = true,
    Blur = 18,
})

-- =========================
-- Navigation
-- =========================
local Home = Window:Tab({ Title = "Home", Icon = "house" })
Home:Section({ Title = "Dashboard", Icon = "layout-dashboard" })
    :Paragraph({
        Title = "Private Mobile Hub",
        Content = "Mobile-first control center. Tools in this project are intended for experiences you own or are authorized to manage.",
    })

local PlayerTab = Window:Tab({ Title = "Player", Icon = "user-round" })
PlayerTab:Section({ Title = "Player information", Collapsible = true })
    :Paragraph({
        Title = "Local player",
        Content = "Player: " .. LocalPlayer.Name .. "  |  UserId: " .. tostring(LocalPlayer.UserId),
    })
PlayerTab:Section({ Title = "Character", Collapsible = true })
    :Button({
        Title = "Refresh character",
        Callback = function()
            if LocalPlayer.Character then
                LocalPlayer.Character:PivotTo(LocalPlayer.Character:GetPivot())
            end
        end,
    })

local Movement = Window:Tab({ Title = "Movement", Icon = "move" })
Movement:Section({ Title = "Movement settings", Collapsible = true })
    :Paragraph({
        Title = "Game-owned controls",
        Content = "Movement abilities should be implemented and permission-checked by your own Roblox experience. This hub does not modify movement in unrelated games.",
    })

local Visuals = Window:Tab({ Title = "Visuals", Icon = "eye" })
Visuals:Section({ Title = "Interface", Collapsible = true })
    :Paragraph({
        Title = "Display",
        Content = "Use Settings to adjust panel transparency and the mobile launcher.",
    })

local Teleport = Window:Tab({ Title = "Teleport", Icon = "map-pin" })
Teleport:Section({ Title = "Saved locations", Collapsible = true })
    :Paragraph({
        Title = "Location slots",
        Content = "Add destination buttons for places in your own experience. Server-side validation is recommended for privileged teleports.",
    })

local Music = Window:Tab({ Title = "Music", Icon = "music-2" })
Music:Section({ Title = "Mobile music player", Icon = "music" })
    :Paragraph({
        Title = "Music controls",
        Content = "Tap the MUSIC capsule to open the player. It accepts Roblox audio asset IDs. NetEase Cloud song IDs and web links are not directly playable by Roblox Sound objects.",
    })

local Settings = Window:Tab({ Title = "Settings", Icon = "settings" })
local Appearance = Settings:Section({ Title = "Appearance", Icon = "palette" })

Appearance:Slider({
    Title = "Panel Transparency",
    Min = 0,
    Max = 0.8,
    Default = 0.24,
    Rounding = 2,
    Callback = function(value)
        pcall(function()
            Window.Window.Main.BackgroundTransparency = value
        end)
    end,
})

-- =========================
-- Shared mobile UI helpers
-- =========================
local oldGui = PlayerGui:FindFirstChild("PrivateMobileHubExtras")
if oldGui then oldGui:Destroy() end

local Extras = Instance.new("ScreenGui")
Extras.Name = "PrivateMobileHubExtras"
Extras.ResetOnSpawn = false
Extras.IgnoreGuiInset = true
Extras.DisplayOrder = 1000
Extras.Parent = PlayerGui

local function makePill(parent, name, text, size, position)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = size
    b.Position = position
    b.BackgroundColor3 = Color3.fromRGB(39, 42, 57)
    b.BackgroundTransparency = 0.06
    b.AutoButtonColor = true
    b.Font = Enum.Font.GothamBold
    b.Text = text
    b.TextColor3 = Color3.fromRGB(248, 248, 255)
    b.TextSize = 13
    b.Parent = parent

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = b

    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(151, 125, 255)
    s.Transparency = 0.22
    s.Thickness = 1
    s.Parent = b
    return b
end

local function makeDraggable(guiObject, dragHandle)
    local dragging = false
    local dragInput, dragStart, startPos
    dragHandle = dragHandle or guiObject

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = guiObject.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            guiObject.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- =========================
-- Capsule launchers
-- =========================
local musicPanel
local hubButton = makePill(
    Extras, "HubCapsule", FLOAT_TEXT,
    UDim2.fromOffset(FLOAT_SIZE.X, FLOAT_SIZE.Y), FLOAT_POSITION
)
hubButton.Activated:Connect(function()
    Window:Toggle()
end)
makeDraggable(hubButton, hubButton)

local musicButton = makePill(
    Extras, "MusicCapsule", MUSIC_FLOAT_TEXT,
    UDim2.fromOffset(82, 38), UDim2.new(1, -60, 0.80, 0)
)
musicButton.Activated:Connect(function()
    musicPanel.Visible = not musicPanel.Visible
end)
makeDraggable(musicButton, musicButton)

-- =========================
-- Compact music player
-- =========================
musicPanel = Instance.new("Frame")
musicPanel.Name = "MusicPanel"
musicPanel.Size = UDim2.fromOffset(300, 210)
musicPanel.Position = UDim2.new(0.5, -150, 0.5, -105)
musicPanel.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
musicPanel.BackgroundTransparency = 0.04
musicPanel.Visible = false
musicPanel.Parent = Extras

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 18)
panelCorner.Parent = musicPanel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(151, 125, 255)
panelStroke.Transparency = 0.18
panelStroke.Thickness = 1.2
panelStroke.Parent = musicPanel

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -24, 0, 34)
header.Position = UDim2.fromOffset(12, 7)
header.BackgroundTransparency = 1
header.Font = Enum.Font.GothamBold
header.Text = "MUSIC PLAYER"
header.TextColor3 = Color3.fromRGB(248, 248, 255)
header.TextSize = 14
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = musicPanel

local musicInput = Instance.new("TextBox")
musicInput.Size = UDim2.new(1, -24, 0, 38)
musicInput.Position = UDim2.fromOffset(12, 48)
musicInput.BackgroundColor3 = Color3.fromRGB(39, 42, 57)
musicInput.TextColor3 = Color3.fromRGB(248, 248, 255)
musicInput.PlaceholderColor3 = Color3.fromRGB(165, 168, 184)
musicInput.PlaceholderText = "Roblox audio ID / rbxassetid://..."
musicInput.Text = ""
musicInput.ClearTextOnFocus = false
musicInput.Font = Enum.Font.Gotham
musicInput.TextSize = 12
musicInput.Parent = musicPanel
Instance.new("UICorner", musicInput).CornerRadius = UDim.new(0, 11)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 34)
status.Position = UDim2.fromOffset(12, 91)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.Text = "Enter a Roblox audio asset ID."
status.TextColor3 = Color3.fromRGB(190, 192, 208)
status.TextSize = 10
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = musicPanel

local sound = Instance.new("Sound")
sound.Name = "PrivateHubMusic"
sound.Volume = DEFAULT_VOLUME
sound.Looped = false
sound.Parent = Extras

local playButton = makePill(musicPanel, "PlayButton", "PLAY", UDim2.fromOffset(84, 36), UDim2.fromOffset(12, 137))
local pauseButton = makePill(musicPanel, "PauseButton", "PAUSE", UDim2.fromOffset(84, 36), UDim2.fromOffset(108, 137))
local stopButton = makePill(musicPanel, "StopButton", "STOP", UDim2.fromOffset(84, 36), UDim2.fromOffset(204, 137))

playButton.Activated:Connect(function()
    local raw = string.gsub(musicInput.Text, "%s+", "")
    local id = string.match(raw, "^rbxassetid://(%d+)$") or string.match(raw, "^(%d+)$")
    if not id then
        if string.find(string.lower(raw), "163.com") or string.find(string.lower(raw), "netease:") then
            status.Text = "NetEase links/song IDs cannot be streamed directly by Roblox Sound. Use an authorized Roblox audio asset ID."
        else
            status.Text = "Invalid format. Enter a numeric Roblox audio asset ID."
        end
        return
    end

    sound:Stop()
    sound.SoundId = "rbxassetid://" .. id
    status.Text = "Loading audio asset..."
    local ok, err = pcall(function()
        sound:Play()
    end)
    if ok then
        status.Text = "Playing if the audio is available to this experience."
    else
        status.Text = "Playback failed: " .. tostring(err)
    end
end)

pauseButton.Activated:Connect(function()
    if sound.IsPlaying then
        sound:Pause()
        status.Text = "Paused."
    elseif sound.TimePosition > 0 then
        sound:Resume()
        status.Text = "Resumed."
    else
        status.Text = "Nothing is playing."
    end
end)

stopButton.Activated:Connect(function()
    sound:Stop()
    status.Text = "Stopped."
end)

makeDraggable(musicPanel, header)

-- Volume buttons (small and touch-friendly).
local volumeDown = makePill(musicPanel, "VolumeDown", "VOL −", UDim2.fromOffset(84, 28), UDim2.fromOffset(12, 178))
local volumeUp = makePill(musicPanel, "VolumeUp", "VOL +", UDim2.fromOffset(84, 28), UDim2.fromOffset(108, 178))
local closeMusic = makePill(musicPanel, "CloseMusic", "CLOSE", UDim2.fromOffset(84, 28), UDim2.fromOffset(204, 178))
volumeDown.TextSize = 10
volumeUp.TextSize = 10
closeMusic.TextSize = 10

volumeDown.Activated:Connect(function()
    sound.Volume = math.max(0, sound.Volume - 0.1)
    status.Text = "Volume: " .. tostring(math.floor(sound.Volume * 100)) .. "%"
end)
volumeUp.Activated:Connect(function()
    sound.Volume = math.min(1, sound.Volume + 0.1)
    status.Text = "Volume: " .. tostring(math.floor(sound.Volume * 100)) .. "%"
end)
closeMusic.Activated:Connect(function()
    musicPanel.Visible = false
end)


-- =========================
-- Quick tools capsule + local HUD
-- Cosmetic/local-only utilities; gameplay authority remains server-side.
-- =========================
local quickPanel = Instance.new("Frame")
quickPanel.Name = "QuickToolsPanel"
quickPanel.Size = UDim2.fromOffset(286, 248)
quickPanel.Position = UDim2.new(0.5, -143, 0.5, -124)
quickPanel.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
quickPanel.BackgroundTransparency = 0.04
quickPanel.Visible = false
quickPanel.Parent = Extras
Instance.new("UICorner", quickPanel).CornerRadius = UDim.new(0, 18)
local quickStroke = Instance.new("UIStroke", quickPanel)
quickStroke.Color = Color3.fromRGB(151, 125, 255)
quickStroke.Transparency = 0.18
quickStroke.Thickness = 1.2

local quickHeader = Instance.new("TextLabel")
quickHeader.Size = UDim2.new(1, -24, 0, 32)
quickHeader.Position = UDim2.fromOffset(12, 7)
quickHeader.BackgroundTransparency = 1
quickHeader.Font = Enum.Font.GothamBold
quickHeader.Text = "QUICK TOOLS"
quickHeader.TextColor3 = Color3.fromRGB(248, 248, 255)
quickHeader.TextSize = 14
quickHeader.TextXAlignment = Enum.TextXAlignment.Left
quickHeader.Parent = quickPanel

local quickInfo = Instance.new("TextLabel")
quickInfo.Size = UDim2.new(1, -24, 0, 48)
quickInfo.Position = UDim2.fromOffset(12, 42)
quickInfo.BackgroundTransparency = 1
quickInfo.Font = Enum.Font.Gotham
quickInfo.Text = "Character data loading..."
quickInfo.TextColor3 = Color3.fromRGB(190, 192, 208)
quickInfo.TextSize = 11
quickInfo.TextWrapped = true
quickInfo.TextXAlignment = Enum.TextXAlignment.Left
quickInfo.Parent = quickPanel

local function setCameraFov(value)
    local camera = workspace.CurrentCamera
    if camera then camera.FieldOfView = value end
end

local fov70 = makePill(quickPanel, "FOV70", "FOV 70", UDim2.fromOffset(78, 34), UDim2.fromOffset(12, 98))
local fov85 = makePill(quickPanel, "FOV85", "FOV 85", UDim2.fromOffset(78, 34), UDim2.fromOffset(104, 98))
local fov100 = makePill(quickPanel, "FOV100", "FOV 100", UDim2.fromOffset(78, 34), UDim2.fromOffset(196, 98))
fov70.Activated:Connect(function() setCameraFov(70) end)
fov85.Activated:Connect(function() setCameraFov(85) end)
fov100.Activated:Connect(function() setCameraFov(100) end)

local resetFov = makePill(quickPanel, "ResetFOV", "RESET CAMERA", UDim2.fromOffset(124, 34), UDim2.fromOffset(12, 144))
resetFov.Activated:Connect(function() setCameraFov(70) end)

local brightEnabled = false
local colorEffect = Instance.new("ColorCorrectionEffect")
colorEffect.Name = "PrivateHubLocalColor"
colorEffect.Brightness = 0.08
colorEffect.Contrast = 0.04
colorEffect.Saturation = 0.05
colorEffect.Enabled = false
colorEffect.Parent = game:GetService("Lighting")

local brightButton = makePill(quickPanel, "LocalVisual", "SOFT LIGHT: OFF", UDim2.fromOffset(124, 34), UDim2.fromOffset(150, 144))
brightButton.Activated:Connect(function()
    brightEnabled = not brightEnabled
    colorEffect.Enabled = brightEnabled
    brightButton.Text = brightEnabled and "SOFT LIGHT: ON" or "SOFT LIGHT: OFF"
end)

local closeQuick = makePill(quickPanel, "CloseQuick", "CLOSE", UDim2.fromOffset(262, 32), UDim2.fromOffset(12, 194))
closeQuick.TextSize = 11
closeQuick.Activated:Connect(function() quickPanel.Visible = false end)
makeDraggable(quickPanel, quickHeader)

local quickButton = makePill(
    Extras, "QuickCapsule", "TOOLS",
    UDim2.fromOffset(76, 38), UDim2.new(1, -60, 0.88, 0)
)
quickButton.Activated:Connect(function()
    quickPanel.Visible = not quickPanel.Visible
end)
makeDraggable(quickButton, quickButton)

local function refreshQuickInfo()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if humanoid and root then
        local p = root.Position
        quickInfo.Text = string.format(
            "HP: %d/%d  |  State: %s\nXYZ: %.0f, %.0f, %.0f",
            math.floor(humanoid.Health), math.floor(humanoid.MaxHealth),
            tostring(humanoid:GetState()):gsub("Enum.HumanoidStateType%.", ""),
            p.X, p.Y, p.Z
        )
    else
        quickInfo.Text = "Character not spawned."
    end
end

task.spawn(function()
    while Extras.Parent do
        refreshQuickInfo()
        task.wait(0.5)
    end
end)

-- Remove the local-only visual effect cleanly when this UI is destroyed.
Extras.Destroying:Connect(function()
    colorEffect:Destroy()
end)



-- =========================
-- Server + account information capsule
-- AccountAge is supplied by Roblox in whole days; creation date is an estimate.
-- =========================
local infoPanel = Instance.new("Frame")
infoPanel.Name = "ServerAccountInfo"
infoPanel.Size = UDim2.fromOffset(316, 292)
infoPanel.Position = UDim2.new(0.5, -158, 0.5, -146)
infoPanel.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
infoPanel.BackgroundTransparency = 0.035
infoPanel.Visible = false
infoPanel.Parent = Extras
Instance.new("UICorner", infoPanel).CornerRadius = UDim.new(0, 18)
local infoStroke = Instance.new("UIStroke", infoPanel)
infoStroke.Color = Color3.fromRGB(151, 125, 255)
infoStroke.Transparency = 0.18
infoStroke.Thickness = 1.2

local infoHeader = Instance.new("TextLabel")
infoHeader.Size = UDim2.new(1, -24, 0, 32)
infoHeader.Position = UDim2.fromOffset(12, 7)
infoHeader.BackgroundTransparency = 1
infoHeader.Font = Enum.Font.GothamBold
infoHeader.Text = "SERVER & ACCOUNT"
infoHeader.TextColor3 = Color3.fromRGB(248, 248, 255)
infoHeader.TextSize = 14
infoHeader.TextXAlignment = Enum.TextXAlignment.Left
infoHeader.Parent = infoPanel

local infoText = Instance.new("TextLabel")
infoText.Size = UDim2.new(1, -24, 1, -88)
infoText.Position = UDim2.fromOffset(12, 42)
infoText.BackgroundTransparency = 1
infoText.Font = Enum.Font.Gotham
infoText.Text = "Loading..."
infoText.TextColor3 = Color3.fromRGB(220, 222, 235)
infoText.TextSize = 11
infoText.TextWrapped = true
infoText.TextYAlignment = Enum.TextYAlignment.Top
infoText.TextXAlignment = Enum.TextXAlignment.Left
infoText.Parent = infoPanel

local function getPingText()
    local ok, value = pcall(function()
        local stats = game:GetService("Stats")
        local item = stats.Network.ServerStatsItem["Data Ping"]
        return item:GetValueString()
    end)
    return ok and tostring(value) or "Unavailable"
end

local function refreshServerInfo()
    local ageDays = LocalPlayer.AccountAge
    local estimatedCreated = os.date("!%Y-%m-%d", os.time() - ageDays * 86400)
    local placeName = "Unknown experience"
    pcall(function()
        placeName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
    end)

    infoText.Text = string.format(
        "PLAYER\nName: %s (@%s)\nDisplay: %s\nUser ID: %d\nAccount age: %d days\nEstimated created: %s\nMembership: %s\n\nSERVER\nExperience: %s\nPlace ID: %d\nServer Job ID: %s\nPlayers: %d / %d\nPing: %s",
        LocalPlayer.DisplayName, LocalPlayer.Name, LocalPlayer.DisplayName,
        LocalPlayer.UserId, ageDays, estimatedCreated,
        tostring(LocalPlayer.MembershipType):gsub("Enum.MembershipType%.", ""),
        placeName, game.PlaceId, game.JobId ~= "" and game.JobId or "Studio session",
        #Players:GetPlayers(), Players.MaxPlayers, getPingText()
    )
end

local infoRefresh = makePill(infoPanel, "RefreshServerInfo", "REFRESH", UDim2.fromOffset(140, 32), UDim2.new(0, 12, 1, -40))
local infoClose = makePill(infoPanel, "CloseServerInfo", "CLOSE", UDim2.fromOffset(140, 32), UDim2.new(1, -152, 1, -40))
infoRefresh.TextSize = 11
infoClose.TextSize = 11
infoRefresh.Activated:Connect(refreshServerInfo)
infoClose.Activated:Connect(function() infoPanel.Visible = false end)
makeDraggable(infoPanel, infoHeader)

local infoButton = makePill(
    Extras, "InfoCapsule", "INFO",
    UDim2.fromOffset(70, 38), UDim2.new(1, -60, 0.64, 0)
)
infoButton.Activated:Connect(function()
    refreshServerInfo()
    infoPanel.Visible = not infoPanel.Visible
end)
makeDraggable(infoButton, infoButton)

Players.PlayerAdded:Connect(function()
    if infoPanel.Visible then refreshServerInfo() end
end)
Players.PlayerRemoving:Connect(function()
    if infoPanel.Visible then task.defer(refreshServerInfo) end
end)

-- =========================
-- Player directory: visible players in this current server only
-- =========================
local directoryPanel = Instance.new("Frame")
directoryPanel.Name = "PlayerDirectory"
directoryPanel.Size = UDim2.fromOffset(316, 300)
directoryPanel.Position = UDim2.new(0.5, -158, 0.5, -150)
directoryPanel.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
directoryPanel.BackgroundTransparency = 0.035
directoryPanel.Visible = false
directoryPanel.Parent = Extras
Instance.new("UICorner", directoryPanel).CornerRadius = UDim.new(0, 18)
local directoryStroke = Instance.new("UIStroke", directoryPanel)
directoryStroke.Color = Color3.fromRGB(151, 125, 255)
directoryStroke.Transparency = 0.18

local directoryHeader = Instance.new("TextLabel")
directoryHeader.Size = UDim2.new(1, -24, 0, 32)
directoryHeader.Position = UDim2.fromOffset(12, 7)
directoryHeader.BackgroundTransparency = 1
directoryHeader.Font = Enum.Font.GothamBold
directoryHeader.Text = "CURRENT SERVER PLAYERS"
directoryHeader.TextColor3 = Color3.fromRGB(248, 248, 255)
directoryHeader.TextSize = 13
directoryHeader.TextXAlignment = Enum.TextXAlignment.Left
directoryHeader.Parent = directoryPanel

local directoryText = Instance.new("TextLabel")
directoryText.Size = UDim2.new(1, -24, 1, -88)
directoryText.Position = UDim2.fromOffset(12, 42)
directoryText.BackgroundTransparency = 1
directoryText.Font = Enum.Font.Gotham
directoryText.Text = ""
directoryText.TextColor3 = Color3.fromRGB(220, 222, 235)
directoryText.TextSize = 11
directoryText.TextWrapped = true
directoryText.TextYAlignment = Enum.TextYAlignment.Top
directoryText.TextXAlignment = Enum.TextXAlignment.Left
directoryText.Parent = directoryPanel

local function refreshDirectory()
    local lines = { "Players in server: " .. tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers) }
    for _, player in ipairs(Players:GetPlayers()) do
        table.insert(lines, string.format(
            "%s (@%s)  |  ID: %d  |  %d days",
            player.DisplayName, player.Name, player.UserId, player.AccountAge
        ))
    end
    directoryText.Text = table.concat(lines, "\n")
end

local directoryRefresh = makePill(directoryPanel, "RefreshDirectory", "REFRESH", UDim2.fromOffset(140, 32), UDim2.new(0, 12, 1, -40))
local directoryClose = makePill(directoryPanel, "CloseDirectory", "CLOSE", UDim2.fromOffset(140, 32), UDim2.new(1, -152, 1, -40))
directoryRefresh.TextSize = 11
directoryClose.TextSize = 11
directoryRefresh.Activated:Connect(refreshDirectory)
directoryClose.Activated:Connect(function() directoryPanel.Visible = false end)
makeDraggable(directoryPanel, directoryHeader)

local directoryButton = makePill(
    Extras, "PlayersCapsule", "PLAYERS",
    UDim2.fromOffset(86, 38), UDim2.new(1, -60, 0.56, 0)
)
directoryButton.Activated:Connect(function()
    refreshDirectory()
    directoryPanel.Visible = not directoryPanel.Visible
end)
makeDraggable(directoryButton, directoryButton)

-- =========================
-- Character settings (client-side preview/settings; server may enforce its own values)
-- =========================
local characterPanel = Instance.new("Frame")
characterPanel.Name = "CharacterSettings"
characterPanel.Size = UDim2.fromOffset(300, 250)
characterPanel.Position = UDim2.new(0.5, -150, 0.5, -125)
characterPanel.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
characterPanel.BackgroundTransparency = 0.035
characterPanel.Visible = false
characterPanel.Parent = Extras
Instance.new("UICorner", characterPanel).CornerRadius = UDim.new(0, 18)
local characterStroke = Instance.new("UIStroke", characterPanel)
characterStroke.Color = Color3.fromRGB(151, 125, 255)
characterStroke.Transparency = 0.18

local characterHeader = Instance.new("TextLabel")
characterHeader.Size = UDim2.new(1, -24, 0, 32)
characterHeader.Position = UDim2.fromOffset(12, 7)
characterHeader.BackgroundTransparency = 1
characterHeader.Font = Enum.Font.GothamBold
characterHeader.Text = "CHARACTER SETTINGS"
characterHeader.TextColor3 = Color3.fromRGB(248, 248, 255)
characterHeader.TextSize = 13
characterHeader.TextXAlignment = Enum.TextXAlignment.Left
characterHeader.Parent = characterPanel

local function makeValueBox(name, placeholder, y)
    local box = Instance.new("TextBox")
    box.Name = name
    box.Size = UDim2.new(1, -24, 0, 34)
    box.Position = UDim2.fromOffset(12, y)
    box.BackgroundColor3 = Color3.fromRGB(39, 42, 57)
    box.TextColor3 = Color3.fromRGB(248, 248, 255)
    box.PlaceholderColor3 = Color3.fromRGB(165, 168, 184)
    box.PlaceholderText = placeholder
    box.Text = ""
    box.ClearTextOnFocus = false
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.Parent = characterPanel
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)
    return box
end

local speedInput = makeValueBox("WalkSpeedInput", "WalkSpeed (default 16)", 48)
local jumpInput = makeValueBox("JumpPowerInput", "JumpPower (default 50)", 90)
local applyCharacter = makePill(characterPanel, "ApplyCharacter", "APPLY", UDim2.fromOffset(132, 34), UDim2.fromOffset(12, 138))
local resetCharacter = makePill(characterPanel, "ResetCharacter", "RESET", UDim2.fromOffset(132, 34), UDim2.fromOffset(156, 138))
local autorotateButton = makePill(characterPanel, "AutoRotate", "AUTO ROTATE: ON", UDim2.fromOffset(276, 32), UDim2.fromOffset(12, 184))
applyCharacter.TextSize = 11
resetCharacter.TextSize = 11
autorotateButton.TextSize = 11

local function getHumanoid()
    local character = LocalPlayer.Character
    return character and character:FindFirstChildOfClass("Humanoid")
end

applyCharacter.Activated:Connect(function()
    local humanoid = getHumanoid()
    if not humanoid then return end
    local speed = tonumber(speedInput.Text)
    local jump = tonumber(jumpInput.Text)
    if speed then humanoid.WalkSpeed = math.clamp(speed, 0, 100) end
    if jump then
        humanoid.UseJumpPower = true
        humanoid.JumpPower = math.clamp(jump, 0, 150)
    end
end)

resetCharacter.Activated:Connect(function()
    local humanoid = getHumanoid()
    if not humanoid then return end
    humanoid.WalkSpeed = 16
    humanoid.UseJumpPower = true
    humanoid.JumpPower = 50
    humanoid.AutoRotate = true
    speedInput.Text = ""
    jumpInput.Text = ""
    autorotateButton.Text = "AUTO ROTATE: ON"
end)

local autoRotateEnabled = true
autorotateButton.Activated:Connect(function()
    local humanoid = getHumanoid()
    autoRotateEnabled = not autoRotateEnabled
    if humanoid then humanoid.AutoRotate = autoRotateEnabled end
    autorotateButton.Text = autoRotateEnabled and "AUTO ROTATE: ON" or "AUTO ROTATE: OFF"
end)

local characterClose = makePill(characterPanel, "CloseCharacter", "CLOSE", UDim2.fromOffset(276, 28), UDim2.fromOffset(12, 218))
characterClose.TextSize = 10
characterClose.Activated:Connect(function() characterPanel.Visible = false end)
makeDraggable(characterPanel, characterHeader)

local characterButton = makePill(
    Extras, "CharacterCapsule", "CHAR",
    UDim2.fromOffset(70, 38), UDim2.new(1, -60, 0.48, 0)
)
characterButton.Activated:Connect(function()
    characterPanel.Visible = not characterPanel.Visible
end)
makeDraggable(characterButton, characterButton)

-- =========================
-- Additional local visual controls
-- =========================
local visualsPanel = Instance.new("Frame")
visualsPanel.Name = "VisualSettings"
visualsPanel.Size = UDim2.fromOffset(300, 206)
visualsPanel.Position = UDim2.new(0.5, -150, 0.5, -103)
visualsPanel.BackgroundColor3 = Color3.fromRGB(22, 24, 34)
visualsPanel.BackgroundTransparency = 0.035
visualsPanel.Visible = false
visualsPanel.Parent = Extras
Instance.new("UICorner", visualsPanel).CornerRadius = UDim.new(0, 18)
local visualsStroke = Instance.new("UIStroke", visualsPanel)
visualsStroke.Color = Color3.fromRGB(151, 125, 255)
visualsStroke.Transparency = 0.18

local visualsHeader = Instance.new("TextLabel")
visualsHeader.Size = UDim2.new(1, -24, 0, 32)
visualsHeader.Position = UDim2.fromOffset(12, 7)
visualsHeader.BackgroundTransparency = 1
visualsHeader.Font = Enum.Font.GothamBold
visualsHeader.Text = "VISUAL SETTINGS"
visualsHeader.TextColor3 = Color3.fromRGB(248, 248, 255)
visualsHeader.TextSize = 13
visualsHeader.TextXAlignment = Enum.TextXAlignment.Left
visualsHeader.Parent = visualsPanel

local Lighting = game:GetService("Lighting")
local savedLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
}
local fullbright = false
local noFog = false
local nightMode = false

local fullbrightButton = makePill(visualsPanel, "Fullbright", "FULLBRIGHT: OFF", UDim2.fromOffset(276, 34), UDim2.fromOffset(12, 48))
local fogButton = makePill(visualsPanel, "NoFog", "FOG: ON", UDim2.fromOffset(132, 34), UDim2.fromOffset(12, 94))
local nightButton = makePill(visualsPanel, "NightMode", "NIGHT: OFF", UDim2.fromOffset(132, 34), UDim2.fromOffset(156, 94))
local visualsClose = makePill(visualsPanel, "CloseVisuals", "CLOSE", UDim2.fromOffset(276, 30), UDim2.fromOffset(12, 158))
fullbrightButton.TextSize = 11
fogButton.TextSize = 11
nightButton.TextSize = 11
visualsClose.TextSize = 10

fullbrightButton.Activated:Connect(function()
    fullbright = not fullbright
    Lighting.Brightness = fullbright and 3 or savedLighting.Brightness
    fullbrightButton.Text = fullbright and "FULLBRIGHT: ON" or "FULLBRIGHT: OFF"
end)

fogButton.Activated:Connect(function()
    noFog = not noFog
    Lighting.FogEnd = noFog and 100000 or savedLighting.FogEnd
    fogButton.Text = noFog and "FOG: OFF" or "FOG: ON"
end)

nightButton.Activated:Connect(function()
    nightMode = not nightMode
    Lighting.ClockTime = nightMode and 0 or savedLighting.ClockTime
    nightButton.Text = nightMode and "NIGHT: ON" or "NIGHT: OFF"
end)

visualsClose.Activated:Connect(function() visualsPanel.Visible = false end)
makeDraggable(visualsPanel, visualsHeader)

local visualsButton = makePill(
    Extras, "VisualCapsule", "VISUAL",
    UDim2.fromOffset(82, 38), UDim2.new(1, -60, 0.40, 0)
)
visualsButton.Activated:Connect(function()
    visualsPanel.Visible = not visualsPanel.Visible
end)
makeDraggable(visualsButton, visualsButton)

-- Restore local lighting tweaks when the UI is destroyed.
Extras.Destroying:Connect(function()
    Lighting.Brightness = savedLighting.Brightness
    Lighting.ClockTime = savedLighting.ClockTime
    Lighting.FogEnd = savedLighting.FogEnd
end)


Window:Toggle(true)
