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

local nailsRunning = false

local function getNailsTool()
    local char = Player.Character
    if not char then return nil end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and string.find(string.lower(t.Name), "punch") then
            return t
        end
    end
    local bp = Player:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and string.find(string.lower(t.Name), "punch") then
                return t
            end
        end
    end
    return nil
end

local function equipNailsTool(tool)
    local char = Player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum:EquipTool(tool)
    else
        tool.Parent = char
    end
end

NailsBtn.MouseButton1Click:Connect(function()
    nailsRunning = not nailsRunning
    if nailsRunning then
        NailsStatus.Text = "ON"
        NailsStatus.TextColor3 = Themes[TH.currentTheme].accent
        tween(NailsRow, 0.2, {BackgroundTransparency = 0.15})
        task.spawn(function()
            while nailsRunning do
                local char = Player.Character
                if not char then task.wait(0.5) continue end
                local tool = getNailsTool()
                if not tool then task.wait(0.5) continue end
                if tool.Parent ~= char then
                    equipNailsTool(tool)
                    task.wait(0.1)
                end
                pcall(function()
                    if tool:IsDescendantOf(char) then
                        tool:Activate()
                    end
                end)
                task.wait(0.1)
            end
        end)
    else
        NailsStatus.Text = "OFF"
        NailsStatus.TextColor3 = Themes[TH.currentTheme].subText
        tween(NailsRow, 0.2, {BackgroundTransparency = 0.3})
    end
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
