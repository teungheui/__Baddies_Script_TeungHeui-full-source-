local genv = (typeof(getgenv) == "function" and getgenv()) or _G
if not genv.TeungHeui then genv.TeungHeui = {} end
local TH = genv.TeungHeui

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

for _, g in ipairs(PlayerGui:GetChildren()) do
    if g.Name == "TeungHeuiLoadOverlay" then g:Destroy() end
end

local LoadGui = Instance.new("ScreenGui")
LoadGui.Name = "TeungHeuiLoadOverlay"
LoadGui.ResetOnSpawn = false
LoadGui.IgnoreGuiInset = true
LoadGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
LoadGui.DisplayOrder = 999999
LoadGui.Parent = PlayerGui

local Backdrop = Instance.new("Frame")
Backdrop.Size = UDim2.new(1, 0, 1, 0)
Backdrop.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
Backdrop.BackgroundTransparency = 0
Backdrop.BorderSizePixel = 0
Backdrop.ZIndex = 1
Backdrop.Parent = LoadGui

local BackdropGrad = Instance.new("UIGradient")
BackdropGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 20, 26)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 10, 12)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 20, 26)),
})
BackdropGrad.Rotation = 135
BackdropGrad.Parent = Backdrop

local Glow = Instance.new("Frame")
Glow.Size = UDim2.new(0, 520, 0, 220)
Glow.Position = UDim2.new(0.5, -260, 0.5, -110)
Glow.BackgroundColor3 = Color3.fromRGB(212, 175, 55)
Glow.BackgroundTransparency = 0.92
Glow.BorderSizePixel = 0
Glow.ZIndex = 2
Glow.Parent = LoadGui
local GlowCorner = Instance.new("UICorner")
GlowCorner.CornerRadius = UDim.new(0, 24)
GlowCorner.Parent = Glow
local GlowGrad = Instance.new("UIGradient")
GlowGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(212, 175, 55)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(140, 90, 200)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 175, 55)),
})
GlowGrad.Rotation = 45
GlowGrad.Parent = Glow

local Panel = Instance.new("Frame")
Panel.Size = UDim2.new(0, 500, 0, 200)
Panel.Position = UDim2.new(0.5, -250, 0.5, -100)
Panel.BackgroundColor3 = Color3.fromRGB(24, 24, 29)
Panel.BackgroundTransparency = 0.05
Panel.BorderSizePixel = 0
Panel.ZIndex = 3
Panel.Parent = LoadGui
local PanelCorner = Instance.new("UICorner")
PanelCorner.CornerRadius = UDim.new(0, 18)
PanelCorner.Parent = Panel
local PanelStroke = Instance.new("UIStroke")
PanelStroke.Color = Color3.fromRGB(212, 175, 55)
PanelStroke.Thickness = 1.5
PanelStroke.Transparency = 0.3
PanelStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
PanelStroke.Parent = Panel

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 0, 34)
Title.Position = UDim2.new(0, 20, 0, 18)
Title.BackgroundTransparency = 1
Title.Text = "Teh Community"
Title.TextColor3 = Color3.fromRGB(212, 175, 55)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 22
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 4
Title.Parent = Panel

local SubTitle = Instance.new("TextLabel")
SubTitle.Size = UDim2.new(1, -40, 0, 18)
SubTitle.Position = UDim2.new(0, 20, 0, 50)
SubTitle.BackgroundTransparency = 1
SubTitle.Text = "Đang khởi tạo..."
SubTitle.TextColor3 = Color3.fromRGB(155, 155, 165)
SubTitle.Font = Enum.Font.Gotham
SubTitle.TextSize = 11
SubTitle.TextXAlignment = Enum.TextXAlignment.Left
SubTitle.ZIndex = 4
SubTitle.Parent = Panel

local FileLabel = Instance.new("TextLabel")
FileLabel.Size = UDim2.new(1, -110, 0, 20)
FileLabel.Position = UDim2.new(0, 20, 0, 86)
FileLabel.BackgroundTransparency = 1
FileLabel.Text = "Đang tải: —"
FileLabel.TextColor3 = Color3.fromRGB(245, 245, 248)
FileLabel.Font = Enum.Font.GothamBold
FileLabel.TextSize = 12
FileLabel.TextXAlignment = Enum.TextXAlignment.Left
FileLabel.ZIndex = 4
FileLabel.Parent = Panel

local PercentLabel = Instance.new("TextLabel")
PercentLabel.Size = UDim2.new(0, 80, 0, 20)
PercentLabel.Position = UDim2.new(1, -100, 0, 86)
PercentLabel.BackgroundTransparency = 1
PercentLabel.Text = "0%"
PercentLabel.TextColor3 = Color3.fromRGB(212, 175, 55)
PercentLabel.Font = Enum.Font.GothamBold
PercentLabel.TextSize = 12
PercentLabel.TextXAlignment = Enum.TextXAlignment.Right
PercentLabel.ZIndex = 4
PercentLabel.Parent = Panel

local BarBg = Instance.new("Frame")
BarBg.Size = UDim2.new(1, -40, 0, 8)
BarBg.Position = UDim2.new(0, 20, 0, 116)
BarBg.BackgroundColor3 = Color3.fromRGB(55, 55, 63)
BarBg.BorderSizePixel = 0
BarBg.ZIndex = 4
BarBg.Parent = Panel
local BarBgCorner = Instance.new("UICorner")
BarBgCorner.CornerRadius = UDim.new(0, 4)
BarBgCorner.Parent = BarBg

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.BackgroundColor3 = Color3.fromRGB(212, 175, 55)
BarFill.BorderSizePixel = 0
BarFill.ZIndex = 5
BarFill.Parent = BarBg
local BarFillCorner = Instance.new("UICorner")
BarFillCorner.CornerRadius = UDim.new(0, 4)
BarFillCorner.Parent = BarFill
local BarFillGrad = Instance.new("UIGradient")
BarFillGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 215, 120)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 175, 55)),
})
BarFillGrad.Parent = BarFill

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -40, 0, 18)
StatusLabel.Position = UDim2.new(0, 20, 0, 140)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Vui lòng chờ..."
StatusLabel.TextColor3 = Color3.fromRGB(155, 155, 165)
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 10
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.ZIndex = 4
StatusLabel.Parent = Panel

local Spinner = Instance.new("Frame")
Spinner.Size = UDim2.new(0, 10, 0, 10)
Spinner.Position = UDim2.new(1, -30, 0, 144)
Spinner.BackgroundColor3 = Color3.fromRGB(212, 175, 55)
Spinner.BorderSizePixel = 0
Spinner.ZIndex = 4
Spinner.Parent = Panel
local SpinnerCorner = Instance.new("UICorner")
SpinnerCorner.CornerRadius = UDim.new(0, 5)
SpinnerCorner.Parent = Spinner

task.spawn(function()
    while LoadGui.Parent do
        local t = TweenService:Create(Spinner, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {BackgroundTransparency = 0.7})
        t:Play()
        t.Completed:Wait()
        if not LoadGui.Parent then break end
        local t2 = TweenService:Create(Spinner, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {BackgroundTransparency = 0})
        t2:Play()
        t2.Completed:Wait()
    end
end)

local LoadState = {total = 0, done = 0, failed = 0, current = ""}

local function refreshUI()
    FileLabel.Text = "Đang tải: " .. (LoadState.current ~= "" and LoadState.current or "—")
    local pct = LoadState.total > 0 and math.clamp(LoadState.done / LoadState.total, 0, 1) or 0
    PercentLabel.Text = string.format("%d%%", math.floor(pct * 100))
    TweenService:Create(BarFill, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(pct, 0, 1, 0)}):Play()
end

TH.Load = TH.Load or {}
TH.Load.state = LoadState

function TH.Load.setStatus(text, color)
    StatusLabel.Text = text
    StatusLabel.TextColor3 = color or Color3.fromRGB(155, 155, 165)
end

function TH.Load.setFile(name)
    LoadState.current = name or ""
    refreshUI()
end

function TH.Load.start(files)
    LoadState.total = #(files or {})
    LoadState.done = 0
    LoadState.failed = 0
    LoadState.current = ""
    refreshUI()
    TH.Load.setStatus("Bắt đầu tải...", nil)
end

function TH.Load.step(name)
    LoadState.current = name or ""
    LoadState.done = LoadState.done + 1
    refreshUI()
end

function TH.Load.fail(name)
    LoadState.failed = LoadState.failed + 1
    TH.Load.setStatus("Lỗi: " .. name, Color3.fromRGB(255, 90, 90))
end

function TH.Load.finish()
    LoadState.current = ""
    PercentLabel.Text = "100%"
    TweenService:Create(BarFill, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 1, 0)}):Play()
    TH.Load.setStatus("Hoàn tất!", Color3.fromRGB(120, 255, 140))
    task.wait(0.5)
    if not LoadGui.Parent then return end
    TweenService:Create(Backdrop, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
    TweenService:Create(Panel, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {BackgroundTransparency = 1, Position = UDim2.new(0.5, -250, 0.5, -140)}):Play()
    TweenService:Create(Glow, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
    for _, d in ipairs(Panel:GetDescendants()) do
        if d:IsA("TextLabel") then
            TweenService:Create(d, TweenInfo.new(0.25), {TextTransparency = 1}):Play()
        end
    end
    TweenService:Create(PanelStroke, TweenInfo.new(0.35), {Transparency = 1}):Play()
    TweenService:Create(BarBg, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
    TweenService:Create(BarFill, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
    task.wait(0.4)
    if LoadGui.Parent then LoadGui:Destroy() end
end

TH.Load.setTheme = function(t)
    Backdrop.BackgroundColor3 = t.background
    BackdropGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, t.backgroundGrad),
        ColorSequenceKeypoint.new(0.5, t.background),
        ColorSequenceKeypoint.new(1, t.backgroundGrad),
    })
    Glow.BackgroundColor3 = t.glow
    GlowGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, t.glow),
        ColorSequenceKeypoint.new(0.5, t.glowAlt),
        ColorSequenceKeypoint.new(1, t.glow),
    })
    Panel.BackgroundColor3 = t.elementBackground
    PanelStroke.Color = t.accent
    Title.TextColor3 = t.accent
    SubTitle.TextColor3 = t.subText
    FileLabel.TextColor3 = t.text
    PercentLabel.TextColor3 = t.accent
    BarBg.BackgroundColor3 = t.elementStroke
    BarFill.BackgroundColor3 = t.accent
    BarFillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, t.accentLight),
        ColorSequenceKeypoint.new(1, t.accent),
    })
    StatusLabel.TextColor3 = t.subText
    Spinner.BackgroundColor3 = t.accent
end
