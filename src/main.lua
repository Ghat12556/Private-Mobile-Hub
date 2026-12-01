-- Private Mobile Hub v1.0.0
-- 简洁中文移动端工具面板：本地信息、界面、音频与视觉设置
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("PrivateMobileHub")
if old then old:Destroy() end

local Theme = {
    bg = Color3.fromRGB(17, 20, 31),
    panel = Color3.fromRGB(25, 29, 43),
    card = Color3.fromRGB(37, 43, 61),
    accent = Color3.fromRGB(137, 112, 255),
    text = Color3.fromRGB(246, 247, 255),
    muted = Color3.fromRGB(168, 174, 194)
}
local gui = Instance.new("ScreenGui")
gui.Name = "PrivateMobileHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = PlayerGui

local function round(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = obj
end
local function outline(obj)
    local s = Instance.new("UIStroke")
    s.Color = Theme.accent
    s.Transparency = 0.55
    s.Thickness = 1
    s.Parent = obj
end
local function text(parent, value, size, color, bold)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Text = value
    t.TextColor3 = color or Theme.text
    t.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    t.TextSize = size or 13
    t.TextWrapped = true
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = parent
    return t
end
local function makeButton(parent, value, height)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, height or 40)
    b.BackgroundColor3 = Theme.card
    b.Text = value
    b.TextColor3 = Theme.text
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 13
    b.AutoButtonColor = true
    b.Parent = parent
    round(b, 10)
    return b
end
local function makeInput(parent, hint)
    local b = Instance.new("TextBox")
    b.Size = UDim2.new(1, 0, 0, 40)
    b.BackgroundColor3 = Theme.card
    b.Text = ""
    b.PlaceholderText = hint
    b.PlaceholderColor3 = Theme.muted
    b.TextColor3 = Theme.text
    b.Font = Enum.Font.Gotham
    b.TextSize = 13
    b.ClearTextOnFocus = false
    b.Parent = parent
    round(b, 10)
    return b
end
local function makePage(parent)
    local p = Instance.new("ScrollingFrame")
    p.Size = UDim2.new(1, 0, 1, 0)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = 3
    p.ScrollBarImageColor3 = Theme.accent
    p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.CanvasSize = UDim2.new()
    p.Visible = false
    p.Parent = parent
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, 9)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = p
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingBottom = UDim.new(0, 12)
    pad.PaddingLeft = UDim.new(0, 2)
    pad.PaddingRight = UDim.new(0, 5)
    pad.Parent = p
    return p
end
local function heading(parent, title, desc)
    local h = Instance.new("Frame")
    h.Size = UDim2.new(1, 0, 0, 53)
    h.BackgroundTransparency = 1
    h.Parent = parent
    local a = text(h, title, 15, Theme.text, true)
    a.Size = UDim2.new(1, 0, 0, 24)
    local d = text(h, desc or "", 11, Theme.muted, false)
    d.Position = UDim2.fromOffset(0, 26)
    d.Size = UDim2.new(1, 0, 0, 24)
    return h
end
local function getHumanoid()
    local ch = LocalPlayer.Character
    return ch and ch:FindFirstChildOfClass("Humanoid")
end

-- 单一悬浮入口
local launcher = Instance.new("TextButton")
launcher.Name = "悬浮入口"
launcher.Size = UDim2.fromOffset(52, 52)
launcher.Position = UDim2.new(1, -66, 0.72, 0)
launcher.BackgroundColor3 = Theme.accent
launcher.Text = "PH"
launcher.TextColor3 = Theme.text
launcher.Font = Enum.Font.GothamBold
launcher.TextSize = 17
launcher.Parent = gui
round(launcher, 17)
outline(launcher)

local window = Instance.new("Frame")
window.Name = "主面板"
window.Size = UDim2.fromOffset(360, 470)
window.Position = UDim2.new(0.5, -180, 0.5, -235)
window.BackgroundColor3 = Theme.bg
window.Parent = gui
round(window, 17)
outline(window)

local uiScale = Instance.new("UIScale")
uiScale.Parent = window
local function resize()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local v = camera.ViewportSize
    uiScale.Scale = math.clamp(math.min((v.X - 18) / 360, (v.Y - 24) / 470), 0.58, 1)
end
resize()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
end

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 54)
top.BackgroundColor3 = Theme.panel
top.Parent = window
round(top, 17)
local title = text(top, "私享移动工具箱", 16, Theme.text, true)
title.Position = UDim2.fromOffset(15, 0)
title.Size = UDim2.new(1, -105, 1, 0)
local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(34, 32)
close.Position = UDim2.new(1, -44, 0, 11)
close.BackgroundColor3 = Theme.card
close.Text = "×"
close.TextColor3 = Theme.text
close.TextSize = 22
close.Font = Enum.Font.Gotham
close.Parent = top
round(close, 9)

local nav = Instance.new("Frame")
nav.Position = UDim2.fromOffset(10, 62)
nav.Size = UDim2.new(1, -20, 0, 38)
nav.BackgroundTransparency = 1
nav.Parent = window
local navLayout = Instance.new("UIListLayout")
navLayout.FillDirection = Enum.FillDirection.Horizontal
navLayout.Padding = UDim.new(0, 5)
navLayout.SortOrder = Enum.SortOrder.LayoutOrder
navLayout.Parent = nav

local contentFrame = Instance.new("Frame")
contentFrame.Position = UDim2.fromOffset(12, 110)
contentFrame.Size = UDim2.new(1, -24, 1, -122)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = window

local pages = {}
local navButtons = {}
local current = "首页"
local pageNames = {"首页", "角色", "玩家", "画面", "音乐", "设置"}
for _, name in ipairs(pageNames) do
    local p = makePage(contentFrame)
    pages[name] = p
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1 / #pageNames, -5, 1, 0)
    b.BackgroundColor3 = Theme.card
    b.Text = name
    b.TextColor3 = Theme.muted
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 11
    b.Parent = nav
    round(b, 8)
    navButtons[name] = b
    b.Activated:Connect(function()
        current = name
        for n, pg in pairs(pages) do
            pg.Visible = n == name
            navButtons[n].BackgroundColor3 = n == name and Theme.accent or Theme.card
            navButtons[n].TextColor3 = n == name and Theme.text or Theme.muted
        end
    end)
end

-- 首页
local home = pages["首页"]
heading(home, "欢迎使用", "界面已整理为单窗口布局，所有功能集中在下方分类。")
local welcome = text(home, "玩家：" .. LocalPlayer.DisplayName .. "  (@" .. LocalPlayer.Name .. ")", 13, Theme.text, true)
welcome.Size = UDim2.new(1, 0, 0, 30)
local status = text(home, "工具状态：正常\n悬浮按钮：点击打开或收起面板\n提示：部分游戏属性由游戏服务器控制。", 12, Theme.muted, false)
status.Size = UDim2.new(1, 0, 0, 68)
local homeRefresh = makeButton(home, "刷新角色信息")
homeRefresh.Activated:Connect(function()
    local h = getHumanoid()
    welcome.Text = "玩家：" .. LocalPlayer.DisplayName .. "  (@" .. LocalPlayer.Name .. ")"
    status.Text = h and ("生命值：" .. math.floor(h.Health) .. "/" .. math.floor(h.MaxHealth) .. "\n移动速度：" .. math.floor(h.WalkSpeed) .. "\n账号年龄：" .. LocalPlayer.AccountAge .. " 天") or "角色尚未生成"
end)
local homeHint = text(home, "功能分类：角色设置、当前玩家、画面效果、音乐播放器与界面设置。", 11, Theme.muted, false)
homeHint.Size = UDim2.new(1, 0, 0, 42)

-- 角色
local role = pages["角色"]
heading(role, "角色设置", "仅尝试调整本地角色属性；游戏服务器可能覆盖这些数值。")
local speedBox = makeInput(role, "移动速度，例如 16")
local jumpBox = makeInput(role, "跳跃数值，例如 50")
local applyRole = makeButton(role, "应用角色设置")
local resetRole = makeButton(role, "恢复默认角色设置")
local rotate = makeButton(role, "自动转向：开启")
local roleStatus = text(role, "输入数值后点击应用。", 11, Theme.muted)
roleStatus.Size = UDim2.new(1, 0, 0, 28)
local rotateOn = true
applyRole.Activated:Connect(function()
    local h = getHumanoid()
    if not h then roleStatus.Text = "角色尚未生成"; return end
    local speed = tonumber(speedBox.Text)
    local jump = tonumber(jumpBox.Text)
    if speed then h.WalkSpeed = math.clamp(speed, 0, 100) end
    if jump then h.UseJumpPower = true; h.JumpPower = math.clamp(jump, 0, 150) end
    roleStatus.Text = "已尝试应用。若数值被重置，说明游戏服务器进行了限制。"
end)
resetRole.Activated:Connect(function()
    local h = getHumanoid()
    if h then h.WalkSpeed = 16; h.UseJumpPower = true; h.JumpPower = 50; h.AutoRotate = true end
    speedBox.Text = ""; jumpBox.Text = ""; rotateOn = true
    rotate.Text = "自动转向：开启"
    roleStatus.Text = "已恢复默认数值。"
end)
rotate.Activated:Connect(function()
    rotateOn = not rotateOn
    local h = getHumanoid()
    if h then h.AutoRotate = rotateOn end
    rotate.Text = rotateOn and "自动转向：开启" or "自动转向：关闭"
end)

-- 玩家列表
local playerPage = pages["玩家"]
heading(playerPage, "当前服务器玩家", "仅显示与你处于同一服务器的玩家。")
local playerCount = text(playerPage, "正在读取玩家列表…", 12, Theme.muted)
playerCount.Size = UDim2.new(1, 0, 0, 28)
local playerList = text(playerPage, "", 12, Theme.text)
playerList.Size = UDim2.new(1, 0, 0, 220)
playerList.TextYAlignment = Enum.TextYAlignment.Top
local refreshPlayers = makeButton(playerPage, "刷新玩家列表")
local function updatePlayers()
    local all = Players:GetPlayers()
    playerCount.Text = "在线人数：" .. #all .. " / " .. Players.MaxPlayers
    local lines = {}
    for _, p in ipairs(all) do
        table.insert(lines, p.DisplayName .. "  (@" .. p.Name .. ")")
    end
    playerList.Text = table.concat(lines, "\n")
end
refreshPlayers.Activated:Connect(updatePlayers)
Players.PlayerAdded:Connect(updatePlayers)
Players.PlayerRemoving:Connect(updatePlayers)
updatePlayers()

-- 画面
local visuals = pages["画面"]
heading(visuals, "画面效果", "这些选项只影响本地客户端显示。")
local original = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd}
local brightOn, fogOff, nightOn = false, false, false
local bright = makeButton(visuals, "高亮画面：关闭")
local fog = makeButton(visuals, "远景雾效：默认")
local night = makeButton(visuals, "夜间模式：关闭")
local fovLabel = text(visuals, "镜头视野：70°", 12, Theme.muted)
fovLabel.Size = UDim2.new(1, 0, 0, 24)
local fovDown = makeButton(visuals, "缩小视野")
local fovUp = makeButton(visuals, "扩大视野")
local restoreVisual = makeButton(visuals, "恢复画面默认值")
local function setFov(v)
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = math.clamp(v, 50, 100); fovLabel.Text = "镜头视野：" .. math.floor(cam.FieldOfView) .. "°" end
end
bright.Activated:Connect(function()
    brightOn = not brightOn
    Lighting.Brightness = brightOn and 3 or original.Brightness
    bright.Text = brightOn and "高亮画面：开启" or "高亮画面：关闭"
end)
fog.Activated:Connect(function()
    fogOff = not fogOff
    Lighting.FogEnd = fogOff and 100000 or original.FogEnd
    fog.Text = fogOff and "远景雾效：关闭" or "远景雾效：默认"
end)
night.Activated:Connect(function()
    nightOn = not nightOn
    Lighting.ClockTime = nightOn and 0 or original.ClockTime
    night.Text = nightOn and "夜间模式：开启" or "夜间模式：关闭"
end)
fovDown.Activated:Connect(function()
    local cam = workspace.CurrentCamera
    if cam then setFov(cam.FieldOfView - 5) end
end)
fovUp.Activated:Connect(function()
    local cam = workspace.CurrentCamera
    if cam then setFov(cam.FieldOfView + 5) end
end)
restoreVisual.Activated:Connect(function()
    brightOn, fogOff, nightOn = false, false, false
    Lighting.Brightness = original.Brightness
    Lighting.FogEnd = original.FogEnd
    Lighting.ClockTime = original.ClockTime
    setFov(70)
    bright.Text = "高亮画面：关闭"
    fog.Text = "远景雾效：默认"
    night.Text = "夜间模式：关闭"
end)

-- 音乐
local music = pages["音乐"]
heading(music, "音乐播放器", "输入有权限使用的 Roblox 音频资源 ID。")
local audioBox = makeInput(music, "音频 ID，例如 123456789")
local audioStatus = text(music, "尚未播放音频。音频权限由 Roblox 资源所有者设置。", 11, Theme.muted)
audioStatus.Size = UDim2.new(1, 0, 0, 40)
local sound = Instance.new("Sound")
sound.Name = "私享工具箱音乐"
sound.Volume = 0.35
sound.Parent = gui
local play = makeButton(music, "播放")
local pause = makeButton(music, "暂停 / 继续")
local stop = makeButton(music, "停止")
local volumeDown = makeButton(music, "音量降低")
local volumeUp = makeButton(music, "音量提高")
play.Activated:Connect(function()
    local raw = string.gsub(audioBox.Text, "%s+", "")
    local id = string.match(raw, "^rbxassetid://(%d+)$") or string.match(raw, "^(%d+)$")
    if not id then audioStatus.Text = "格式错误：请输入数字音频 ID"; return end
    sound:Stop()
    sound.SoundId = "rbxassetid://" .. id
    local ok, err = pcall(function() sound:Play() end)
    audioStatus.Text = ok and "已发送播放请求；若无声音，请检查音频权限。" or ("播放失败：" .. tostring(err))
end)
pause.Activated:Connect(function()
    if sound.IsPlaying then sound:Pause(); audioStatus.Text = "已暂停。"
    elseif sound.TimePosition > 0 then sound:Resume(); audioStatus.Text = "继续播放。"
    else audioStatus.Text = "当前没有可继续的音频。" end
end)
stop.Activated:Connect(function() sound:Stop(); audioStatus.Text = "已停止。" end)
volumeDown.Activated:Connect(function() sound.Volume = math.max(0, sound.Volume - 0.1); audioStatus.Text = "当前音量：" .. math.floor(sound.Volume * 100) .. "%" end)
volumeUp.Activated:Connect(function() sound.Volume = math.min(1, sound.Volume + 0.1); audioStatus.Text = "当前音量：" .. math.floor(sound.Volume * 100) .. "%" end)

-- 设置
local settings = pages["设置"]
heading(settings, "界面设置", "统一管理窗口显示，不再把多个按钮散落在屏幕边缘。")
local hideWindow = makeButton(settings, "收起主窗口")
local resetAll = makeButton(settings, "恢复画面与角色默认值")
local about = text(settings, "版本：1.0.0\n布局：单窗口 / 中文分类 / 手机自适应\n说明：工具仅提供本地客户端功能；游戏服务器拥有最终权限。", 11, Theme.muted)
about.Size = UDim2.new(1, 0, 0, 74)
hideWindow.Activated:Connect(function() window.Visible = false end)
resetAll.Activated:Connect(function()
    restoreVisual:Activate()
    resetRole:Activate()
end)

-- 初始显示首页
navButtons["首页"].BackgroundColor3 = Theme.accent
navButtons["首页"].TextColor3 = Theme.text
pages["首页"].Visible = true

launcher.Activated:Connect(function()
    window.Visible = not window.Visible
end)
close.Activated:Connect(function() window.Visible = false end)

-- 悬浮入口可拖动
do
    local dragging, start, origin = false, nil, nil
    launcher.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            start = input.Position
            origin = launcher.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - start
            launcher.Position = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X, origin.Y.Scale, origin.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
end

-- 标题栏拖动窗口
do
    local dragging, start, origin = false, nil, nil
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            start = input.Position
            origin = window.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - start
            window.Position = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X, origin.Y.Scale, origin.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
end

gui.Destroying:Connect(function()
    Lighting.Brightness = original.Brightness
    Lighting.FogEnd = original.FogEnd
    Lighting.ClockTime = original.ClockTime
end)
