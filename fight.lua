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
AutoHitRow.LayoutOrder = 1.5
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
AutoHitLbl.ZIndex = 6
AutoHitLbl.Parent = AutoHitRow

local AutoHitSwitch = Instance.new("TextButton")
AutoHitSwitch.Size = UDim2.new(0, 36, 0, 18)
AutoHitSwitch.Position = UDim2.new(0, 10, 0.5, -9)
AutoHitSwitch.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
AutoHitSwitch.BackgroundTransparency = 0
AutoHitSwitch.Text = ""
AutoHitSwitch.BorderSizePixel = 0
AutoHitSwitch.AutoButtonColor = false
AutoHitSwitch.ZIndex = 6
AutoHitSwitch.Parent = AutoHitRow
addCorner(AutoHitSwitch, 9)

local AutoHitKnob = Instance.new("Frame")
AutoHitKnob.Size = UDim2.new(0, 14, 0, 14)
AutoHitKnob.Position = UDim2.new(0, 2, 0.5, -7)
AutoHitKnob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
AutoHitKnob.BorderSizePixel = 0
AutoHitKnob.ZIndex = 7
AutoHitKnob.Parent = AutoHitSwitch
addCorner(AutoHitKnob, 7)

local AutoHitLockBtn = Instance.new("TextButton")
AutoHitLockBtn.Size = UDim2.new(0, 24, 0, 24)
AutoHitLockBtn.Position = UDim2.new(1, -30, 0.5, -12)
AutoHitLockBtn.BackgroundColor3 = tFight.elementBackground
AutoHitLockBtn.BackgroundTransparency = 0.2
AutoHitLockBtn.Text = "🔓"
AutoHitLockBtn.TextColor3 = tFight.accent
AutoHitLockBtn.Font = Enum.Font.GothamBold
AutoHitLockBtn.TextSize = 12
AutoHitLockBtn.BorderSizePixel = 0
AutoHitLockBtn.AutoButtonColor = false
AutoHitLockBtn.ZIndex = 7
AutoHitLockBtn.Parent = AutoHitRow
addCorner(AutoHitLockBtn, 5)

local autoHitEnabled = false
local autoHitLocked = false
local autoHitGui = nil
local savedAutoHitPos = UDim2.new(0.5, -50, 0.5, -22)

local function UpdateAutoHitGui()
    if not autoHitGui or not autoHitGui.Parent then return end
    local stroke = autoHitGui:FindFirstChild("MainFrame") and autoHitGui.MainFrame:FindFirstChildOfClass("UIStroke")
    local btn = autoHitGui:FindFirstChild("MainFrame") and autoHitGui.MainFrame:FindFirstChildOfClass("TextButton")
    if btn and stroke then
        if autoHitLocked then
            btn.Text = autoHitEnabled and "PVP: ON" or "PVP: OFF"
            btn.TextColor3 = autoHitEnabled and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(212, 175, 55)
            stroke.Color = autoHitEnabled and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(212, 175, 55)
            stroke.Transparency = autoHitEnabled and 0.05 or 0.35
        else
            btn.Text = autoHitEnabled and "PVP: ON" or "PVP: OFF"
            btn.TextColor3 = Color3.fromRGB(212, 175, 55)
            stroke.Color = Color3.fromRGB(212, 175, 55)
            stroke.Transparency = 0.35
        end
    end
end

local function CreateAutoHitGui()
    if autoHitGui and autoHitGui.Parent then return autoHitGui end

    local gui = Instance.new("ScreenGui")
    gui.Name = "AutoHitHub"
    gui.ResetOnSpawn = false
    gui.Parent = Player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Name = "MainFrame"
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
    btn.Text = "PVP: OFF"
    btn.TextColor3 = Color3.fromRGB(212, 175, 55)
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
            if wasClick and autoHitLocked then
                autoHitEnabled = not autoHitEnabled
                UpdateAutoHitGui()
                if autoHitEnabled then
                    task.spawn(function()
                        while autoHitEnabled do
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
                            task.wait(0.1)
                        end
                    end)
                end
            end
        end
    end)

    autoHitGui = gui
    return gui
end

AutoHitSwitch.MouseButton1Click:Connect(function()
    autoHitEnabled = not autoHitEnabled
    if autoHitEnabled then
        tween(AutoHitSwitch, 0.15, {BackgroundColor3 = tFight.accent})
        tween(AutoHitKnob, 0.15, {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
    else
        tween(AutoHitSwitch, 0.15, {BackgroundColor3 = Color3.fromRGB(60, 60, 70)})
        tween(AutoHitKnob, 0.15, {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(200, 200, 200)})
    end
    if autoHitGui then
        autoHitGui.Enabled = autoHitEnabled or autoHitLocked
    end
    UpdateAutoHitGui()
end)

AutoHitLockBtn.MouseButton1Click:Connect(function()
    autoHitLocked = not autoHitLocked
    AutoHitLockBtn.Text = autoHitLocked and "🔒" or "🔓"
    AutoHitLockBtn.TextColor3 = autoHitLocked and tFight.accent or tFight.subText
    if autoHitLocked then
        CreateAutoHitGui()
        if autoHitGui then autoHitGui.Enabled = autoHitEnabled end
    else
        if autoHitGui then autoHitGui.Enabled = false end
    end
    UpdateAutoHitGui()
end)

local AntiStompRow = Instance.new("Frame")
AntiStompRow.Size = UDim2.new(1, 0, 0, 30)
AntiStompRow.BackgroundColor3 = tFight.elementBackground
AntiStompRow.BackgroundTransparency = 0.3
AntiStompRow.BorderSizePixel = 0
AntiStompRow.ZIndex = 5
AntiStompRow.Parent = FightPage
AntiStompRow.LayoutOrder = 2
addCorner(AntiStompRow, 6)
addStroke(AntiStompRow, tFight.elementStroke, 1, 0.4)

local AntiStompLbl = Instance.new("TextLabel")
AntiStompLbl.Size = UDim2.new(1, -60, 1, 0)
AntiStompLbl.Position = UDim2.new(0, 50, 0, 0)
AntiStompLbl.BackgroundTransparency = 1
AntiStompLbl.Text = "🛡  Anti Stomp"
AntiStompLbl.TextColor3 = tFight.text
AntiStompLbl.Font = Enum.Font.GothamBold
AntiStompLbl.TextSize = 10
AntiStompLbl.TextXAlignment = Enum.TextXAlignment.Left
AntiStompLbl.ZIndex = 6
AntiStompLbl.Parent = AntiStompRow

local AntiStompSwitch = Instance.new("TextButton")
AntiStompSwitch.Size = UDim2.new(0, 36, 0, 18)
AntiStompSwitch.Position = UDim2.new(0, 10, 0.5, -9)
AntiStompSwitch.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
AntiStompSwitch.Text = ""
AntiStompSwitch.BorderSizePixel = 0
AntiStompSwitch.AutoButtonColor = false
AntiStompSwitch.ZIndex = 6
AntiStompSwitch.Parent = AntiStompRow
addCorner(AntiStompSwitch, 9)

local AntiStompKnob = Instance.new("Frame")
AntiStompKnob.Size = UDim2.new(0, 14, 0, 14)
AntiStompKnob.Position = UDim2.new(0, 2, 0.5, -7)
AntiStompKnob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
AntiStompKnob.BorderSizePixel = 0
AntiStompKnob.ZIndex = 7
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

local NailsRow = Instance.new("Frame")
NailsRow.Size = UDim2.new(1, 0, 0, 30)
NailsRow.BackgroundColor3 = tFight.elementBackground
NailsRow.BackgroundTransparency = 0.3
NailsRow.BorderSizePixel = 0
NailsRow.ZIndex = 5
NailsRow.Parent = FightPage
NailsRow.LayoutOrder = 4
addCorner(NailsRow, 6)
addStroke(NailsRow, tFight.elementStroke, 1, 0.4)

local NailsLbl = Instance.new("TextLabel")
NailsLbl.Size = UDim2.new(1, -60, 1, 0)
NailsLbl.Position = UDim2.new(0, 50, 0, 0)
NailsLbl.BackgroundTransparency = 1
NailsLbl.Text = "💅🏻  Farm Nails"
NailsLbl.TextColor3 = tFight.text
NailsLbl.Font = Enum.Font.GothamBold
NailsLbl.TextSize = 10
NailsLbl.TextXAlignment = Enum.TextXAlignment.Left
NailsLbl.ZIndex = 6
NailsLbl.Parent = NailsRow

local NailsSwitch = Instance.new("TextButton")
NailsSwitch.Size = UDim2.new(0, 36, 0, 18)
NailsSwitch.Position = UDim2.new(0, 10, 0.5, -9)
NailsSwitch.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
NailsSwitch.Text = ""
NailsSwitch.BorderSizePixel = 0
NailsSwitch.AutoButtonColor = false
NailsSwitch.ZIndex = 6
NailsSwitch.Parent = NailsRow
addCorner(NailsSwitch, 9)

local NailsKnob = Instance.new("Frame")
NailsKnob.Size = UDim2.new(0, 14, 0, 14)
NailsKnob.Position = UDim2.new(0, 2, 0.5, -7)
NailsKnob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
NailsKnob.BorderSizePixel = 0
NailsKnob.ZIndex = 7
NailsKnob.Parent = NailsSwitch
addCorner(NailsKnob, 7)

local TOOL_KEYWORD = "punch"
local nailsRunning = false
local originalBags = {}

local function GetAllBags()
    local list = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name == "Part" then
            local bb = obj:FindFirstChild("BillboardGui")
            if bb then
                table.insert(list, {part = obj, bb = bb})
            end
        end
    end
    return list
end

local function GetText(bb)
    for _, d in ipairs(bb:GetDescendants()) do
        if d:IsA("TextLabel") and d.Text ~= "" then return d.Text end
    end
    return nil
end

local function IsMax(text)
    if not text then return false end
    if string.find(string.lower(text), "max") then return true end
    local cur, mx = text:match("(%d+)%s*/%s*(%d+)")
    if cur and mx then return tonumber(cur) >= tonumber(mx) end
    return false
end

local function AllBagsMaxed()
    local bags = GetAllBags()
    if #bags == 0 then return false end
    for _, bag in ipairs(bags) do
        if not IsMax(GetText(bag.bb)) then return false end
    end
    return true
end

local function GetNailsTool()
    local char = Player.Character
    if not char then return nil end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and string.find(string.lower(t.Name), TOOL_KEYWORD) then return t end
    end
    local bp = Player:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and string.find(string.lower(t.Name), TOOL_KEYWORD) then return t end
        end
    end
    return nil
end

local function MoveBags()
    local bags = GetAllBags()
    if #bags == 0 then return end
    local char = Player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if next(originalBags) == nil then
        for i, bag in ipairs(bags) do
            originalBags[i] = {
                part = bag.part,
                cframe = bag.part.CFrame,
                trans = bag.part.Transparency,
                bb = bag.bb,
                bb_enabled = bag.bb.Enabled
            }
        end
    end

    local look = hrp.CFrame.LookVector
    local flatLook = Vector3.new(look.X, 0, look.Z).Unit
    local targetPos = hrp.Position + flatLook * 5

    for i, bag in ipairs(bags) do
        pcall(function()
            bag.part.Anchored = true
            bag.part.CFrame = CFrame.new(targetPos)
            bag.part.Transparency = 1
            bag.part.CanCollide = false
            bag.bb.Enabled = false
        end)
    end
end

local function RestoreBags()
    for i, d in pairs(originalBags) do
        if d.part and d.part.Parent then
            pcall(function()
                d.part.CFrame = d.cframe
                d.part.Transparency = d.trans
                d.part.Anchored = false
                if d.bb then d.bb.Enabled = d.bb_enabled end
            end)
        end
    end
    originalBags = {}
end

local function StopFarmNails()
    nailsRunning = false
    tween(NailsSwitch, 0.15, {BackgroundColor3 = Color3.fromRGB(60, 60, 70)})
    tween(NailsKnob, 0.15, {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(200, 200, 200)})
    RestoreBags()
end

local function StartFarmNails()
    if nailsRunning then return end
    if AllBagsMaxed() then return end
    nailsRunning = true
    tween(NailsSwitch, 0.15, {BackgroundColor3 = tFight.accent})
    tween(NailsKnob, 0.15, {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
    task.spawn(function()
        while nailsRunning do
            local char = Player.Character
            if char then
                MoveBags()
                local tool = GetNailsTool()
                if tool then
                    if tool.Parent ~= char then
                        local hum = char:FindFirstChildOfClass("Humanoid")
                        if hum then hum:EquipTool(tool) else tool.Parent = char end
                        task.wait(0.1)
                    end
                    pcall(function() if tool:IsDescendantOf(char) then tool:Activate() end end)
                end
                if AllBagsMaxed() then
                    StopFarmNails()
                    break
                end
            end
            task.wait(0.1)
        end
    end)
end

local function ToggleFarmNails()
    if nailsRunning then
        StopFarmNails()
    else
        StartFarmNails()
    end
end

NailsSwitch.MouseButton1Click:Connect(ToggleFarmNails)

TH.UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F then ToggleFarmNails() end
end)

table.insert(TH.themeRefreshers, function(t)
    FightHeader.TextColor3 = t.accent
    AntiStompRow.BackgroundColor3 = t.elementBackground
    AntiStompLbl.TextColor3 = t.text
    NailsRow.BackgroundColor3 = t.elementBackground
    NailsLbl.TextColor3 = t.text
end)
