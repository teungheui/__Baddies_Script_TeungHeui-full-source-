local TH = getgenv().TeungHeui
assert(TH and TH.MainGui, "")

local Player = TH.Player
local tween = TH.tween
local addCorner = TH.addCorner
local addStroke = TH.addStroke
local Themes = TH.Themes

local FarmPage = TH.CreatePage("Farm")
local tFarm = Themes[TH.currentTheme]

local FarmHeader = Instance.new("TextLabel")
FarmHeader.Size = UDim2.new(1, 0, 0, 20)
FarmHeader.BackgroundTransparency = 1
FarmHeader.Text = "🌾  FARM"
FarmHeader.TextColor3 = tFarm.accent
FarmHeader.Font = Enum.Font.GothamBold
FarmHeader.TextSize = 12
FarmHeader.TextXAlignment = Enum.TextXAlignment.Left
FarmHeader.ZIndex = 5
FarmHeader.Parent = FarmPage
FarmHeader.LayoutOrder = 1

local ATMRow = Instance.new("Frame")
ATMRow.Size = UDim2.new(1, 0, 0, 30)
ATMRow.BackgroundColor3 = tFarm.elementBackground
ATMRow.BackgroundTransparency = 0.3
ATMRow.BorderSizePixel = 0
ATMRow.ZIndex = 5
ATMRow.Parent = FarmPage
ATMRow.LayoutOrder = 2
addCorner(ATMRow, 6)
addStroke(ATMRow, tFarm.elementStroke, 1, 0.4)

local ATMLbl = Instance.new("TextLabel")
ATMLbl.Size = UDim2.new(1, -60, 1, 0)
ATMLbl.Position = UDim2.new(0, 10, 0, 0)
ATMLbl.BackgroundTransparency = 1
ATMLbl.Text = "🏧  Farm ATM"
ATMLbl.TextColor3 = tFarm.text
ATMLbl.Font = Enum.Font.GothamBold
ATMLbl.TextSize = 10
ATMLbl.TextXAlignment = Enum.TextXAlignment.Left
ATMLbl.ZIndex = 6
ATMLbl.Parent = ATMRow

local ATMSwitch = Instance.new("TextButton")
ATMSwitch.Size = UDim2.new(0, 34, 0, 18)
ATMSwitch.Position = UDim2.new(1, -44, 0.5, -9)
ATMSwitch.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
ATMSwitch.Text = ""
ATMSwitch.BorderSizePixel = 0
ATMSwitch.AutoButtonColor = false
ATMSwitch.ZIndex = 6
ATMSwitch.Parent = ATMRow
addCorner(ATMSwitch, 9)

local ATMKnob = Instance.new("Frame")
ATMKnob.Size = UDim2.new(0, 14, 0, 14)
ATMKnob.Position = UDim2.new(0, 2, 0.5, -7)
ATMKnob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
ATMKnob.BorderSizePixel = 0
ATMKnob.ZIndex = 7
ATMKnob.Parent = ATMSwitch
addCorner(ATMKnob, 7)

local atmSpeed = 60
local atmRunning = false
local atmTween = nil
local atmNoclipConn = nil
local atmNoclipOriginal = {}
local atmOriginalParts = {}

local function ENABLEFARMNOCLIP()
    if atmNoclipConn then return end
    atmNoclipConn = TH.RunService.Stepped:Connect(function()
        local char = Player.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    if atmNoclipOriginal[part] == nil then
                        atmNoclipOriginal[part] = part.CanCollide
                    end
                    part.CanCollide = false
                end
            end
        end
    end)
end

local function DISABLEFARMNOCLIP()
    if atmNoclipConn then
        atmNoclipConn:Disconnect()
        atmNoclipConn = nil
    end
    for part, state in pairs(atmNoclipOriginal) do
        if part and part.Parent then
            pcall(function() part.CanCollide = state end)
        end
    end
    atmNoclipOriginal = {}
end

local function FARMTWEENPOS(targetpos, speed)
    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root or typeof(targetpos) ~= "Vector3" then return false end
    ENABLEFARMNOCLIP()
    local finalpos = targetpos + Vector3.new(0, 4, 0)
    local distance = (root.Position - finalpos).Magnitude
    local duration = math.max(distance / (speed or 60), 0.1)
    if atmTween then pcall(function() atmTween:Cancel() end) end
    atmTween = TH.TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = CFrame.new(finalpos)})
    atmTween:Play()
    atmTween.Completed:Wait()
    atmTween = nil
    return true
end

local function FINDCLOSESTCASH()
    local folder = workspace:FindFirstChild("Cash")
    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not folder or not root then return nil end
    local closest, distance = nil, math.huge
    for _, cash in ipairs(folder:GetChildren()) do
        if cash:IsA("BasePart") and cash.Name == "Cash" and cash.Position.Y - cash.Size.Y * 0.5 >= 0 and not cash.Anchored and cash.Size.Magnitude >= 0.5 then
            local d = (root.Position - cash.Position).Magnitude
            if d < distance then closest, distance = cash, d end
        end
    end
    return closest
end

local function COLLECTCASHPROMPT(cash)
    if not cash then return end
    for _, prompt in ipairs(cash:GetDescendants()) do
        if prompt:IsA("ProximityPrompt") and prompt.Enabled then
            pcall(function()
                prompt.RequiresLineOfSight = false
                prompt.HoldDuration = 0
                if fireproximityprompt then
                    fireproximityprompt(prompt)
                else
                    prompt:InputHoldBegin()
                    task.wait(0.02)
                    prompt:InputHoldEnd()
                end
            end)
        end
    end
end

local atmHiddenVisuals = {}

local function HIDEATMVISUAL(obj)
    if atmHiddenVisuals[obj] ~= nil then return end
    local data = {}
    if obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") or obj:IsA("Beam") or obj:IsA("ParticleEmitter")
        or obj:IsA("Trail") or obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("Highlight")
        or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
        data.Enabled = obj.Enabled
        atmHiddenVisuals[obj] = data
        pcall(function() obj.Enabled = false end)
    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        data.Transparency = obj.Transparency
        atmHiddenVisuals[obj] = data
        pcall(function() obj.Transparency = 1 end)
    end
end

local function HIDEATMMODEL(model)
    for _, obj in ipairs(model:GetDescendants()) do
        HIDEATMVISUAL(obj)
    end
end

local function MODIFYATMTARGETS()
    local damageables = workspace:FindFirstChild("Damageables")
    if damageables then
        for _, model in ipairs(damageables:GetChildren()) do
            HIDEATMMODEL(model)
            for _, part in ipairs(model:GetDescendants()) do
                if part:IsA("BasePart") then
                    if not atmOriginalParts[part] then
                        atmOriginalParts[part] = {
                            Size = part.Size,
                            Transparency = part.Transparency,
                            CanCollide = part.CanCollide,
                            CastShadow = part.CastShadow,
                        }
                    end
                    part.Transparency = 1
                    pcall(function() part.LocalTransparencyModifier = 1 end)
                    pcall(function() part.CastShadow = false end)
                    part.Size = Vector3.new(1000, 1000, 1000)
                    part.CanCollide = false
                end
            end
        end
    end
end

local function RESTOREATMTARGETS()
    for obj, data in pairs(atmHiddenVisuals) do
        if obj and obj.Parent then
            if data.Enabled ~= nil then
                pcall(function() obj.Enabled = data.Enabled end)
            end
            if data.Transparency ~= nil then
                pcall(function() obj.Transparency = data.Transparency end)
            end
        end
    end
    atmHiddenVisuals = {}
    for part, data in pairs(atmOriginalParts) do
        if part and part.Parent then
            pcall(function()
                part.Size = data.Size
                part.Transparency = data.Transparency
                part.CanCollide = data.CanCollide
                part.CastShadow = data.CastShadow
                part.LocalTransparencyModifier = 0
            end)
        end
    end
    atmOriginalParts = {}
end

local function CLEARATMZONES()
    local plots = workspace:FindFirstChild("PresentHousePlots")
    if plots then
        for _, folder in ipairs(plots:GetChildren()) do
            local lock = folder:FindFirstChild("LockZone")
            if lock then pcall(function() lock:Destroy() end) end
        end
    end
    local mansion = workspace:FindFirstChild("Mansion")
    local detector = mansion and mansion:FindFirstChild("MansionDetector")
    if detector then pcall(function() detector:Destroy() end) end
end

local function FIREATMACTION()
    local character = Player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local backpack = Player:FindFirstChildOfClass("Backpack")
    if character and humanoid then
        local punchtool = nil
        for _, container in ipairs({character, backpack}) do
            if container then
                for _, item in ipairs(container:GetChildren()) do
                    if item:IsA("Tool") then
                        local name = item.Name:lower()
                        if name:find("1 punches", 1, true)
                            or name:find("1 punch", 1, true)
                            or name == "punches"
                            or name == "punch" then
                            punchtool = item
                            break
                        end
                    end
                end
            end
            if punchtool then break end
        end
        if punchtool and punchtool.Parent ~= character then
            pcall(function() humanoid:EquipTool(punchtool) end)
        end
    end
    local punch = TH.ReplicatedStorage:FindFirstChild("PUNCHEVENT")
    if punch then pcall(function() punch:FireServer(1) end) end
end

local function ENSUREFARMPVP()
    local characters = workspace:FindFirstChild("Characters")
    local mymodel = characters and characters:FindFirstChild(Player.Name)
    if not mymodel then return end
    if mymodel:FindFirstChild("hasPvpOn") then return end
    local modules = TH.ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    local changepvp = net and net:FindFirstChild("RE/ChangePVP")
    if changepvp then pcall(function() changepvp:FireServer() end) end
end

local function UpdateATMVisuals()
    if atmRunning then
        tween(ATMSwitch, 0.15, {BackgroundColor3 = tFarm.accent})
        tween(ATMKnob, 0.15, {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
        ATMLbl.TextColor3 = tFarm.accent
    else
        tween(ATMSwitch, 0.15, {BackgroundColor3 = Color3.fromRGB(60, 60, 70)})
        tween(ATMKnob, 0.15, {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(200, 200, 200)})
        ATMLbl.TextColor3 = tFarm.text
    end
end

local function StopATMFarm()
    atmRunning = false
    if atmTween then
        pcall(function() atmTween:Cancel() end)
        atmTween = nil
    end
    DISABLEFARMNOCLIP()
    RESTOREATMTARGETS()
    UpdateATMVisuals()
end

local function StartATMFarm()
    if atmRunning then return end
    atmRunning = true
    UpdateATMVisuals()
    ENSUREFARMPVP()
    MODIFYATMTARGETS()
    CLEARATMZONES()
    task.spawn(function()
        while atmRunning do
            ENSUREFARMPVP()
            MODIFYATMTARGETS()
            CLEARATMZONES()
            task.wait(0.5)
        end
    end)
    task.spawn(function()
        while atmRunning do
            FIREATMACTION()
            task.wait(0.01)
        end
    end)
    task.spawn(function()
        while atmRunning do
            ENSUREFARMPVP()
            local cash = FINDCLOSESTCASH()
            if cash then
                FARMTWEENPOS(cash.Position, atmSpeed)
                if atmRunning then COLLECTCASHPROMPT(cash) end
            else
                task.wait(0.5)
            end
            task.wait(0.05)
        end
    end)
end

ATMSwitch.MouseButton1Click:Connect(function()
    if atmRunning then
        StopATMFarm()
    else
        StartATMFarm()
    end
end)

local NailsRow = Instance.new("Frame")
NailsRow.Size = UDim2.new(1, 0, 0, 30)
NailsRow.BackgroundColor3 = tFarm.elementBackground
NailsRow.BackgroundTransparency = 0.3
NailsRow.BorderSizePixel = 0
NailsRow.ZIndex = 5
NailsRow.Parent = FarmPage
NailsRow.LayoutOrder = 3
addCorner(NailsRow, 6)
addStroke(NailsRow, tFarm.elementStroke, 1, 0.4)

local NailsLbl = Instance.new("TextLabel")
NailsLbl.Size = UDim2.new(1, -60, 1, 0)
NailsLbl.Position = UDim2.new(0, 10, 0, 0)
NailsLbl.BackgroundTransparency = 1
NailsLbl.Text = "💅🏻  Farm Nails"
NailsLbl.TextColor3 = tFarm.text
NailsLbl.Font = Enum.Font.GothamBold
NailsLbl.TextSize = 10
NailsLbl.TextXAlignment = Enum.TextXAlignment.Left
NailsLbl.ZIndex = 6
NailsLbl.Parent = NailsRow

local NailsSwitch = Instance.new("TextButton")
NailsSwitch.Size = UDim2.new(0, 34, 0, 18)
NailsSwitch.Position = UDim2.new(1, -44, 0.5, -9)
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

local function UpdateNailsVisuals()
    if nailsRunning then
        tween(NailsSwitch, 0.15, {BackgroundColor3 = tFarm.accent})
        tween(NailsKnob, 0.15, {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
        NailsLbl.TextColor3 = tFarm.accent
    else
        tween(NailsSwitch, 0.15, {BackgroundColor3 = Color3.fromRGB(60, 60, 70)})
        tween(NailsKnob, 0.15, {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(200, 200, 200)})
        NailsLbl.TextColor3 = tFarm.text
    end
end

local function StopFarmNails()
    nailsRunning = false
    UpdateNailsVisuals()
    RestoreBags()
end

local function StartFarmNails()
    if nailsRunning then return end
    if AllBagsMaxed() then return end
    nailsRunning = true
    UpdateNailsVisuals()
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

NailsSwitch.MouseButton1Click:Connect(function()
    if nailsRunning then
        StopFarmNails()
    else
        StartFarmNails()
    end
end)

table.insert(TH.themeRefreshers, function(t)
    FarmHeader.TextColor3 = t.accent
    ATMRow.BackgroundColor3 = t.elementBackground
    ATMLbl.TextColor3 = atmRunning and t.accent or t.text
    NailsRow.BackgroundColor3 = t.elementBackground
    NailsLbl.TextColor3 = nailsRunning and t.accent or t.text
end)
