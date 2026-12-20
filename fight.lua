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

local sliderBlockers = {}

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
    local blocker = sliderBlockers[slider]
    if blocker then
        blocker.Visible = not enabled
        blocker.Active = not enabled
    end
end

local function makeSliderBlocker(slider)
    if not slider or not slider.frame then return end
    local existing = sliderBlockers[slider]
    if existing and existing.Parent then return existing end
    local blocker = Instance.new("TextButton")
    blocker.Size = UDim2.new(1, 0, 1, 0)
    blocker.Position = UDim2.new(0, 0, 0, 0)
    blocker.BackgroundTransparency = 1
    blocker.Text = ""
    blocker.AutoButtonColor = false
    blocker.Active = true
    blocker.Visible = false
    blocker.ZIndex = 50
    blocker.Parent = slider.frame
    sliderBlockers[slider] = blocker
    return blocker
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

local function refreshSliderBlockers()
    for slider, blocker in pairs(sliderBlockers) do
        if blocker and blocker.Parent then
            local shouldBlock = (slider._disabled == true) or isDraggingHub
            blocker.Visible = shouldBlock
            blocker.Active = shouldBlock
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
    refreshSliderBlockers()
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
                refreshSliderBlockers()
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
                refreshSliderBlockers()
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
        autoAttackGuiAlpha = v
        if autoHitHubFrame then
            applyGuiLook(autoHitHubFrame, autoAttackGuiSize, autoAttackGuiAlpha)
        end
    end,
})
autoAttackAlphaSlider.frame.LayoutOrder = 4
autoAttackAlphaSlider.frame.Visible = autoHitGuiVisible

makeSliderBlocker(autoAttackSizeSlider)
makeSliderBlocker(autoAttackAlphaSlider)
setSliderEnabled(autoAttackSizeSlider, not autoHitLocked)
setSliderEnabled(autoAttackAlphaSlider, not autoHitLocked)
refreshSliderBlockers()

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
    refreshSliderBlockers()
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
AntiStompLbl.Text = "🛡  Anti Stomp"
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

local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = TH.ReplicatedStorage

local AtkCfg = {
    distPad = 2,
    moveSpeed = 70,
    attackDelay = 0.05,
    equipInterval = 0.2,
    stompHp = 4,
    stompHeight = 1,
    stompReach = 3,
    stompSnap = 8,
    stompSpeed = 200,
    stompCd = 0.15,
    underFoot = -10.8,
    groundSink = 3,
}

local atkTarget = nil
local atkTracking = false
local atkBuyPan = true
local atkStompOn = true
local atkPunchCount = 0
local atkLastEquip = 0
local atkPunchTool = nil
local atkStomping = false
local atkOnTarget = false
local atkLastStompFire = 0
local atkOrgWalk = nil
local atkFollowConn = nil
local atkSmoothVel = Vector3.zero
local atkNoclipOn = false
local atkNoclipConn = nil
local atkNoclipDescConn = nil
local atkNoclipParts = {}
local atkNoclipSaved = {}
local atkGroup = "THAtkNoclip"
local atkRagCache = {target = nil, time = 0, value = false}
local atkBodyCache = {target = nil, time = 0, pos = nil}

pcall(function() PhysicsService:CreateCollisionGroup(atkGroup) end)
pcall(function() PhysicsService:CollisionGroupSetCollidable(atkGroup, atkGroup, false) end)
pcall(function() PhysicsService:CollisionGroupSetCollidable(atkGroup, "Default", false) end)

local AtkFloorParams = RaycastParams.new()
local atkFilterSet = pcall(function() AtkFloorParams.FilterType = Enum.RaycastFilterType.Exclude end)
if not atkFilterSet then
    pcall(function() AtkFloorParams.FilterType = Enum.RaycastFilterType.Blacklist end)
end
AtkFloorParams.IgnoreWater = true
pcall(function() AtkFloorParams.RespectCanCollide = true end)

local AtkDivider = Instance.new("Frame")
AtkDivider.Size = UDim2.new(1, 0, 0, 1)
AtkDivider.BackgroundColor3 = tFight.elementStroke
AtkDivider.BackgroundTransparency = 0.3
AtkDivider.BorderSizePixel = 0
AtkDivider.ZIndex = 5
AtkDivider.Parent = FightPage
AtkDivider.LayoutOrder = 5.5

local AtkSectionHeader = Instance.new("TextLabel")
AtkSectionHeader.Size = UDim2.new(1, 0, 0, 18)
AtkSectionHeader.BackgroundTransparency = 1
AtkSectionHeader.Text = "⚔  ATTACK TARGET"
AtkSectionHeader.TextColor3 = tFight.accent
AtkSectionHeader.Font = Enum.Font.GothamBold
AtkSectionHeader.TextSize = 11
AtkSectionHeader.TextXAlignment = Enum.TextXAlignment.Left
AtkSectionHeader.ZIndex = 5
AtkSectionHeader.Parent = FightPage
AtkSectionHeader.LayoutOrder = 5.6

local AtkRow = Instance.new("Frame")
AtkRow.Size = UDim2.new(1, 0, 0, 30)
AtkRow.BackgroundColor3 = tFight.elementBackground
AtkRow.BackgroundTransparency = 0.3
AtkRow.BorderSizePixel = 0
AtkRow.ZIndex = 5
AtkRow.Parent = FightPage
AtkRow.LayoutOrder = 7
addCorner(AtkRow, 6)
addStroke(AtkRow, tFight.elementStroke, 1, 0.4)

local AtkLbl = Instance.new("TextLabel")
AtkLbl.Size = UDim2.new(1, -206, 1, 0)
AtkLbl.Position = UDim2.new(0, 10, 0, 0)
AtkLbl.BackgroundTransparency = 1
AtkLbl.Text = "⚔  Attack Target"
AtkLbl.TextColor3 = tFight.text
AtkLbl.Font = Enum.Font.GothamBold
AtkLbl.TextSize = 10
AtkLbl.TextXAlignment = Enum.TextXAlignment.Left
AtkLbl.ZIndex = 6
AtkLbl.Parent = AtkRow

local AtkBuyPanBtn = Instance.new("TextButton")
AtkBuyPanBtn.Size = UDim2.new(0, 66, 0, 20)
AtkBuyPanBtn.Position = UDim2.new(1, -194, 0.5, -10)
AtkBuyPanBtn.BackgroundColor3 = tFight.accent
AtkBuyPanBtn.BackgroundTransparency = 0
AtkBuyPanBtn.Text = "🛒 Pan"
AtkBuyPanBtn.TextColor3 = tFight.tabSelectedText
AtkBuyPanBtn.Font = Enum.Font.GothamBold
AtkBuyPanBtn.TextSize = 9
AtkBuyPanBtn.BorderSizePixel = 0
AtkBuyPanBtn.AutoButtonColor = false
AtkBuyPanBtn.ZIndex = 8
AtkBuyPanBtn.Parent = AtkRow
addCorner(AtkBuyPanBtn, 5)
local AtkBuyPanStroke = addStroke(AtkBuyPanBtn, tFight.accentLight, 1, 0)

local AtkStompBtn = Instance.new("TextButton")
AtkStompBtn.Size = UDim2.new(0, 76, 0, 20)
AtkStompBtn.Position = UDim2.new(1, -124, 0.5, -10)
AtkStompBtn.BackgroundColor3 = tFight.accent
AtkStompBtn.BackgroundTransparency = 0
AtkStompBtn.Text = "💢 Stomp"
AtkStompBtn.TextColor3 = tFight.tabSelectedText
AtkStompBtn.Font = Enum.Font.GothamBold
AtkStompBtn.TextSize = 9
AtkStompBtn.BorderSizePixel = 0
AtkStompBtn.AutoButtonColor = false
AtkStompBtn.ZIndex = 8
AtkStompBtn.Parent = AtkRow
addCorner(AtkStompBtn, 5)
local AtkStompStroke = addStroke(AtkStompBtn, tFight.accentLight, 1, 0)

local AtkSwitch = Instance.new("TextButton")
AtkSwitch.Size = UDim2.new(0, 34, 0, 18)
AtkSwitch.Position = UDim2.new(1, -44, 0.5, -9)
AtkSwitch.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
AtkSwitch.Text = ""
AtkSwitch.BorderSizePixel = 0
AtkSwitch.AutoButtonColor = false
AtkSwitch.ZIndex = 10
AtkSwitch.Parent = AtkRow
addCorner(AtkSwitch, 9)

local AtkKnob = Instance.new("Frame")
AtkKnob.Size = UDim2.new(0, 14, 0, 14)
AtkKnob.Position = UDim2.new(0, 2, 0.5, -7)
AtkKnob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
AtkKnob.BorderSizePixel = 0
AtkKnob.ZIndex = 11
AtkKnob.Parent = AtkSwitch
addCorner(AtkKnob, 7)

local AtkTargetContainer = Instance.new("Frame")
AtkTargetContainer.Size = UDim2.new(1, 0, 0, 60)
AtkTargetContainer.BackgroundTransparency = 1
AtkTargetContainer.ZIndex = 5
AtkTargetContainer.Parent = FightPage
AtkTargetContainer.LayoutOrder = 8
AtkTargetContainer.Visible = true

local AtkTargetContainerLayout = Instance.new("UIListLayout")
AtkTargetContainerLayout.Padding = UDim.new(0, 3)
AtkTargetContainerLayout.SortOrder = Enum.SortOrder.LayoutOrder
AtkTargetContainerLayout.Parent = AtkTargetContainer

local AtkStatus = Instance.new("TextLabel")
AtkStatus.Size = UDim2.new(1, 0, 0, 14)
AtkStatus.BackgroundTransparency = 1
AtkStatus.Text = "Đích: chưa chọn"
AtkStatus.TextColor3 = tFight.subText
AtkStatus.Font = Enum.Font.Gotham
AtkStatus.TextSize = 9
AtkStatus.TextXAlignment = Enum.TextXAlignment.Left
AtkStatus.ZIndex = 5
AtkStatus.Parent = AtkTargetContainer
AtkStatus.LayoutOrder = 1

local AtkSelectBtn = Instance.new("TextButton")
AtkSelectBtn.Size = UDim2.new(1, 0, 0, 26)
AtkSelectBtn.Position = UDim2.new(0, 0, 0, 0)
AtkSelectBtn.BackgroundColor3 = tFight.elementBackground
AtkSelectBtn.BackgroundTransparency = 0.2
AtkSelectBtn.Text = "👤  Chọn Target"
AtkSelectBtn.TextColor3 = tFight.text
AtkSelectBtn.Font = Enum.Font.GothamBold
AtkSelectBtn.TextSize = 10
AtkSelectBtn.TextXAlignment = Enum.TextXAlignment.Left
AtkSelectBtn.BorderSizePixel = 0
AtkSelectBtn.AutoButtonColor = false
AtkSelectBtn.ZIndex = 5
AtkSelectBtn.Parent = AtkTargetContainer
AtkSelectBtn.LayoutOrder = 2
addCorner(AtkSelectBtn, 5)
local AtkSelectStroke = addStroke(AtkSelectBtn, tFight.elementStroke, 1, 0.4)
local AtkSelectPad = Instance.new("UIPadding")
AtkSelectPad.PaddingLeft = UDim.new(0, 10)
AtkSelectPad.Parent = AtkSelectBtn

local AtkListFrame = Instance.new("Frame")
AtkListFrame.Size = UDim2.new(0, 200, 0, 150)
AtkListFrame.BackgroundColor3 = tFight.background
AtkListFrame.BackgroundTransparency = 0.05
AtkListFrame.BorderSizePixel = 0
AtkListFrame.Visible = false
AtkListFrame.ZIndex = 100
AtkListFrame.Parent = TH.MainGui
addCorner(AtkListFrame, 5)
addStroke(AtkListFrame, tFight.elementStroke, 1, 0.3)

local AtkListScroll = Instance.new("ScrollingFrame")
AtkListScroll.Size = UDim2.new(1, -6, 1, -6)
AtkListScroll.Position = UDim2.new(0, 3, 0, 3)
AtkListScroll.BackgroundTransparency = 1
AtkListScroll.BorderSizePixel = 0
AtkListScroll.ScrollBarThickness = 2
AtkListScroll.ScrollBarImageColor3 = tFight.accent
AtkListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
AtkListScroll.ZIndex = 101
AtkListScroll.Parent = AtkListFrame

local AtkListLayout = Instance.new("UIListLayout")
AtkListLayout.Padding = UDim.new(0, 3)
AtkListLayout.SortOrder = Enum.SortOrder.LayoutOrder
AtkListLayout.Parent = AtkListScroll

local AtkBackdrop = Instance.new("TextButton")
AtkBackdrop.Size = UDim2.new(1, 0, 1, 0)
AtkBackdrop.BackgroundTransparency = 1
AtkBackdrop.Text = ""
AtkBackdrop.AutoButtonColor = false
AtkBackdrop.Visible = false
AtkBackdrop.ZIndex = 99
AtkBackdrop.Parent = TH.MainGui

AtkBackdrop.MouseButton1Click:Connect(function()
    AtkListFrame.Visible = false
    AtkBackdrop.Visible = false
end)

local function AtkDisplay(plr)
    if not plr then return "chưa chọn" end
    if plr.DisplayName ~= "" then return plr.DisplayName end
    return plr.Name
end

local function AtkRootOf(plr)
    local ch = plr and plr.Character
    return ch and ch:FindFirstChild("HumanoidRootPart")
end

local function AtkHumOf(plr)
    local ch = plr and plr.Character
    return ch and ch:FindFirstChildOfClass("Humanoid")
end

local function AtkIsRagdolled(char)
    if not char then return false end
    local now = os.clock()
    if atkRagCache.target == char and (now - atkRagCache.time) < 0.25 then
        return atkRagCache.value
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local isRag = false
    if hum then
        if hum.Health <= 0 then
            isRag = true
        elseif hum.PlatformStand then
            isRag = true
        else
            local state = hum:GetState()
            if state == Enum.HumanoidStateType.Physics or state == Enum.HumanoidStateType.Ragdoll then
                isRag = true
            else
                local motorCount, motorOff = 0, 0
                for _, d in ipairs(char:GetDescendants()) do
                    if d:IsA("Motor6D") then
                        motorCount = motorCount + 1
                        if not d.Enabled then motorOff = motorOff + 1 end
                    end
                end
                if motorCount > 0 and motorOff >= motorCount * 0.5 then isRag = true end
            end
        end
    end
    atkRagCache.target = char
    atkRagCache.time = now
    atkRagCache.value = isRag
    return isRag
end

local function AtkBodyPos(char)
    if not char then return nil end
    local now = os.clock()
    if atkBodyCache.target == char and (now - atkBodyCache.time) < 0.15 then
        return atkBodyCache.pos
    end
    local best, bestY = nil, -math.huge
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            local n = part.Name
            if n == "Head" or n == "UpperTorso" or n == "Torso" or n == "HumanoidRootPart" then
                if part.Position.Y > bestY then
                    bestY = part.Position.Y
                    best = part
                end
            end
        end
    end
    local pos = best and best.Position or nil
    atkBodyCache.target = char
    atkBodyCache.time = now
    atkBodyCache.pos = pos
    return pos
end

local function AtkFloorY(pos)
    local filter = {}
    for _, other in ipairs(Players:GetPlayers()) do
        if other.Character then table.insert(filter, other.Character) end
    end
    AtkFloorParams.FilterDescendantsInstances = filter
    local res = workspace:Raycast(pos + Vector3.new(0, 20, 0), Vector3.new(0, -200, 0), AtkFloorParams)
    return res and res.Position.Y or nil
end

local function AtkMoveAbove(myRoot, targetChar, delta)
    local bodyPos = AtkBodyPos(targetChar)
    if not bodyPos then return false end
    local desired = Vector3.new(bodyPos.X, bodyPos.Y + AtkCfg.stompHeight, bodyPos.Z)
    local myPos = myRoot.Position
    local diff = desired - myPos
    local dist = diff.Magnitude
    if dist <= AtkCfg.stompReach or dist <= AtkCfg.stompSnap then
        myRoot.CFrame = CFrame.lookAt(desired, desired + Vector3.new(0, -1, 0))
        if myRoot.AssemblyLinearVelocity.Magnitude > 0.01 then myRoot.AssemblyLinearVelocity = Vector3.zero end
        if myRoot.AssemblyAngularVelocity.Magnitude > 0.01 then myRoot.AssemblyAngularVelocity = Vector3.zero end
        return true
    end
    local dt = math.min(delta or 0.02, 0.05)
    local step = math.min(dist, AtkCfg.stompSpeed * dt)
    myRoot.CFrame = CFrame.new(myPos + diff.Unit * step)
    if myRoot.AssemblyLinearVelocity.Magnitude > 0.01 then myRoot.AssemblyLinearVelocity = Vector3.zero end
    if myRoot.AssemblyAngularVelocity.Magnitude > 0.01 then myRoot.AssemblyAngularVelocity = Vector3.zero end
    return false
end

local function AtkHasPan()
    local function contains(container)
        if not container then return false end
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") and string.find(string.lower(item.Name), "pan", 1, true) then return true end
        end
        return false
    end
    return contains(Player.Character) or contains(Player:FindFirstChildOfClass("Backpack")) or contains(Player:FindFirstChildOfClass("StarterGear"))
end

local function AtkBuyPanNow()
    if AtkHasPan() then return end
    local char = Player.Character
    if not char then return end
    local button = workspace:FindFirstChild("Pan Buy button", true)
    if not button or not button:IsA("BasePart") then return end
    pcall(function() char:PivotTo(button.CFrame + Vector3.new(0, 2, 0)) end)
    local prompt = button:FindFirstChildWhichIsA("ProximityPrompt", true)
    if not prompt then return end
    local tries = 0
    while not AtkHasPan() and tries < 60 and atkTracking do
        if fireproximityprompt then
            pcall(fireproximityprompt, prompt)
        else
            pcall(function()
                prompt:InputHoldBegin()
                task.wait(0.02)
                prompt:InputHoldEnd()
            end)
        end
        task.wait(0.1)
        tries = tries + 1
    end
end

local function AtkFindPan(container)
    if not container then return nil end
    for _, item in ipairs(container:GetChildren()) do
        if item:IsA("Tool") and string.find(string.lower(item.Name), "pan", 1, true) then return item end
    end
    return nil
end

local function AtkEnsureTool(char, hum)
    if atkPunchTool and atkPunchTool.Parent and atkPunchTool:IsDescendantOf(char) then return atkPunchTool end
    local equipped = AtkFindPan(char)
    if equipped then
        atkPunchTool = equipped
        return equipped
    end
    local fromBag = AtkFindPan(Player:FindFirstChildOfClass("Backpack"))
    if fromBag then
        local now = os.clock()
        if now - atkLastEquip >= AtkCfg.equipInterval then
            atkLastEquip = now
            pcall(function() hum:EquipTool(fromBag) end)
        end
    end
    return nil
end

local function AtkFireStomp(target)
    local event = ReplicatedStorage:FindFirstChild("STOMPEVENT")
    if not event or not event:IsA("RemoteEvent") then return false end
    local ok = pcall(function() event:FireServer() end)
    if not ok then
        ok = pcall(function() event:FireServer(target.Character) end)
    end
    return ok
end

local function AtkFirePan()
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    local remote = net and net:FindFirstChild("RE/panHit")
    if remote and remote:IsA("RemoteEvent") then
        pcall(function() remote:FireServer(1) end)
        return true
    end
    return false
end

local function AtkUpdateVisuals()
    local t = Themes[TH.currentTheme]
    if atkTracking then
        tween(AtkSwitch, 0.15, {BackgroundColor3 = t.accent})
        tween(AtkKnob, 0.15, {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
        AtkLbl.TextColor3 = t.accent
        if atkTarget then
            AtkStatus.Text = "▶ " .. AtkDisplay(atkTarget) .. "  |  cú: " .. tostring(atkPunchCount)
            AtkStatus.TextColor3 = t.accent
        else
            AtkStatus.Text = "⚠ Chưa chọn target!"
            AtkStatus.TextColor3 = Color3.fromRGB(255, 170, 60)
        end
    else
        tween(AtkSwitch, 0.15, {BackgroundColor3 = Color3.fromRGB(60, 60, 70)})
        tween(AtkKnob, 0.15, {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(200, 200, 200)})
        AtkLbl.TextColor3 = t.text
        AtkStatus.Text = "Đích: " .. AtkDisplay(atkTarget)
        AtkStatus.TextColor3 = t.subText
    end
    if atkBuyPan then
        AtkBuyPanBtn.BackgroundColor3 = t.accent
        AtkBuyPanBtn.BackgroundTransparency = 0
        AtkBuyPanBtn.TextColor3 = t.tabSelectedText
        tween(AtkBuyPanStroke, 0.15, {Color = t.accentLight, Transparency = 0})
    else
        AtkBuyPanBtn.BackgroundColor3 = t.elementBackground
        AtkBuyPanBtn.BackgroundTransparency = 0.2
        AtkBuyPanBtn.TextColor3 = t.accent
        tween(AtkBuyPanStroke, 0.15, {Color = t.accent, Transparency = 0.3})
    end
    if atkStompOn then
        AtkStompBtn.BackgroundColor3 = t.accent
        AtkStompBtn.BackgroundTransparency = 0
        AtkStompBtn.TextColor3 = t.tabSelectedText
        tween(AtkStompStroke, 0.15, {Color = t.accentLight, Transparency = 0})
    else
        AtkStompBtn.BackgroundColor3 = t.elementBackground
        AtkStompBtn.BackgroundTransparency = 0.2
        AtkStompBtn.TextColor3 = t.accent
        tween(AtkStompStroke, 0.15, {Color = t.accent, Transparency = 0.3})
    end
    AtkTargetContainer.Visible = true
end

local function AtkApplyNoclipPart(part)
    if not part or not part:IsA("BasePart") then return end
    if atkNoclipSaved[part] == nil then
        atkNoclipSaved[part] = {collide = part.CanCollide, group = part.CollisionGroup}
        table.insert(atkNoclipParts, part)
    end
    pcall(function()
        part.CanCollide = false
        part.CollisionGroup = atkGroup
    end)
end

local function AtkStartNoclip(char)
    atkNoclipOn = true
    if atkNoclipConn then atkNoclipConn:Disconnect() atkNoclipConn = nil end
    if atkNoclipDescConn then atkNoclipDescConn:Disconnect() atkNoclipDescConn = nil end
    atkNoclipParts = {}
    atkNoclipSaved = {}
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then AtkApplyNoclipPart(part) end
    end
    atkNoclipDescConn = char.DescendantAdded:Connect(function(d)
        if atkNoclipOn and d:IsA("BasePart") then AtkApplyNoclipPart(d) end
    end)
    atkNoclipConn = TH.RunService.Heartbeat:Connect(function()
        for i = 1, #atkNoclipParts do
            local part = atkNoclipParts[i]
            if part and part.Parent then
                if part.CanCollide then pcall(function() part.CanCollide = false end) end
                if part.CollisionGroup ~= atkGroup then pcall(function() part.CollisionGroup = atkGroup end) end
            end
        end
    end)
end

local function AtkStopNoclip()
    atkNoclipOn = false
    if atkNoclipConn then atkNoclipConn:Disconnect() atkNoclipConn = nil end
    if atkNoclipDescConn then atkNoclipDescConn:Disconnect() atkNoclipDescConn = nil end
    for part, d in pairs(atkNoclipSaved) do
        if part and part.Parent then
            pcall(function()
                part.CanCollide = d.collide
                part.CollisionGroup = d.group
            end)
        end
    end
    atkNoclipParts = {}
    atkNoclipSaved = {}
end

local function AtkFollowStep(delta)
    if not atkTracking then return end
    local target = atkTarget
    if not target or not target.Parent or not target.Character then return end
    local myChar = Player.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local targetRoot = AtkRootOf(target)
    if not myRoot or not targetRoot then return end
    if not atkNoclipOn then AtkStartNoclip(myChar) end

    local tChar = target.Character
    local tHum = AtkHumOf(target)
    if atkStomping then
        if atkStompOn and tHum and tHum.Health > 0 and tHum.Health < AtkCfg.stompHp and AtkIsRagdolled(tChar) then
            atkOnTarget = AtkMoveAbove(myRoot, tChar, delta)
            return
        end
        atkStomping = false
        atkOnTarget = false
    end

    local dt = math.min(delta, 0.05)
    local vel = targetRoot.AssemblyLinearVelocity
    atkSmoothVel = atkSmoothVel:Lerp(Vector3.new(vel.X, 0, vel.Z), 1 - math.exp(-16 * dt))

    local myPos = myRoot.Position
    local flat = Vector3.new(myPos.X - targetRoot.Position.X, 0, myPos.Z - targetRoot.Position.Z)
    if flat.Magnitude < 0.001 then flat = Vector3.new(0, 0, 1) else flat = flat.Unit end

    local desired = Vector3.new(
        targetRoot.Position.X + flat.X * AtkCfg.distPad,
        targetRoot.Position.Y + AtkCfg.underFoot,
        targetRoot.Position.Z + flat.Z * AtkCfg.distPad
    )
    local ground = AtkFloorY(desired)
    if ground then
        local minY = ground - AtkCfg.groundSink
        if desired.Y < minY then desired = Vector3.new(desired.X, minY, desired.Z) end
    end

    local diff = desired - myPos
    local dist = diff.Magnitude
    local lookDir = (targetRoot.Position + Vector3.new(0, 8, 0)) - myPos
    if lookDir.Magnitude < 0.001 then lookDir = Vector3.new(0, 1, 0) else lookDir = lookDir.Unit end

    local newPos = myPos
    if dist > 0.08 then
        newPos = myPos + diff.Unit * math.min(dist, AtkCfg.moveSpeed * dt)
    end
    myRoot.CFrame = CFrame.lookAt(newPos, newPos + lookDir)
    if myRoot.AssemblyLinearVelocity.Magnitude > 0.01 then myRoot.AssemblyLinearVelocity = Vector3.zero end
    if myRoot.AssemblyAngularVelocity.Magnitude > 0.01 then myRoot.AssemblyAngularVelocity = Vector3.zero end
end

local function AtkAttackStep()
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not hum or hum.Health <= 0 then return end
    local target = atkTarget
    if not target or not target.Parent or not target.Character then return end
    local tChar = target.Character
    local tHum = AtkHumOf(target)
    local targetDead = false
    local canStomp = false
    if tHum then
        if tHum.Health <= 0 then
            targetDead = true
        elseif atkStompOn and tHum.Health < AtkCfg.stompHp and AtkIsRagdolled(tChar) then
            canStomp = true
        end
    end
    if canStomp and not targetDead then
        atkStomping = true
        if atkOnTarget then
            local now = os.clock()
            if now - atkLastStompFire >= AtkCfg.stompCd then
                atkLastStompFire = now
                if AtkFireStomp(target) then atkPunchCount = atkPunchCount + 1 end
            end
        end
        return
    end
    atkStomping = false
    atkOnTarget = false
    if targetDead then return end
    local tool = AtkEnsureTool(char, hum)
    if AtkFirePan() then atkPunchCount = atkPunchCount + 1 end
    if tool and tool.Parent == char then
        pcall(function() tool.Enabled = true end)
        pcall(function() tool:Activate() end)
    end
end

local function AtkStart()
    if atkTracking then return end
    if not atkTarget or not atkTarget.Parent then
        AtkStatus.Text = "⚠ Chưa chọn target!"
        AtkStatus.TextColor3 = Color3.fromRGB(255, 170, 60)
        return
    end
    atkTracking = true
    atkPunchCount = 0
    atkSmoothVel = Vector3.zero
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        atkOrgWalk = hum.WalkSpeed
        hum.WalkSpeed = 0
        hum.AutoRotate = false
    end
    AtkStartNoclip(char)
    TH.Hitbox.setSource("attack", true, 20, 0, function() return atkTarget end)
    if atkFollowConn then atkFollowConn:Disconnect() end
    atkFollowConn = TH.RunService.RenderStepped:Connect(function(delta) pcall(AtkFollowStep, delta) end)
    task.spawn(function()
        if atkBuyPan and not AtkHasPan() then pcall(AtkBuyPanNow) end
        while atkTracking do
            pcall(AtkAttackStep)
            task.wait(AtkCfg.attackDelay)
        end
    end)
    AtkUpdateVisuals()
end

local function AtkStop()
    if not atkTracking then return end
    atkTracking = false
    if atkFollowConn then atkFollowConn:Disconnect() atkFollowConn = nil end
    AtkStopNoclip()
    TH.Hitbox.setSource("attack", false, nil, nil, nil)
    local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() hum.AutoRotate = true end)
        if atkOrgWalk ~= nil then pcall(function() hum.WalkSpeed = atkOrgWalk end) end
    end
    atkOrgWalk = nil
    atkStomping = false
    atkOnTarget = false
    AtkUpdateVisuals()
end

local function AtkRefreshList()
    for _, child in ipairs(AtkListScroll:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
    end
    local count = 0
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= Player then
            count = count + 1
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -3, 0, 22)
            btn.BackgroundColor3 = Themes[TH.currentTheme].elementBackground
            btn.BackgroundTransparency = 0.4
            btn.Text = "  " .. AtkDisplay(other)
            btn.TextColor3 = Themes[TH.currentTheme].text
            btn.Font = Enum.Font.Gotham
            btn.TextSize = 9
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.BorderSizePixel = 0
            btn.AutoButtonColor = false
            btn.ZIndex = 102
            btn.Parent = AtkListScroll
            addCorner(btn, 4)
            if other == atkTarget then
                btn.TextColor3 = Themes[TH.currentTheme].accent
                btn.BackgroundTransparency = 0.2
            end
            btn.MouseButton1Click:Connect(function()
                atkTarget = other
                AtkListFrame.Visible = false
                AtkBackdrop.Visible = false
                AtkSelectBtn.Text = "👤  " .. AtkDisplay(other)
                AtkSelectBtn.TextColor3 = Themes[TH.currentTheme].accent
                tween(AtkSelectStroke, 0.2, {Color = Themes[TH.currentTheme].accent, Transparency = 0.2})
                AtkUpdateVisuals()
            end)
        end
    end
    if count == 0 then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, -3, 0, 22)
        empty.BackgroundTransparency = 1
        empty.Text = "  Không có người chơi khác"
        empty.TextColor3 = Themes[TH.currentTheme].subText
        empty.Font = Enum.Font.Gotham
        empty.TextSize = 9
        empty.TextXAlignment = Enum.TextXAlignment.Left
        empty.ZIndex = 102
        empty.Parent = AtkListScroll
    end
    task.defer(function()
        AtkListScroll.CanvasSize = UDim2.new(0, 0, 0, AtkListLayout.AbsoluteContentSize.Y + 6)
    end)
end

AtkSwitch.MouseButton1Click:Connect(function()
    if atkTracking then AtkStop() else AtkStart() end
end)

AtkSelectBtn.MouseButton1Click:Connect(function()
    AtkListFrame.Visible = not AtkListFrame.Visible
    if AtkListFrame.Visible then
        local abs = AtkSelectBtn.AbsolutePosition
        local sz = AtkSelectBtn.AbsoluteSize
        AtkListFrame.Position = UDim2.fromOffset(abs.X, abs.Y + sz.Y + 4)
        AtkListFrame.Size = UDim2.fromOffset(math.max(sz.X, 160), 150)
        AtkBackdrop.Visible = true
        AtkRefreshList()
    else
        AtkBackdrop.Visible = false
    end
end)

AtkStompBtn.MouseButton1Click:Connect(function()
    atkStompOn = not atkStompOn
    if not atkStompOn then
        atkStomping = false
        atkOnTarget = false
    end
    AtkUpdateVisuals()
end)

AtkBuyPanBtn.MouseButton1Click:Connect(function()
    atkBuyPan = not atkBuyPan
    AtkUpdateVisuals()
    if atkBuyPan and atkTracking and not AtkHasPan() then
        task.spawn(function() pcall(AtkBuyPanNow) end)
    end
end)

Players.PlayerRemoving:Connect(function(other)
    if atkTarget == other then
        if atkTracking then AtkStop() end
        atkTarget = nil
        AtkSelectBtn.Text = "👤  Chọn Target"
        AtkSelectBtn.TextColor3 = Themes[TH.currentTheme].text
        tween(AtkSelectStroke, 0.2, {Color = Themes[TH.currentTheme].elementStroke, Transparency = 0.4})
        AtkUpdateVisuals()
    end
    if AtkListFrame.Visible then task.defer(AtkRefreshList) end
end)

Player.CharacterAdded:Connect(function(char)
    if not atkTracking then return end
    task.wait(0.4)
    if not atkTracking then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        atkOrgWalk = hum.WalkSpeed
        pcall(function()
            hum.WalkSpeed = 0
            hum.AutoRotate = false
        end)
    end
    AtkStartNoclip(char)
end)

task.spawn(function()
    while true do
        task.wait(1)
        if atkTracking then AtkUpdateVisuals() end
    end
end)

AtkUpdateVisuals()

table.insert(TH.themeRefreshers, function(t)
    AtkRow.BackgroundColor3 = t.elementBackground
    AtkLbl.TextColor3 = atkTracking and t.accent or t.text
    AtkSelectBtn.BackgroundColor3 = t.elementBackground
    AtkSelectStroke.Color = atkTarget and t.accent or t.elementStroke
    AtkDivider.BackgroundColor3 = t.elementStroke
    AtkSectionHeader.TextColor3 = t.accent
    AtkListFrame.BackgroundColor3 = t.background
    AtkListScroll.ScrollBarImageColor3 = t.accent
    if not atkTracking then AtkStatus.TextColor3 = t.subText end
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
