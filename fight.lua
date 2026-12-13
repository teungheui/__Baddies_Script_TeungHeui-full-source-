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
AutoHitLbl.Size = UDim2.new(1, -60, 1, 0)
AutoHitLbl.Position = UDim2.new(0, 10, 0, 0)
AutoHitLbl.BackgroundTransparency = 1
AutoHitLbl.Text = "🤜🏻  Auto Đánh"
AutoHitLbl.TextColor3 = tFight.text
AutoHitLbl.Font = Enum.Font.GothamBold
AutoHitLbl.TextSize = 10
AutoHitLbl.TextXAlignment = Enum.TextXAlignment.Left
AutoHitLbl.ZIndex = 6
AutoHitLbl.Parent = AutoHitRow

local AutoHitStatus = Instance.new("TextLabel")
AutoHitStatus.Size = UDim2.new(0, 40, 1, 0)
AutoHitStatus.Position = UDim2.new(1, -50, 0, 0)
AutoHitStatus.BackgroundTransparency = 1
AutoHitStatus.Text = "OFF"
AutoHitStatus.TextColor3 = tFight.subText
AutoHitStatus.Font = Enum.Font.GothamBold
AutoHitStatus.TextSize = 9
AutoHitStatus.TextXAlignment = Enum.TextXAlignment.Right
AutoHitStatus.ZIndex = 6
AutoHitStatus.Parent = AutoHitRow

local AutoHitBtn = Instance.new("TextButton")
AutoHitBtn.Size = UDim2.new(1, 0, 1, 0)
AutoHitBtn.BackgroundTransparency = 1
AutoHitBtn.Text = ""
AutoHitBtn.ZIndex = 7
AutoHitBtn.Parent = AutoHitRow

local autoHitEnabled = false

local function GetAutoHitTool()
    local char = Player.Character
    if not char then return nil end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then return tool end
    local bp = Player:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then return t end
        end
    end
    return nil
end

AutoHitBtn.MouseButton1Click:Connect(function()
    autoHitEnabled = not autoHitEnabled
    if autoHitEnabled then
        AutoHitStatus.Text = "ON"
        AutoHitStatus.TextColor3 = Themes[TH.currentTheme].accent
        tween(AutoHitRow, 0.2, {BackgroundTransparency = 0.15})
        task.spawn(function()
            while autoHitEnabled do
                local char = Player.Character
                if char then
                    local tool = GetAutoHitTool()
                    if tool then
                        if tool.Parent ~= char then
                            local hum = char:FindFirstChildOfClass("Humanoid")
                            if hum then hum:EquipTool(tool) else tool.Parent = char end
                            task.wait(0.1)
                        end
                        pcall(function()
                            for i = 1, 7 do
                                if tool:IsDescendantOf(char) then
                                    tool:Activate()
                                end
                            end
                        end)
                            end
                    pcall(function()
                        local grab = TH.ReplicatedStorage and TH.ReplicatedStorage:FindFirstChild("JALADADEPELOEVENT")
                        if grab then grab:FireServer() end
                    end)
                end
                task.wait(0.1)
            end
        end)
    else
        AutoHitStatus.Text = "OFF"
        AutoHitStatus.TextColor3 = Themes[TH.currentTheme].subText
        tween(AutoHitRow, 0.2, {BackgroundTransparency = 0.3})
    end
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
AntiStompLbl.Position = UDim2.new(0, 10, 0, 0)
AntiStompLbl.BackgroundTransparency = 1
AntiStompLbl.Text = "🛡  Anti Stomp"
AntiStompLbl.TextColor3 = tFight.text
AntiStompLbl.Font = Enum.Font.GothamBold
AntiStompLbl.TextSize = 10
AntiStompLbl.TextXAlignment = Enum.TextXAlignment.Left
AntiStompLbl.ZIndex = 6
AntiStompLbl.Parent = AntiStompRow

local AntiStompStatus = Instance.new("TextLabel")
AntiStompStatus.Size = UDim2.new(0, 40, 1, 0)
AntiStompStatus.Position = UDim2.new(1, -50, 0, 0)
AntiStompStatus.BackgroundTransparency = 1
AntiStompStatus.Text = "OFF"
AntiStompStatus.TextColor3 = tFight.subText
AntiStompStatus.Font = Enum.Font.GothamBold
AntiStompStatus.TextSize = 9
AntiStompStatus.TextXAlignment = Enum.TextXAlignment.Right
AntiStompStatus.ZIndex = 6
AntiStompStatus.Parent = AntiStompRow

local AntiStompBtn = Instance.new("TextButton")
AntiStompBtn.Size = UDim2.new(1, 0, 1, 0)
AntiStompBtn.BackgroundTransparency = 1
AntiStompBtn.Text = ""
AntiStompBtn.ZIndex = 7
AntiStompBtn.Parent = AntiStompRow

local antiStompEnabled = false
local antiStompPart = nil

AntiStompBtn.MouseButton1Click:Connect(function()
    antiStompEnabled = not antiStompEnabled
    if antiStompEnabled then
        AntiStompStatus.Text = "ON"
        AntiStompStatus.TextColor3 = Themes[TH.currentTheme].accent
        tween(AntiStompRow, 0.2, {BackgroundTransparency = 0.15})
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
        AntiStompStatus.Text = "OFF"
        AntiStompStatus.TextColor3 = Themes[TH.currentTheme].subText
        tween(AntiStompRow, 0.2, {BackgroundTransparency = 0.3})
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
NailsLbl.Position = UDim2.new(0, 10, 0, 0)
NailsLbl.BackgroundTransparency = 1
NailsLbl.Text = "💅🏻  Farm Nails"
NailsLbl.TextColor3 = tFight.text
NailsLbl.Font = Enum.Font.GothamBold
NailsLbl.TextSize = 10
NailsLbl.TextXAlignment = Enum.TextXAlignment.Left
NailsLbl.ZIndex = 6
NailsLbl.Parent = NailsRow

local NailsStatus = Instance.new("TextLabel")
NailsStatus.Size = UDim2.new(0, 40, 1, 0)
NailsStatus.Position = UDim2.new(1, -50, 0, 0)
NailsStatus.BackgroundTransparency = 1
NailsStatus.Text = "OFF"
NailsStatus.TextColor3 = tFight.subText
NailsStatus.Font = Enum.Font.GothamBold
NailsStatus.TextSize = 9
NailsStatus.TextXAlignment = Enum.TextXAlignment.Right
NailsStatus.ZIndex = 6
NailsStatus.Parent = NailsRow

local NailsBtn = Instance.new("TextButton")
NailsBtn.Size = UDim2.new(1, 0, 1, 0)
NailsBtn.BackgroundTransparency = 1
NailsBtn.Text = ""
NailsBtn.ZIndex = 7
NailsBtn.Parent = NailsRow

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
    NailsStatus.Text = "OFF"
    NailsStatus.TextColor3 = Themes[TH.currentTheme].subText
    tween(NailsRow, 0.2, {BackgroundTransparency = 0.3})
    RestoreBags()
end

local function StartFarmNails()
    if nailsRunning then return end
    if AllBagsMaxed() then return end
    nailsRunning = true
    NailsStatus.Text = "ON"
    NailsStatus.TextColor3 = Themes[TH.currentTheme].accent
    tween(NailsRow, 0.2, {BackgroundTransparency = 0.15})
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

NailsBtn.MouseButton1Click:Connect(ToggleFarmNails)

TH.UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.F then ToggleFarmNails() end
end)

table.insert(TH.themeRefreshers, function(t)
    FightHeader.TextColor3 = t.accent
    AntiStompRow.BackgroundColor3 = t.elementBackground
    AntiStompLbl.TextColor3 = t.text
    AntiStompStatus.TextColor3 = t.subText
    FightHint.TextColor3 = t.subText
    NailsRow.BackgroundColor3 = t.elementBackground
    NailsLbl.TextColor3 = t.text
    NailsStatus.TextColor3 = t.subText
end)
