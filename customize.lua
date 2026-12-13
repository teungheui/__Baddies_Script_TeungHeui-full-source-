local TH = getgenv().TeungHeui
assert(TH and TH.MainGui, "[TH] customize.lua: gui.lua must be loaded first!")

local Players = TH.Players
local Player = TH.Player
local Themes = TH.Themes
local tween = TH.tween
local addCorner = TH.addCorner
local addStroke = TH.addStroke
local addGradient = TH.addGradient
local seq = TH.seq
local CreateSlider = TH.CreateSlider

local CustomizePage = TH.CreatePage("Customize")
local tCustom = Themes[TH.currentTheme]

-- ==== Movement section ====
local MovementHeader = Instance.new("TextLabel")
MovementHeader.Size = UDim2.new(1, 0, 0, 22)
MovementHeader.BackgroundTransparency = 1
MovementHeader.Text = "🏃  Di chuyển"
MovementHeader.TextColor3 = tCustom.accent
MovementHeader.Font = Enum.Font.GothamBold
MovementHeader.TextSize = 13
MovementHeader.TextXAlignment = Enum.TextXAlignment.Left
MovementHeader.ZIndex = 5
MovementHeader.Parent = CustomizePage
MovementHeader.LayoutOrder = 1

local MovementDesc = Instance.new("TextLabel")
MovementDesc.Size = UDim2.new(1, 0, 0, 42)
MovementDesc.BackgroundTransparency = 1
MovementDesc.Text = "⚠ Speed giới hạn 80 để tránh rubberband. Jump > 50 vẫn có thể bị anti-cheat flag. Bật công tắt để áp dụng."
MovementDesc.TextColor3 = Color3.fromRGB(255, 160, 90)
MovementDesc.Font = Enum.Font.Gotham
MovementDesc.TextSize = 11
MovementDesc.TextWrapped = true
MovementDesc.TextXAlignment = Enum.TextXAlignment.Left
MovementDesc.TextYAlignment = Enum.TextYAlignment.Top
MovementDesc.ZIndex = 5
MovementDesc.Parent = CustomizePage
MovementDesc.LayoutOrder = 2

local SpeedSlider = CreateSlider({parent = CustomizePage, name = "Tốc độ chạy", min = 16, max = 80, default = 16, decimals = 0, warnThreshold = 70, hasToggle = true, toggleDefault = false, callback = function(v) end})
SpeedSlider.frame.LayoutOrder = 3
local JumpSlider = CreateSlider({parent = CustomizePage, name = "Lực nhảy", min = 7.2, max = 100, default = 7.2, decimals = 1, warnThreshold = 50, hasToggle = true, toggleDefault = false, callback = function(v) end})
JumpSlider.frame.LayoutOrder = 4

local HitboxHeader = Instance.new("TextLabel")
HitboxHeader.Size = UDim2.new(1, 0, 0, 22)
HitboxHeader.BackgroundTransparency = 1
HitboxHeader.Text = "🥊  Hitbox"
HitboxHeader.TextColor3 = tCustom.accent
HitboxHeader.Font = Enum.Font.GothamBold
HitboxHeader.TextSize = 13
HitboxHeader.TextXAlignment = Enum.TextXAlignment.Left
HitboxHeader.ZIndex = 5
HitboxHeader.Parent = CustomizePage
HitboxHeader.LayoutOrder = 5

local HitboxDesc = Instance.new("TextLabel")
HitboxDesc.Size = UDim2.new(1, 0, 0, 30)
HitboxDesc.BackgroundTransparency = 1
HitboxDesc.Text = "Expand Hitbox: khi đấm, hitbox tự lan sang mọi người trong bán kính Hitbox Size."
HitboxDesc.TextColor3 = tCustom.subText
HitboxDesc.Font = Enum.Font.Gotham
HitboxDesc.TextSize = 10
HitboxDesc.TextWrapped = true
HitboxDesc.TextXAlignment = Enum.TextXAlignment.Left
HitboxDesc.TextYAlignment = Enum.TextYAlignment.Top
HitboxDesc.ZIndex = 5
HitboxDesc.Parent = CustomizePage
HitboxDesc.LayoutOrder = 6

local ExpandHitboxRow = Instance.new("Frame")
ExpandHitboxRow.Size = UDim2.new(1, 0, 0, 30)
ExpandHitboxRow.BackgroundColor3 = tCustom.elementBackground
ExpandHitboxRow.BackgroundTransparency = 0.3
ExpandHitboxRow.BorderSizePixel = 0
ExpandHitboxRow.ZIndex = 5
ExpandHitboxRow.Parent = CustomizePage
ExpandHitboxRow.LayoutOrder = 7
addCorner(ExpandHitboxRow, 6)
addStroke(ExpandHitboxRow, tCustom.elementStroke, 1, 0.4)

local ExpandHitboxLbl = Instance.new("TextLabel")
ExpandHitboxLbl.Size = UDim2.new(1, -60, 1, 0)
ExpandHitboxLbl.Position = UDim2.new(0, 10, 0, 0)
ExpandHitboxLbl.BackgroundTransparency = 1
ExpandHitboxLbl.Text = "🥊  Expand Hitbox"
ExpandHitboxLbl.TextColor3 = tCustom.text
ExpandHitboxLbl.Font = Enum.Font.GothamBold
ExpandHitboxLbl.TextSize = 10
ExpandHitboxLbl.TextXAlignment = Enum.TextXAlignment.Left
ExpandHitboxLbl.ZIndex = 6
ExpandHitboxLbl.Parent = ExpandHitboxRow

local ExpandHitboxStatus = Instance.new("TextLabel")
ExpandHitboxStatus.Size = UDim2.new(0, 40, 1, 0)
ExpandHitboxStatus.Position = UDim2.new(1, -50, 0, 0)
ExpandHitboxStatus.BackgroundTransparency = 1
ExpandHitboxStatus.Text = "OFF"
ExpandHitboxStatus.TextColor3 = tCustom.subText
ExpandHitboxStatus.Font = Enum.Font.GothamBold
ExpandHitboxStatus.TextSize = 9
ExpandHitboxStatus.TextXAlignment = Enum.TextXAlignment.Right
ExpandHitboxStatus.ZIndex = 6
ExpandHitboxStatus.Parent = ExpandHitboxRow

local ExpandHitboxBtn = Instance.new("TextButton")
ExpandHitboxBtn.Size = UDim2.new(1, 0, 1, 0)
ExpandHitboxBtn.BackgroundTransparency = 1
ExpandHitboxBtn.Text = ""
ExpandHitboxBtn.ZIndex = 7
ExpandHitboxBtn.Parent = ExpandHitboxRow

local expandEnabled = false
local expandConn = nil
local auraDistance = 10

local function isMine(obj)
    local myChar = Player.Character
    if not myChar then return false end
    local weld = obj:FindFirstChildWhichIsA("WeldConstraint") or obj:FindFirstChildWhichIsA("Weld") or obj:FindFirstChildWhichIsA("Motor6D")
    if weld and weld.Part0 then
        local model = weld.Part0:FindFirstAncestorWhichIsA("Model")
        if model == myChar then return true end
    end
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("WeldConstraint") or d:IsA("Weld") or d:IsA("Motor6D") then
            local p0 = d.Part0
            if p0 and p0:IsDescendantOf(myChar) then return true end
            if d.Part1 and d.Part1:IsDescendantOf(myChar) then return true end
        end
    end
    return false
end

local function handleExpandHitbox(obj)
    if not expandEnabled then return end
    if obj.Name ~= "Hitbox" then return end
    if not isMine(obj) then return end
    local myChar = Player.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Player and plr.Character then
            local root = plr.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local dist = (root.Position - myRoot.Position).Magnitude
                if dist <= auraDistance then
                    pcall(function() firetouchinterest(obj, root, 0) end)
                end
            end
        end
    end
end

ExpandHitboxBtn.MouseButton1Click:Connect(function()
    expandEnabled = not expandEnabled
    if expandEnabled then
        ExpandHitboxStatus.Text = "ON"
        ExpandHitboxStatus.TextColor3 = Themes[TH.currentTheme].accent
        tween(ExpandHitboxRow, 0.2, {BackgroundTransparency = 0.15})
        local debris = workspace:FindFirstChild("Debris")
        if debris then
            expandConn = debris.ChildAdded:Connect(function(child) task.wait() handleExpandHitbox(child) end)
        else
            expandConn = workspace.DescendantAdded:Connect(function(child) if child.Name == "Hitbox" then task.wait() handleExpandHitbox(child) end end)
        end
    else
        ExpandHitboxStatus.Text = "OFF"
        ExpandHitboxStatus.TextColor3 = Themes[TH.currentTheme].subText
        tween(ExpandHitboxRow, 0.2, {BackgroundTransparency = 0.3})
        if expandConn then expandConn:Disconnect(); expandConn = nil end
    end
end)

local ExpandHitboxSlider = CreateSlider({
    parent = CustomizePage,
    name = "Hitbox Size",
    min = 5, max = 25, default = 10,
    decimals = 0,
    callback = function(v) auraDistance = v end,
})
ExpandHitboxSlider.frame.LayoutOrder = 8

local ThemeHeader = Instance.new("TextLabel")
ThemeHeader.Size = UDim2.new(1, 0, 0, 22)
ThemeHeader.BackgroundTransparency = 1
ThemeHeader.Text = "🎨  Giao diện"
ThemeHeader.TextColor3 = tCustom.accent
ThemeHeader.Font = Enum.Font.GothamBold
ThemeHeader.TextSize = 13
ThemeHeader.TextXAlignment = Enum.TextXAlignment.Left
ThemeHeader.ZIndex = 5
ThemeHeader.Parent = CustomizePage
ThemeHeader.LayoutOrder = 9

local ThemeToggleBtn = Instance.new("TextButton")
ThemeToggleBtn.Size = UDim2.new(1, 0, 0, 28)
ThemeToggleBtn.BackgroundColor3 = tCustom.elementBackground
ThemeToggleBtn.BackgroundTransparency = 0.2
ThemeToggleBtn.Text = "▼  Mở danh sách giao diện"
ThemeToggleBtn.TextColor3 = tCustom.text
ThemeToggleBtn.Font = Enum.Font.GothamBold
ThemeToggleBtn.TextSize = 11
ThemeToggleBtn.TextXAlignment = Enum.TextXAlignment.Left
ThemeToggleBtn.BorderSizePixel = 0
ThemeToggleBtn.AutoButtonColor = false
ThemeToggleBtn.ZIndex = 5
ThemeToggleBtn.Parent = CustomizePage
ThemeToggleBtn.LayoutOrder = 10
addCorner(ThemeToggleBtn, 6)
local ThemeToggleStroke = addStroke(ThemeToggleBtn, tCustom.elementStroke, 1, 0.4)
local ThemeTogglePad = Instance.new("UIPadding"); ThemeTogglePad.PaddingLeft = UDim.new(0, 12); ThemeTogglePad.Parent = ThemeToggleBtn

local ThemeGridContainer = Instance.new("Frame")
ThemeGridContainer.Size = UDim2.new(1, 0, 0, 0)
ThemeGridContainer.ClipsDescendants = true
ThemeGridContainer.BackgroundTransparency = 1
ThemeGridContainer.Visible = false
ThemeGridContainer.ZIndex = 5
ThemeGridContainer.Parent = CustomizePage
ThemeGridContainer.LayoutOrder = 11

local Grid = Instance.new("Frame")
Grid.Size = UDim2.new(1, 0, 0, 210)
Grid.BackgroundTransparency = 1
Grid.ZIndex = 5
Grid.Parent = ThemeGridContainer

local GridLayout = Instance.new("UIGridLayout")
GridLayout.CellSize = UDim2.new(0, 175, 0, 96)
GridLayout.CellPadding = UDim2.new(0, 8, 0, 10)
GridLayout.SortOrder = Enum.SortOrder.LayoutOrder
GridLayout.FillDirectionMaxCells = 2
GridLayout.Parent = Grid

local themeExpanded = false
local function SetThemeExpanded(state)
    themeExpanded = state
    if state then
        ThemeToggleBtn.Text = "▲  Đóng danh sách giao diện"
        ThemeGridContainer.Visible = true
        ThemeGridContainer.Size = UDim2.new(1, 0, 0, 0)
        tween(ThemeGridContainer, 0.3, {Size = UDim2.new(1, 0, 0, 210)}, Enum.EasingStyle.Quart)
    else
        ThemeToggleBtn.Text = "▼  Mở danh sách giao diện"
        local tw = tween(ThemeGridContainer, 0.3, {Size = UDim2.new(1, 0, 0, 0)}, Enum.EasingStyle.Quart)
        tw.Completed:Connect(function() if not themeExpanded then ThemeGridContainer.Visible = false end end)
    end
end
ThemeToggleBtn.MouseButton1Click:Connect(function() SetThemeExpanded(not themeExpanded) end)

local ThemeButtons = {}
local function CreateThemeButton(themeKey, order)
    local t = Themes[themeKey]
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 175, 0, 96)
    btn.BackgroundColor3 = t.background
    btn.Text = ""
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.LayoutOrder = order
    btn.ZIndex = 6
    btn.Parent = Grid
    addCorner(btn, 10)
    local stroke = addStroke(btn, t.elementStroke, 1.5, 0.4)
    local preview = Instance.new("Frame")
    preview.Size = UDim2.new(1, -16, 0, 50)
    preview.Position = UDim2.new(0, 8, 0, 8)
    preview.BackgroundColor3 = t.backgroundGrad
    preview.BackgroundTransparency = t.backgroundTransparency
    preview.BorderSizePixel = 0
    preview.ZIndex = 7
    preview.Parent = btn
    addCorner(preview, 6)
    addGradient(preview, seq({0, t.backgroundGrad}, {1, t.topbar}), 135)
    addStroke(preview, t.elementStroke, 1, 0.5)
    for i, color in ipairs({t.accent, t.topbar, t.text}) do
        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, 8, 0, 8)
        dot.Position = UDim2.new(0, 8 + (i - 1) * 12, 0, 8)
        dot.BackgroundColor3 = color
        dot.BorderSizePixel = 0
        dot.ZIndex = 8
        dot.Parent = preview
        addCorner(dot, 999)
    end
    local stripe = Instance.new("Frame")
    stripe.Size = UDim2.new(1, -16, 0, 3)
    stripe.Position = UDim2.new(0, 8, 1, -11)
    stripe.BackgroundColor3 = t.accent
    stripe.BorderSizePixel = 0
    stripe.ZIndex = 8
    stripe.Parent = preview
    addCorner(stripe, 2)
    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(1, -16, 0, 22)
    nameLbl.Position = UDim2.new(0, 8, 1, -28)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = t.name
    nameLbl.TextColor3 = t.text
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextSize = 11
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.ZIndex = 8
    nameLbl.Parent = btn
    local check = Instance.new("TextLabel")
    check.Size = UDim2.new(0, 20, 0, 20)
    check.Position = UDim2.new(1, -26, 0, 12)
    check.BackgroundColor3 = t.accent
    check.Text = "✓"
    check.TextColor3 = t.tabSelectedText
    check.Font = Enum.Font.GothamBold
    check.TextSize = 12
    check.BorderSizePixel = 0
    check.Visible = false
    check.ZIndex = 9
    check.Parent = btn
    addCorner(check, 999)
    local data = {key = themeKey, btn = btn, stroke = stroke, check = check, active = false}
    table.insert(ThemeButtons, data)
    btn.MouseEnter:Connect(function() if not data.active then tween(stroke, 0.2, {Transparency = 0, Color = Themes[TH.currentTheme].accent}) tween(btn, 0.2, {Size = UDim2.new(0, 178, 0, 99)}, Enum.EasingStyle.Back) end end)
    btn.MouseLeave:Connect(function() if not data.active then tween(stroke, 0.2, {Transparency = 0.4, Color = Themes[TH.currentTheme].elementStroke}) tween(btn, 0.2, {Size = UDim2.new(0, 175, 0, 96)}, Enum.EasingStyle.Back) end end)
    btn.MouseButton1Click:Connect(function() TH.ApplyTheme(themeKey) task.wait(0.15) SetThemeExpanded(false) end)
    return data
end

for i, key in ipairs(TH.ThemeOrder) do CreateThemeButton(key, i) end

table.insert(TH.themeRefreshers, function(t)
    MovementHeader.TextColor3 = t.accent
    MovementDesc.TextColor3 = t.subText
    HitboxHeader.TextColor3 = t.accent
    HitboxDesc.TextColor3 = t.subText
    ExpandHitboxRow.BackgroundColor3 = t.elementBackground
    ExpandHitboxLbl.TextColor3 = t.text
    ExpandHitboxStatus.TextColor3 = t.subText
    ThemeHeader.TextColor3 = t.accent
    ThemeToggleBtn.BackgroundColor3 = t.elementBackground
    ThemeToggleBtn.TextColor3 = t.text
    ThemeToggleStroke.Color = t.elementStroke
    for _, d in ipairs(ThemeButtons) do
        if d.key == TH.currentTheme then
            d.active = true
            d.check.Visible = true
            d.check.BackgroundColor3 = t.accent
            d.check.TextColor3 = t.tabSelectedText
            tween(d.stroke, 0.25, {Color = t.accent, Transparency = 0, Thickness = 2.5})
        else
            d.active = false
            d.check.Visible = false
            tween(d.stroke, 0.25, {Color = Themes[d.key].elementStroke, Transparency = 0.4, Thickness = 1.5})
        end
    end
end)
