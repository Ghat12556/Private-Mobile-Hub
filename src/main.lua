-- Private Mobile Hub v2.0.0
-- 单文件整合版：现代化侧边导航、搜索、通知、移动端适配与内置功能
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("PrivateMobileHub")
if old then old:Destroy() end

local Theme = {
    bg = Color3.fromRGB(13, 15, 24),
    panel = Color3.fromRGB(20, 23, 35),
    side = Color3.fromRGB(17, 20, 31),
    card = Color3.fromRGB(27, 32, 48),
    card2 = Color3.fromRGB(34, 40, 59),
    accent = Color3.fromRGB(143, 112, 255),
    accent2 = Color3.fromRGB(92, 110, 255),
    text = Color3.fromRGB(245, 246, 255),
    muted = Color3.fromRGB(151, 160, 184),
    green = Color3.fromRGB(91, 211, 155),
    red = Color3.fromRGB(255, 105, 125)
}
local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = obj
end
local function stroke(obj, color, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.accent
    s.Transparency = transparency or 0.72
    s.Thickness = 1
    s.Parent = obj
    return s
end
local function label(parent, value, size, color, bold)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Text = value or ""
    t.TextColor3 = color or Theme.text
    t.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    t.TextSize = size or 12
    t.TextWrapped = true
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = parent
    return t
end
local function button(parent, value, width, height, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(width or 90, height or 34)
    b.BackgroundColor3 = color or Theme.card2
    b.Text = value
    b.TextColor3 = Theme.text
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 11
    b.AutoButtonColor = true
    b.Parent = parent
    corner(b, 9)
    return b
end
local function input(parent, hint, width)
    local b = Instance.new("TextBox")
    b.Size = UDim2.new(width or 1, width and 0 or 0, 0, 36)
    b.BackgroundColor3 = Theme.card2
    b.Text = ""
    b.PlaceholderText = hint
    b.PlaceholderColor3 = Theme.muted
    b.TextColor3 = Theme.text
    b.Font = Enum.Font.Gotham
    b.TextSize = 12
    b.ClearTextOnFocus = false
    b.Parent = parent
    corner(b, 9)
    return b
end
local function getHumanoid()
    local ch = LocalPlayer.Character
    return ch and ch:FindFirstChildOfClass("Humanoid")
end
local function getRoot(player)
    local ch = player and player.Character
    return ch and ch:FindFirstChild("HumanoidRootPart")
end

local gui = Instance.new("ScreenGui")
gui.Name = "PrivateMobileHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = PlayerGui

local window = Instance.new("Frame")
window.Name = "主窗口"
window.Size = UDim2.fromOffset(620, 500)
window.Position = UDim2.new(0.5, -310, 0.5, -250)
window.BackgroundColor3 = Theme.bg
window.Parent = gui
corner(window, 17)
stroke(window, Theme.accent, 0.48)
local scale = Instance.new("UIScale")
scale.Parent = window
local function resize()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local v = camera.ViewportSize
    scale.Scale = math.clamp(math.min((v.X - 16) / 620, (v.Y - 20) / 500), 0.48, 1)
end
resize()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
end

-- 顶栏
local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 58)
top.BackgroundColor3 = Theme.panel
top.Parent = window
corner(top, 17)
local logo = Instance.new("Frame")
logo.Position = UDim2.fromOffset(14, 11)
logo.Size = UDim2.fromOffset(36, 36)
logo.BackgroundColor3 = Theme.accent
logo.Parent = top
corner(logo, 11)
local logoText = label(logo, "P", 19, Theme.text, true)
logoText.Size = UDim2.fromScale(1, 1)
logoText.TextXAlignment = Enum.TextXAlignment.Center
local title = label(top, "PRIVATE HUB", 14, Theme.text, true)
title.Position = UDim2.fromOffset(60, 9)
title.Size = UDim2.fromOffset(150, 20)
local subtitle = label(top, "移动端整合工具箱  •  V2.0", 9, Theme.muted, false)
subtitle.Position = UDim2.fromOffset(60, 29)
subtitle.Size = UDim2.fromOffset(190, 16)
local search = Instance.new("TextBox")
search.Position = UDim2.new(1, -205, 0, 13)
search.Size = UDim2.fromOffset(150, 32)
search.BackgroundColor3 = Theme.card
search.Text = ""
search.PlaceholderText = "⌕  搜索当前分类"
search.PlaceholderColor3 = Theme.muted
search.TextColor3 = Theme.text
search.Font = Enum.Font.Gotham
search.TextSize = 10
search.ClearTextOnFocus = false
search.Parent = top
corner(search, 9)
local close = button(top, "×", 30, 30, Theme.card2)
close.Position = UDim2.new(1, -43, 0, 14)
close.TextSize = 19

-- 主体与侧栏
local sidebar = Instance.new("Frame")
sidebar.Position = UDim2.fromOffset(10, 68)
sidebar.Size = UDim2.new(0, 128, 1, -78)
sidebar.BackgroundColor3 = Theme.side
sidebar.Parent = window
corner(sidebar, 13)
local sideTitle = label(sidebar, "工作空间", 10, Theme.muted, true)
sideTitle.Position = UDim2.fromOffset(12, 12)
sideTitle.Size = UDim2.new(1, -20, 0, 20)
local navHolder = Instance.new("Frame")
navHolder.Position = UDim2.fromOffset(7, 40)
navHolder.Size = UDim2.new(1, -14, 1, -88)
navHolder.BackgroundTransparency = 1
navHolder.Parent = sidebar
local navLayout = Instance.new("UIListLayout")
navLayout.Padding = UDim.new(0, 6)
navLayout.SortOrder = Enum.SortOrder.LayoutOrder
navLayout.Parent = navHolder
local sideFoot = label(sidebar, "PRIVATE  •  LOCAL", 8, Theme.muted, true)
sideFoot.Position = UDim2.new(0, 11, 1, -30)
sideFoot.Size = UDim2.new(1, -18, 0, 16)

local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(148, 68)
content.Size = UDim2.new(1, -158, 1, -78)
content.BackgroundTransparency = 1
content.Parent = window

local pages, navButtons, searchable = {}, {}, {}
local pageNames = {"首页", "角色", "移动", "玩家", "视觉", "音乐", "设置"}
local icons = { "⌂", "♙", "➤", "♧", "◈", "♫", "⚙" }
local currentPage = "首页"
local toast
local function notify(message, good)
    if toast then toast:Destroy() end
    toast = Instance.new("TextLabel")
    toast.AnchorPoint = Vector2.new(0.5, 1)
    toast.Position = UDim2.new(0.5, 0, 1, -12)
    toast.Size = UDim2.fromOffset(260, 34)
    toast.BackgroundColor3 = good == false and Color3.fromRGB(100, 39, 52) or Color3.fromRGB(40, 48, 68)
    toast.TextColor3 = Theme.text
    toast.Text = tostring(message)
    toast.Font = Enum.Font.GothamMedium
    toast.TextSize = 11
    toast.ZIndex = 20
    toast.Parent = window
    corner(toast, 10)
    task.delay(2.2, function()
        if toast then toast:Destroy(); toast = nil end
    end)
end

local function makePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Theme.accent
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new()
    page.Visible = false
    page.Parent = content
    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 9)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = page
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingBottom = UDim.new(0, 12)
    pad.PaddingLeft = UDim.new(0, 2)
    pad.PaddingRight = UDim.new(0, 5)
    pad.Parent = page
    pages[name] = page
    local nav = button(navHolder, icons[table.find(pageNames, name)] .. "   " .. name, 114, 36, Theme.side)
    nav.TextXAlignment = Enum.TextXAlignment.Left
    nav.TextSize = 11
    nav.LayoutOrder = #pageNames
    navButtons[name] = nav
    nav.Activated:Connect(function()
        currentPage = name
        for n, p in pairs(pages) do
            p.Visible = n == name
            navButtons[n].BackgroundColor3 = n == name and Theme.accent or Theme.side
            navButtons[n].TextColor3 = n == name and Theme.text or Theme.muted
        end
        search.Text = ""
        for _, item in ipairs(searchable) do
            if item.Parent == page then item.Visible = true end
        end
    end)
    return page
end
for _, name in ipairs(pageNames) do makePage(name) end

local function section(page, titleText, desc)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, desc and 46 or 28)
    f.BackgroundTransparency = 1
    f.Parent = page
    local t = label(f, titleText, 13, Theme.text, true)
    t.Size = UDim2.new(1, 0, 0, 21)
    if desc then
        local d = label(f, desc, 9, Theme.muted, false)
        d.Position = UDim2.fromOffset(0, 23)
        d.Size = UDim2.new(1, 0, 0, 18)
    end
    return f
end
local function featureRow(page, titleText, desc, keywords)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, desc and 58 or 48)
    row.BackgroundColor3 = Theme.card
    row.Parent = page
    corner(row, 11)
    local t = label(row, titleText, 11, Theme.text, true)
    t.Position = UDim2.fromOffset(12, desc and 8 or 0)
    t.Size = UDim2.new(1, -125, 0, desc and 19 or 48)
    if not desc then t.TextYAlignment = Enum.TextYAlignment.Center end
    if desc then
        local d = label(row, desc, 9, Theme.muted, false)
        d.Position = UDim2.fromOffset(12, 29)
        d.Size = UDim2.new(1, -125, 0, 19)
    end
    row:SetAttribute("SearchText", string.lower(titleText .. " " .. (desc or "") .. " " .. (keywords or "")))
    table.insert(searchable, row)
    return row
end
local function action(page, titleText, desc, buttonText, callback, keywords)
    local row = featureRow(page, titleText, desc, keywords)
    local b = button(row, buttonText or "执行", 82, 30, Theme.card2)
    b.AnchorPoint = Vector2.new(1, 0.5)
    b.Position = UDim2.new(1, -10, 0.5, 0)
    b.Activated:Connect(callback)
    return row, b
end
local function toggle(page, titleText, desc, initial, callback, keywords)
    local enabled = initial == true
    local row = featureRow(page, titleText, desc, keywords)
    local b = button(row, enabled and "开启" or "关闭", 62, 28, enabled and Theme.accent or Theme.card2)
    b.AnchorPoint = Vector2.new(1, 0.5)
    b.Position = UDim2.new(1, -10, 0.5, 0)
    local function paint()
        b.Text = enabled and "开启" or "关闭"
        b.BackgroundColor3 = enabled and Theme.accent or Theme.card2
    end
    b.Activated:Connect(function()
        enabled = not enabled
        paint()
        local ok, err = pcall(callback, enabled)
        if not ok then notify("功能执行失败：" .. tostring(err), false) end
    end)
    return row, function(value)
        enabled = value
        paint()
        callback(enabled)
    end
end
local function valueControl(page, titleText, desc, initial, minValue, maxValue, step, callback, suffix, keywords)
    local value = initial
    local row = featureRow(page, titleText, desc, keywords)
    local minus = button(row, "−", 27, 27, Theme.card2)
    minus.AnchorPoint = Vector2.new(1, 0.5)
    minus.Position = UDim2.new(1, -89, 0.5, 0)
    local valueLabel = label(row, tostring(value) .. (suffix or ""), 10, Theme.accent, true)
    valueLabel.AnchorPoint = Vector2.new(1, 0.5)
    valueLabel.Position = UDim2.new(1, -43, 0.5, 0)
    valueLabel.Size = UDim2.fromOffset(43, 24)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Center
    local plus = button(row, "+", 27, 27, Theme.card2)
    plus.AnchorPoint = Vector2.new(1, 0.5)
    plus.Position = UDim2.new(1, -10, 0.5, 0)
    local function set(v)
        value = math.clamp(math.floor(v / step + 0.5) * step, minValue, maxValue)
        valueLabel.Text = tostring(value) .. (suffix or "")
        callback(value)
    end
    minus.Activated:Connect(function() set(value - step) end)
    plus.Activated:Connect(function() set(value + step) end)
    return row, function() return value end, set
end

-- 首页
local home = pages["首页"]
section(home, "欢迎回来，" .. LocalPlayer.DisplayName, "你的功能已整合在一个面板中，选择左侧分类开始使用。")
local hero = Instance.new("Frame")
hero.Size = UDim2.new(1, 0, 0, 92)
hero.BackgroundColor3 = Theme.card
hero.Parent = home
corner(hero, 13)
local heroAccent = Instance.new("Frame")
heroAccent.Size = UDim2.new(0, 4, 1, -22)
heroAccent.Position = UDim2.fromOffset(0, 11)
heroAccent.BackgroundColor3 = Theme.accent
heroAccent.Parent = hero
corner(heroAccent, 3)
local heroTitle = label(hero, "PRIVATE MOBILE HUB", 15, Theme.text, true)
heroTitle.Position = UDim2.fromOffset(15, 17)
heroTitle.Size = UDim2.new(1, -25, 0, 24)
local heroDesc = label(hero, "统一界面 · 快速搜索 · 本地功能整合", 10, Theme.muted, false)
heroDesc.Position = UDim2.fromOffset(15, 47)
heroDesc.Size = UDim2.new(1, -25, 0, 20)
section(home, "实时状态", "数据来自当前客户端")
local stats = Instance.new("Frame")
stats.Size = UDim2.new(1, 0, 0, 68)
stats.BackgroundTransparency = 1
stats.Parent = home
local statsLayout = Instance.new("UIListLayout")
statsLayout.FillDirection = Enum.FillDirection.Horizontal
statsLayout.Padding = UDim.new(0, 7)
statsLayout.Parent = stats
local function statCard(titleText, initial)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1/3, -5, 1, 0)
    f.BackgroundColor3 = Theme.card
    f.Parent = stats
    corner(f, 10)
    local v = label(f, initial, 15, Theme.accent, true)
    v.Position = UDim2.fromOffset(10, 8)
    v.Size = UDim2.new(1, -15, 0, 23)
    local t = label(f, titleText, 9, Theme.muted, false)
    t.Position = UDim2.fromOffset(10, 37)
    t.Size = UDim2.new(1, -15, 0, 17)
    return v
end
local healthStat = statCard("生命值", "--")
local speedStat = statCard("移动速度", "--")
local playerStat = statCard("服务器人数", tostring(#Players:GetPlayers()))
action(home, "刷新状态信息", "更新生命值、移动速度和服务器人数。", "刷新", function()
    local h = getHumanoid()
    healthStat.Text = h and (math.floor(h.Health) .. "/" .. math.floor(h.MaxHealth)) or "--"
    speedStat.Text = h and tostring(math.floor(h.WalkSpeed)) or "--"
    playerStat.Text = tostring(#Players:GetPlayers())
    notify("状态信息已更新")
end)
action(home, "快速打开视觉设置", "跳转到画面效果与镜头控制。", "打开", function()
    navButtons["视觉"]:Activate()
end)

-- 角色页
local role = pages["角色"]
section(role, "角色控制", "调整本地角色属性，服务器规则可能覆盖修改。")
local speedInput = input(role, "移动速度数值，例如 16")
speedInput.Size = UDim2.new(1, 0, 0, 36)
local jumpInput = input(role, "跳跃力度数值，例如 50")
jumpInput.Size = UDim2.new(1, 0, 0, 36)
action(role, "应用角色数值", "将输入值应用到当前角色。", "应用", function()
    local h = getHumanoid()
    if not h then notify("角色尚未生成", false); return end
    local speed = tonumber(speedInput.Text)
    local jump = tonumber(jumpInput.Text)
    if speed then h.WalkSpeed = math.clamp(speed, 0, 100) end
    if jump then h.UseJumpPower = true; h.JumpPower = math.clamp(jump, 0, 150) end
    notify("已应用可识别的数值")
end, "速度 跳跃")
toggle(role, "自动转向", "角色移动时自动面向移动方向。", true, function(on)
    local h = getHumanoid()
    if h then h.AutoRotate = on end
end, "autorotate")
action(role, "恢复角色默认值", "移动速度 16、跳跃力度 50、自动转向开启。", "恢复", function()
    local h = getHumanoid()
    if h then h.WalkSpeed = 16; h.UseJumpPower = true; h.JumpPower = 50; h.AutoRotate = true end
    speedInput.Text = ""; jumpInput.Text = ""
    notify("角色默认值已恢复")
end)

-- 移动页
local movement = pages["移动"]
section(movement, "移动设置", "快捷调节移动速度，并提供本地冲刺开关。")
local sprintEnabled = false
local savedSpeed = 16
toggle(movement, "冲刺模式", "开启后使用冲刺速度；关闭时恢复之前的速度。", false, function(on)
    local h = getHumanoid()
    if not h then notify("角色尚未生成", false); return end
    if on then savedSpeed = h.WalkSpeed; h.WalkSpeed = math.max(savedSpeed, 26)
    else h.WalkSpeed = savedSpeed end
    sprintEnabled = on
end, "跑步 sprint")
valueControl(movement, "移动速度快捷调节", "每次点击加减 2，范围 8–50。", 16, 8, 50, 2, function(v)
    local h = getHumanoid()
    if h then h.WalkSpeed = v end
end, "", "walkspeed 速度")
valueControl(movement, "跳跃力度快捷调节", "每次点击加减 5，范围 20–100。", 50, 20, 100, 5, function(v)
    local h = getHumanoid()
    if h then h.UseJumpPower = true; h.JumpPower = v end
end, "", "jump power 跳跃")
action(movement, "重新获取角色", "角色重生或属性异常时重新读取角色对象。", "刷新", function()
    notify(getHumanoid() and "已找到当前角色" or "当前角色尚未生成", getHumanoid() ~= nil)
end)

-- 玩家页
local playerPage = pages["玩家"]
section(playerPage, "服务器玩家", "查看同一服务器玩家；传送仅在本地尝试执行。")
local playerCount = label(playerPage, "在线人数：" .. #Players:GetPlayers(), 10, Theme.muted, true)
playerCount.Size = UDim2.new(1, 0, 0, 22)
local playerRows = Instance.new("Frame")
playerRows.Size = UDim2.new(1, 0, 0, 10)
playerRows.AutomaticSize = Enum.AutomaticSize.Y
playerRows.BackgroundTransparency = 1
playerRows.Parent = playerPage
local playerLayout = Instance.new("UIListLayout")
playerLayout.Padding = UDim.new(0, 6)
playerLayout.Parent = playerRows
local function refreshPlayerList()
    for _, child in ipairs(playerRows:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    local all = Players:GetPlayers()
    playerCount.Text = "在线人数：" .. #all .. " / " .. Players.MaxPlayers
    for _, target in ipairs(all) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 48)
        row.BackgroundColor3 = Theme.card
        row.Parent = playerRows
        corner(row, 10)
        local name = label(row, target.DisplayName, 10, Theme.text, true)
        name.Position = UDim2.fromOffset(10, 5)
        name.Size = UDim2.new(1, -105, 0, 18)
        local username = label(row, "@" .. target.Name .. (target == LocalPlayer and "  ·  你" or ""), 8, Theme.muted, false)
        username.Position = UDim2.fromOffset(10, 25)
        username.Size = UDim2.new(1, -105, 0, 15)
        if target ~= LocalPlayer then
            local tp = button(row, "靠近", 64, 28, Theme.card2)
            tp.AnchorPoint = Vector2.new(1, 0.5)
            tp.Position = UDim2.new(1, -8, 0.5, 0)
            tp.Activated:Connect(function()
                local root = getRoot(LocalPlayer)
                local targetRoot = getRoot(target)
                if root and targetRoot then
                    root.CFrame = targetRoot.CFrame * CFrame.new(3, 0, 0)
                    notify("已在本地尝试移动到 " .. target.DisplayName .. " 附近")
                else notify("玩家角色尚未加载", false) end
            end)
        end
    end
end
action(playerPage, "刷新玩家列表", "重新读取当前服务器玩家。", "刷新", refreshPlayerList)
refreshPlayerList()
Players.PlayerAdded:Connect(refreshPlayerList)
Players.PlayerRemoving:Connect(refreshPlayerList)

-- 视觉页
local visuals = pages["视觉"]
section(visuals, "画面增强", "本地画面选项，不会改变其他玩家的画面。")
local original = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient
}
local originalFov = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70
toggle(visuals, "高亮模式", "提高亮度并增强环境光。", false, function(on)
    Lighting.Brightness = on and 3 or original.Brightness
    Lighting.Ambient = on and Color3.fromRGB(180, 180, 200) or original.Ambient
    Lighting.OutdoorAmbient = on and Color3.fromRGB(180, 180, 200) or original.OutdoorAmbient
end)
toggle(visuals, "夜间模式", "将本地时间切换为夜晚，再次点击恢复。", false, function(on)
    Lighting.ClockTime = on and 0 or original.ClockTime
end)
toggle(visuals, "关闭远景雾效", "扩大雾效距离，改善远处可见度。", false, function(on)
    Lighting.FogEnd = on and 100000 or original.FogEnd
end)
valueControl(visuals, "镜头视野 FOV", "调整镜头视野，范围 50–100。", 70, 50, 100, 5, function(v)
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = v end
end, "°", "视野 镜头 fov")
toggle(visuals, "玩家高亮", "为当前服务器其他玩家添加本地轮廓高亮。", false, function(on)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local ch = p.Character
            if ch then
                local existing = ch:FindFirstChild("PMH_Highlight")
                if on and not existing then
                    local h = Instance.new("Highlight")
                    h.Name = "PMH_Highlight"
                    h.FillColor = Theme.accent
                    h.OutlineColor = Color3.fromRGB(235, 230, 255)
                    h.FillTransparency = 0.72
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    h.Parent = ch
                elseif not on and existing then existing:Destroy() end
            end
        end
    end
end, "esp outline 轮廓")
action(visuals, "恢复默认画面", "恢复脚本启动时记录的本地画面参数。", "恢复", function()
    Lighting.Brightness = original.Brightness
    Lighting.ClockTime = original.ClockTime
    Lighting.FogEnd = original.FogEnd
    Lighting.Ambient = original.Ambient
    Lighting.OutdoorAmbient = original.OutdoorAmbient
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = originalFov end
    for _, p in ipairs(Players:GetPlayers()) do
        local ch = p.Character
        local h = ch and ch:FindFirstChild("PMH_Highlight")
        if h then h:Destroy() end
    end
    notify("画面参数已恢复")
end)

-- 音乐页
local music = pages["音乐"]
section(music, "内置音乐播放器", "使用你有权限访问的 Roblox 音频资源 ID。")
local audioInput = input(music, "输入 Roblox 音频 ID")
audioInput.Size = UDim2.new(1, 0, 0, 36)
local sound = Instance.new("Sound")
sound.Name = "PMH_Music"
sound.Volume = 0.35
sound.Parent = gui
local musicStatus = label(music, "状态：等待播放", 9, Theme.muted, false)
musicStatus.Size = UDim2.new(1, 0, 0, 20)
local musicButtons = Instance.new("Frame")
musicButtons.Size = UDim2.new(1, 0, 0, 34)
musicButtons.BackgroundTransparency = 1
musicButtons.Parent = music
local musicLayout = Instance.new("UIListLayout")
musicLayout.FillDirection = Enum.FillDirection.Horizontal
musicLayout.Padding = UDim.new(0, 6)
musicLayout.Parent = musicButtons
local playButton = button(musicButtons, "▶ 播放", 82, 32, Theme.accent)
local pauseButton = button(musicButtons, "Ⅱ 暂停", 82, 32)
local stopButton = button(musicButtons, "■ 停止", 82, 32)
playButton.Activated:Connect(function()
    local id = string.match(string.gsub(audioInput.Text, "%s+", ""), "^(%d+)$")
    if not id then musicStatus.Text = "状态：请输入纯数字音频 ID"; return end
    sound:Stop()
    sound.SoundId = "rbxassetid://" .. id
    local ok, err = pcall(function() sound:Play() end)
    musicStatus.Text = ok and "状态：已发送播放请求（受音频权限限制）" or ("状态：播放失败 " .. tostring(err))
end)
pauseButton.Activated:Connect(function()
    if sound.IsPlaying then sound:Pause(); musicStatus.Text = "状态：已暂停"
    elseif sound.TimePosition > 0 then sound:Resume(); musicStatus.Text = "状态：继续播放"
    else musicStatus.Text = "状态：当前没有音频" end
end)
stopButton.Activated:Connect(function() sound:Stop(); musicStatus.Text = "状态：已停止" end)
valueControl(music, "播放音量", "调整本地播放器音量，范围 0–100%。", 35, 0, 100, 5, function(v)
    sound.Volume = v / 100
end, "%", "volume 音量")

-- 设置页
local settings = pages["设置"]
section(settings, "个性化", "窗口、配色和脚本行为设置。")
action(settings, "收起主窗口", "保留右侧悬浮入口，点击即可重新打开。", "收起", function()
    window.Visible = false
end)
local accentChoices = {
    {"紫罗兰", Color3.fromRGB(143,112,255)},
    {"海蓝", Color3.fromRGB(74,153,255)},
    {"薄荷", Color3.fromRGB(67,205,164)},
    {"玫红", Color3.fromRGB(238,94,157)}
}
local themeRow = Instance.new("Frame")
themeRow.Size = UDim2.new(1, 0, 0, 58)
themeRow.BackgroundColor3 = Theme.card
themeRow.Parent = settings
corner(themeRow, 11)
local themeLabel = label(themeRow, "主题强调色", 10, Theme.text, true)
themeLabel.Position = UDim2.fromOffset(12, 6)
themeLabel.Size = UDim2.new(1, -20, 0, 17)
local themeButtons = Instance.new("Frame")
themeButtons.Position = UDim2.fromOffset(10, 29)
themeButtons.Size = UDim2.new(1, -20, 0, 22)
themeButtons.BackgroundTransparency = 1
themeButtons.Parent = themeRow
local themeLayout = Instance.new("UIListLayout")
themeLayout.FillDirection = Enum.FillDirection.Horizontal
themeLayout.Padding = UDim.new(0, 7)
themeLayout.Parent = themeButtons
for _, choice in ipairs(accentChoices) do
    local b = button(themeButtons, choice[1], 67, 22, choice[2])
    b.TextSize = 9
    b.Activated:Connect(function()
        Theme.accent = choice[2]
        for _, obj in ipairs(gui:GetDescendants()) do
            if obj:IsA("UIStroke") then obj.Color = Theme.accent end
        end
        logo.BackgroundColor3 = Theme.accent
        for _, p in ipairs(pageNames) do
            if navButtons[p].BackgroundColor3 ~= Theme.side then navButtons[p].BackgroundColor3 = Theme.accent end
        end
        notify("主题颜色已切换")
    end)
end
action(settings, "恢复全部默认设置", "恢复角色、画面、视野和音乐音量。", "恢复", function()
    local h = getHumanoid()
    if h then h.WalkSpeed = 16; h.UseJumpPower = true; h.JumpPower = 50; h.AutoRotate = true end
    Lighting.Brightness = original.Brightness
    Lighting.ClockTime = original.ClockTime
    Lighting.FogEnd = original.FogEnd
    Lighting.Ambient = original.Ambient
    Lighting.OutdoorAmbient = original.OutdoorAmbient
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = originalFov end
    sound:Stop()
    sound.Volume = 0.35
    for _, p in ipairs(Players:GetPlayers()) do
        local ch = p.Character
        local hlight = ch and ch:FindFirstChild("PMH_Highlight")
        if hlight then hlight:Destroy() end
    end
    notify("已恢复可还原的默认设置")
end)
local about = label(settings, "版本 2.0.0  ·  单文件整合\n所有界面与功能均写在 src/main.lua 内。部分角色和音频功能受游戏服务器及 Roblox 资源权限限制。", 9, Theme.muted, false)
about.Size = UDim2.new(1, 0, 0, 42)

-- 搜索当前分类内功能
local function applySearch()
    local query = string.lower(search.Text or "")
    for _, item in ipairs(searchable) do
        if item.Parent == pages[currentPage] then
            local haystack = item:GetAttribute("SearchText") or ""
            item.Visible = query == "" or string.find(haystack, query, 1, true) ~= nil
        end
    end
end
search:GetPropertyChangedSignal("Text"):Connect(applySearch)

-- 初始状态
currentPage = "首页"
pages["首页"].Visible = true
navButtons["首页"].BackgroundColor3 = Theme.accent
navButtons["首页"].TextColor3 = Theme.text
for name, nav in pairs(navButtons) do
    if name ~= "首页" then nav.TextColor3 = Theme.muted end
end
local function showPage(name)
    currentPage = name
    for n, p in pairs(pages) do
        p.Visible = n == name
        navButtons[n].BackgroundColor3 = n == name and Theme.accent or Theme.side
        navButtons[n].TextColor3 = n == name and Theme.text or Theme.muted
    end
    search.Text = ""
end
-- 顶部关闭与悬浮入口
local launcher = button(gui, "P", 48, 48, Theme.accent)
launcher.Name = "悬浮入口"
launcher.Position = UDim2.new(1, -62, 0.72, 0)
launcher.TextSize = 17
launcher.ZIndex = 10
corner(launcher, 16)
stroke(launcher, Theme.accent, 0.35)
launcher.Activated:Connect(function() window.Visible = not window.Visible end)
close.Activated:Connect(function() window.Visible = false end)

-- 拖动悬浮入口与窗口
local function makeDraggable(handle, target)
    local dragging, dragInput, startPos, targetPos = false, nil, nil, nil
    handle.InputBegan:Connect(function(inputObject)
        if inputObject.UserInputType == Enum.UserInputType.MouseButton1 or inputObject.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startPos = inputObject.Position
            targetPos = target.Position
            inputObject.Changed:Connect(function()
                if inputObject.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(inputObject)
        if dragging and (inputObject.UserInputType == Enum.UserInputType.MouseMovement or inputObject.UserInputType == Enum.UserInputType.Touch) then
            local delta = inputObject.Position - startPos
            target.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset + delta.X, targetPos.Y.Scale, targetPos.Y.Offset + delta.Y)
        end
    end)
end
makeDraggable(launcher, launcher)
makeDraggable(top, window)

gui.Destroying:Connect(function()
    sound:Stop()
    Lighting.Brightness = original.Brightness
    Lighting.ClockTime = original.ClockTime
    Lighting.FogEnd = original.FogEnd
    Lighting.Ambient = original.Ambient
    Lighting.OutdoorAmbient = original.OutdoorAmbient
    for _, p in ipairs(Players:GetPlayers()) do
        local ch = p.Character
        local h = ch and ch:FindFirstChild("PMH_Highlight")
        if h then h:Destroy() end
    end
end)
