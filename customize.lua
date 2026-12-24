local TH = getgenv().TeungHeui
assert(TH and TH.MainGui, "")

local Players = TH.Players
local Player = TH.Player
local Themes = TH.Themes
local tween = TH.tween
local addCorner = TH.addCorner
local addStroke = TH.addStroke
local CreateSlider = TH.CreateSlider
local VirtualUser = game:GetService("VirtualUser")

local CustomizePage = TH.CreatePage("Customize")
local tCustom = Themes[TH.currentTheme]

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

local AFKDivider = Instance.new("Frame")
AFKDivider.Size = UDim2.new(1, 0, 0, 1)
AFKDivider.BackgroundColor3 = tCustom.elementStroke
AFKDivider.BackgroundTransparency = 0.3
AFKDivider.BorderSizePixel = 0
AFKDivider.ZIndex = 5
AFKDivider.Parent = CustomizePage
AFKDivider.LayoutOrder = 9

local AFKHeader = Instance.new("TextLabel")
AFKHeader.Size = UDim2.new(1, 0, 0, 22)
AFKHeader.BackgroundTransparency = 1
AFKHeader.Text = "💤  AFK"
AFKHeader.TextColor3 = tCustom.accent
AFKHeader.Font = Enum.Font.GothamBold
AFKHeader.TextSize = 13
AFKHeader.TextXAlignment = Enum.TextXAlignment.Left
AFKHeader.ZIndex = 5
AFKHeader.Parent = CustomizePage
AFKHeader.LayoutOrder = 10

local afkRunning = false
local afkStartTime = 0
local afkAccumulated = 0
local afkKickCount = 0
local afkIdledConn = nil

local AFKRow = Instance.new("Frame")
AFKRow.Size = UDim2.new(1, 0, 0, 44)
AFKRow.BackgroundColor3 = tCustom.elementBackground
AFKRow.BackgroundTransparency = 0.3
AFKRow.BorderSizePixel = 0
AFKRow.ZIndex = 5
AFKRow.Parent = CustomizePage
AFKRow.LayoutOrder = 11
addCorner(AFKRow, 6)
addStroke(AFKRow, tCustom.elementStroke, 1, 0.4)

local AFKTitle = Instance.new("TextLabel")
AFKTitle.Size = UDim2.new(1, -60, 0, 18)
AFKTitle.Position = UDim2.new(0, 10, 0, 4)
AFKTitle.BackgroundTransparency = 1
AFKTitle.Text = "💤  Anti-AFK"
AFKTitle.TextColor3 = tCustom.text
AFKTitle.Font = Enum.Font.GothamBold
AFKTitle.TextSize = 10
AFKTitle.TextXAlignment = Enum.TextXAlignment.Left
AFKTitle.ZIndex = 6
AFKTitle.Parent = AFKRow

local AFKSub = Instance.new("TextLabel")
AFKSub.Size = UDim2.new(1, -60, 0, 14)
AFKSub.Position = UDim2.new(0, 10, 0, 22)
AFKSub.BackgroundTransparency = 1
AFKSub.Text = "00:00:00  •  Kick: 0"
AFKSub.TextColor3 = tCustom.subText
AFKSub.Font = Enum.Font.Gotham
AFKSub.TextSize = 9
AFKSub.TextXAlignment = Enum.TextXAlignment.Left
AFKSub.ZIndex = 6
AFKSub.Parent = AFKRow

local AFKSwitch = Instance.new("TextButton")
AFKSwitch.Size = UDim2.new(0, 34, 0, 18)
AFKSwitch.Position = UDim2.new(1, -44, 0.5, -9)
AFKSwitch.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
AFKSwitch.Text = ""
AFKSwitch.BorderSizePixel = 0
AFKSwitch.AutoButtonColor = false
AFKSwitch.ZIndex = 10
AFKSwitch.Parent = AFKRow
addCorner(AFKSwitch, 9)

local AFKKnob = Instance.new("Frame")
AFKKnob.Size = UDim2.new(0, 14, 0, 14)
AFKKnob.Position = UDim2.new(0, 2, 0.5, -7)
AFKKnob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
AFKKnob.BorderSizePixel = 0
AFKKnob.ZIndex = 11
AFKKnob.Parent = AFKSwitch
addCorner(AFKKnob, 7)

local function formatAFKTime(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = math.floor(sec % 60)
    return string.format("%02d:%02d:%02d", h, m, s)
end

local function getAFKElapsed()
    if afkRunning then
        return afkAccumulated + (os.time() - afkStartTime)
    else
        return afkAccumulated
    end
end

local function updateAFKVisuals()
    local t = Themes[TH.currentTheme]
    if afkRunning then
        tween(AFKSwitch, 0.15, {BackgroundColor3 = t.accent})
        tween(AFKKnob, 0.15, {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
        AFKTitle.TextColor3 = t.accent
        tween(AFKRow, 0.2, {BackgroundTransparency = 0.15})
    else
        tween(AFKSwitch, 0.15, {BackgroundColor3 = Color3.fromRGB(60, 60, 70)})
        tween(AFKKnob, 0.15, {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(200, 200, 200)})
        AFKTitle.TextColor3 = t.text
        tween(AFKRow, 0.2, {BackgroundTransparency = 0.3})
    end
end

local function startAFK()
    if afkRunning then return end
    afkRunning = true
    afkStartTime = os.time()
    updateAFKVisuals()
end

local function stopAFK()
    if not afkRunning then return end
    afkAccumulated = getAFKElapsed()
    afkRunning = false
    updateAFKVisuals()
end

AFKSwitch.MouseButton1Click:Connect(function()
    if afkRunning then
        stopAFK()
    else
        startAFK()
    end
end)

afkIdledConn = Player.Idled:Connect(function()
    if not afkRunning then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
    afkKickCount = afkKickCount + 1
end)

task.spawn(function()
    while TH.MainGui and TH.MainGui.Parent do
        local elapsed = getAFKElapsed()
        AFKSub.Text = formatAFKTime(elapsed) .. "  •  Kick: " .. tostring(afkKickCount)
        task.wait(1)
    end
end)

updateAFKVisuals()

table.insert(TH.themeRefreshers, function(t)
    MovementHeader.TextColor3 = t.accent
    HitboxHeader.TextColor3 = t.accent
    ExpandHitboxRow.BackgroundColor3 = t.elementBackground
    ExpandHitboxLbl.TextColor3 = t.text
    ExpandHitboxStatus.TextColor3 = t.subText
    AFKDivider.BackgroundColor3 = t.elementStroke
    AFKHeader.TextColor3 = t.accent
    AFKRow.BackgroundColor3 = t.elementBackground
    AFKTitle.TextColor3 = afkRunning and t.accent or t.text
    AFKSub.TextColor3 = t.subText
    if afkRunning then
        AFKSwitch.BackgroundColor3 = t.accent
        AFKKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    else
        AFKSwitch.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
        AFKKnob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    end
end)
