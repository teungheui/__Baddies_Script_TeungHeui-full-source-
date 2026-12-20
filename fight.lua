local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local Version = "vs_1.2.2"

local genv = (typeof(getgenv) == "function" and getgenv()) or _G
if not genv.TeungHeui then genv.TeungHeui = {} end
local TH = genv.TeungHeui

TH.Players = Players
TH.TweenService = TweenService
TH.MarketplaceService = MarketplaceService
TH.UserInputService = UserInputService
TH.RunService = RunService
TH.Lighting = Lighting
TH.ReplicatedStorage = ReplicatedStorage
TH.Player = Player
TH.PlayerGui = PlayerGui
TH.Version = Version

TH.themeRefreshers = {}
TH.Pages = {}
TH.MenuButtons = {}
TH.SliderList = {}
TH.aim = {
    SelectedTarget = nil,
    updateTargetVisuals = function() end,
    clearTargetVisuals = function() end,
}
TH.esp = {
    EspState = {Outline = false, Name = false, Health = false, Cash = false, Pvp = false},
    createEspForPlayer = function() end,
    refreshAllEsp = function() end,
}

local hookedRemotes = {}
local function hookRemote(remote)
    if not remote or not remote:IsA("RemoteEvent") then return end
    if hookedRemotes[remote] then return end
    hookedRemotes[remote] = true
    pcall(function()
        local oldFire = remote.FireServer
        hookfunction(oldFire, function(self, ...)
            for _, a in ipairs({...}) do
                if typeof(a) == "string" and a:lower():match("^x%-%d+$") then return end
            end
            return oldFire(self, ...)
        end)
    end)
end
pcall(function() for _, obj in ipairs(game:GetDescendants()) do if obj:IsA("RemoteEvent") and not obj:IsDescendantOf(ReplicatedStorage) then hookRemote(obj) end end end)
pcall(function() for _, obj in getgc(true) do if typeof(obj) == "function" and islclosure(obj) and not isexecutorclosure(obj) then for _, v in getupvalues(obj) do if typeof(v) == "RemoteEvent" then hookRemote(v) end end end end end)
task.spawn(function() game.DescendantAdded:Connect(function(obj) if obj:IsA("RemoteEvent") and not obj:IsDescendantOf(ReplicatedStorage) then task.wait(1) hookRemote(obj) end end) end)

local spawnPositions = {}
task.spawn(function() task.wait(2) pcall(function() for _, v in ipairs(workspace:GetDescendants()) do if v:IsA("BasePart") and (v.Name:find("LocationSpawn") or (v.Parent and v.Parent.Name:find("LocationSpawn"))) then table.insert(spawnPositions, v.Position) end end end) end)

local antiTeleportActive = true
Player.CharacterAdded:Connect(function(char)
    local hrp = char:WaitForChild("HumanoidRootPart", 8)
    if not hrp then return end
    local lastPos, lastVel = hrp.Position, Vector3.zero
    RunService.Heartbeat:Connect(function()
        if not antiTeleportActive or not hrp.Parent then return end
        local pos = hrp.Position
        if (pos - lastPos).Magnitude > 50 and #spawnPositions > 0 then
            for _, sp in ipairs(spawnPositions) do
                if (pos - sp).Magnitude < 100 then hrp.CFrame = CFrame.new(lastPos); hrp.AssemblyLinearVelocity = lastVel; return end
            end
        end
        lastPos = pos; lastVel = hrp.AssemblyLinearVelocity
    end)
end)

local function tween(obj, time, props, style, dir) local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out), props) t:Play() return t end
local function addCorner(parent, r) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r or 8) c.Parent = parent return c end
local function addStroke(parent, color, thickness, transparency) local s = Instance.new("UIStroke") s.Color = color or Color3.fromRGB(55, 55, 63) s.Thickness = thickness or 1 s.Transparency = transparency or 0 s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border s.Parent = parent return s end
local function addGradient(parent, seqIn, rotation) local g = Instance.new("UIGradient") g.Color = seqIn g.Rotation = rotation or 90 g.Parent = parent return g end
local function seq(...) local kps = {} for _, v in ipairs({...}) do table.insert(kps, ColorSequenceKeypoint.new(v[1], v[2])) end return ColorSequence.new(kps) end

TH.tween = tween
TH.addCorner = addCorner
TH.addStroke = addStroke
TH.addGradient = addGradient
TH.seq = seq

local Themes = {
    Gold = { name = "Gold", background = Color3.fromRGB(10, 10, 12), backgroundGrad = Color3.fromRGB(22, 20, 26), topbar = Color3.fromRGB(16, 16, 20), topbarAccent = Color3.fromRGB(30, 26, 20), tabBackground = Color3.fromRGB(22, 22, 27), elementBackground = Color3.fromRGB(24, 24, 29), elementStroke = Color3.fromRGB(55, 55, 63), text = Color3.fromRGB(245, 245, 248), subText = Color3.fromRGB(155, 155, 165), accent = Color3.fromRGB(212, 175, 55), accentLight = Color3.fromRGB(255, 215, 120), tabSelectedText = Color3.fromRGB(12, 12, 14), glow = Color3.fromRGB(212, 175, 55), glowAlt = Color3.fromRGB(140, 90, 200), backgroundTransparency = 0, topbarTransparency = 0, elementTransparency = 0.35, blur = false },
    Glass = { name = "Glass", background = Color3.fromRGB(60, 85, 130), backgroundGrad = Color3.fromRGB(40, 60, 100), topbar = Color3.fromRGB(45, 65, 105), topbarAccent = Color3.fromRGB(60, 90, 140), tabBackground = Color3.fromRGB(70, 100, 145), elementBackground = Color3.fromRGB(130, 165, 210), elementStroke = Color3.fromRGB(200, 225, 255), text = Color3.fromRGB(255, 255, 255), subText = Color3.fromRGB(215, 230, 245), accent = Color3.fromRGB(120, 220, 255), accentLight = Color3.fromRGB(200, 240, 255), tabSelectedText = Color3.fromRGB(20, 40, 70), glow = Color3.fromRGB(120, 220, 255), glowAlt = Color3.fromRGB(180, 150, 255), backgroundTransparency = 0.35, topbarTransparency = 0.3, elementTransparency = 0.55, blur = true },
    Christmas = { name = "Giáng sinh", background = Color3.fromRGB(15, 32, 22), backgroundGrad = Color3.fromRGB(25, 48, 32), topbar = Color3.fromRGB(10, 22, 15), topbarAccent = Color3.fromRGB(35, 60, 40), tabBackground = Color3.fromRGB(22, 42, 28), elementBackground = Color3.fromRGB(32, 55, 38), elementStroke = Color3.fromRGB(70, 100, 75), text = Color3.fromRGB(255, 245, 230), subText = Color3.fromRGB(190, 210, 180), accent = Color3.fromRGB(220, 45, 50), accentLight = Color3.fromRGB(255, 200, 80), tabSelectedText = Color3.fromRGB(255, 255, 255), glow = Color3.fromRGB(220, 45, 50), glowAlt = Color3.fromRGB(60, 180, 90), backgroundTransparency = 0, topbarTransparency = 0, elementTransparency = 0.3, blur = false },
    White = { name = "Trắng", background = Color3.fromRGB(248, 248, 252), backgroundGrad = Color3.fromRGB(235, 235, 242), topbar = Color3.fromRGB(225, 225, 232), topbarAccent = Color3.fromRGB(210, 210, 220), tabBackground = Color3.fromRGB(238, 238, 245), elementBackground = Color3.fromRGB(245, 245, 250), elementStroke = Color3.fromRGB(205, 205, 215), text = Color3.fromRGB(25, 25, 35), subText = Color3.fromRGB(110, 110, 125), accent = Color3.fromRGB(200, 160, 45), accentLight = Color3.fromRGB(230, 195, 75), tabSelectedText = Color3.fromRGB(255, 255, 255), glow = Color3.fromRGB(200, 160, 45), glowAlt = Color3.fromRGB(230, 195, 75), backgroundTransparency = 0, topbarTransparency = 0, elementTransparency = 0.15, blur = false },
}
local ThemeOrder = {"Gold", "Glass", "Christmas", "White"}
TH.Themes = Themes
TH.ThemeOrder = ThemeOrder

local currentTheme = _G.TeungHeuiTheme or TH._theme or "Gold"
if not Themes[currentTheme] then currentTheme = "Gold" end
TH.currentTheme = currentTheme
TH._theme = currentTheme
_G.TeungHeuiTheme = currentTheme

local DraggingInputs = {}
TH.DraggingInputs = DraggingInputs

for _, g in ipairs(PlayerGui:GetChildren()) do
    if g.Name == "TeungHeuiGui" or g.Name == "TeungHeuiCircle" or g.Name:match("^TeungHeuiAim_") then
        g:Destroy()
    end
end
local oldBlur = Lighting:FindFirstChild("TeungHeuiBlur")
if oldBlur then oldBlur:Destroy() end

local MainGui = Instance.new("ScreenGui")
MainGui.Name = "TeungHeuiGui"
MainGui.ResetOnSpawn = false
MainGui.IgnoreGuiInset = true
MainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
MainGui.DisplayOrder = 999
MainGui.Parent = PlayerGui

local CircleGui = Instance.new("ScreenGui")
CircleGui.Name = "TeungHeuiCircle"
CircleGui.ResetOnSpawn = false
CircleGui.IgnoreGuiInset = true
CircleGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
CircleGui.DisplayOrder = 1000
CircleGui.Parent = PlayerGui

TH.MainGui = MainGui
TH.CircleGui = CircleGui

local StartPos = UDim2.new(0.5, -280, 0.5, -155)
local OpenSize = UDim2.new(0, 560, 0, 310)
TH.OpenSize = OpenSize

local Glow = Instance.new("Frame")
Glow.Size = OpenSize + UDim2.new(0, 12, 0, 12)
Glow.Position = StartPos - UDim2.new(0, 6, 0, 6)
Glow.BackgroundColor3 = Color3.fromRGB(212, 175, 55)
Glow.BackgroundTransparency = 0.94
Glow.BorderSizePixel = 0
Glow.ZIndex = 0
Glow.Parent = MainGui
addCorner(Glow, 20)
local GlowGrad = addGradient(Glow, seq({0, Color3.fromRGB(212, 175, 55)}, {0.5, Color3.fromRGB(140, 90, 200)}, {1, Color3.fromRGB(212, 175, 55)}), 45)

local Shadow = Instance.new("Frame")
Shadow.Size = OpenSize
Shadow.Position = StartPos + UDim2.new(0, 4, 0, 6)
Shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Shadow.BackgroundTransparency = 0.55
Shadow.BorderSizePixel = 0
Shadow.ZIndex = 1
Shadow.Parent = MainGui
addCorner(Shadow, 16)

local MainFrame = Instance.new("Frame")
MainFrame.Size = OpenSize
MainFrame.Position = StartPos
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.ZIndex = 2
MainFrame.Parent = MainGui
addCorner(MainFrame, 14)
local MainGrad = addGradient(MainFrame, seq({0, Color3.fromRGB(22, 20, 26)}, {0.5, Color3.fromRGB(10, 10, 12)}, {1, Color3.fromRGB(22, 20, 26)}), 135)
local MainStroke = addStroke(MainFrame, Color3.fromRGB(212, 175, 55), 1.2, 0.4)
local mainScale = Instance.new("UIScale"); mainScale.Parent = MainFrame
local shadowScale = Instance.new("UIScale"); shadowScale.Parent = Shadow
local glowScale = Instance.new("UIScale"); glowScale.Parent = Glow

TH.MainFrame = MainFrame
TH.Shadow = Shadow
TH.Glow = Glow

local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
TitleBar.BorderSizePixel = 0
TitleBar.Active = true
TitleBar.ZIndex = 3
TitleBar.Parent = MainFrame
addCorner(TitleBar, 14)
local TitleGrad = addGradient(TitleBar, seq({0, Color3.fromRGB(16, 16, 20)}, {0.5, Color3.fromRGB(30, 26, 20)}, {1, Color3.fromRGB(16, 16, 20)}), 90)
local TitleCover = Instance.new("Frame")
TitleCover.Size = UDim2.new(1, 0, 0, 12)
TitleCover.Position = UDim2.new(0, 0, 1, -12)
TitleCover.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
TitleCover.BorderSizePixel = 0
TitleCover.ZIndex = 3
TitleCover.Parent = TitleBar
local TitleAccent = Instance.new("Frame")
TitleAccent.Size = UDim2.new(1, 0, 0, 1)
TitleAccent.Position = UDim2.new(0, 0, 1, -1)
TitleAccent.BorderSizePixel = 0
TitleAccent.ZIndex = 5
TitleAccent.Parent = TitleBar
local TitleAccentGrad = addGradient(TitleAccent, seq({0, Color3.fromRGB(10, 10, 12)}, {0.3, Color3.fromRGB(212, 175, 55)}, {0.5, Color3.fromRGB(255, 215, 120)}, {0.7, Color3.fromRGB(212, 175, 55)}, {1, Color3.fromRGB(10, 10, 12)}))
local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1, -110, 1, 0)
TitleText.Position = UDim2.new(0, 18, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "Teh Community | " .. Version
TitleText.TextColor3 = Color3.fromRGB(212, 175, 55)
TitleText.Font = Enum.Font.GothamBold
TitleText.TextSize = 13
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.ZIndex = 4
TitleText.Parent = TitleBar
local TitleTextGrad = addGradient(TitleText, seq({0, Color3.fromRGB(255, 215, 120)}, {0.5, Color3.fromRGB(212, 175, 55)}, {1, Color3.fromRGB(255, 215, 120)}))

TH.TitleBar = TitleBar

local function CreateCircleButton(parent, name, pos, hoverColor, symbol)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(0, 20, 0, 20)
    btn.Position = pos
    btn.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    btn.Text = symbol or ""
    btn.TextColor3 = Color3.fromRGB(160, 160, 170)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.ZIndex = 6
    btn.Parent = parent
    addCorner(btn, 999)
    local s = addStroke(btn, Color3.fromRGB(55, 55, 63), 1, 0.4)
    btn.MouseEnter:Connect(function()
        tween(btn, 0.25, {BackgroundColor3 = hoverColor})
        tween(s, 0.25, {Transparency = 0, Color = hoverColor})
        tween(btn, 0.25, {TextColor3 = Color3.fromRGB(20, 20, 20)})
    end)
    btn.MouseLeave:Connect(function()
        tween(btn, 0.25, {BackgroundColor3 = Color3.fromRGB(16, 16, 20)})
        tween(s, 0.25, {Transparency = 0.4, Color = Color3.fromRGB(55, 55, 63)})
        tween(btn, 0.25, {TextColor3 = Color3.fromRGB(160, 160, 170)})
    end)
    return btn
end
local MinimizeBtn = CreateCircleButton(TitleBar, "MinimizeBtn", UDim2.new(1, -64, 0.5, -10), Color3.fromRGB(240, 190, 60), "–")
local CloseBtn = CreateCircleButton(TitleBar, "CloseBtn", UDim2.new(1, -38, 0.5, -10), Color3.fromRGB(220, 70, 70), "X")

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 130, 1, -50)
Sidebar.Position = UDim2.new(0, 8, 0, 44)
Sidebar.BackgroundColor3 = Color3.fromRGB(22, 22, 27)
Sidebar.BackgroundTransparency = 0.35
Sidebar.BorderSizePixel = 0
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.ScrollBarThickness = 2
Sidebar.ScrollBarImageColor3 = Color3.fromRGB(212, 175, 55)
Sidebar.ScrollBarImageTransparency = 0.2
Sidebar.ZIndex = 3
Sidebar.Parent = MainFrame
addCorner(Sidebar, 10)
local SidebarStroke = addStroke(Sidebar, Color3.fromRGB(55, 55, 63), 1, 0.55)
local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 4)
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Parent = Sidebar
local SidebarPad = Instance.new("UIPadding")
SidebarPad.PaddingTop = UDim.new(0, 8)
SidebarPad.PaddingLeft = UDim.new(0, 6)
SidebarPad.PaddingRight = UDim.new(0, 6)
SidebarPad.PaddingBottom = UDim.new(0, 8)
SidebarPad.Parent = Sidebar
SidebarLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() Sidebar.CanvasSize = UDim2.new(0, 0, 0, SidebarLayout.AbsoluteContentSize.Y + 16) end)

TH.Sidebar = Sidebar
TH.SidebarStroke = SidebarStroke

local MenuButtons = TH.MenuButtons
local Pages = TH.Pages

local function SetActivePage(key)
    for k, d in pairs(MenuButtons) do
        local t = Themes[TH.currentTheme]
        if k == key then
            d.active = true
            tween(d.btn, 0.25, {BackgroundColor3 = t.accent, TextColor3 = t.tabSelectedText})
            tween(d.stroke, 0.25, {Color = t.accentLight, Transparency = 0})
            tween(d.indicator, 0.25, {Size = UDim2.new(0, 2, 0, 16)})
        else
            d.active = false
            tween(d.btn, 0.25, {BackgroundColor3 = t.tabBackground, TextColor3 = t.text})
            tween(d.stroke, 0.25, {Color = t.elementStroke, Transparency = 0.55})
            tween(d.indicator, 0.25, {Size = UDim2.new(0, 2, 0, 0)})
        end
    end
    for name, page in pairs(Pages) do page.Visible = (name == key) end
end
TH.SetActivePage = SetActivePage

local function CreateMenuButton(text, pageKey)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 26)
    btn.BackgroundColor3 = Themes[TH.currentTheme].tabBackground
    btn.Text = text
    btn.TextColor3 = Themes[TH.currentTheme].text
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 11
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.ZIndex = 4
    btn.Parent = Sidebar
    addCorner(btn, 7)
    local stroke = addStroke(btn, Themes[TH.currentTheme].elementStroke, 1, 0.55)
    local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 12); pad.Parent = btn
    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 2, 0, 0)
    indicator.Position = UDim2.new(0, 0, 0.5, 0)
    indicator.AnchorPoint = Vector2.new(0, 0.5)
    indicator.BackgroundColor3 = Themes[TH.currentTheme].accent
    indicator.BorderSizePixel = 0
    indicator.ZIndex = 6
    indicator.Parent = btn
    addCorner(indicator, 2)
    btn.MouseEnter:Connect(function() if MenuButtons[pageKey] and MenuButtons[pageKey].active then return end tween(btn, 0.25, {BackgroundColor3 = Themes[TH.currentTheme].elementBackground}) end)
    btn.MouseLeave:Connect(function() if MenuButtons[pageKey] and MenuButtons[pageKey].active then return end tween(btn, 0.25, {BackgroundColor3 = Themes[TH.currentTheme].tabBackground}) end)
    btn.MouseButton1Click:Connect(function() SetActivePage(pageKey) end)
    MenuButtons[pageKey] = {btn = btn, stroke = stroke, indicator = indicator, active = false}
    return btn
end
TH.CreateMenuButton = CreateMenuButton

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -146, 1, -50)
ContentArea.Position = UDim2.new(0, 146, 0, 44)
ContentArea.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
ContentArea.BackgroundTransparency = 0.2
ContentArea.BorderSizePixel = 0
ContentArea.ClipsDescendants = true
ContentArea.ZIndex = 3
ContentArea.Parent = MainFrame
addCorner(ContentArea, 10)
local ContentStroke = addStroke(ContentArea, Color3.fromRGB(55, 55, 63), 1, 0.5)
local PageContainer = Instance.new("Frame")
PageContainer.Size = UDim2.new(1, 0, 1, 0)
PageContainer.BackgroundTransparency = 1
PageContainer.ZIndex = 4
PageContainer.Parent = ContentArea

TH.ContentArea = ContentArea
TH.ContentStroke = ContentStroke

local function CreatePage(key)
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 2
    page.ScrollBarImageColor3 = Themes[TH.currentTheme].accent
    page.ScrollBarImageTransparency = 0.2
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.ScrollingDirection = Enum.ScrollingDirection.Y
    page.Visible = false
    page.ZIndex = 4
    page.Parent = PageContainer
    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 6)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = page
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 10)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.Parent = page
    list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() page.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + 20) end)
    Pages[key] = page
    return page
end
TH.CreatePage = CreatePage

local SliderList = TH.SliderList

local HumanoidDefaults = {}
local function captureHumanoidDefaults()
    local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    HumanoidDefaults.WalkSpeed = hum.WalkSpeed
    HumanoidDefaults.UseJumpPower = hum.UseJumpPower
    HumanoidDefaults.JumpPower = hum.JumpPower
    HumanoidDefaults.JumpHeight = hum.JumpHeight
end
captureHumanoidDefaults()
TH.HumanoidDefaults = HumanoidDefaults

local function CreateSlider(config)
    local parent = config.parent
    local nameText = config.name
    local minVal = config.min
    local maxVal = config.max
    local defaultVal = config.default
    local decimals = config.decimals or 0
    local suffix = config.suffix or ""
    local callback = config.callback or function() end
    local warnThreshold = config.warnThreshold
    local hasToggle = config.hasToggle or false
    local toggleDefault = config.toggleDefault or false
    local containerHeight = hasToggle and 46 or 42
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, containerHeight)
    container.BackgroundColor3 = Themes[TH.currentTheme].elementBackground
    container.BackgroundTransparency = 0.4
    container.BorderSizePixel = 0
    container.ZIndex = 5
    container.Parent = parent
    addCorner(container, 6)
    local containerStroke = addStroke(container, Themes[TH.currentTheme].elementStroke, 1, 0.55)
    local labelRow = Instance.new("Frame")
    labelRow.Size = UDim2.new(1, -20, 0, 16)
    labelRow.Position = UDim2.new(0, 10, 0, 5)
    labelRow.BackgroundTransparency = 1
    labelRow.ZIndex = 6
    labelRow.Parent = container
    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(0.6, 0, 1, 0)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = nameText
    nameLbl.TextColor3 = Themes[TH.currentTheme].subText
    nameLbl.Font = Enum.Font.Gotham
    nameLbl.TextSize = 10
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.ZIndex = 7
    nameLbl.Parent = labelRow
    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0.4, 0, 1, 0)
    valLbl.Position = UDim2.new(0.6, 0, 0, 0)
    valLbl.BackgroundTransparency = 1
    valLbl.TextColor3 = Themes[TH.currentTheme].accent
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 10
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.ZIndex = 7
    valLbl.Parent = labelRow
    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -20, 0, 4)
    track.Position = UDim2.new(0, 10, 0, 28)
    track.BackgroundColor3 = Themes[TH.currentTheme].elementStroke
    track.BorderSizePixel = 0
    track.ZIndex = 6
    track.Parent = container
    addCorner(track, 2)
    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = Themes[TH.currentTheme].accent
    fill.BorderSizePixel = 0
    fill.ZIndex = 7
    fill.Parent = track
    addCorner(fill, 2)
    local handle = Instance.new("Frame")
    handle.Size = UDim2.new(0, 12, 0, 12)
    handle.AnchorPoint = Vector2.new(0.5, 0.5)
    handle.Position = UDim2.new(0, 0, 0.5, 0)
    handle.BackgroundColor3 = Themes[TH.currentTheme].accentLight
    handle.BorderSizePixel = 0
    handle.ZIndex = 8
    handle.Parent = track
    addCorner(handle, 999)
    local handleStroke = addStroke(handle, Themes[TH.currentTheme].accent, 1.5, 0)
    local toggleBg, toggleKnob
    if hasToggle then
        nameLbl.Size = UDim2.new(1, -120, 1, 0)
        valLbl.Size = UDim2.new(0, 60, 1, 0)
        valLbl.Position = UDim2.new(1, -112, 0, 0)
        toggleBg = Instance.new("Frame")
        toggleBg.Size = UDim2.new(0, 40, 0, 20)
        toggleBg.Position = UDim2.new(1, -48, 0.5, -10)
        toggleBg.BackgroundColor3 = Themes[TH.currentTheme].elementStroke
        toggleBg.BorderSizePixel = 0
        toggleBg.ZIndex = 6
        toggleBg.Parent = labelRow
        addCorner(toggleBg, 999)
        toggleKnob = Instance.new("Frame")
        toggleKnob.Size = UDim2.new(0, 14, 0, 14)
        toggleKnob.Position = UDim2.new(0, 3, 0.5, -7)
        toggleKnob.BackgroundColor3 = Themes[TH.currentTheme].subText
        toggleKnob.BorderSizePixel = 0
        toggleKnob.ZIndex = 7
        toggleKnob.Parent = toggleBg
        addCorner(toggleKnob, 999)
    end
    local value = defaultVal
    local enabled = toggleDefault
    local function formatVal(v)
        if decimals <= 0 then return tostring(math.floor(v + 0.5)) .. suffix end
        return string.format("%." .. decimals .. "f", v) .. suffix
    end
    local function snapVal(v)
        if decimals <= 0 then return math.floor(v + 0.5) end
        local mult = 10 ^ decimals
        return math.floor(v * mult + 0.5) / mult
    end
    local function applyValue()
        local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        if nameText == "Tốc độ chạy" then
            if enabled then
                hum.WalkSpeed = value
            elseif HumanoidDefaults.WalkSpeed then
                hum.WalkSpeed = HumanoidDefaults.WalkSpeed
            end
        elseif nameText == "Lực nhảy" then
            if enabled then
                pcall(function() hum.UseJumpPower = true end)
                pcall(function() hum.JumpPower = value end)
                pcall(function() hum.JumpHeight = value end)
            elseif HumanoidDefaults.UseJumpPower ~= nil then
                pcall(function() hum.UseJumpPower = HumanoidDefaults.UseJumpPower end)
                pcall(function() hum.JumpPower = HumanoidDefaults.JumpPower end)
                pcall(function() hum.JumpHeight = HumanoidDefaults.JumpHeight end)
            end
        end
    end
    local function setValue(v)
        v = math.clamp(snapVal(v), minVal, maxVal)
        value = v
        local pct = (v - minVal) / (maxVal - minVal)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        handle.Position = UDim2.new(pct, 0, 0.5, 0)
        valLbl.Text = formatVal(v)
        if warnThreshold and v > warnThreshold then
            valLbl.TextColor3 = Color3.fromRGB(255, 90, 90)
            containerStroke.Color = Color3.fromRGB(255, 90, 90)
            containerStroke.Transparency = 0.2
        else
            valLbl.TextColor3 = Themes[TH.currentTheme].accent
            containerStroke.Color = Themes[TH.currentTheme].elementStroke
            containerStroke.Transparency = 0.55
        end
        callback(v)
        applyValue()
    end
    local dragging = false
    local dragTouchId = nil
    local sliderObj
    local function updateFromX(x)
        if sliderObj and sliderObj._disabled then return end
        local absX = track.AbsolutePosition.X
        local width = track.AbsoluteSize.X
        if width <= 0 then return end
        local pct = math.clamp((x - absX) / width, 0, 1)
        setValue(minVal + pct * (maxVal - minVal))
    end
    local function stopDrag()
        if dragTouchId ~= nil then
            DraggingInputs[dragTouchId] = nil
            dragTouchId = nil
        end
        dragging = false
    end
    local function beginDrag(input)
        if sliderObj and sliderObj._disabled then return end
        if dragging then return end
        if DraggingInputs[input] then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            DraggingInputs[input] = true
            dragging = true; dragTouchId = nil
            updateFromX(input.Position.X)
        elseif input.UserInputType == Enum.UserInputType.Touch then
            DraggingInputs[input] = true
            dragging = true; dragTouchId = input
            updateFromX(input.Position.X)
        end
    end
    track.InputBegan:Connect(beginDrag)
    handle.InputBegan:Connect(beginDrag)
    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if sliderObj and sliderObj._disabled then stopDrag() return end
        if dragTouchId == nil and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateFromX(input.Position.X)
        elseif dragTouchId ~= nil and input == dragTouchId then
            updateFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if not dragging then return end
        if (dragTouchId == nil and input.UserInputType == Enum.UserInputType.MouseButton1) or (dragTouchId ~= nil and input == dragTouchId) then
            stopDrag()
        end
    end)
    setValue(defaultVal)
    if hasToggle and toggleBg and toggleKnob then
        local toggleBtn = Instance.new("TextButton")
        toggleBtn.Size = UDim2.new(1, 0, 1, 0)
        toggleBtn.BackgroundTransparency = 1
        toggleBtn.Text = ""
        toggleBtn.ZIndex = 8
        toggleBtn.Parent = toggleBg
        local function refreshToggle()
            if enabled then
                tween(toggleBg, 0.15, {BackgroundColor3 = Themes[TH.currentTheme].accent})
                tween(toggleKnob, 0.15, {Position = UDim2.new(1, -17, 0.5, -7), BackgroundColor3 = Themes[TH.currentTheme].tabSelectedText})
            else
                tween(toggleBg, 0.15, {BackgroundColor3 = Themes[TH.currentTheme].elementStroke})
                tween(toggleKnob, 0.15, {Position = UDim2.new(0, 3, 0.5, -7), BackgroundColor3 = Themes[TH.currentTheme].subText})
            end
        end
        refreshToggle()
        toggleBtn.MouseButton1Click:Connect(function() enabled = not enabled refreshToggle() applyValue() end)
    end
    sliderObj = {frame = container, stroke = containerStroke, label = nameLbl, valueLabel = valLbl, track = track, fill = fill, handle = handle, handleStroke = handleStroke, setValue = setValue, getValue = function() return value end, reapply = applyValue, warnThreshold = warnThreshold, getEnabled = function() return enabled end, hasToggle = hasToggle}
    table.insert(SliderList, sliderObj)
    return sliderObj
end
TH.CreateSlider = CreateSlider

local CircleGlow = Instance.new("Frame")
CircleGlow.Size = UDim2.new(0, 52, 0, 52)
CircleGlow.AnchorPoint = Vector2.new(0.5, 0)
CircleGlow.Position = UDim2.new(0.5, 0, 0, 12)
CircleGlow.BackgroundColor3 = Color3.fromRGB(212, 175, 55)
CircleGlow.BackgroundTransparency = 0.82
CircleGlow.BorderSizePixel = 0
CircleGlow.Visible = false
CircleGlow.ZIndex = 0
CircleGlow.Parent = CircleGui
addCorner(CircleGlow, 999)
local CircleBtn = Instance.new("TextButton")
CircleBtn.Size = UDim2.new(0, 44, 0, 44)
CircleBtn.AnchorPoint = Vector2.new(0.5, 0)
CircleBtn.Position = UDim2.new(0.5, 0, 0, 16)
CircleBtn.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
CircleBtn.Text = ""
CircleBtn.TextColor3 = Color3.fromRGB(212, 175, 55)
CircleBtn.Font = Enum.Font.GothamBold
CircleBtn.TextSize = 13
CircleBtn.BorderSizePixel = 0
CircleBtn.AutoButtonColor = false
CircleBtn.Visible = false
CircleBtn.ZIndex = 2
CircleBtn.ClipsDescendants = true
CircleBtn.Parent = CircleGui
addCorner(CircleBtn, 999)
local CircleStroke = addStroke(CircleBtn, Color3.fromRGB(212, 175, 55), 1.5, 0.15)
local CircleBtnGrad = addGradient(CircleBtn, seq({0, Color3.fromRGB(30, 26, 20)}, {1, Color3.fromRGB(16, 16, 20)}), 135)

local CircleImg = Instance.new("ImageLabel")
CircleImg.Size = UDim2.new(1, -4, 1, -4)
CircleImg.Position = UDim2.new(0, 2, 0, 2)
CircleImg.BackgroundTransparency = 1
CircleImg.Image = ""
CircleImg.ScaleType = Enum.ScaleType.Crop
CircleImg.ZIndex = 3
CircleImg.Parent = CircleBtn
addCorner(CircleImg, 999)

do
    local url = "https://cdn.upanhlaylink.com/i/RZ1wIk6t.jpg"
    local path = "circle_icon.jpg"
    local okWrite = pcall(function()
        if type(isfile) == "function" and isfile(path) then
            return
        end
        writefile(path, game:HttpGet(url))
    end)
    if okWrite then
        local okAsset, asset = pcall(getcustomasset, path)
        if okAsset and asset then
            CircleImg.Image = asset
        end
    end
end

task.spawn(function()
    while CircleGui.Parent do
        task.wait(2.5)
        if CircleBtn.Visible then
            tween(CircleGlow, 0.7, {BackgroundTransparency = 0.68})
            task.wait(0.7)
            tween(CircleGlow, 0.7, {BackgroundTransparency = 0.82})
        end
    end
end)
CircleBtn.MouseEnter:Connect(function() tween(CircleBtn, 0.25, {Size = UDim2.new(0, 48, 0, 48)}, Enum.EasingStyle.Back) tween(CircleStroke, 0.25, {Transparency = 0}) end)
CircleBtn.MouseLeave:Connect(function() tween(CircleBtn, 0.25, {Size = UDim2.new(0, 44, 0, 44)}, Enum.EasingStyle.Back) tween(CircleStroke, 0.25, {Transparency = 0.15}) end)

TH.CircleGlow = CircleGlow
TH.CircleBtn = CircleBtn
TH.CircleStroke = CircleStroke
TH.CircleBtnGrad = CircleBtnGrad

local savedMainPos = StartPos
local savedShadowPos = StartPos + UDim2.new(0, 4, 0, 6)
local savedGlowPos = StartPos - UDim2.new(0, 6, 0, 6)
local mainOpen = true
TH.mainOpen = true

local function HideMain()
    if not mainOpen then return end
    mainOpen = false
    TH.mainOpen = false
    savedMainPos = MainFrame.Position
    savedShadowPos = Shadow.Position
    savedGlowPos = Glow.Position

    CircleBtn.Visible = true
    CircleGlow.Visible = true
    CircleBtn.Size = UDim2.new(0, 44, 0, 44)
    CircleGlow.Size = UDim2.new(0, 52, 0, 52)
    CircleGlow.BackgroundTransparency = 0.82

    local circleAbs = CircleBtn.AbsolutePosition
    local circleSize = CircleBtn.AbsoluteSize
    local cx = circleAbs.X + circleSize.X / 2
    local cy = circleAbs.Y + circleSize.Y / 2
    local mainW = MainFrame.AbsoluteSize.X
    local mainH = MainFrame.AbsoluteSize.Y
    local targetMain = UDim2.fromOffset(cx - mainW / 2, cy - mainH / 2)
    local targetGlow = UDim2.fromOffset(cx - (mainW + 12) / 2, cy - (mainH + 12) / 2)

    local t = 0.35
    local style = Enum.EasingStyle.Back
    local dir = Enum.EasingDirection.In
    tween(MainFrame, t, {Position = targetMain}, style, dir)
    tween(Shadow, t, {Position = targetMain}, style, dir)
    tween(Glow, t, {Position = targetGlow}, style, dir)
    tween(mainScale, t, {Scale = 0}, style, dir)
    tween(shadowScale, t, {Scale = 0}, style, dir)
    tween(glowScale, t, {Scale = 0}, style, dir)
    task.delay(t + 0.05, function()
        if mainOpen then return end
        MainFrame.Visible = false
        Shadow.Visible = false
        Glow.Visible = false
        CircleBtn.Size = UDim2.new(0, 44, 0, 44)
        CircleGlow.Size = UDim2.new(0, 52, 0, 52)
        CircleGlow.BackgroundTransparency = 0.82
    end)
end
local function ShowMain()
    if mainOpen then return end
    mainOpen = true
    TH.mainOpen = true

    local circleAbs = CircleBtn.AbsolutePosition
    local circleSize = CircleBtn.AbsoluteSize
    local cx = circleAbs.X + circleSize.X / 2
    local cy = circleAbs.Y + circleSize.Y / 2
    local mainW = MainFrame.AbsoluteSize.X
    local mainH = MainFrame.AbsoluteSize.Y
    local fromMain = UDim2.fromOffset(cx - mainW / 2, cy - mainH / 2)
    local fromGlow = UDim2.fromOffset(cx - (mainW + 12) / 2, cy - (mainH + 12) / 2)

    CircleBtn.Visible = false
    CircleGlow.Visible = false

    MainFrame.Position = fromMain
    Shadow.Position = fromMain
    Glow.Position = fromGlow
    mainScale.Scale = 0; shadowScale.Scale = 0; glowScale.Scale = 0
    MainFrame.Visible = true; Shadow.Visible = true; Glow.Visible = true
    local t = 0.45
    local style = Enum.EasingStyle.Back
    tween(MainFrame, t, {Position = savedMainPos}, style)
    tween(Shadow, t, {Position = savedShadowPos}, style)
    tween(Glow, t, {Position = savedGlowPos}, style)
    tween(mainScale, t, {Scale = 1}, style)
    tween(shadowScale, t, {Scale = 1}, style)
    tween(glowScale, t, {Scale = 1}, style)
end
TH.HideMain = HideMain
TH.ShowMain = ShowMain

MinimizeBtn.MouseButton1Click:Connect(function()
    HideMain()
end)

local circleDragging = false
local circleDragInput = nil
local circleDragStart = nil
local circleStartPos = nil
local circleDidMove = false

CircleBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        circleDragInput = input
        circleDragStart = input.Position
        circleStartPos = CircleBtn.Position
        circleDidMove = false
        circleDragging = true
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not circleDragging or input ~= circleDragInput then return end
    local delta = input.Position - circleDragStart
    if delta.Magnitude > 6 then
        circleDidMove = true
        CircleBtn.Position = UDim2.new(circleStartPos.X.Scale, circleStartPos.X.Offset + delta.X, circleStartPos.Y.Scale, circleStartPos.Y.Offset + delta.Y)
        CircleGlow.Position = UDim2.new(CircleBtn.Position.X.Scale, CircleBtn.Position.X.Offset, CircleBtn.Position.Y.Scale, CircleBtn.Position.Y.Offset - 4)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if not circleDragging or input ~= circleDragInput then return end
    circleDragging = false
    circleDragInput = nil
    if not circleDidMove and not mainOpen then
        ShowMain()
    end
    circleDidMove = false
end)

local closeConfirmOpen = false
CloseBtn.MouseButton1Click:Connect(function()
    if closeConfirmOpen then return end
    closeConfirmOpen = true
    local confirm = Instance.new("Frame")
    confirm.Size = UDim2.fromOffset(280, 120)
    confirm.Position = UDim2.new(0.5, -140, 0.5, -60)
    confirm.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    confirm.BorderSizePixel = 0
    confirm.ZIndex = 2000
    confirm.Parent = MainGui
    addCorner(confirm, 10)
    addStroke(confirm, Color3.fromRGB(212, 175, 55), 1.2, 0.3)
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 28)
    title.Position = UDim2.new(0, 10, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "Đóng GUI?"
    title.TextColor3 = Color3.fromRGB(212, 175, 55)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 2001
    title.Parent = confirm
    local msg = Instance.new("TextLabel")
    msg.Size = UDim2.new(1, -20, 0, 40)
    msg.Position = UDim2.new(0, 10, 0, 38)
    msg.BackgroundTransparency = 1
    msg.Text = "Bạn có chắc muốn đóng GUI không?"
    msg.TextColor3 = Color3.fromRGB(200, 200, 210)
    msg.Font = Enum.Font.Gotham
    msg.TextSize = 11
    msg.TextXAlignment = Enum.TextXAlignment.Left
    msg.TextWrapped = true
    msg.ZIndex = 2001
    msg.Parent = confirm
    local yesBtn = Instance.new("TextButton")
    yesBtn.Size = UDim2.fromOffset(120, 30)
    yesBtn.Position = UDim2.new(0, 10, 1, -40)
    yesBtn.BackgroundColor3 = Color3.fromRGB(220, 70, 70)
    yesBtn.Text = "Đóng"
    yesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    yesBtn.Font = Enum.Font.GothamBold
    yesBtn.TextSize = 11
    yesBtn.BorderSizePixel = 0
    yesBtn.AutoButtonColor = false
    yesBtn.ZIndex = 2001
    yesBtn.Parent = confirm
    addCorner(yesBtn, 6)
    local noBtn = Instance.new("TextButton")
    noBtn.Size = UDim2.fromOffset(120, 30)
    noBtn.Position = UDim2.new(1, -130, 1, -40)
    noBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
    noBtn.Text = "Hủy"
    noBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
    noBtn.Font = Enum.Font.GothamBold
    noBtn.TextSize = 11
    noBtn.BorderSizePixel = 0
    noBtn.AutoButtonColor = false
    noBtn.ZIndex = 2001
    noBtn.Parent = confirm
    addCorner(noBtn, 6)
    local function closeConfirm()
        if confirm.Parent then confirm:Destroy() end
        closeConfirmOpen = false
    end
    yesBtn.MouseButton1Click:Connect(function()
        closeConfirm()
        antiTeleportActive = false
        pcall(function() MainGui:Destroy() end)
        pcall(function() CircleGui:Destroy() end)
    end)
    noBtn.MouseButton1Click:Connect(closeConfirm)
end)

local function makeDraggable(handle, frame, shadows, onMoved)
    local dragging = false
    local dragTouchId = nil
    local dragStart = nil
    local startPos = nil
    local function updateDrag(pos)
        if not dragStart or not startPos then return end
        local delta = pos - dragStart
        local newPos = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        frame.Position = newPos
        for _, s in ipairs(shadows or {}) do s.obj.Position = newPos + s.offset end
        if onMoved then onMoved(newPos) end
    end
    handle.InputBegan:Connect(function(input)
        if dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragTouchId = nil
            dragStart = input.Position; startPos = frame.Position
        elseif input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragTouchId = input
            dragStart = input.Position; startPos = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if dragTouchId == nil and input.UserInputType == Enum.UserInputType.MouseMovement then updateDrag(input.Position)
        elseif dragTouchId ~= nil and input == dragTouchId then updateDrag(input.Position) end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if not dragging then return end
        if (dragTouchId == nil and input.UserInputType == Enum.UserInputType.MouseButton1) or (dragTouchId ~= nil and input == dragTouchId) then
            dragging = false; dragTouchId = nil; dragStart = nil; startPos = nil
        end
    end)
end
makeDraggable(TitleBar, MainFrame, {{obj = Shadow, offset = UDim2.new(0, 4, 0, 6)}, {obj = Glow, offset = UDim2.new(0, -6, 0, -6)}}, function(newPos)
    savedMainPos = newPos
    savedShadowPos = newPos + UDim2.new(0, 4, 0, 6)
    savedGlowPos = newPos - UDim2.new(0, 6, 0, 6)
end)

local Hitbox = {
    sources = {},
    store = {},
    order = {"attack", "autohit", "combo", "aim"},
    GAP = 5,
    MIN = 4,
    MAX = 60,
}
TH.Hitbox = Hitbox

function Hitbox.setSource(key, on, size, alpha, target)
    if not key then return end
    local src = Hitbox.sources[key]
    if not src then
        src = {size = 20, alpha = 0}
        Hitbox.sources[key] = src
    end
    src.on = on and true or false
    if size then src.size = math.clamp(size, Hitbox.MIN, Hitbox.MAX) end
    if alpha then src.alpha = math.clamp(alpha, 0, 100) end
    src.target = target
end

local function hitboxSafeSize(size, dist)
    if not dist or dist <= 0 then return size end
    return math.clamp(dist - Hitbox.GAP, math.min(Hitbox.MIN, size), size)
end

local function hitboxRevert(plr)
    local rec = Hitbox.store[plr]
    if not rec then return end
    Hitbox.store[plr] = nil
    local hrp = rec.hrp
    if hrp and hrp.Parent then
        pcall(function()
            hrp.Size = rec.Size
            hrp.Transparency = rec.Transparency
            hrp.Color = rec.Color
            hrp.Material = rec.Material
            hrp.CanCollide = rec.CanCollide
        end)
    end
end

function Hitbox.revertAll()
    local list = {}
    for plr in pairs(Hitbox.store) do table.insert(list, plr) end
    for _, plr in ipairs(list) do pcall(hitboxRevert, plr) end
end

local function hitboxApply(plr, size, alpha, myRoot)
    if not plr or plr == Player then return end
    local ch = plr.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp then
        if Hitbox.store[plr] then pcall(hitboxRevert, plr) end
        return
    end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then
        if Hitbox.store[plr] then pcall(hitboxRevert, plr) end
        return
    end
    local dist = myRoot and (hrp.Position - myRoot.Position).Magnitude or nil
    local s = hitboxSafeSize(size, dist)
    local rec = Hitbox.store[plr]
    if rec and rec.hrp ~= hrp then
        pcall(hitboxRevert, plr)
        rec = nil
    end
    if not rec then
        rec = {
            hrp = hrp,
            Size = hrp.Size,
            Transparency = hrp.Transparency,
            Color = hrp.Color,
            Material = hrp.Material,
            CanCollide = hrp.CanCollide,
        }
        Hitbox.store[plr] = rec
    end
    local vec = Vector3.new(s, s, s)
    if rec.hrp.Size ~= vec then pcall(function() rec.hrp.Size = vec end) end
    if rec.hrp.Transparency ~= alpha then pcall(function() rec.hrp.Transparency = alpha end) end
    if rec.hrp.CanCollide then pcall(function() rec.hrp.CanCollide = false end) end
end

local function hitboxActive()
    for _, key in ipairs(Hitbox.order) do
        local src = Hitbox.sources[key]
        if src and src.on then return src end
    end
    return nil
end

function Hitbox.sync()
    local src = hitboxActive()
    if not src then
        Hitbox.revertAll()
        return
    end
    local myChar = Player.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local alpha = 1 - (math.clamp(src.alpha, 0, 100) / 100)
    local target = src.target
    if type(target) == "function" then
        local ok, res = pcall(target)
        target = ok and res or nil
    end
    local want = {}
    if target then
        if target.Parent and target.Character then want[target] = true end
    else
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= Player then want[plr] = true end
        end
    end
    for plr in pairs(Hitbox.store) do
        if not want[plr] then pcall(hitboxRevert, plr) end
    end
    for plr in pairs(want) do
        pcall(hitboxApply, plr, src.size, alpha, myRoot)
    end
end

task.spawn(function()
    while true do
        pcall(Hitbox.sync)
        task.wait(0.12)
    end
end)

local function ApplyTheme(themeKey)
    if not Themes[themeKey] then return end
    TH.currentTheme = themeKey
    TH._theme = themeKey
    _G.TeungHeuiTheme = themeKey
    local t = Themes[themeKey]

    MainFrame.BackgroundColor3 = t.background
    MainFrame.BackgroundTransparency = t.backgroundTransparency
    MainGrad.Color = seq({0, t.backgroundGrad}, {0.5, t.background}, {1, t.backgroundGrad})
    MainStroke.Color = t.accent
    Glow.BackgroundColor3 = t.glow
    GlowGrad.Color = seq({0, t.glow}, {0.5, t.glowAlt}, {1, t.glow})
    TitleBar.BackgroundColor3 = t.topbar
    TitleBar.BackgroundTransparency = t.topbarTransparency
    TitleGrad.Color = seq({0, t.topbar}, {0.5, t.topbarAccent}, {1, t.topbar})
    TitleCover.BackgroundColor3 = t.topbar
    TitleCover.BackgroundTransparency = t.topbarTransparency
    TitleAccentGrad.Color = seq({0, t.background}, {0.3, t.accent}, {0.5, t.accentLight}, {0.7, t.accent}, {1, t.background})
    TitleText.TextColor3 = t.accent
    TitleTextGrad.Color = seq({0, t.accentLight}, {0.5, t.accent}, {1, t.accentLight})

    Sidebar.BackgroundColor3 = t.tabBackground
    Sidebar.BackgroundTransparency = themeKey == "Glass" and 0.55 or 0.35
    Sidebar.ScrollBarImageColor3 = t.accent
    SidebarStroke.Color = t.elementStroke
    ContentArea.BackgroundColor3 = t.background
    ContentArea.BackgroundTransparency = themeKey == "Glass" and 0.45 or 0.2
    ContentStroke.Color = t.elementStroke

    for k, d in pairs(MenuButtons) do
        if d.active then
            d.btn.BackgroundColor3 = t.accent
            d.btn.TextColor3 = t.tabSelectedText
            d.stroke.Color = t.accentLight
            d.stroke.Transparency = 0
            d.indicator.BackgroundColor3 = t.accent
        else
            d.btn.BackgroundColor3 = t.tabBackground
            d.btn.TextColor3 = t.text
            d.stroke.Color = t.elementStroke
            d.stroke.Transparency = 0.55
            d.indicator.BackgroundColor3 = t.accent
        end
    end
    for _, p in pairs(Pages) do p.ScrollBarImageColor3 = t.accent end

    for _, sl in ipairs(SliderList) do
        sl.frame.BackgroundColor3 = t.elementBackground
        sl.frame.BackgroundTransparency = math.min(1, t.elementTransparency + 0.05)
        sl.label.TextColor3 = t.subText
        sl.track.BackgroundColor3 = t.elementStroke
        sl.fill.BackgroundColor3 = t.accent
        sl.handle.BackgroundColor3 = t.accentLight
        sl.handleStroke.Color = t.accent
        if sl.warnThreshold and sl.getValue() > sl.warnThreshold then
            sl.valueLabel.TextColor3 = Color3.fromRGB(255, 90, 90)
            sl.stroke.Color = Color3.fromRGB(255, 90, 90)
            sl.stroke.Transparency = 0.2
        else
            sl.valueLabel.TextColor3 = t.accent
            sl.stroke.Color = t.elementStroke
            sl.stroke.Transparency = 0.55
        end
    end

    CircleGlow.BackgroundColor3 = t.glow
    CircleBtn.BackgroundColor3 = t.topbar
    CircleBtn.TextColor3 = t.accent
    CircleBtnGrad.Color = seq({0, t.topbarAccent}, {1, t.topbar})
    CircleStroke.Color = t.accent

    local existingBlur = Lighting:FindFirstChild("TeungHeuiBlur")
    if t.blur then
        if not existingBlur then
            local blur = Instance.new("BlurEffect")
            blur.Name = "TeungHeuiBlur"
            blur.Size = 14
            blur.Parent = Lighting
        end
    else
        if existingBlur then existingBlur:Destroy() end
    end

    for _, fn in ipairs(TH.themeRefreshers) do
        pcall(fn, t)
    end
end
TH.ApplyTheme = ApplyTheme

CreateMenuButton("Trang chủ", "Home")
CreateMenuButton("Fight", "Fight")
CreateMenuButton("AIM/COMBO", "Aim")
CreateMenuButton("ESP", "Esp")
CreateMenuButton("Farm", "Farm")
CreateMenuButton("OP", "Op")
CreateMenuButton("Tùy chỉnh", "Customize")
