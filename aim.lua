local TH = getgenv().TeungHeui
assert(TH and TH.MainGui, "[TH] aim.lua: gui.lua must be loaded first!")

local Players = TH.Players
local Player = TH.Player
local PlayerGui = TH.PlayerGui
local RunService = TH.RunService
local ReplicatedStorage = TH.ReplicatedStorage
local UserInputService = TH.UserInputService
local Themes = TH.Themes
local tween = TH.tween
local addCorner = TH.addCorner
local addStroke = TH.addStroke

local AimPage = TH.CreatePage("Aim")
local tAim = Themes[TH.currentTheme]
local function setLO(obj, n) if obj and obj:IsA("GuiObject") then obj.LayoutOrder = n end end

local AimHeader = Instance.new("TextLabel")
AimHeader.Size = UDim2.new(1, 0, 0, 20)
AimHeader.BackgroundTransparency = 1
AimHeader.Text = "🎯  AIM"
AimHeader.TextColor3 = tAim.accent
AimHeader.Font = Enum.Font.GothamBold
AimHeader.TextSize = 12
AimHeader.TextXAlignment = Enum.TextXAlignment.Left
AimHeader.ZIndex = 5
AimHeader.Parent = AimPage
setLO(AimHeader, 1)

local TargetSectionLbl = Instance.new("TextLabel")
TargetSectionLbl.Size = UDim2.new(1, 0, 0, 14)
TargetSectionLbl.BackgroundTransparency = 1
TargetSectionLbl.Text = "MỤC TIÊU"
TargetSectionLbl.TextColor3 = tAim.subText
TargetSectionLbl.Font = Enum.Font.GothamBold
TargetSectionLbl.TextSize = 9
TargetSectionLbl.TextXAlignment = Enum.TextXAlignment.Left
TargetSectionLbl.ZIndex = 5
TargetSectionLbl.Parent = AimPage
setLO(TargetSectionLbl, 2)

local TargetSelectBtn = Instance.new("TextButton")
TargetSelectBtn.Size = UDim2.new(1, 0, 0, 28)
TargetSelectBtn.BackgroundColor3 = tAim.elementBackground
TargetSelectBtn.BackgroundTransparency = 0.2
TargetSelectBtn.Text = "👤  Chưa chọn mục tiêu"
TargetSelectBtn.TextColor3 = tAim.subText
TargetSelectBtn.Font = Enum.Font.GothamBold
TargetSelectBtn.TextSize = 10
TargetSelectBtn.TextXAlignment = Enum.TextXAlignment.Left
TargetSelectBtn.BorderSizePixel = 0
TargetSelectBtn.AutoButtonColor = false
TargetSelectBtn.ZIndex = 5
TargetSelectBtn.Parent = AimPage
setLO(TargetSelectBtn, 3)
addCorner(TargetSelectBtn, 5)
local TargetSelectStroke = addStroke(TargetSelectBtn, tAim.elementStroke, 1, 0.4)
local TargetSelectPad = Instance.new("UIPadding"); TargetSelectPad.PaddingLeft = UDim.new(0, 10); TargetSelectPad.Parent = TargetSelectBtn

local TargetListFrame = Instance.new("Frame")
TargetListFrame.Size = UDim2.new(0, 200, 0, 110)
TargetListFrame.BackgroundColor3 = tAim.background
TargetListFrame.BackgroundTransparency = 0.05
TargetListFrame.BorderSizePixel = 0
TargetListFrame.Visible = false
TargetListFrame.ZIndex = 100
TargetListFrame.Parent = TH.MainGui
addCorner(TargetListFrame, 5)
addStroke(TargetListFrame, tAim.elementStroke, 1, 0.3)

local TargetScroll = Instance.new("ScrollingFrame")
TargetScroll.Size = UDim2.new(1, -6, 1, -6)
TargetScroll.Position = UDim2.new(0, 3, 0, 3)
TargetScroll.BackgroundTransparency = 1
TargetScroll.BorderSizePixel = 0
TargetScroll.ScrollBarThickness = 2
TargetScroll.ScrollBarImageColor3 = tAim.accent
TargetScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
TargetScroll.ZIndex = 101
TargetScroll.Parent = TargetListFrame

local TargetListLayout = Instance.new("UIListLayout")
TargetListLayout.Padding = UDim.new(0, 3)
TargetListLayout.SortOrder = Enum.SortOrder.LayoutOrder
TargetListLayout.Parent = TargetScroll

local TargetBackdrop = Instance.new("TextButton")
TargetBackdrop.Size = UDim2.new(1, 0, 1, 0)
TargetBackdrop.BackgroundTransparency = 1
TargetBackdrop.Text = ""
TargetBackdrop.AutoButtonColor = false
TargetBackdrop.Visible = false
TargetBackdrop.ZIndex = 99
TargetBackdrop.Parent = TH.MainGui

TargetBackdrop.MouseButton1Click:Connect(function()
    TargetListFrame.Visible = false
    TargetBackdrop.Visible = false
end)

local TargetHitbox = nil
local TargetNameLabel = nil
local targetCharConn = nil

local function clearTargetVisuals()
    if TargetHitbox and TargetHitbox.Parent then pcall(function() TargetHitbox:Destroy() end) end
    TargetHitbox = nil
    if TargetNameLabel and TargetNameLabel.Parent then pcall(function() TargetNameLabel:Destroy() end) end
    TargetNameLabel = nil
    if targetCharConn then pcall(function() targetCharConn:Disconnect() end) targetCharConn = nil end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character then
            local oldHl = plr.Character:FindFirstChild("TH_TargetOutline")
            if oldHl then pcall(function() oldHl:Destroy() end) end
        end
    end
end
TH.aim.clearTargetVisuals = clearTargetVisuals

local function updateTargetVisuals()
    clearTargetVisuals()
    if not TH.aim.SelectedTarget then return end
    local function buildBB()
        if TargetNameLabel and TargetNameLabel.Parent then TargetNameLabel:Destroy() end
        TargetNameLabel = nil
        if not TH.aim.SelectedTarget or not TH.aim.SelectedTarget.Character then return end
        local char = TH.aim.SelectedTarget.Character
        local head = char:FindFirstChild("Head")
        if not head then return end
        local oldHl = char:FindFirstChild("TH_TargetOutline")
        if oldHl then oldHl:Destroy() end
        local hl = Instance.new("Highlight")
        hl.Name = "TH_TargetOutline"
        hl.Adornee = char
        hl.FillColor = Color3.fromRGB(255, 255, 255)
        hl.FillTransparency = 1
        hl.OutlineColor = Color3.fromRGB(120, 255, 140)
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = char
        TargetHitbox = hl
        local bb = Instance.new("BillboardGui")
        bb.Name = "TH_TargetNameBB"
        bb.Size = UDim2.new(0, 160, 0, 40)
        bb.StudsOffset = Vector3.new(0, 2.8, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = head
        bb.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        bb.Parent = head
        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, 0, 0, 18)
        nameLbl.Position = UDim2.new(0, 0, 0, 0)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Text = "🎯 " .. TH.aim.SelectedTarget.DisplayName
        nameLbl.TextColor3 = Color3.fromRGB(120, 255, 140)
        nameLbl.TextStrokeTransparency = 0
        nameLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        nameLbl.Font = Enum.Font.GothamBold
        nameLbl.TextSize = 14
        nameLbl.ZIndex = 100
        nameLbl.Parent = bb
        TargetNameLabel = bb
    end
    buildBB()
    targetCharConn = TH.aim.SelectedTarget.CharacterAdded:Connect(function()
        task.wait(0.5)
        if TH.aim.SelectedTarget then
            buildBB()
            TH.esp.createEspForPlayer(TH.aim.SelectedTarget)
        end
    end)
end
TH.aim.updateTargetVisuals = updateTargetVisuals

local function RefreshTargetList()
    for _, v in ipairs(TargetScroll:GetChildren()) do
        if v:IsA("TextButton") or v:IsA("TextLabel") then v:Destroy() end
    end
    local count = 0
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Player then
            count = count + 1
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -3, 0, 22)
            btn.BackgroundColor3 = Themes[TH.currentTheme].elementBackground
            btn.BackgroundTransparency = 0.4
            btn.Text = "  " .. plr.DisplayName
            btn.TextColor3 = Themes[TH.currentTheme].text
            btn.Font = Enum.Font.Gotham
            btn.TextSize = 9
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.BorderSizePixel = 0
            btn.AutoButtonColor = false
            btn.ZIndex = 102
            btn.Parent = TargetScroll
            addCorner(btn, 4)
            if plr == TH.aim.SelectedTarget then
                btn.TextColor3 = Themes[TH.currentTheme].accent
                btn.BackgroundTransparency = 0.2
            end
            btn.MouseEnter:Connect(function() tween(btn, 0.15, {BackgroundTransparency = 0.15}) end)
            btn.MouseLeave:Connect(function()
                if plr == TH.aim.SelectedTarget then
                    tween(btn, 0.15, {BackgroundTransparency = 0.2})
                else
                    tween(btn, 0.15, {BackgroundTransparency = 0.4})
                end
            end)
            btn.MouseButton1Click:Connect(function()
                local oldTarget = TH.aim.SelectedTarget
                TH.aim.SelectedTarget = plr
                clearTargetVisuals()
                if oldTarget and oldTarget ~= plr then
                    TH.esp.createEspForPlayer(oldTarget)
                end
                TargetSelectBtn.Text = "👤  " .. plr.DisplayName
                TargetSelectBtn.TextColor3 = Themes[TH.currentTheme].accent
                tween(TargetSelectStroke, 0.2, {Color = Themes[TH.currentTheme].accent, Transparency = 0.2})
                TargetListFrame.Visible = false
                TargetBackdrop.Visible = false
                updateTargetVisuals()
                TH.esp.refreshAllEsp()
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
        empty.Parent = TargetScroll
    end
    task.defer(function()
        TargetScroll.CanvasSize = UDim2.new(0, 0, 0, TargetListLayout.AbsoluteContentSize.Y + 6)
    end)
end

TargetSelectBtn.MouseButton1Click:Connect(function()
    TargetListFrame.Visible = not TargetListFrame.Visible
    if TargetListFrame.Visible then
        local abs = TargetSelectBtn.AbsolutePosition
        local sz = TargetSelectBtn.AbsoluteSize
        TargetListFrame.Position = UDim2.fromOffset(abs.X, abs.Y + sz.Y + 4)
        TargetListFrame.Size = UDim2.fromOffset(sz.X, 110)
        TargetBackdrop.Visible = true
        RefreshTargetList()
    else
        TargetBackdrop.Visible = false
    end
end)

Players.PlayerRemoving:Connect(function(plr)
    if TH.aim.SelectedTarget == plr then
        TH.aim.SelectedTarget = nil
        TargetSelectBtn.Text = "👤  Chưa chọn mục tiêu"
        TargetSelectBtn.TextColor3 = Themes[TH.currentTheme].subText
        tween(TargetSelectStroke, 0.2, {Color = Themes[TH.currentTheme].elementStroke, Transparency = 0.4})
        pcall(clearTargetVisuals)
        pcall(TH.esp.refreshAllEsp)
    end
    if TargetListFrame.Visible then
        task.defer(RefreshTargetList)
    else
        TargetBackdrop.Visible = false
    end
end)

local ToolsSectionLbl = Instance.new("TextLabel")
ToolsSectionLbl.Size = UDim2.new(1, 0, 0, 14)
ToolsSectionLbl.BackgroundTransparency = 1
ToolsSectionLbl.Text = "CÔNG CỤ"
ToolsSectionLbl.TextColor3 = tAim.subText
ToolsSectionLbl.Font = Enum.Font.GothamBold
ToolsSectionLbl.TextSize = 9
ToolsSectionLbl.TextXAlignment = Enum.TextXAlignment.Left
ToolsSectionLbl.ZIndex = 5
ToolsSectionLbl.Parent = AimPage
setLO(ToolsSectionLbl, 5)

local NetMod = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
local snowRemote = NetMod and NetMod:FindFirstChild("RE/snowballLauncherFire")
local rpgRemote = NetMod and NetMod:FindFirstChild("RE/RPG_Fire")
local rpgReloadRemote = NetMod and NetMod:FindFirstChild("RE/RPG_Reload")
local VALID_SNOW = {["Snowball Launcher"] = true, ["Golden Snowball Launcher"] = true}
local VALID_RPG = {["RPG"] = true}

local function getToolsByList(valid)
    local tools = {}
    local char = Player.Character
    local backpack = Player:FindFirstChild("Backpack")
    if char then for _, v in pairs(char:GetChildren()) do if v:IsA("Tool") and valid[v.Name] then table.insert(tools, v) end end end
    if backpack then for _, v in pairs(backpack:GetChildren()) do if v:IsA("Tool") and valid[v.Name] then table.insert(tools, v) end end end
    return tools
end

local function giveBoard()
    pcall(function()
        local board
        local char = Player.Character
        if not char then return end
        for _, tool in pairs(char:GetChildren()) do
            if tool:IsA("Tool") and string.find(string.lower(tool.Name), "board") then board = tool break end
        end
        if not board then
            local backpack = Player:FindFirstChild("Backpack")
            if backpack then
                for _, tool in pairs(backpack:GetChildren()) do
                    if tool:IsA("Tool") and string.find(string.lower(tool.Name), "board") then board = tool break end
                end
            end
        end
        if not board then return end
        if board.Parent ~= char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum:EquipTool(board) else board.Parent = char end
            task.wait(0.15)
        end
        if board:IsDescendantOf(char) then pcall(function() board:Activate() end) end
    end)
end

local hitboxEnabled = false
local hitboxSize = 20
local HB = {}
HB.GAP = 5; HB.MIN = 4; HB.data = {}
function HB.safeSize(dist) if not dist or dist <= 0 then return hitboxSize end return math.clamp(dist - HB.GAP, math.min(HB.MIN, hitboxSize), hitboxSize) end
function HB.myHrp() local char = Player.Character return char and char:FindFirstChild("HumanoidRootPart") or nil end
function HB.apply(plr, size)
    if plr == Player then return end
    local char = plr.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if not HB.data[hrp] then HB.data[hrp] = {Size=hrp.Size, Transparency=hrp.Transparency, Color=hrp.Color, Material=hrp.Material, CanCollide=hrp.CanCollide} end
    local s = size or hitboxSize
    hrp.Size = Vector3.new(s, s, s)
    hrp.Transparency = 1; hrp.Color = Color3.fromRGB(0,0,0); hrp.Material = Enum.Material.Neon; hrp.CanCollide = false
end
function HB.revert(hrp)
    local d = HB.data[hrp]; HB.data[hrp] = nil
    if not d then return end
    if hrp and hrp.Parent then pcall(function() hrp.Size = d.Size; hrp.Transparency = d.Transparency; hrp.Color = d.Color; hrp.Material = d.Material; hrp.CanCollide = d.CanCollide end) end
end
function HB.clean() local list = {} for hrp in pairs(HB.data) do if not hrp.Parent then table.insert(list, hrp) end end for _, hrp in ipairs(list) do HB.data[hrp] = nil end end
function HB.reapply(plr)
    local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    local myHrp = HB.myHrp()
    local d = (hrp and myHrp) and (hrp.Position - myHrp.Position).Magnitude or nil
    HB.apply(plr, HB.safeSize(d))
end
local function setHitboxEnabled(state, size)
    hitboxEnabled = state
    if state then
        local myHrp = HB.myHrp()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= Player then
                local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                local d = (hrp and myHrp) and (hrp.Position - myHrp.Position).Magnitude or nil
                local safe = HB.safeSize(d)
                HB.apply(plr, (size and math.min(size, safe)) or safe)
            end
        end
    else
        local list = {}
        for hrp in pairs(HB.data) do table.insert(list, hrp) end
        for _, hrp in ipairs(list) do HB.revert(hrp) end
        HB.clean()
    end
end

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function() task.wait(0.5) if hitboxEnabled then HB.reapply(plr) end end)
end)
Players.PlayerRemoving:Connect(function(plr)
    local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if hrp then HB.revert(hrp) end
end)

local lastVelocity = Vector3.zero

local function getSmartPrediction(origin, hrp)
    local velocity = hrp.AssemblyLinearVelocity
    local smoothVelocity = (velocity + lastVelocity) / 2
    lastVelocity = velocity
    local distance = (hrp.Position - origin).Magnitude
    local predictTime = math.clamp(distance / 110, 0.07, 0.32)
    local verticalOffset = 0
    if math.abs(velocity.Y) > 2 then verticalOffset = velocity.Y * 0.12 end
    local predictedPos = hrp.Position + smoothVelocity * predictTime + Vector3.new(0, verticalOffset, 0)
    return predictedPos - Vector3.new(0, 2.2, 0)
end

local function fireSnowOnce()
    if not TH.aim.SelectedTarget or not snowRemote then return end
    local char = Player.Character
    if not char then return end
    local targetChar = TH.aim.SelectedTarget.Character
    if not targetChar then return end
    local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
    if not targetHum or targetHum.Health <= 0 then return end
    local hrp = targetChar:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local oldTool = char:FindFirstChildOfClass("Tool")
    local origin = char:FindFirstChild("Head") and char.Head.Position or (char.HumanoidRootPart and char.HumanoidRootPart.Position) or Vector3.zero
    do
        local look = (hrp.Position - origin).Unit
        local function partContains(part, p)
            local lp = part.CFrame:PointToObjectSpace(p)
            local h = part.Size * 0.5
            return math.abs(lp.X) <= h.X and math.abs(lp.Y) <= h.Y and math.abs(lp.Z) <= h.Z
        end
        for _ = 1, 15 do
            local inside = false
            for _, v in ipairs(char:GetChildren()) do
                if v:IsA("BasePart") and partContains(v, origin) then inside = true break end
            end
            if not inside then break end
            origin = origin + look * 0.8
        end
    end
    local targetPos = getSmartPrediction(origin, hrp)
    local direction = (targetPos - origin).Unit
    local tools = getToolsByList(VALID_SNOW)
    if #tools == 0 then return end
    for _, tool in ipairs(tools) do tool.Parent = char end
    RunService.Heartbeat:Wait()
    for i = 1, #tools do
        pcall(function() snowRemote:FireServer(origin, direction, targetPos) end)
    end
    if oldTool then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum:UnequipTools() end) end
        task.wait()
        oldTool.Parent = char
        RunService.Heartbeat:Wait()
    end
    giveBoard()
end

local function getGroundPosition(hrp)
    if not hrp then return nil end
    local origin = hrp.Position + Vector3.new(0, 2, 0)
    local direction = Vector3.new(0, -1000, 0)
    local filter = {}
    local function addCharParts(char)
        if not char then return end
        for _, p in ipairs(char:GetDescendants()) do if p:IsA("BasePart") then table.insert(filter, p) end end
    end
    addCharParts(hrp.Parent); addCharParts(Player.Character)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = filter
    params.IgnoreWater = true
    local result = workspace:Raycast(origin, direction, params)
    if result and result.Position then return Vector3.new(hrp.Position.X, result.Position.Y, hrp.Position.Z) end
    local fallbackY = workspace.FallenPartsDestroyHeight + 5
    return Vector3.new(hrp.Position.X, fallbackY, hrp.Position.Z)
end

local function fireRpgOnce()
    if not TH.aim.SelectedTarget or not rpgRemote then return end
    local char = Player.Character
    if not char then return end
    local targetChar = TH.aim.SelectedTarget.Character
    if not targetChar then return end
    local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
    if not targetHum or targetHum.Health <= 0 then return end
    local hrp = targetChar:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local tools = getToolsByList(VALID_RPG)
    local rpg = tools[1]
    if not rpg then return end
    local oldTool = char:FindFirstChildOfClass("Tool")
    rpg.Parent = char
    task.wait(0.02)
    local aimPoint = getGroundPosition(hrp)
    if not aimPoint then return end
    pcall(function() rpgRemote:FireServer(aimPoint) end)
    pcall(function() if rpgReloadRemote then rpgReloadRemote:FireServer() end end)
    task.wait(0.6)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then hum:UnequipTools() end
    if oldTool then task.wait() oldTool.Parent = char end
    giveBoard()
end

local isAimLocked = false
local aimGuiRefs = {}

local function updateAimLockVisuals()
    for _, ref in pairs(aimGuiRefs) do
        if ref and ref.gui and ref.gui.Parent and ref.refresh then ref.refresh() end
    end
end

local function createAimGui(id, title, fireFunc, defaultPos)
    if aimGuiRefs[id] and aimGuiRefs[id].gui and aimGuiRefs[id].gui.Parent then aimGuiRefs[id].gui:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name = "TeungHeuiAim_" .. id
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 2000
    gui.Parent = PlayerGui
    local t = Themes[TH.currentTheme]
    local accent = t.accent
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 100, 0, 44)
    frame.Position = defaultPos
    frame.BackgroundColor3 = t.elementBackground
    frame.BackgroundTransparency = 0.05
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.ZIndex = 2
    frame.Parent = gui
    addCorner(frame, 10)
    local stroke = addStroke(frame, accent, 2, 0.1)
    local fireBtn = Instance.new("TextButton")
    fireBtn.Size = UDim2.new(1, 0, 1, 0)
    fireBtn.BackgroundTransparency = 1
    fireBtn.Text = title
    fireBtn.TextColor3 = accent
    fireBtn.Font = Enum.Font.GothamBold
    fireBtn.TextSize = 16
    fireBtn.BorderSizePixel = 0
    fireBtn.AutoButtonColor = false
    fireBtn.ZIndex = 3
    fireBtn.Parent = frame
    local dragHint = Instance.new("TextLabel")
    dragHint.Size = UDim2.new(0, 12, 0, 12)
    dragHint.Position = UDim2.new(1, -14, 0, 2)
    dragHint.BackgroundTransparency = 1
    dragHint.Text = "✥"
    dragHint.TextColor3 = t.subText
    dragHint.Font = Enum.Font.GothamBold
    dragHint.TextSize = 9
    dragHint.ZIndex = 4
    dragHint.Parent = frame
    local warnLbl = Instance.new("TextLabel")
    warnLbl.Size = UDim2.new(1, 0, 0, 10)
    warnLbl.Position = UDim2.new(0, 0, 1, 1)
    warnLbl.BackgroundTransparency = 1
    warnLbl.Text = "⚠ Chưa chọn mục tiêu"
    warnLbl.TextColor3 = Color3.fromRGB(255, 170, 60)
    warnLbl.Font = Enum.Font.GothamBold
    warnLbl.TextSize = 7
    warnLbl.TextTransparency = 1
    warnLbl.ZIndex = 5
    warnLbl.Parent = frame
    local warningActive = false
    local function showWarning()
        if warningActive then return end
        warningActive = true
        warnLbl.TextTransparency = 0
        local origX = frame.Position.X.Offset
        for i = 1, 3 do
            frame.Position = UDim2.new(frame.Position.X.Scale, origX + 3, frame.Position.Y.Scale, frame.Position.Y.Offset)
            task.wait(0.04)
            frame.Position = UDim2.new(frame.Position.X.Scale, origX - 3, frame.Position.Y.Scale, frame.Position.Y.Offset)
            task.wait(0.04)
        end
        frame.Position = UDim2.new(frame.Position.X.Scale, origX, frame.Position.Y.Scale, frame.Position.Y.Offset)
        task.wait(0.9)
        tween(warnLbl, 0.2, {TextTransparency = 1})
        warningActive = false
    end
    local fireCooldown = false
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil
    local didMove = false
    fireBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
            dragStart = input.Position
            startPos = frame.Position
            didMove = false
            dragging = not isAimLocked
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not gui.Parent then return end
        if input ~= dragInput then return end
        if not dragging then return end
        local delta = input.Position - dragStart
        if delta.Magnitude > 5 then
            didMove = true
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if not gui.Parent then return end
        if input ~= dragInput then return end
        local wasClick = not didMove
        dragging = false
        dragInput = nil
        if wasClick and isAimLocked then
            if not TH.aim.SelectedTarget then showWarning() return end
            if fireCooldown then return end
            fireCooldown = true
            task.spawn(function() pcall(fireFunc) end)
            task.delay(1.0, function() fireCooldown = false end)
        end
    end)
    local function refresh()
        if isAimLocked then
            stroke.Color = accent; stroke.Transparency = 0.05
            dragHint.Text = "🔒"; dragHint.TextColor3 = accent
            fireBtn.TextColor3 = accent
        else
            stroke.Color = accent; stroke.Transparency = 0.35
            dragHint.Text = "🔓"; dragHint.TextColor3 = t.subText
            fireBtn.TextColor3 = accent
        end
    end
    refresh()
    aimGuiRefs[id] = {gui = gui, frame = frame, refresh = refresh}
    return aimGuiRefs[id]
end

local SpawnRow = Instance.new("Frame")
SpawnRow.Size = UDim2.new(1, 0, 0, 36)
SpawnRow.BackgroundTransparency = 1
SpawnRow.ZIndex = 5
SpawnRow.Parent = AimPage
setLO(SpawnRow, 6)

local SnowAimBtn = Instance.new("TextButton")
SnowAimBtn.Size = UDim2.new(0.5, -3, 0, 36)
SnowAimBtn.Position = UDim2.new(0, 0, 0, 0)
SnowAimBtn.BackgroundColor3 = tAim.elementBackground
SnowAimBtn.BackgroundTransparency = 0.1
SnowAimBtn.Text = "❄  SNOW"
SnowAimBtn.TextColor3 = tAim.accent
SnowAimBtn.Font = Enum.Font.GothamBold
SnowAimBtn.TextSize = 11
SnowAimBtn.BorderSizePixel = 0
SnowAimBtn.AutoButtonColor = false
SnowAimBtn.ZIndex = 5
SnowAimBtn.Parent = SpawnRow
addCorner(SnowAimBtn, 6)
local SnowAimStroke = addStroke(SnowAimBtn, tAim.accent, 1, 0.3)
SnowAimBtn.MouseEnter:Connect(function() tween(SnowAimBtn, 0.15, {BackgroundTransparency = 0}) tween(SnowAimStroke, 0.15, {Transparency = 0}) end)
SnowAimBtn.MouseLeave:Connect(function() tween(SnowAimBtn, 0.15, {BackgroundTransparency = 0.1}) tween(SnowAimStroke, 0.15, {Transparency = 0.3}) end)

local RpgAimBtn = Instance.new("TextButton")
RpgAimBtn.Size = UDim2.new(0.5, -3, 0, 36)
RpgAimBtn.Position = UDim2.new(0.5, 3, 0, 0)
RpgAimBtn.BackgroundColor3 = tAim.elementBackground
RpgAimBtn.BackgroundTransparency = 0.1
RpgAimBtn.Text = "🚀  RPG"
RpgAimBtn.TextColor3 = tAim.accent
RpgAimBtn.Font = Enum.Font.GothamBold
RpgAimBtn.TextSize = 11
RpgAimBtn.BorderSizePixel = 0
RpgAimBtn.AutoButtonColor = false
RpgAimBtn.ZIndex = 5
RpgAimBtn.Parent = SpawnRow
addCorner(RpgAimBtn, 6)
local RpgAimStroke = addStroke(RpgAimBtn, tAim.accent, 1, 0.3)
RpgAimBtn.MouseEnter:Connect(function() tween(RpgAimBtn, 0.15, {BackgroundTransparency = 0}) tween(RpgAimStroke, 0.15, {Transparency = 0}) end)
RpgAimBtn.MouseLeave:Connect(function() tween(RpgAimBtn, 0.15, {BackgroundTransparency = 0.1}) tween(RpgAimStroke, 0.15, {Transparency = 0.3}) end)

local snowAimOn = false
local rpgAimOn = false
SnowAimBtn.MouseButton1Click:Connect(function()
    snowAimOn = not snowAimOn
    local t = Themes[TH.currentTheme]
    if snowAimOn then
        SnowAimBtn.Text = "❄  SNOW ON"
        SnowAimBtn.BackgroundColor3 = t.accent
        SnowAimBtn.TextColor3 = t.tabSelectedText
        tween(SnowAimStroke, 0.2, {Color = t.accentLight, Transparency = 0})
        createAimGui("snow", "❄ SNOW", fireSnowOnce, UDim2.new(0.5, -120, 0.5, -22))
    else
        SnowAimBtn.Text = "❄  SNOW OFF"
        SnowAimBtn.BackgroundColor3 = t.elementBackground
        SnowAimBtn.TextColor3 = t.accent
        tween(SnowAimStroke, 0.2, {Color = t.accent, Transparency = 0.3})
        if aimGuiRefs["snow"] and aimGuiRefs["snow"].gui then aimGuiRefs["snow"].gui:Destroy(); aimGuiRefs["snow"] = nil end
    end
end)
RpgAimBtn.MouseButton1Click:Connect(function()
    rpgAimOn = not rpgAimOn
    local t = Themes[TH.currentTheme]
    if rpgAimOn then
        RpgAimBtn.Text = "🚀  RPG ON"
        RpgAimBtn.BackgroundColor3 = t.accent
        RpgAimBtn.TextColor3 = t.tabSelectedText
        tween(RpgAimStroke, 0.2, {Color = t.accentLight, Transparency = 0})
        createAimGui("rpg", "🚀 RPG", fireRpgOnce, UDim2.new(0.5, 20, 0.5, -22))
    else
        RpgAimBtn.Text = "🚀  RPG OFF"
        RpgAimBtn.BackgroundColor3 = t.elementBackground
        RpgAimBtn.TextColor3 = t.accent
        tween(RpgAimStroke, 0.2, {Color = t.accent, Transparency = 0.3})
        if aimGuiRefs["rpg"] and aimGuiRefs["rpg"].gui then aimGuiRefs["rpg"].gui:Destroy(); aimGuiRefs["rpg"] = nil end
    end
end)

local LockAimBtn = Instance.new("TextButton")
LockAimBtn.Size = UDim2.new(1, 0, 0, 30)
LockAimBtn.BackgroundColor3 = tAim.elementBackground
LockAimBtn.BackgroundTransparency = 0.15
LockAimBtn.Text = "🔓  MỞ KHOÁ"
LockAimBtn.TextColor3 = tAim.accent
LockAimBtn.Font = Enum.Font.GothamBold
LockAimBtn.TextSize = 10
LockAimBtn.BorderSizePixel = 0
LockAimBtn.AutoButtonColor = false
LockAimBtn.ZIndex = 5
LockAimBtn.Parent = AimPage
setLO(LockAimBtn, 7)
addCorner(LockAimBtn, 6)
local LockAimStroke = addStroke(LockAimBtn, tAim.accent, 1.2, 0.3)
LockAimBtn.MouseButton1Click:Connect(function()
    isAimLocked = not isAimLocked
    local t = Themes[TH.currentTheme]
    if isAimLocked then
        LockAimBtn.Text = "🔒  ĐÃ KHOÁ"
        LockAimBtn.BackgroundColor3 = t.accent
        LockAimBtn.TextColor3 = t.tabSelectedText
        tween(LockAimStroke, 0.2, {Color = t.accentLight, Transparency = 0})
    else
        LockAimBtn.Text = "🔓  MỞ KHOÁ"
        LockAimBtn.BackgroundColor3 = t.elementBackground
        LockAimBtn.TextColor3 = t.accent
        tween(LockAimStroke, 0.2, {Color = t.accent, Transparency = 0.3})
    end
    updateAimLockVisuals()
end)

local ComboBtn = Instance.new("TextButton")
ComboBtn.Size = UDim2.new(1, 0, 0, 34)
ComboBtn.BackgroundColor3 = tAim.elementBackground
ComboBtn.BackgroundTransparency = 0.1
ComboBtn.Text = "⚡  COMBO"
ComboBtn.TextColor3 = tAim.accent
ComboBtn.Font = Enum.Font.GothamBold
ComboBtn.TextSize = 11
ComboBtn.BorderSizePixel = 0
ComboBtn.AutoButtonColor = false
ComboBtn.ZIndex = 5
ComboBtn.Parent = AimPage
setLO(ComboBtn, 8)
addCorner(ComboBtn, 6)
local ComboStroke = addStroke(ComboBtn, tAim.accent, 1, 0.3)

ComboBtn.MouseEnter:Connect(function()
    tween(ComboBtn, 0.15, {BackgroundTransparency = 0})
    tween(ComboStroke, 0.15, {Transparency = 0})
end)
ComboBtn.MouseLeave:Connect(function()
    if not comboOn then
        tween(ComboBtn, 0.15, {BackgroundTransparency = 0.1})
        tween(ComboStroke, 0.15, {Transparency = 0.3})
    end
end)

local comboOn = false
local comboGui = nil
local comboEnabled = false
local comboConfig = {
    slots = {
        [1] = {"", "", "", "", ""},
        [2] = {"", "", "", "", ""},
    },
    triggerW = 100,
    triggerH = 42,
    transparency = 0.4,
    triggerPos = {},
}

local function canFile() return type(readfile) == "function" and type(writefile) == "function" end
local COMBO_SAVE = "TH_ComboDeck.json"

local function saveComboCfg()
    if not canFile() then return end
    task.delay(0.5, function()
        pcall(function() writefile(COMBO_SAVE, HttpService:JSONEncode(comboConfig)) end)
    end)
end

local function loadComboCfg()
    if not canFile() then return end
    local ok, raw = pcall(function()
        if type(isfile) == "function" and not isfile(COMBO_SAVE) then return nil end
        return readfile(COMBO_SAVE)
    end)
    if not ok or type(raw) ~= "string" then return end
    local ok2, data = pcall(HttpService.JSONDecode, HttpService, raw)
    if not ok2 or type(data) ~= "table" then return end
    if type(data.slots) == "table" then
        for i = 1, 2 do
            if type(data.slots[i]) == "table" then
                for s = 1, 5 do
                    if type(data.slots[i][s]) == "string" then comboConfig.slots[i][s] = data.slots[i][s] end
                end
            end
        end
    end
    if type(data.triggerW) == "number" then comboConfig.triggerW = math.clamp(data.triggerW, 60, 200) end
    if type(data.triggerH) == "number" then comboConfig.triggerH = math.clamp(data.triggerH, 30, 90) end
    if type(data.transparency) == "number" then comboConfig.transparency = math.clamp(data.transparency, 0, 0.9) end
    if type(data.triggerPos) == "table" then comboConfig.triggerPos = data.triggerPos end
end
loadComboCfg()

local function listTools()
    local seen, out = {}, {}
    local bp = Player:FindFirstChildOfClass("Backpack")
    local char = Player.Character
    for _, c in ipairs({ bp, char }) do
        if c then
            for _, ch in ipairs(c:GetChildren()) do
                if ch:IsA("Tool") and not seen[ch.Name] then
                    seen[ch.Name] = true
                    table.insert(out, ch.Name)
                end
            end
        end
    end
    table.sort(out)
    return out
end

local function findToolByName(name)
    if name == "" then return nil end
    local want = name:lower()
    local char = Player.Character
    local bp = Player:FindFirstChildOfClass("Backpack")
    for _, c in ipairs({ char, bp }) do
        if c then
            for _, ch in ipairs(c:GetChildren()) do
                if ch:IsA("Tool") and ch.Name:lower() == want then return ch end
            end
        end
    end
    return nil
end

local comboRunning = false
local comboCancel = false

local function runCombo(index, onState)
    if comboRunning then comboCancel = true return end
    comboRunning, comboCancel = true, false
    if onState then onState(true) end
    task.spawn(function()
        pcall(function()
            for s = 1, 5 do
                if comboCancel then break end
                local name = comboConfig.slots[index][s]
                if name ~= "" then
                    local char = Player.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if not hum or hum.Health <= 0 then break end
                    local tool = findToolByName(name)
                    if tool then
                        if tool.Parent ~= char then
                            hum:EquipTool(tool)
                            task.wait(0.01)
                        end
                        if tool.Parent == char then tool:Activate() end
                        task.wait(0.01)
                    end
                end
            end
        end)
        comboRunning, comboCancel = false, false
        if onState then onState(false) end
    end)
end

local function createComboGui()
    if comboGui and comboGui.Parent then
        comboGui.Enabled = true
        return comboGui
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "TH_ComboMacro"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 2001
    gui.Parent = PlayerGui

    local COLORS = {
        bg = tAim.background,
        panel = tAim.elementBackground,
        accent = tAim.accent,
        text = tAim.text,
        sub = tAim.subText,
        dark = tAim.elementBackground,
    }

    local window = Instance.new("Frame")
    window.Name = "Window"
    window.Size = UDim2.fromOffset(420, 380)
    window.AnchorPoint = Vector2.new(0.5, 0.5)
    window.Position = UDim2.fromScale(0.5, 0.45)
    window.BorderSizePixel = 0
    window.Active = true
    window.BackgroundColor3 = COLORS.bg
    window.BackgroundTransparency = comboConfig.transparency
    window.Parent = gui
    addCorner(window, 14)

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundTransparency = 1
    header.Parent = window

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Text = "⚡ COMBO MACRO"
    titleLbl.TextSize = 15
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextColor3 = COLORS.accent
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.BackgroundTransparency = 1
    titleLbl.Position = UDim2.fromOffset(14, 0)
    titleLbl.Size = UDim2.new(1, -60, 1, 0)
    titleLbl.Parent = header

    local closeBtn = Instance.new("TextButton")
    closeBtn.Text = "×"
    closeBtn.TextSize = 20
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Size = UDim2.fromOffset(32, 26)
    closeBtn.Position = UDim2.new(1, -42, 0, 7)
    closeBtn.BackgroundColor3 = COLORS.panel
    closeBtn.TextColor3 = COLORS.text
    closeBtn.BorderSizePixel = 0
    closeBtn.Parent = header
    addCorner(closeBtn, 8)

    local lockIndicator = Instance.new("TextLabel")
    lockIndicator.Text = "🔓"
    lockIndicator.TextSize = 12
    lockIndicator.Font = Enum.Font.GothamBold
    lockIndicator.BackgroundTransparency = 1
    lockIndicator.Position = UDim2.new(1, -70, 0, 10)
    lockIndicator.Size = UDim2.fromOffset(20, 20)
    lockIndicator.TextColor3 = COLORS.sub
    lockIndicator.Parent = header

    local dragging, dragInput, dragStart, startPos, didMove = false, nil, nil, nil, false
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if isAimLocked then return end
            dragInput = input
            dragStart = input.Position
            startPos = window.Position
            didMove = false
            dragging = true
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not gui.Parent then return end
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            if delta.Magnitude > 5 then
                didMove = true
                window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input == dragInput then
            dragging = false
            dragInput = nil
        end
    end)

    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, -20, 1, -100)
    body.Position = UDim2.fromOffset(10, 46)
    body.BackgroundTransparency = 1
    body.Parent = window

    local bodyLayout = Instance.new("UIListLayout")
    bodyLayout.FillDirection = Enum.FillDirection.Horizontal
    bodyLayout.Padding = UDim.new(0, 8)
    bodyLayout.Parent = body

    local slotButtons = {[1] = {}, [2] = {}}

    for comboIdx = 1, 2 do
        local col = Instance.new("Frame")
        col.Size = UDim2.new(0.5, -4, 1, 0)
        col.BackgroundColor3 = COLORS.panel
        col.BackgroundTransparency = 0.4
        col.BorderSizePixel = 0
        col.Parent = body
        addCorner(col, 8)

        local colTitle = Instance.new("TextLabel")
        colTitle.Size = UDim2.new(1, 0, 0, 24)
        colTitle.BackgroundTransparency = 1
        colTitle.Text = "COMBO " .. comboIdx
        colTitle.TextColor3 = COLORS.accent
        colTitle.Font = Enum.Font.GothamBold
        colTitle.TextSize = 11
        colTitle.Parent = col

        local slotLayout = Instance.new("UIListLayout")
        slotLayout.Padding = UDim.new(0, 5)
        slotLayout.Parent = col

        local slotPad = Instance.new("UIPadding")
        slotPad.PaddingTop = UDim.new(0, 26)
        slotPad.PaddingLeft = UDim.new(0, 5)
        slotPad.PaddingRight = UDim.new(0, 5)
        slotPad.Parent = col

        for s = 1, 5 do
            local slotBtn = Instance.new("TextButton")
            slotBtn.Size = UDim2.new(1, 0, 0, 36)
            slotBtn.BackgroundColor3 = COLORS.dark
            slotBtn.BackgroundTransparency = 0.2
            slotBtn.Text = comboConfig.slots[comboIdx][s] ~= "" and comboConfig.slots[comboIdx][s] or "Slot " .. s .. ": chọn tool..."
            slotBtn.TextColor3 = comboConfig.slots[comboIdx][s] ~= "" and COLORS.text or COLORS.sub
            slotBtn.Font = Enum.Font.Gotham
            slotBtn.TextSize = 10
            slotBtn.BorderSizePixel = 0
            slotBtn.TextTruncate = Enum.TextTruncate.AtEnd
            slotBtn.Parent = col
            addCorner(slotBtn, 6)
            slotButtons[comboIdx][s] = slotBtn

            slotBtn.MouseButton1Click:Connect(function()
                if isAimLocked then return end
                local picker = Instance.new("Frame")
                picker.Size = UDim2.fromScale(1, 1)
                picker.BackgroundColor3 = COLORS.bg
                picker.BackgroundTransparency = 0.05
                picker.BorderSizePixel = 0
                picker.ZIndex = 50
                picker.Parent = gui
                addCorner(picker, 14)

                local pTitle = Instance.new("TextLabel")
                pTitle.Size = UDim2.new(1, -20, 0, 26)
                pTitle.Position = UDim2.fromOffset(10, 6)
                pTitle.BackgroundTransparency = 1
                pTitle.Text = "Chọn tool cho Combo " .. comboIdx .. " - Slot " .. s
                pTitle.TextColor3 = COLORS.text
                pTitle.Font = Enum.Font.GothamBold
                pTitle.TextSize = 12
                pTitle.TextXAlignment = Enum.TextXAlignment.Left
                pTitle.ZIndex = 51
                pTitle.Parent = picker

                local pClose = Instance.new("TextButton")
                pClose.Size = UDim2.fromOffset(50, 24)
                pClose.Position = UDim2.new(1, -60, 0, 8)
                pClose.BackgroundColor3 = COLORS.panel
                pClose.Text = "Đóng"
                pClose.TextColor3 = COLORS.text
                pClose.TextSize = 11
                pClose.Font = Enum.Font.GothamBold
                pClose.BorderSizePixel = 0
                pClose.ZIndex = 51
                pClose.Parent = picker
                addCorner(pClose, 6)
                pClose.MouseButton1Click:Connect(function() picker:Destroy() end)

                local scroll = Instance.new("ScrollingFrame")
                scroll.Size = UDim2.new(1, -20, 1, -44)
                scroll.Position = UDim2.fromOffset(10, 38)
                scroll.BackgroundTransparency = 1
                scroll.BorderSizePixel = 0
                scroll.ScrollBarThickness = 3
                scroll.ScrollBarImageColor3 = COLORS.accent
                scroll.CanvasSize = UDim2.new()
                scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
                scroll.ZIndex = 51
                scroll.Parent = picker

                local listLayout = Instance.new("UIListLayout")
                listLayout.Padding = UDim.new(0, 4)
                listLayout.Parent = scroll

                local function makeEntry(text, value)
                    local b = Instance.new("TextButton")
                    b.Size = UDim2.new(1, -6, 0, 32)
                    b.BackgroundColor3 = COLORS.panel
                    b.Text = text
                    b.TextColor3 = COLORS.text
                    b.TextSize = 12
                    b.Font = Enum.Font.GothamMedium
                    b.BorderSizePixel = 0
                    b.ZIndex = 52
                    b.Parent = scroll
                    addCorner(b, 6)
                    b.MouseButton1Click:Connect(function()
                        comboConfig.slots[comboIdx][s] = value
                        slotBtn.Text = value ~= "" and value or ("Slot " .. s .. ": chọn tool...")
                        slotBtn.TextColor3 = value ~= "" and COLORS.text or COLORS.sub
                        saveComboCfg()
                        picker:Destroy()
                    end)
                end

                makeEntry("None (xóa slot)", "")
                for _, n in ipairs(listTools()) do makeEntry(n, n) end
            end)
        end
    end

    local footer = Instance.new("Frame")
    footer.Size = UDim2.new(1, -20, 0, 44)
    footer.Position = UDim2.new(0, 10, 1, -52)
    footer.BackgroundTransparency = 1
    footer.Parent = window

    local footerLayout = Instance.new("UIListLayout")
    footerLayout.FillDirection = Enum.FillDirection.Horizontal
    footerLayout.Padding = UDim.new(0, 6)
    footerLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    footerLayout.Parent = footer

    local sizeLbl = Instance.new("TextLabel")
    sizeLbl.Size = UDim2.fromOffset(110, 30)
    sizeLbl.BackgroundTransparency = 1
    sizeLbl.Text = "Trigger: " .. comboConfig.triggerW .. "x" .. comboConfig.triggerH
    sizeLbl.TextColor3 = COLORS.sub
    sizeLbl.Font = Enum.Font.Gotham
    sizeLbl.TextSize = 10
    sizeLbl.Parent = footer

    local minusBtn = Instance.new("TextButton")
    minusBtn.Size = UDim2.fromOffset(30, 30)
    minusBtn.BackgroundColor3 = COLORS.panel
    minusBtn.Text = "−"
    minusBtn.TextColor3 = COLORS.text
    minusBtn.TextSize = 16
    minusBtn.Font = Enum.Font.GothamBold
    minusBtn.BorderSizePixel = 0
    minusBtn.Parent = footer
    addCorner(minusBtn, 6)

    local plusBtn = Instance.new("TextButton")
    plusBtn.Size = UDim2.fromOffset(30, 30)
    plusBtn.BackgroundColor3 = COLORS.panel
    plusBtn.Text = "+"
    plusBtn.TextColor3 = COLORS.text
    plusBtn.TextSize = 16
    plusBtn.Font = Enum.Font.GothamBold
    plusBtn.BorderSizePixel = 0
    plusBtn.Parent = footer
    addCorner(plusBtn, 6)

    local resetBtn = Instance.new("TextButton")
    resetBtn.Size = UDim2.fromOffset(80, 30)
    resetBtn.BackgroundColor3 = COLORS.panel
    resetBtn.Text = "Reset Pos"
    resetBtn.TextColor3 = COLORS.text
    resetBtn.TextSize = 10
    resetBtn.Font = Enum.Font.GothamBold
    resetBtn.BorderSizePixel = 0
    resetBtn.Parent = footer
    addCorner(resetBtn, 6)

    local triggers = {}

    local function layoutTriggers()
        for i, t in ipairs(triggers) do
            t.Size = UDim2.fromOffset(comboConfig.triggerW, comboConfig.triggerH)
        end
    end

    local function updateSizeLbl()
        sizeLbl.Text = "Trigger: " .. comboConfig.triggerW .. "x" .. comboConfig.triggerH
    end

    minusBtn.MouseButton1Click:Connect(function()
        comboConfig.triggerW = math.clamp(comboConfig.triggerW - 10, 60, 200)
        comboConfig.triggerH = math.clamp(math.floor(comboConfig.triggerH * 0.8 + 5), 30, 90)
        updateSizeLbl()
        layoutTriggers()
        saveComboCfg()
    end)

    plusBtn.MouseButton1Click:Connect(function()
        comboConfig.triggerW = math.clamp(comboConfig.triggerW + 10, 60, 200)
        comboConfig.triggerH = math.clamp(math.floor(comboConfig.triggerH * 1.2), 30, 90)
        updateSizeLbl()
        layoutTriggers()
        saveComboCfg()
    end)

    resetBtn.MouseButton1Click:Connect(function()
        window.Position = UDim2.fromScale(0.5, 0.45)
        for i, t in ipairs(triggers) do
            t.Position = UDim2.new(0.5, (i - 1.5) * 130, 1, -24)
        end
        comboConfig.triggerPos = {}
        saveComboCfg()
    end)

    for i = 1, 2 do
        local tb = Instance.new("TextButton")
        tb.Size = UDim2.fromOffset(comboConfig.triggerW, comboConfig.triggerH)
        tb.AnchorPoint = Vector2.new(0.5, 1)
        tb.Position = UDim2.new(0.5, (i - 1.5) * 130, 1, -24)
        tb.BackgroundColor3 = COLORS.bg
        tb.Text = "COMBO " .. i
        tb.TextColor3 = COLORS.text
        tb.TextSize = 13
        tb.Font = Enum.Font.GothamBold
        tb.BackgroundTransparency = 0.35
        tb.BorderSizePixel = 0
        tb.AutoButtonColor = false
        tb.ZIndex = 10
        tb.Parent = gui
        addCorner(tb, 20)
        triggers[i] = tb

        local tDrag, tInput, tStart, tPos, tMoved = false, nil, nil, nil, false
        tb.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if isAimLocked then return end
                tInput = input
                tStart = input.Position
                tPos = tb.Position
                tMoved = false
                tDrag = true
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if not gui.Parent then return end
            if input == tInput and tDrag then
                local d = input.Position - tStart
                if d.Magnitude > 5 then
                    tMoved = true
                    tb.Position = UDim2.new(tPos.X.Scale, tPos.X.Offset + d.X, tPos.Y.Scale, tPos.Y.Offset + d.Y)
                end
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input == tInput then
                local wasClick = not tMoved
                tDrag = false
                tInput = nil
                if wasClick then
                    if isAimLocked then
                        runCombo(i, function(active)
                            tb.BackgroundTransparency = active and 0.1 or 0.35
                        end)
                    end
                end
            end
        end)
    end
    layoutTriggers()

    local function refreshLock()
        if isAimLocked then
            lockIndicator.Text = "🔒"
            lockIndicator.TextColor3 = COLORS.accent
        else
            lockIndicator.Text = "🔓"
            lockIndicator.TextColor3 = COLORS.sub
        end
    end
    refreshLock()

    comboGui = gui
    return gui
end

ComboBtn.MouseButton1Click:Connect(function()
    comboOn = not comboOn
    if comboOn then
        ComboBtn.Text = "⚡  COMBO ON"
        ComboBtn.BackgroundColor3 = tAim.accent
        ComboBtn.TextColor3 = tAim.tabSelectedText
        tween(ComboStroke, 0.2, {Color = tAim.accentLight, Transparency = 0})
        createComboGui()
    else
        ComboBtn.Text = "⚡  COMBO OFF"
        ComboBtn.BackgroundColor3 = tAim.elementBackground
        ComboBtn.TextColor3 = tAim.accent
        tween(ComboStroke, 0.2, {Color = tAim.accent, Transparency = 0.3})
        if comboGui and comboGui.Parent then comboGui:Destroy() end
        comboGui = nil
    end
end)

table.insert(TH.themeRefreshers, function(t)
    ComboBtn.BackgroundColor3 = comboOn and t.accent or t.elementBackground
    ComboBtn.TextColor3 = comboOn and t.tabSelectedText or t.accent
    ComboStroke.Color = comboOn and t.accentLight or t.accent
    if comboGui and comboGui.Parent then
        for _, c in ipairs(comboGui:GetDescendants()) do
            if c:IsA("UIStroke") then c.Color = t.elementStroke end
        end
    end
end)

table.insert(TH.themeRefreshers, function(t)
    AimHeader.TextColor3 = t.accent
    TargetSectionLbl.TextColor3 = t.subText
    ToolsSectionLbl.TextColor3 = t.subText
    TargetSelectBtn.BackgroundColor3 = t.elementBackground
    if TH.aim.SelectedTarget then
        TargetSelectBtn.TextColor3 = t.accent
        TargetSelectStroke.Color = t.accent
        TargetSelectStroke.Transparency = 0.2
    else
        TargetSelectBtn.TextColor3 = t.subText
        TargetSelectStroke.Color = t.elementStroke
        TargetSelectStroke.Transparency = 0.4
    end
    TargetListFrame.BackgroundColor3 = t.background
    for _, c in ipairs(TargetListFrame:GetDescendants()) do
        if c:IsA("UIStroke") then c.Color = t.elementStroke end
    end
    TargetScroll.ScrollBarImageColor3 = t.accent
    for _, c in ipairs(TargetScroll:GetChildren()) do
        if c:IsA("TextButton") then
            c.BackgroundColor3 = t.elementBackground
            c.TextColor3 = (c.Text:gsub("%s", "") == (TH.aim.SelectedTarget and TH.aim.SelectedTarget.DisplayName or "\0")) and t.accent or t.text
        end
    end
    if snowAimOn then
        SnowAimBtn.BackgroundColor3 = t.accent
        SnowAimBtn.TextColor3 = t.tabSelectedText
        SnowAimStroke.Color = t.accentLight
    else
        SnowAimBtn.BackgroundColor3 = t.elementBackground
        SnowAimBtn.TextColor3 = t.accent
        SnowAimStroke.Color = t.accent
    end
    if rpgAimOn then
        RpgAimBtn.BackgroundColor3 = t.accent
        RpgAimBtn.TextColor3 = t.tabSelectedText
        RpgAimStroke.Color = t.accentLight
    else
        RpgAimBtn.BackgroundColor3 = t.elementBackground
        RpgAimBtn.TextColor3 = t.accent
        RpgAimStroke.Color = t.accent
    end
    if isAimLocked then
        LockAimBtn.BackgroundColor3 = t.accent
        LockAimBtn.TextColor3 = t.tabSelectedText
        LockAimStroke.Color = t.accentLight
    else
        LockAimBtn.BackgroundColor3 = t.elementBackground
        LockAimBtn.TextColor3 = t.accent
        LockAimStroke.Color = t.accent
    end
    HintLbl.TextColor3 = t.subText
end)
