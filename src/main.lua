-- Private Mobile Hub
-- UI shell only. No gameplay automation or exploit features.
-- Reference library: RayVinzUI (see THIRD_PARTY.md)

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local PLAYER = Players.LocalPlayer
local PLAYER_GUI = PLAYER:WaitForChild("PlayerGui")

-- Customize these values to change the floating launcher.
local FLOAT_ICON = "rbxassetid://0" -- replace with your Roblox image asset ID
local FLOAT_TEXT = "H"
local FLOAT_SIZE = 54
local FLOAT_POSITION = UDim2.new(1, -82, 0.72, 0)

local SOURCE = "https://raw.githubusercontent.com/RayVinz/library/main/RayVinzUI.lua"
local UI = loadstring(game:HttpGet(SOURCE))()
UI:LoadLucide()

local Window = UI:CreateWindow({
    Title = "Private Mobile Hub",
    Author = "Private Project",
    Version = "0.1.0",
    Logo = "layout-dashboard",
    Width = 640,
    Height = 440,
    Resizable = true,
    Search = true,
    Blur = 18,
})

-- Empty navigation groups: add your own authorized project tools later.
local Home = Window:Tab({ Title = "Home", Icon = "house" })
Home:Section({ Title = "Welcome", Icon = "sparkles" })
    :Paragraph({
        Title = "Private Mobile Hub",
        Content = "UI shell installed. Add your own game tools to this panel.",
    })

local Player = Window:Tab({ Title = "Player", Icon = "user-round" })
Player:Section({ Title = "Player", Collapsible = true })

local Movement = Window:Tab({ Title = "Movement", Icon = "move" })
Movement:Section({ Title = "Movement", Collapsible = true })

local Visuals = Window:Tab({ Title = "Visuals", Icon = "eye" })
Visuals:Section({ Title = "Visuals", Collapsible = true })

local Teleport = Window:Tab({ Title = "Teleport", Icon = "map-pin" })
Teleport:Section({ Title = "Locations", Collapsible = true })

local Settings = Window:Tab({ Title = "Settings", Icon = "settings" })
local Appearance = Settings:Section({ Title = "Appearance", Icon = "palette" })

-- Adjust the main panel's background opacity (0 = solid, 1 = transparent).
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

-- A separate draggable mobile launcher. Replace FLOAT_ICON with your own asset ID.
local launcher = Instance.new("ScreenGui")
launcher.Name = "PrivateMobileHubLauncher"
launcher.ResetOnSpawn = false
launcher.IgnoreGuiInset = true
launcher.Parent = PLAYER_GUI

local button = Instance.new("ImageButton")
button.Name = "FloatingLauncher"
button.Size = UDim2.fromOffset(FLOAT_SIZE, FLOAT_SIZE)
button.Position = FLOAT_POSITION
button.AnchorPoint = Vector2.new(0.5, 0.5)
button.BackgroundColor3 = Color3.fromRGB(28, 30, 40)
button.BackgroundTransparency = 0.12
button.AutoButtonColor = true
button.Image = FLOAT_ICON ~= "rbxassetid://0" and FLOAT_ICON or ""
button.Parent = launcher

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = button

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(170, 130, 255)
outline.Transparency = 0.18
outline.Thickness = 1.5
outline.Parent = button

local fallback = Instance.new("TextLabel")
fallback.Name = "FallbackText"
fallback.BackgroundTransparency = 1
fallback.Size = UDim2.fromScale(1, 1)
fallback.Font = Enum.Font.GothamBold
fallback.Text = FLOAT_TEXT
fallback.TextColor3 = Color3.fromRGB(245, 245, 250)
fallback.TextSize = 22
fallback.Visible = button.Image == ""
fallback.Parent = button

button.Activated:Connect(function()
    Window:Toggle()
end)

-- Touch/mouse drag support for the floating launcher.
local dragging = false
local dragStart
local startPosition
button.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = button.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        button.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

Window:Toggle(true)
