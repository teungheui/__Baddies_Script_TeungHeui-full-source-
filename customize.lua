local TH = getgenv().TeungHeui
assert(TH and TH.MainGui, "")

local Players = TH.Players
local Player = TH.Player
local RunService = TH.RunService
local Themes = TH.Themes
local tween = TH.tween
local addCorner = TH.addCorner
local addStroke = TH.addStroke
local addGradient = TH.addGradient
local seq = TH.seq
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

local BASE_GUI_W = 100
local BASE_GUI_H = 44
local BASE_CORNER = 10
local BASE_STROKE = 2

local afkGuiSize = 100
local afkGuiAlpha = 5

local function applyGuiLook(frame, w, alphaPct)
    if not frame or not frame.Parent then return end
    local scale = w / BASE_GUI_W
    local a = math.clamp(alphaPct / 100, 0, 1)
    frame.Size = UDim2.new(0, w, 0, math.floor(BASE_GUI_H * scale))
    frame.BackgroundTransparency = a
    for _, d in ipairs(frame:GetDescendants()) do
        if d:IsA("UICorner") then
            d.CornerRadius = UDim.new(0, math.floor(BASE_CORNER * scale))
        elseif d:IsA("UIStroke") then
            local baseT = d:GetAttribute("TH_BaseTransparency")
            if not baseT then
                baseT = d.Transparency
                d:SetAttribute("TH_BaseTransparency", baseT)
            end
            d.Thickness = math.max(1, BASE_STROKE * scale)
            d.Transparency = math.clamp(baseT + a * (1 - baseT), 0, 1)
        elseif d:IsA("TextButton") or d:IsA("TextLabel") then
            if d.TextSize and d.TextSize > 0 then
                local base = d:GetAttribute("TH_BaseTextSize")
                if not base then
                    base = d.TextSize
                    d:SetAttribute("TH_BaseTextSize", base)
                end
                d.TextSize = math.max(6, math.floor(base * scale))
            end
            local baseTT = d:GetAttribute("TH_BaseTextTransparency")
            if not baseTT then
                baseTT = d.TextTransparency
                d:SetAttribute("TH_BaseTextTransparency", baseTT)
            end
            d.TextTransparency = math.clamp(baseTT + a * (1 - baseTT), 0, 1)
        end
    end
end

local afkRunning = false
local afkStartTime = 0
local afkAccumulated = 0
local afkKickCount = 0
local afkIdledConn = nil

local AFKRow = Instance.new("Frame")
AFKRow.Size = UDim2.new(1, 0, 0, 30)
AFKRow.BackgroundColor3 = tCustom.elementBackground
AFKRow.BackgroundTransparency = 0.3
AFKRow.BorderSizePixel = 0
AFKRow.ZIndex = 5
AFKRow.Parent = CustomizePage
AFKRow.LayoutOrder = 11
addCorner(AFKRow, 6)
addStroke(AFKRow, tCustom.elementStroke, 1, 0.4)

local AFKTitle = Instance.new("TextLabel")
AFKTitle.Size = UDim2.new(1, -60, 1, 0)
AFKTitle.Position = UDim2.new(0, 10, 0, 0)
AFKTitle.BackgroundTransparency = 1
AFKTitle.Text = "💤  Anti-AFK"
AFKTitle.TextColor3 = tCustom.text
AFKTitle.Font = Enum.Font.GothamBold
AFKTitle.TextSize = 10
AFKTitle.TextXAlignment = Enum.TextXAlignment.Left
AFKTitle.ZIndex = 6
AFKTitle.Parent = AFKRow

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

local afkHubGui = nil
local afkHubFrame = nil
local afkHubBtn = nil
local afkHubStroke = nil
local afkGuiVisible = false
local afkEnabled = false
local savedAfkPos = UDim2.new(0.5, -50, 0.5, -22)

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

local function SyncAfkHub()
    if not afkHubBtn or not afkHubFrame or not afkHubStroke then return end
    afkHubBtn.Text = afkEnabled and "ON" or "OFF"
    if afkEnabled then
        tween(afkHubFrame, 0.2, {BackgroundColor3 = Color3.fromRGB(30, 40, 30)})
        tween(afkHubStroke, 0.2, {Color = Color3.fromRGB(100, 255, 100), Transparency = 0.05})
        afkHubBtn.TextColor3 = Color3.fromRGB(100, 255, 100)
    else
        tween(afkHubFrame, 0.2, {BackgroundColor3 = Color3.fromRGB(24, 24, 29)})
        tween(afkHubStroke, 0.2, {Color = Color3.fromRGB(212, 175, 55), Transparency = 0.35})
        afkHubBtn.TextColor3 = Color3.fromRGB(212, 175, 55)
    end
end

local function CreateAfkHubGui()
    if afkHubGui and afkHubGui.Parent then return afkHubGui end

    local gui = Instance.new("ScreenGui")
    gui.Name = "AfkHub"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = Player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 100, 0, 44)
    frame.Position = savedAfkPos
    frame.BackgroundColor3 = Color3.fromRGB(24, 24, 29)
    frame.BackgroundTransparency = 0.05
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Parent = gui
    addCorner(frame, 10)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(212, 175, 55)
    stroke.Thickness = 2
    stroke.Transparency = 0.35
    stroke.Parent = frame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = afkEnabled and "ON" or "OFF"
    btn.TextColor3 = afkEnabled and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(212, 175, 55)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Parent = frame

    local dragHint = Instance.new("TextLabel")
    dragHint.Size = UDim2.new(0, 12, 0, 12)
    dragHint.Position = UDim2.new(1, -14, 0, 2)
    dragHint.BackgroundTransparency = 1
    dragHint.Text = "💤"
    dragHint.TextColor3 = Color3.fromRGB(155, 155, 165)
    dragHint.Font = Enum.Font.GothamBold
    dragHint.TextSize = 9
    dragHint.Parent = frame

    local timeLbl = Instance.new("TextLabel")
    timeLbl.Size = UDim2.new(1, 0, 0, 12)
    timeLbl.Position = UDim2.new(0, 0, 1, 2)
    timeLbl.BackgroundTransparency = 1
    timeLbl.Text = "00:00:00  •  Kick: 0"
    timeLbl.TextColor3 = Color3.fromRGB(155, 155, 165)
    timeLbl.Font = Enum.Font.Gotham
    timeLbl.TextSize = 8
    timeLbl.Parent = frame

    local dragging, dragInput, dragStart, startPos, didMove = false, nil, nil, nil, false

    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
            dragStart = input.Position
            startPos = frame.Position
            didMove = false
            dragging = true
        end
    end)

    TH.UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            if delta.Magnitude > 5 then
                didMove = true
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                savedAfkPos = frame.Position
            end
        end
    end)

    TH.UserInputService.InputEnded:Connect(function(input)
        if input == dragInput then
            local wasClick = not didMove
            dragging = false
            dragInput = nil
            if wasClick then
                if afkEnabled then
                    afkAccumulated = getAFKElapsed()
                    afkEnabled = false
                    afkRunning = false
                else
                    afkEnabled = true
                    afkRunning = true
                    afkStartTime = os.time()
                end
                SyncAfkHub()
            end
        end
    end)

    afkHubGui = gui
    afkHubFrame = frame
    afkHubBtn = btn
    afkHubStroke = stroke
    applyGuiLook(frame, afkGuiSize, afkGuiAlpha)
    SyncAfkHub()
    return gui
end

local afkSizeSlider = TH.CreateSlider({
    parent = CustomizePage,
    name = "Size GUI (AFK)",
    min = 60, max = 200, default = afkGuiSize, decimals = 0,
    callback = function(v)
        afkGuiSize = v
        if afkHubFrame then
            applyGuiLook(afkHubFrame, afkGuiSize, afkGuiAlpha)
        end
    end,
})
afkSizeSlider.frame.LayoutOrder = 12
afkSizeSlider.frame.Visible = afkGuiVisible

local afkAlphaSlider = TH.CreateSlider({
    parent = CustomizePage,
    name = "Độ đậm GUI (AFK)",
    min = 0, max = 100, default = afkGuiAlpha, decimals = 0, suffix = "%",
    callback = function(v)
        afkGuiAlpha = v
        if afkHubFrame then
            applyGuiLook(afkHubFrame, afkGuiSize, afkGuiAlpha)
        end
    end,
})
afkAlphaSlider.frame.LayoutOrder = 13
afkAlphaSlider.frame.Visible = afkGuiVisible

local function UpdateAFKVisuals()
    local t = Themes[TH.currentTheme]
    if afkEnabled then
        tween(AFKSwitch, 0.15, {BackgroundColor3 = t.accent})
        tween(AFKKnob, 0.15, {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
        AFKTitle.TextColor3 = t.accent
    else
        tween(AFKSwitch, 0.15, {BackgroundColor3 = Color3.fromRGB(60, 60, 70)})
        tween(AFKKnob, 0.15, {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(200, 200, 200)})
        AFKTitle.TextColor3 = t.text
    end
    afkSizeSlider.frame.Visible = afkGuiVisible
    afkAlphaSlider.frame.Visible = afkGuiVisible
end

AFKSwitch.MouseButton1Click:Connect(function()
    afkGuiVisible = not afkGuiVisible
    if afkGuiVisible then
        CreateAfkHubGui()
        if afkHubGui then afkHubGui.Enabled = true end
    else
        if afkHubGui then afkHubGui.Enabled = false end
    end
    UpdateAFKVisuals()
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
        if afkHubGui and afkHubGui.Parent then
            local timeLbl = afkHubGui:FindFirstChild("timeLbl", true)
            if not timeLbl then
                for _, d in ipairs(afkHubGui:GetDescendants()) do
                    if d:IsA("TextLabel") and d.Text:find("Kick") then
                        timeLbl = d
                        break
                    end
                end
            end
            if timeLbl then
                timeLbl.Text = formatAFKTime(elapsed) .. "  •  Kick: " .. tostring(afkKickCount)
            end
        end
        task.wait(1)
    end
end)

UpdateAFKVisuals()

table.insert(TH.themeRefreshers, function(t)
    MovementHeader.TextColor3 = t.accent
    HitboxHeader.TextColor3 = t.accent
    ExpandHitboxRow.BackgroundColor3 = t.elementBackground
    ExpandHitboxLbl.TextColor3 = t.text
    ExpandHitboxStatus.TextColor3 = t.subText
    AFKDivider.BackgroundColor3 = t.elementStroke
    AFKHeader.TextColor3 = t.accent
    AFKRow.BackgroundColor3 = t.elementBackground
    AFKTitle.TextColor3 = afkEnabled and t.accent or t.text
end)
