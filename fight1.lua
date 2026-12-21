local TH = getgenv().TeungHeui
assert(TH and TH.MainGui, "")

local Players = TH.Players
local Player = TH.Player
local RunService = TH.RunService
local Themes = TH.Themes
local tween = TH.tween
local addCorner = TH.addCorner
local addStroke = TH.addStroke

local FightPage = TH.CreatePage("Fight")
local tFight = Themes[TH.currentTheme]

local BASE_GUI_W = 100
local BASE_GUI_H = 44
local BASE_CORNER = 10
local BASE_STROKE = 2

local autoAttackGuiSize = 100
local autoAttackGuiAlpha = 5

local function setSliderEnabled(slider, enabled)
    if not slider or not slider.frame then return end
    slider._disabled = not enabled
    slider.frame.Active = enabled
    for _, d in ipairs(slider.frame:GetDescendants()) do
        if d:IsA("GuiButton") then
            d.Active = enabled
            d.Selectable = enabled
        end
        if d:IsA("TextLabel") then
            d.TextTransparency = enabled and 0 or 0.6
        end
    end
    for _, key in ipairs({"knob", "fill", "track", "bar", "handle"}) do
        local part = slider[key]
        if part and part:IsA("GuiObject") then
            part.Active = enabled
            for _, d in ipairs(part:GetDescendants()) do
                if d:IsA("GuiButton") then d.Active = enabled end
            end
        end
    end
end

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

local FightHeader = Instance.new("TextLabel")
FightHeader.Size = UDim2.new(1, 0, 0, 20)
FightHeader.BackgroundTransparency = 1
FightHeader.Text = "⚔  FIGHT"
FightHeader.TextColor3 = tFight.accent
FightHeader.Font = Enum.Font.GothamBold
FightHeader.TextSize = 12
FightHeader.TextXAlignment = Enum.TextXAlignment.Left
FightHeader.ZIndex = 5
FightHeader.Parent = FightPage
FightHeader.LayoutOrder = 1

local AutoHitRow = Instance.new("Frame")
AutoHitRow.Size = UDim2.new(1, 0, 0, 30)
AutoHitRow.BackgroundColor3 = tFight.elementBackground
AutoHitRow.BackgroundTransparency = 0.3
AutoHitRow.BorderSizePixel = 0
AutoHitRow.ZIndex = 5
AutoHitRow.Parent = FightPage
AutoHitRow.LayoutOrder = 2
addCorner(AutoHitRow, 6)
addStroke(AutoHitRow, tFight.elementStroke, 1, 0.4)

local AutoHitLbl = Instance.new("TextLabel")
AutoHitLbl.Size = UDim2.new(1, -90, 1, 0)
AutoHitLbl.Position = UDim2.new(0, 10, 0, 0)
AutoHitLbl.BackgroundTransparency = 1
AutoHitLbl.Text = "🤜🏻  Auto Đánh"
AutoHitLbl.TextColor3 = tFight.text
AutoHitLbl.Font = Enum.Font.GothamBold
AutoHitLbl.TextSize = 10
AutoHitLbl.TextXAlignment = Enum.TextXAlignment.Left
AutoHitLbl.ZIndex = 5
AutoHitLbl.Active = false
AutoHitLbl.Parent = AutoHitRow

local AutoHitSwitch = Instance.new("TextButton")
AutoHitSwitch.Size = UDim2.new(0, 34, 0, 18)
AutoHitSwitch.Position = UDim2.new(1, -80, 0.5, -9)
AutoHitSwitch.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
AutoHitSwitch.Text = ""
AutoHitSwitch.BorderSizePixel = 0
AutoHitSwitch.AutoButtonColor = false
AutoHitSwitch.ZIndex = 10
AutoHitSwitch.Parent = AutoHitRow
addCorner(AutoHitSwitch, 9)

local AutoHitKnob = Instance.new("Frame")
AutoHitKnob.Size = UDim2.new(0, 14, 0, 14)
AutoHitKnob.Position = UDim2.new(0, 2, 0.5, -7)
AutoHitKnob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
AutoHitKnob.BorderSizePixel = 0
AutoHitKnob.ZIndex = 11
AutoHitKnob.Parent = AutoHitSwitch
addCorner(AutoHitKnob, 7)

local AutoHitLockBtn = Instance.new("TextButton")
AutoHitLockBtn.Size = UDim2.new(0, 24, 0, 24)
AutoHitLockBtn.Position = UDim2.new(1, -34, 0.5, -12)
AutoHitLockBtn.BackgroundColor3 = tFight.elementBackground
AutoHitLockBtn.BackgroundTransparency = 0.2
AutoHitLockBtn.Text = "🔓"
AutoHitLockBtn.TextColor3 = tFight.accent
AutoHitLockBtn.Font = Enum.Font.GothamBold
AutoHitLockBtn.TextSize = 12
AutoHitLockBtn.BorderSizePixel = 0
AutoHitLockBtn.AutoButtonColor = false
AutoHitLockBtn.ZIndex = 10
AutoHitLockBtn.Parent = AutoHitRow
addCorner(AutoHitLockBtn, 5)

local autoHitGuiVisible = false
local autoHitLocked = false
local autoHitEnabled = false
local autoHitGui = nil
local autoHitHubFrame = nil
local autoHitHubBtn = nil
local autoHitHubStroke = nil
local savedAutoHitPos = UDim2.new(0.5, -50, 0.5, -22)
local isDraggingHub = false

local autoAttackSizeSlider
local autoAttackAlphaSlider
local sliderBlockers = {}

local function makeBlocker(slider)
    if not slider or not slider.frame then return end
    if sliderBlockers[slider] then return end
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 1, 0)
    b.BackgroundTransparency = 1
    b.Text = ""
    b.AutoButtonColor = false
    b.Active = true
    b.Visible = false
    b.ZIndex = 50
    b.Parent = slider.frame
    sliderBlockers[slider] = b
end

local function refreshBlockers()
    for s, b in pairs(sliderBlockers) do
        if b and b.Parent then
            local block = (s._disabled == true) or isDraggingHub
            b.Visible = block
            b.Active = block
        end
    end
end

local function UpdateAutoHitVisuals()
    if autoHitGuiVisible then
        tween(AutoHitSwitch, 0.15, {BackgroundColor3 = tFight.accent})
        tween(AutoHitKnob, 0.15, {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
        AutoHitLbl.TextColor3 = tFight.accent
    else
        tween(AutoHitSwitch, 0.15, {BackgroundColor3 = Color3.fromRGB(60, 60, 70)})
        tween(AutoHitKnob, 0.15, {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(200, 200, 200)})
        AutoHitLbl.TextColor3 = tFight.text
    end
    AutoHitLockBtn.Text = autoHitLocked and "🔒" or "🔓"
    AutoHitLockBtn.TextColor3 = autoHitLocked and tFight.accent or tFight.subText
    if autoAttackSizeSlider then setSliderEnabled(autoAttackSizeSlider, not autoHitLocked) end
    if autoAttackAlphaSlider then setSliderEnabled(autoAttackAlphaSlider, not autoHitLocked) end
    refreshBlockers()
end

local function SyncHub()
    if not autoHitHubBtn or not autoHitHubFrame or not autoHitHubStroke then return end
    autoHitHubBtn.Text = autoHitEnabled and "ON" or "OFF"
    if autoHitEnabled then
        tween(autoHitHubFrame, 0.2, {BackgroundColor3 = Color3.fromRGB(30, 40, 30)})
        tween(autoHitHubStroke, 0.2, {Color = Color3.fromRGB(100, 255, 100), Transparency = 0.05})
        autoHitHubBtn.TextColor3 = Color3.fromRGB(100, 255, 100)
    else
        tween(autoHitHubFrame, 0.2, {BackgroundColor3 = Color3.fromRGB(24, 24, 29)})
        tween(autoHitHubStroke, 0.2, {Color = Color3.fromRGB(212, 175, 55), Transparency = 0.35})
        autoHitHubBtn.TextColor3 = Color3.fromRGB(212, 175, 55)
    end
end

local function AutoHitTick()
    local char = TH.Player.Character
    if char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            pcall(function()
                for i = 1, 7 do tool:Activate() end
            end)
        end
        pcall(function()
            local grab = game:GetService("ReplicatedStorage"):FindFirstChild("JALADADEPELOEVENT")
            if grab then grab:FireServer() end
        end)
    end
end

local function CreateAutoHitGui()
    if autoHitGui and autoHitGui.Parent then return autoHitGui end

    local gui = Instance.new("ScreenGui")
    gui.Name = "AutoHitHub"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = Player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 100, 0, 44)
    frame.Position = savedAutoHitPos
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
    btn.Text = autoHitEnabled and "ON" or "OFF"
    btn.TextColor3 = autoHitEnabled and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(212, 175, 55)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Parent = frame

    local dragHint = Instance.new("TextLabel")
    dragHint.Size = UDim2.new(0, 12, 0, 12)
    dragHint.Position = UDim2.new(1, -14, 0, 2)
    dragHint.BackgroundTransparency = 1
    dragHint.Text = "🤜🏻"
    dragHint.TextColor3 = Color3.fromRGB(155, 155, 165)
    dragHint.Font = Enum.Font.GothamBold
    dragHint.TextSize = 9
    dragHint.Parent = frame

    local dragging, dragInput, dragStart, startPos, didMove = false, nil, nil, nil, false

    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
            dragStart = input.Position
            startPos = frame.Position
            didMove = false
            dragging = not autoHitLocked
            if dragging then
                isDraggingHub = true
                refreshBlockers()
            end
        end
    end)

    TH.UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            if delta.Magnitude > 5 then
                didMove = true
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                savedAutoHitPos = frame.Position
            end
        end
    end)

    TH.UserInputService.InputEnded:Connect(function(input)
        if input == dragInput then
            local wasClick = not didMove
            dragging = false
            dragInput = nil
            if isDraggingHub then
                isDraggingHub = false
                refreshBlockers()
            end
            if wasClick and autoHitLocked then
                autoHitEnabled = not autoHitEnabled
                SyncHub()
            end
        end
    end)

    autoHitGui = gui
    autoHitHubFrame = frame
    autoHitHubBtn = btn
    autoHitHubStroke = stroke
    applyGuiLook(frame, autoAttackGuiSize, autoAttackGuiAlpha)
    SyncHub()
    return gui
end

task.spawn(function()
    while true do
        task.wait(0.1)
        if autoHitEnabled then
            AutoHitTick()
        end
    end
end)

autoAttackSizeSlider = TH.CreateSlider({
    parent = FightPage,
    name = "Size GUI (Auto Attack)",
    min = 60, max = 200, default = autoAttackGuiSize, decimals = 0,
    callback = function(v)
        if autoHitLocked then return end
        autoAttackGuiSize = v
        if autoHitHubFrame then
            applyGuiLook(autoHitHubFrame, autoAttackGuiSize, autoAttackGuiAlpha)
        end
    end,
})
autoAttackSizeSlider.frame.LayoutOrder = 3
autoAttackSizeSlider.frame.Visible = autoHitGuiVisible

autoAttackAlphaSlider = TH.CreateSlider({
    parent = FightPage,
    name = "Độ đậm GUI (Auto Attack)",
    min = 0, max = 100, default = autoAttackGuiAlpha, decimals = 0, suffix = "%",
    callback = function(v)
        if autoHitLocked then return end
        autoAttackGuiAlpha = v
        if autoHitHubFrame then
            applyGuiLook(autoHitHubFrame, autoAttackGuiSize, autoAttackGuiAlpha)
        end
    end,
})
autoAttackAlphaSlider.frame.LayoutOrder = 4
autoAttackAlphaSlider.frame.Visible = autoHitGuiVisible

makeBlocker(autoAttackSizeSlider)
makeBlocker(autoAttackAlphaSlider)
setSliderEnabled(autoAttackSizeSlider, not autoHitLocked)
setSliderEnabled(autoAttackAlphaSlider, not autoHitLocked)
refreshBlockers()

AutoHitSwitch.MouseButton1Click:Connect(function()
    autoHitGuiVisible = not autoHitGuiVisible
    if autoHitGuiVisible then
        CreateAutoHitGui()
        if autoHitGui then autoHitGui.Enabled = true end
    else
        if autoHitGui then autoHitGui.Enabled = false end
    end
    UpdateAutoHitVisuals()
    if autoAttackSizeSlider then autoAttackSizeSlider.frame.Visible = autoHitGuiVisible end
    if autoAttackAlphaSlider then autoAttackAlphaSlider.frame.Visible = autoHitGuiVisible end
end)

AutoHitLockBtn.MouseButton1Click:Connect(function()
    autoHitLocked = not autoHitLocked
    UpdateAutoHitVisuals()
    if autoHitLocked then
        CreateAutoHitGui()
        if autoHitGui then autoHitGui.Enabled = autoHitGuiVisible end
    else
        autoHitEnabled = false
        SyncHub()
    end
    if autoAttackSizeSlider then setSliderEnabled(autoAttackSizeSlider, not autoHitLocked) end
    if autoAttackAlphaSlider then setSliderEnabled(autoAttackAlphaSlider, not autoHitLocked) end
    refreshBlockers()
end)

local AntiStompRow = Instance.new("Frame")
AntiStompRow.Size = UDim2.new(1, 0, 0, 30)
AntiStompRow.BackgroundColor3 = tFight.elementBackground
AntiStompRow.BackgroundTransparency = 0.3
AntiStompRow.BorderSizePixel = 0
AntiStompRow.ZIndex = 5
AntiStompRow.Parent = FightPage
AntiStompRow.LayoutOrder = 5
addCorner(AntiStompRow, 6)
addStroke(AntiStompRow, tFight.elementStroke, 1, 0.4)

local AntiStompLbl = Instance.new("TextLabel")
AntiStompLbl.Size = UDim2.new(1, -60, 1, 0)
AntiStompLbl.Position = UDim2.new(0, 10, 0, 0)
AntiStompLbl.BackgroundTransparency = 1
AntiStompLbl.Text = "🛡  Anti Stomp (UNFINISHED)"
AntiStompLbl.TextColor3 = tFight.text
AntiStompLbl.Font = Enum.Font.GothamBold
AntiStompLbl.TextSize = 10
AntiStompLbl.TextXAlignment = Enum.TextXAlignment.Left
AntiStompLbl.ZIndex = 5
AntiStompLbl.Active = false
AntiStompLbl.Parent = AntiStompRow

local AntiStompSwitch = Instance.new("TextButton")
AntiStompSwitch.Size = UDim2.new(0, 34, 0, 18)
AntiStompSwitch.Position = UDim2.new(1, -44, 0.5, -9)
AntiStompSwitch.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
AntiStompSwitch.Text = ""
AntiStompSwitch.BorderSizePixel = 0
AntiStompSwitch.AutoButtonColor = false
AntiStompSwitch.ZIndex = 10
AntiStompSwitch.Parent = AntiStompRow
addCorner(AntiStompSwitch, 9)

local AntiStompKnob = Instance.new("Frame")
AntiStompKnob.Size = UDim2.new(0, 14, 0, 14)
AntiStompKnob.Position = UDim2.new(0, 2, 0.5, -7)
AntiStompKnob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
AntiStompKnob.BorderSizePixel = 0
AntiStompKnob.ZIndex = 11
AntiStompKnob.Parent = AntiStompSwitch
addCorner(AntiStompKnob, 7)

local antiStompEnabled = false
local antiStompPart = nil

AntiStompSwitch.MouseButton1Click:Connect(function()
    antiStompEnabled = not antiStompEnabled
    if antiStompEnabled then
        tween(AntiStompSwitch, 0.15, {BackgroundColor3 = tFight.accent})
        tween(AntiStompKnob, 0.15, {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
        task.spawn(function()
            local humanoid, head
            local function setup(char)
                humanoid = char:WaitForChild("Humanoid", 5)
                head = char:WaitForChild("Head", 5)
            end
            if Player.Character then setup(Player.Character) end
            Player.CharacterAdded:Connect(setup)
            while antiStompEnabled do
                task.wait(0.1)
                local low = humanoid and humanoid.Health > 0 and humanoid.Health < humanoid.MaxHealth * 0.3
                if low and head and head.Parent and head.Position.Y > workspace.FallenPartsDestroyHeight + 360 then
                    if not (antiStompPart and antiStompPart.Parent) then
                        local part = Instance.new("Part")
                        part.Name = "TH_AntiStomp"
                        part.Size = Vector3.new(999, 4, 999)
                        part.Anchored = true
                        part.CanCollide = true
                        part.CanQuery = false
                        part.CanTouch = false
                        part.Transparency = 1
                        part.Color = Color3.fromRGB(255, 0, 0)
                        part.Parent = workspace
                        antiStompPart = part
                    end
                    antiStompPart.CFrame = CFrame.new(head.Position + Vector3.new(0, 2.5, 0))
                elseif antiStompPart and antiStompPart.Parent then
                    antiStompPart:Destroy()
                    antiStompPart = nil
                end
            end
            if antiStompPart and antiStompPart.Parent then antiStompPart:Destroy() end
            antiStompPart = nil
        end)
    else
        tween(AntiStompSwitch, 0.15, {BackgroundColor3 = Color3.fromRGB(60, 60, 70)})
        tween(AntiStompKnob, 0.15, {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(200, 200, 200)})
        if antiStompPart and antiStompPart.Parent then antiStompPart:Destroy() end
        antiStompPart = nil
    end
end)

table.insert(TH.themeRefreshers, function(t)
    FightHeader.TextColor3 = t.accent
    AutoHitRow.BackgroundColor3 = t.elementBackground
    AutoHitLbl.TextColor3 = autoHitGuiVisible and t.accent or t.text
    AutoHitLockBtn.BackgroundColor3 = t.elementBackground
    AutoHitLockBtn.TextColor3 = autoHitLocked and t.accent or t.subText
    AntiStompRow.BackgroundColor3 = t.elementBackground
    AntiStompLbl.TextColor3 = t.text
end)
