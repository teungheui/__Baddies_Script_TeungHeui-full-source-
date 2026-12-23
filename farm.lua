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

local SlayDivider = Instance.new("Frame")
SlayDivider.Size = UDim2.new(1, 0, 0, 1)
SlayDivider.BackgroundColor3 = tFarm.elementStroke
SlayDivider.BackgroundTransparency = 0.3
SlayDivider.BorderSizePixel = 0
SlayDivider.ZIndex = 5
SlayDivider.Parent = FarmPage
SlayDivider.LayoutOrder = 4

local SlayHeader = Instance.new("TextLabel")
SlayHeader.Size = UDim2.new(1, 0, 0, 20)
SlayHeader.BackgroundTransparency = 1
SlayHeader.Text = "💅🏻  FARM SLAY"
SlayHeader.TextColor3 = tFarm.accent
SlayHeader.Font = Enum.Font.GothamBold
SlayHeader.TextSize = 12
SlayHeader.TextXAlignment = Enum.TextXAlignment.Left
SlayHeader.ZIndex = 5
SlayHeader.Parent = FarmPage
SlayHeader.LayoutOrder = 5

local SlayRow = Instance.new("Frame")
SlayRow.Size = UDim2.new(1, 0, 0, 36)
SlayRow.BackgroundTransparency = 1
SlayRow.ZIndex = 5
SlayRow.Parent = FarmPage
SlayRow.LayoutOrder = 6

local MainBtn = Instance.new("TextButton")
MainBtn.Size = UDim2.new(0.5, -3, 0, 36)
MainBtn.Position = UDim2.new(0, 0, 0, 0)
MainBtn.BackgroundColor3 = tFarm.elementBackground
MainBtn.BackgroundTransparency = 0.1
MainBtn.Text = "🟢  MAIN"
MainBtn.TextColor3 = tFarm.accent
MainBtn.Font = Enum.Font.GothamBold
MainBtn.TextSize = 11
MainBtn.BorderSizePixel = 0
MainBtn.AutoButtonColor = false
MainBtn.ZIndex = 5
MainBtn.Parent = SlayRow
addCorner(MainBtn, 6)
local MainStroke = addStroke(MainBtn, tFarm.accent, 1, 0.3)

local CloneBtn = Instance.new("TextButton")
CloneBtn.Size = UDim2.new(0.5, -3, 0, 36)
CloneBtn.Position = UDim2.new(0.5, 3, 0, 0)
CloneBtn.BackgroundColor3 = tFarm.elementBackground
CloneBtn.BackgroundTransparency = 0.1
CloneBtn.Text = "👥  CLONE"
CloneBtn.TextColor3 = tFarm.accent
CloneBtn.Font = Enum.Font.GothamBold
CloneBtn.TextSize = 11
CloneBtn.BorderSizePixel = 0
CloneBtn.AutoButtonColor = false
CloneBtn.ZIndex = 5
CloneBtn.Parent = SlayRow
addCorner(CloneBtn, 6)
local CloneStroke = addStroke(CloneBtn, tFarm.accent, 1, 0.3)

local MainPanel = Instance.new("Frame")
MainPanel.Size = UDim2.new(1, 0, 0, 0)
MainPanel.BackgroundTransparency = 1
MainPanel.ZIndex = 5
MainPanel.Parent = FarmPage
MainPanel.LayoutOrder = 7
MainPanel.Visible = false
MainPanel.AutomaticSize = Enum.AutomaticSize.Y

local mainLayout = Instance.new("UIListLayout")
mainLayout.SortOrder = Enum.SortOrder.LayoutOrder
mainLayout.Padding = UDim.new(0, 6)
mainLayout.Parent = MainPanel

local ClonePanel = Instance.new("Frame")
ClonePanel.Size = UDim2.new(1, 0, 0, 0)
ClonePanel.BackgroundTransparency = 1
ClonePanel.ZIndex = 5
ClonePanel.Parent = FarmPage
ClonePanel.LayoutOrder = 8
ClonePanel.Visible = false
ClonePanel.AutomaticSize = Enum.AutomaticSize.Y

local cloneLayout = Instance.new("UIListLayout")
cloneLayout.SortOrder = Enum.SortOrder.LayoutOrder
cloneLayout.Padding = UDim.new(0, 6)
cloneLayout.Parent = ClonePanel

local POS = Vector3.new(-8.34, 649.20, -0.28)
local CFG = {
    Path = {"CentralBank", "Laser"},
    MaxTouches = 7,
    CheckInterval = 0.01,
    TeleportWait = 0.3,
    DistanceThreshold = 5,
    TouchPerCycle = 3,
    StompRadius = 100,
    StompHealthMin = 1,
    StompHealthMax = 10,
    StompCooldown = 0.5,
    StompRange = 5,
}

local remote_stomp = TH.ReplicatedStorage:FindFirstChild("STOMPEVENT")
local webhookURL = ""
local webhookMsgID = nil
local slayStart = 0
local farmStart = 0
local mainRunning = false
local cloneRunning = false
local floatingGui = nil
local mainThread = nil
local cloneThread = nil
local webhookThread = nil

local function getHRP()
    local c = Player.Character
    if not c then return nil end
    return c:FindFirstChild("HumanoidRootPart")
        or c:FindFirstChild("UpperTorso")
        or c:FindFirstChild("Torso")
end

local function getLaser()
    local cur = workspace
    for _, n in ipairs(CFG.Path) do
        if not cur then return nil end
        cur = cur:FindFirstChild(n)
    end
    return cur
end

local function isRagdoll()
    local c = Player.Character
    if not c then return false end
    local h = c:FindFirstChildOfClass("Humanoid")
    if not h then return false end
    if h.PlatformStand or h.Sit or h.Health <= 0 then return true end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("Motor6D") and p.Enabled == false then return true end
    end
    return false
end

local function fireTouch(a, b, t)
    if type(firetouchinterest) == "function" then
        pcall(firetouchinterest, a, b, t)
        return true
    elseif type(firetouchtransmitter) == "function" then
        local ti = a:FindFirstChild("TouchInterest")
            or a:FindFirstChildOfClass("TouchTransmitter")
        if ti then
            pcall(firetouchtransmitter, ti, b, t)
            return true
        end
    end
    return false
end

local function touchOnce(laser, hrp)
    if laser.CanTouch == false then laser.CanTouch = true end
    fireTouch(laser, hrp, 0)
    fireTouch(laser, hrp, 1)
end

local function atPos()
    local hrp = getHRP()
    if not hrp then return false end
    return (hrp.Position - POS).Magnitude <= CFG.DistanceThreshold
end

local function teleport()
    local hrp = getHRP()
    if not hrp then return false end
    hrp.CFrame = CFrame.new(POS)
    return true
end

local function ensureAtPos()
    teleport()
    task.wait(CFG.TeleportWait)
    local tries = 0
    while cloneRunning and not atPos() and tries < 10 do
        teleport()
        task.wait(CFG.CheckInterval)
        tries = tries + 1
    end
end

local needsTeleport = false
local lastChar = nil
local respawnConn = nil
local watchdogConn = nil

local function forceTeleportUntilAtPos()
    local tries = 0
    while cloneRunning and tries < 200 do
        local hrp = getHRP()
        if hrp then
            pcall(function() hrp.CFrame = CFrame.new(POS) end)
            task.wait(0.05)
            if atPos() then
                needsTeleport = false
                return true
            end
        end
        tries = tries + 1
        task.wait(0.05)
    end
    return false
end

local function onCharacterSpawned(char)
    if not cloneRunning then return end
    needsTeleport = true
    task.spawn(function()
        local hrp = char:WaitForChild("HumanoidRootPart", 10)
        if not hrp then return end
        task.wait(0.1)
        if not cloneRunning then return end
        forceTeleportUntilAtPos()
    end)
end

local function startRespawnWatchdog()
    if respawnConn then respawnConn:Disconnect() end
    if watchdogConn then watchdogConn:Disconnect() end

    respawnConn = Player.CharacterAdded:Connect(function(char)
        onCharacterSpawned(char)
    end)

    watchdogConn = TH.RunService.Heartbeat:Connect(function()
        if not cloneRunning then return end
        if needsTeleport then return end
        local char = Player.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        if char ~= lastChar then
            lastChar = char
            needsTeleport = true
            task.spawn(function()
                task.wait(0.05)
                if cloneRunning then forceTeleportUntilAtPos() end
            end)
        end
    end)
end

local function stopRespawnWatchdog()
    if respawnConn then respawnConn:Disconnect(); respawnConn = nil end
    if watchdogConn then watchdogConn:Disconnect(); watchdogConn = nil end
    needsTeleport = false
    lastChar = nil
end

local function touchLoop(laser)
    local touched = 0
    while cloneRunning do
        if needsTeleport then
            task.wait(0.05)
            continue
        end
        if isRagdoll() then
            task.wait(0.2)
            continue
        end
        local hrp = getHRP()
        if not hrp then
            task.wait(0.2)
            continue
        end
        if not atPos() then
            pcall(function() hrp.CFrame = CFrame.new(POS) end)
            task.wait(0.05)
            continue
        end
        for _ = 1, CFG.TouchPerCycle do
            touchOnce(laser, hrp)
        end
        touched = touched + CFG.TouchPerCycle
        task.wait(CFG.CheckInterval)
        if touched >= CFG.MaxTouches then
            touched = 0
            task.wait(0.05)
        end
    end
end

local function cloneStart()
    if cloneRunning then return end
    cloneRunning = true
    needsTeleport = false
    lastChar = Player.Character
    startRespawnWatchdog()
    cloneThread = task.spawn(function()
        while cloneRunning do
            local hrp = getHRP()
            if not hrp then
                task.wait(0.2)
                continue
            end
            if needsTeleport then
                forceTeleportUntilAtPos()
                if not cloneRunning then break end
            end
            teleport()
            task.wait(CFG.TeleportWait)
            if not cloneRunning then break end
            ensureAtPos()
            if not cloneRunning then break end
            local laser = getLaser()
            if not laser then
                task.wait(0.3)
                continue
            end
            touchLoop(laser)
            if not cloneRunning then break end
        end
    end)
end

local function cloneStop()
    cloneRunning = false
    needsTeleport = false
    stopRespawnWatchdog()
    if cloneThread then
        pcall(task.cancel, cloneThread)
        cloneThread = nil
    end
end

local function findStompTarget()
    local hrp = getHRP()
    if not hrp then return nil end
    local best, bestDist = nil, math.huge
    for _, p in ipairs(TH.Players:GetPlayers()) do
        if p ~= Player then
            local c = p.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            local r = c and c:FindFirstChild("HumanoidRootPart")
            if h and r and h.Health >= CFG.StompHealthMin and h.Health <= CFG.StompHealthMax then
                local d = (r.Position - POS).Magnitude
                if d <= CFG.StompRadius and d < bestDist then
                    bestDist = d
                    best = p
                end
            end
        end
    end
    return best
end

local function getSlay()
    local s = Player:FindFirstChild("leaderstats")
    if s then
        local v = s:FindFirstChild("Slays")
        if v then return v.Value end
    end
    return 0
end

local function formatTime(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = math.floor(sec % 60)
    return string.format("%02d:%02d:%02d", h, m, s)
end

local function buildEmbed()
    local total = getSlay()
    local farmed = total - slayStart
    local elapsed = (farmStart > 0) and (os.time() - farmStart) or 0
    local timeStr = formatTime(elapsed)
    local now = os.date("!%Y-%m-%dT%H:%M:%SZ", os.time())
    return {
        title = "˚₊‧꒰ა 📊 **SLAY FARMING PROGRESS** 📊 ໒꒱ ‧₊˚",
        description = string.format(
            "💅 Total Slay goal: `%d\n`💥 Slay farmed: `%d\n`⏰ Time spent: `%s\n`\n╭─────── ⋅ʚ♡ɞ⋅ ───────╮\n 🕒 Last updated: `%s\n`╰─────── ⋅ʚ♡ɞ⋅ ───────╯",
            total, farmed, timeStr, os.date("%H:%M:%S")
        ),
        color = tonumber("a8d8ff", 16),
        author = {
            name = "TeH Notification🔔",
            icon_url = "https://cdn.upanhlaylink.com/i/RZ1wIk6t.jpg"
        },
        footer = { text = "TeH Notification🔔" },
        timestamp = now,
        image = { url = "https://cdn.upanhlaylink.com/i/f5JtuURe.gif" }
    }
end

local function getRequest()
    if typeof(request) == "function" then return request end
    if typeof(http_request) == "function" then return http_request end
    if syn and typeof(syn.request) == "function" then return syn.request end
    if http and typeof(http.request) == "function" then return http.request end
    return nil
end

local HttpService = game:GetService("HttpService")

local function webhookSend()
    if webhookURL == "" then return false end
    local req = getRequest()
    if not req then return false end
    local data = {
        username = "TeH Community",
        avatar_url = "https://cdn.upanhlaylink.com/i/RZ1wIk6t.jpg",
        embeds = { buildEmbed() }
    }
    local ok, body = pcall(function() return HttpService:JSONEncode(data) end)
    if not ok then return false end
    local url = webhookURL
    if string.find(url, "?") then url = url .. "&wait=true" else url = url .. "?wait=true" end
    local ok2, res = pcall(function()
        return req({
            Url = url,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = body
        })
    end)
    if not ok2 or not res then return false end
    local code = tonumber(res.StatusCode or res.Status)
    if code and code >= 400 then return false end
    local ok3, msg = pcall(function() return HttpService:JSONDecode(res.Body) end)
    if ok3 and msg then webhookMsgID = msg.id end
    return true
end

local function webhookEdit()
    if webhookURL == "" or not webhookMsgID then return end
    local req = getRequest()
    if not req then return end
    local data = { embeds = { buildEmbed() } }
    local ok, body = pcall(function() return HttpService:JSONEncode(data) end)
    if not ok then return end
    local url = webhookURL .. "/messages/" .. tostring(webhookMsgID)
    pcall(function()
        req({
            Url = url,
            Method = "PATCH",
            Headers = { ["Content-Type"] = "application/json" },
            Body = body
        })
    end)
end

local webhookBtn = Instance.new("TextButton")
webhookBtn.Size = UDim2.new(1, 0, 0, 30)
webhookBtn.BackgroundColor3 = tFarm.elementBackground
webhookBtn.BackgroundTransparency = 0.3
webhookBtn.Text = "＋  Add Webhook"
webhookBtn.TextColor3 = tFarm.text
webhookBtn.Font = Enum.Font.GothamBold
webhookBtn.TextSize = 10
webhookBtn.BorderSizePixel = 0
webhookBtn.AutoButtonColor = false
webhookBtn.ZIndex = 6
webhookBtn.Parent = MainPanel
webhookBtn.LayoutOrder = 1
addCorner(webhookBtn, 6)
addStroke(webhookBtn, tFarm.elementStroke, 1, 0.4)

local webhookFrame = Instance.new("Frame")
webhookFrame.Size = UDim2.new(1, 0, 0, 76)
webhookFrame.BackgroundTransparency = 1
webhookFrame.ZIndex = 6
webhookFrame.Parent = MainPanel
webhookFrame.LayoutOrder = 2
webhookFrame.Visible = false

local webhookBox = Instance.new("TextBox")
webhookBox.Size = UDim2.new(1, 0, 0, 32)
webhookBox.Position = UDim2.new(0, 0, 0, 0)
webhookBox.BackgroundColor3 = tFarm.elementBackground
webhookBox.BackgroundTransparency = 0.3
webhookBox.PlaceholderText = "Dán webhook URL..."
webhookBox.Text = ""
webhookBox.TextColor3 = tFarm.text
webhookBox.Font = Enum.Font.Gotham
webhookBox.TextSize = 10
webhookBox.ClearTextOnFocus = false
webhookBox.TextXAlignment = Enum.TextXAlignment.Left
webhookBox.BorderSizePixel = 0
webhookBox.ZIndex = 7
webhookBox.Parent = webhookFrame
addCorner(webhookBox, 6)
addStroke(webhookBox, tFarm.elementStroke, 1, 0.4)

local webhookSave = Instance.new("TextButton")
webhookSave.Size = UDim2.new(0.5, -3, 0, 28)
webhookSave.Position = UDim2.new(0, 0, 0, 38)
webhookSave.BackgroundColor3 = tFarm.accent
webhookSave.BackgroundTransparency = 0.2
webhookSave.Text = "Save"
webhookSave.TextColor3 = Color3.new(1, 1, 1)
webhookSave.Font = Enum.Font.GothamBold
webhookSave.TextSize = 10
webhookSave.BorderSizePixel = 0
webhookSave.ZIndex = 7
webhookSave.Parent = webhookFrame
addCorner(webhookSave, 6)

local webhookCancel = Instance.new("TextButton")
webhookCancel.Size = UDim2.new(0.5, -3, 0, 28)
webhookCancel.Position = UDim2.new(0.5, 3, 0, 38)
webhookCancel.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
webhookCancel.Text = "Cancel"
webhookCancel.TextColor3 = Color3.new(1, 1, 1)
webhookCancel.Font = Enum.Font.GothamBold
webhookCancel.TextSize = 10
webhookCancel.BorderSizePixel = 0
webhookCancel.ZIndex = 7
webhookCancel.Parent = webhookFrame
addCorner(webhookCancel, 6)

webhookBtn.MouseButton1Click:Connect(function()
    webhookBtn.Visible = false
    webhookFrame.Visible = true
    webhookBox.Text = webhookURL
end)

webhookSave.MouseButton1Click:Connect(function()
    local u = webhookBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
    webhookURL = u
    webhookFrame.Visible = false
    webhookBtn.Visible = true
    webhookBtn.Text = u ~= "" and "✅  Webhook Saved" or "＋  Add Webhook"
    if u ~= "" then
        slayStart = getSlay()
        if farmStart == 0 then farmStart = os.time() end
        webhookSend()
    end
end)

webhookCancel.MouseButton1Click:Connect(function()
    webhookFrame.Visible = false
    webhookBtn.Visible = true
end)

local function createActionRow(parent, order)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 28)
    row.BackgroundTransparency = 1
    row.ZIndex = 5
    row.LayoutOrder = order
    row.Parent = parent

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(50, 80, 60)
    btn.BackgroundTransparency = 0.2
    btn.Text = "ON"
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 10
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.ZIndex = 6
    btn.Parent = row
    addCorner(btn, 6)
    local stroke = addStroke(btn, tFarm.accent, 1, 0.3)

    return row, btn, stroke
end

local mainActionRow, mainActionBtn, mainActionStroke = createActionRow(MainPanel, 3)
local cloneActionRow, cloneActionBtn, cloneActionStroke = createActionRow(ClonePanel, 1)

local function updateActionBtn(btn, stroke, on)
    if on then
        btn.Text = "ON"
        btn.BackgroundColor3 = tFarm.accent
        btn.TextColor3 = tFarm.tabSelectedText
        tween(stroke, 0.15, {Color = tFarm.accentLight, Transparency = 0})
    else
        btn.Text = "OFF"
        btn.BackgroundColor3 = tFarm.elementBackground
        btn.TextColor3 = tFarm.accent
        tween(stroke, 0.15, {Color = tFarm.elementStroke, Transparency = 0.4})
    end
end

updateActionBtn(mainActionBtn, mainActionStroke, false)
updateActionBtn(cloneActionBtn, cloneActionStroke, false)

local function showWarnPopup(featureOn, featureWant)
    local old = TH.MainGui:FindFirstChild("SlayWarnPopup")
    if old then old:Destroy() end
    local popup = Instance.new("Frame")
    popup.Name = "SlayWarnPopup"
    popup.Size = UDim2.new(0, 280, 0, 110)
    popup.Position = UDim2.new(0.5, -140, 0.5, -55)
    popup.BackgroundColor3 = tFarm.background
    popup.BorderSizePixel = 0
    popup.ZIndex = 2000
    popup.Parent = TH.MainGui
    addCorner(popup, 10)
    addStroke(popup, tFarm.accent, 1.2, 0.3)

    local msg = Instance.new("TextLabel")
    msg.Size = UDim2.new(1, -20, 0, 70)
    msg.Position = UDim2.new(0, 10, 0, 10)
    msg.BackgroundTransparency = 1
    msg.Text = "You currently have " .. featureOn .. " enabled. Please disable it before enabling the " .. featureWant .. "."
    msg.TextColor3 = tFarm.text
    msg.Font = Enum.Font.Gotham
    msg.TextSize = 11
    msg.TextWrapped = true
    msg.TextXAlignment = Enum.TextXAlignment.Left
    msg.TextYAlignment = Enum.TextYAlignment.Center
    msg.ZIndex = 2001
    msg.Parent = popup

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 80, 0, 26)
    closeBtn.Position = UDim2.new(1, -90, 1, -34)
    closeBtn.BackgroundColor3 = tFarm.accent
    closeBtn.Text = "Close"
    closeBtn.TextColor3 = tFarm.tabSelectedText
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 10
    closeBtn.BorderSizePixel = 0
    closeBtn.AutoButtonColor = false
    closeBtn.ZIndex = 2001
    closeBtn.Parent = popup
    addCorner(closeBtn, 6)

    closeBtn.MouseButton1Click:Connect(function()
        if popup.Parent then popup:Destroy() end
    end)
end

local function createFloatingGui()
    if floatingGui then return end
    local gui = Instance.new("ScreenGui")
    gui.Name = "SlayInfoGui"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999998
    pcall(function() gui.Parent = game:GetService("CoreGui") end)
    if not gui.Parent then gui.Parent = Player:WaitForChild("PlayerGui") end

    local frame = Instance.new("Frame", gui)
    frame.Size = UDim2.new(0, 240, 0, 120)
    frame.Position = UDim2.new(0, 20, 0, 20)
    frame.BackgroundColor3 = tFarm.elementBackground
    frame.BackgroundTransparency = 0.15
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.ClipsDescendants = true
    addCorner(frame, 10)
    addStroke(frame, tFarm.accent, 1.5, 0.3)

    local title = Instance.new("TextLabel", frame)
    title.Size = UDim2.new(1, -16, 0, 24)
    title.Position = UDim2.new(0, 8, 0, 4)
    title.BackgroundTransparency = 1
    title.Text = "📊 SLAY FARMING"
    title.TextColor3 = tFarm.accent
    title.Font = Enum.Font.GothamBold
    title.TextSize = 11
    title.TextXAlignment = Enum.TextXAlignment.Left

    local line1 = Instance.new("TextLabel", frame)
    line1.Size = UDim2.new(1, -16, 0, 16)
    line1.Position = UDim2.new(0, 8, 0, 30)
    line1.BackgroundTransparency = 1
    line1.Text = "Total: 0"
    line1.TextColor3 = tFarm.text
    line1.Font = Enum.Font.Gotham
    line1.TextSize = 10
    line1.TextXAlignment = Enum.TextXAlignment.Left

    local line2 = Instance.new("TextLabel", frame)
    line2.Size = UDim2.new(1, -16, 0, 16)
    line2.Position = UDim2.new(0, 8, 0, 48)
    line2.BackgroundTransparency = 1
    line2.Text = "Farmed: 0"
    line2.TextColor3 = tFarm.text
    line2.Font = Enum.Font.Gotham
    line2.TextSize = 10
    line2.TextXAlignment = Enum.TextXAlignment.Left

    local line3 = Instance.new("TextLabel", frame)
    line3.Size = UDim2.new(1, -16, 0, 16)
    line3.Position = UDim2.new(0, 8, 0, 66)
    line3.BackgroundTransparency = 1
    line3.Text = "Time: 00:00:00"
    line3.TextColor3 = tFarm.text
    line3.Font = Enum.Font.Gotham
    line3.TextSize = 10
    line3.TextXAlignment = Enum.TextXAlignment.Left

    local line4 = Instance.new("TextLabel", frame)
    line4.Size = UDim2.new(1, -16, 0, 16)
    line4.Position = UDim2.new(0, 8, 0, 84)
    line4.BackgroundTransparency = 1
    line4.Text = "Updated: --:--:--"
    line4.TextColor3 = tFarm.text
    line4.Font = Enum.Font.Gotham
    line4.TextSize = 10
    line4.TextXAlignment = Enum.TextXAlignment.Left

    local dragging = false
    local dragStart, startPos
    frame.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = i.Position
            startPos = frame.Position
        end
    end)
    TH.UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    TH.UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    floatingGui = gui

    task.spawn(function()
        while floatingGui == gui and gui.Parent do
            local total = getSlay()
            local farmed = total - slayStart
            local elapsed = (farmStart > 0) and (os.time() - farmStart) or 0
            line1.Text = "Total: " .. tostring(total)
            line2.Text = "Farmed: " .. tostring(farmed)
            line3.Text = "Time: " .. formatTime(elapsed)
            line4.Text = "Updated: " .. os.date("%H:%M:%S")
            task.wait(1)
        end
    end)
end

local function destroyFloatingGui()
    if floatingGui then
        floatingGui:Destroy()
        floatingGui = nil
    end
end

local function stopMainSlay()
    mainRunning = false
    if mainThread then
        pcall(task.cancel, mainThread)
        mainThread = nil
    end
    if webhookThread then
        pcall(task.cancel, webhookThread)
        webhookThread = nil
    end
    destroyFloatingGui()
    updateActionBtn(mainActionBtn, mainActionStroke, false)
end

local function startMainSlay()
    if cloneRunning then
        showWarnPopup("Clone", "Main")
        return
    end
    mainRunning = true
    updateActionBtn(mainActionBtn, mainActionStroke, true)
    createFloatingGui()
    slayStart = getSlay()
    farmStart = os.time()
    if webhookURL ~= "" then
        webhookSend()
        webhookThread = task.spawn(function()
            while mainRunning do
                task.wait(10)
                if mainRunning then webhookEdit() end
            end
        end)
    end
    mainThread = task.spawn(function()
        while mainRunning do
            task.wait(0.1)
            local target = findStompTarget()
            if target then
                local tc = target.Character
                local tr = tc and tc:FindFirstChild("HumanoidRootPart")
                local hrp = getHRP()
                if tr and hrp then
                    hrp.CFrame = CFrame.new(tr.Position)
                    task.wait(0.05)
                    if remote_stomp then
                        pcall(function() remote_stomp:FireServer() end)
                        task.wait(CFG.StompCooldown)
                    end
                end
            else
                if not atPos() then teleport() end
                task.wait(0.1)
            end
        end
    end)
end

mainActionBtn.MouseButton1Click:Connect(function()
    if mainRunning then
        stopMainSlay()
    else
        startMainSlay()
    end
end)

local function stopCloneSlay()
    cloneStop()
    updateActionBtn(cloneActionBtn, cloneActionStroke, false)
end

local function startCloneSlay()
    if mainRunning then
        showWarnPopup("Main", "Clone")
        return
    end
    cloneStart()
    updateActionBtn(cloneActionBtn, cloneActionStroke, true)
end

cloneActionBtn.MouseButton1Click:Connect(function()
    if cloneRunning then
        stopCloneSlay()
    else
        startCloneSlay()
    end
end)

MainBtn.MouseButton1Click:Connect(function()
    local willOpen = not MainPanel.Visible
    MainPanel.Visible = willOpen
    ClonePanel.Visible = false
    if willOpen then
        tween(MainBtn, 0.15, {BackgroundColor3 = tFarm.accent, BackgroundTransparency = 0.2})
        MainBtn.TextColor3 = tFarm.tabSelectedText
        tween(MainStroke, 0.15, {Color = tFarm.accentLight, Transparency = 0})
        tween(CloneBtn, 0.15, {BackgroundColor3 = tFarm.elementBackground, BackgroundTransparency = 0.1})
        CloneBtn.TextColor3 = tFarm.accent
        tween(CloneStroke, 0.15, {Color = tFarm.accent, Transparency = 0.3})
    else
        tween(MainBtn, 0.15, {BackgroundColor3 = tFarm.elementBackground, BackgroundTransparency = 0.1})
        MainBtn.TextColor3 = tFarm.accent
        tween(MainStroke, 0.15, {Color = tFarm.accent, Transparency = 0.3})
    end
end)

CloneBtn.MouseButton1Click:Connect(function()
    local willOpen = not ClonePanel.Visible
    ClonePanel.Visible = willOpen
    MainPanel.Visible = false
    if willOpen then
        tween(CloneBtn, 0.15, {BackgroundColor3 = tFarm.accent, BackgroundTransparency = 0.2})
        CloneBtn.TextColor3 = tFarm.tabSelectedText
        tween(CloneStroke, 0.15, {Color = tFarm.accentLight, Transparency = 0})
        tween(MainBtn, 0.15, {BackgroundColor3 = tFarm.elementBackground, BackgroundTransparency = 0.1})
        MainBtn.TextColor3 = tFarm.accent
        tween(MainStroke, 0.15, {Color = tFarm.accent, Transparency = 0.3})
    else
        tween(CloneBtn, 0.15, {BackgroundColor3 = tFarm.elementBackground, BackgroundTransparency = 0.1})
        CloneBtn.TextColor3 = tFarm.accent
        tween(CloneStroke, 0.15, {Color = tFarm.accent, Transparency = 0.3})
    end
end)

Player.CharacterAdded:Connect(function(char)
    if not cloneRunning then return end
    needsTeleport = true
    task.spawn(function()
        local hrp = char:WaitForChild("HumanoidRootPart", 10)
        if not hrp then return end
        task.wait(0.1)
        if not cloneRunning then return end
        forceTeleportUntilAtPos()
    end)
end)

table.insert(TH.themeRefreshers, function(t)
    FarmHeader.TextColor3 = t.accent
    ATMRow.BackgroundColor3 = t.elementBackground
    ATMLbl.TextColor3 = atmRunning and t.accent or t.text
    NailsRow.BackgroundColor3 = t.elementBackground
    NailsLbl.TextColor3 = nailsRunning and t.accent or t.text
    SlayDivider.BackgroundColor3 = t.elementStroke
    SlayHeader.TextColor3 = t.accent
    if MainPanel.Visible then
        MainBtn.BackgroundColor3 = t.accent
        MainBtn.TextColor3 = t.tabSelectedText
        MainStroke.Color = t.accentLight
    else
        MainBtn.BackgroundColor3 = t.elementBackground
        MainBtn.TextColor3 = t.accent
        MainStroke.Color = t.accent
    end
    if ClonePanel.Visible then
        CloneBtn.BackgroundColor3 = t.accent
        CloneBtn.TextColor3 = t.tabSelectedText
        CloneStroke.Color = t.accentLight
    else
        CloneBtn.BackgroundColor3 = t.elementBackground
        CloneBtn.TextColor3 = t.accent
        CloneStroke.Color = t.accent
    end
    updateActionBtn(mainActionBtn, mainActionStroke, mainRunning)
    updateActionBtn(cloneActionBtn, cloneActionStroke, cloneRunning)
end)
