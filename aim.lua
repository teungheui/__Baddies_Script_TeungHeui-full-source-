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

local sliderBlockers = {}
local isDraggingHub = false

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

TH.aim = TH.aim or {}
local aimMode = "target"
TH.aim.mode = aimMode

local BASE_GUI_W = 100
local BASE_GUI_H = 44
local BASE_CORNER = 10
local BASE_STROKE = 2

local guiAimSize = 100
local guiAimAlpha = 5
local guiComboSize = 120
local guiComboAlpha = 5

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

local ModeSectionLbl = Instance.new("TextLabel")
ModeSectionLbl.Size = UDim2.new(1, 0, 0, 14)
ModeSectionLbl.BackgroundTransparency = 1
ModeSectionLbl.Text = "CHẾ ĐỘ AIM"
ModeSectionLbl.TextColor3 = tAim.subText
ModeSectionLbl.Font = Enum.Font.GothamBold
ModeSectionLbl.TextSize = 9
ModeSectionLbl.TextXAlignment = Enum.TextXAlignment.Left
ModeSectionLbl.ZIndex = 5
ModeSectionLbl.Parent = AimPage
setLO(ModeSectionLbl, 2)

local ModeRow = Instance.new("Frame")
ModeRow.Size = UDim2.new(1, 0, 0, 34)
ModeRow.BackgroundTransparency = 1
ModeRow.ZIndex = 5
ModeRow.Parent = AimPage
setLO(ModeRow, 3)

local AimTargetBtn = Instance.new("TextButton")
AimTargetBtn.Size = UDim2.new(0.5, -3, 0, 32)
AimTargetBtn.Position = UDim2.new(0, 0, 0, 0)
AimTargetBtn.BackgroundColor3 = tAim.elementBackground
AimTargetBtn.BackgroundTransparency = 0.15
AimTargetBtn.Text = "🎯  Aim Target"
AimTargetBtn.TextColor3 = tAim.accent
AimTargetBtn.Font = Enum.Font.GothamBold
AimTargetBtn.TextSize = 10
AimTargetBtn.BorderSizePixel = 0
AimTargetBtn.AutoButtonColor = false
AimTargetBtn.ZIndex = 5
AimTargetBtn.Parent = ModeRow
addCorner(AimTargetBtn, 6)
local AimTargetStroke = addStroke(AimTargetBtn, tAim.accent, 1.2, 0.1)

local AimShiftBtn = Instance.new("TextButton")
AimShiftBtn.Size = UDim2.new(0.5, -3, 0, 32)
AimShiftBtn.Position = UDim2.new(0.5, 3, 0, 0)
AimShiftBtn.BackgroundColor3 = tAim.elementBackground
AimShiftBtn.BackgroundTransparency = 0.35
AimShiftBtn.Text = "🖱  Aim Shift Lock"
AimShiftBtn.TextColor3 = tAim.subText
AimShiftBtn.Font = Enum.Font.GothamBold
AimShiftBtn.TextSize = 10
AimShiftBtn.BorderSizePixel = 0
AimShiftBtn.AutoButtonColor = false
AimShiftBtn.ZIndex = 5
AimShiftBtn.Parent = ModeRow
addCorner(AimShiftBtn, 6)
local AimShiftStroke = addStroke(AimShiftBtn, tAim.elementStroke, 1, 0.4)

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
setLO(TargetSectionLbl, 4)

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
setLO(TargetSelectBtn, 5)
addCorner(TargetSelectBtn, 5)
local TargetSelectStroke = addStroke(TargetSelectBtn, tAim.elementStroke, 1, 0.4)
local TargetSelectPad = Instance.new("UIPadding")
TargetSelectPad.PaddingLeft = UDim.new(0, 10)
TargetSelectPad.Parent = TargetSelectBtn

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
    if aimMode ~= "target" then return end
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
        if TH.aim.SelectedTarget and aimMode == "target" then
            buildBB()
            if TH.esp and TH.esp.createEspForPlayer then
                TH.esp.createEspForPlayer(TH.aim.SelectedTarget)
            end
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
                if oldTarget and oldTarget ~= plr and aimMode == "target" then
                    if TH.esp and TH.esp.createEspForPlayer then
                        TH.esp.createEspForPlayer(oldTarget)
                    end
                end
                TargetSelectBtn.Text = "👤  " .. plr.DisplayName
                TargetSelectBtn.TextColor3 = Themes[TH.currentTheme].accent
                tween(TargetSelectStroke, 0.2, {Color = Themes[TH.currentTheme].accent, Transparency = 0.2})
                TargetListFrame.Visible = false
                TargetBackdrop.Visible = false
                if aimMode == "target" then
                    updateTargetVisuals()
                    if TH.esp and TH.esp.refreshAllEsp then TH.esp.refreshAllEsp() end
                end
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
    if aimMode ~= "target" then return end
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
        if TH.esp and TH.esp.refreshAllEsp then pcall(TH.esp.refreshAllEsp) end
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
setLO(ToolsSectionLbl, 6)

local NetMod = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
local snowRemote = NetMod and NetMod:FindFirstChild("RE/snowballLauncherFire")
local rpgRemote = NetMod and NetMod:FindFirstChild("RE/RPG_Fire")
local rpgReloadRemote = NetMod and NetMod:FindFirstChild("RE/RPG_Reload")
local snowReloadRemote = NetMod and NetMod:FindFirstChild("RE/snowballLauncherReload")
local VALID_SNOW = {["Snowball Launcher"] = true, ["Golden Snowball Launcher"] = true}
local VALID_RPG = {["RPG"] = true}
local GOLDEN_NAME = "Golden Snowball Launcher"
local SNOW_NAME = "Snowball Launcher"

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

local function getCameraAim()
    local camera = workspace.CurrentCamera
    if not camera then return nil end
    local char = Player.Character
    if not char then return nil end
    local head = char:FindFirstChild("Head")
    local origin = head and head.Position or camera.CFrame.Position
    return origin, camera.CFrame.LookVector
end

local function getGroundPositionFromCamera()
    local camera = workspace.CurrentCamera
    if not camera then return nil end
    local origin = camera.CFrame.Position
    local direction = camera.CFrame.LookVector * 500
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {Player.Character}
    params.IgnoreWater = true
    local result = workspace:Raycast(origin, direction, params)
    if result and result.Position then return result.Position end
    return origin + direction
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

local function fireSnowOnce()
    if not snowRemote then return end
    local char = Player.Character
    if not char then return end
    local oldTool = char:FindFirstChildOfClass("Tool")

    if aimMode == "shiftlock" then
        local origin, direction = getCameraAim()
        if not origin or not direction then return end
        local look = direction.Unit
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
        local targetPos = origin + look * 200
        local tools = getToolsByList(VALID_SNOW)
        if #tools == 0 then return end
        for _, tool in ipairs(tools) do
            if tool.Parent ~= char then tool.Parent = char end
        end
        RunService.Heartbeat:Wait()
        for i = 1, #tools do
            pcall(function() snowRemote:FireServer(origin, look, targetPos) end)
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum:UnequipTools() end) end
        task.wait()
        if oldTool and oldTool.Parent ~= char then
            oldTool.Parent = char
            RunService.Heartbeat:Wait()
        end
        giveBoard()
        return
    end

    if not TH.aim.SelectedTarget then return end
    local targetChar = TH.aim.SelectedTarget.Character
    if not targetChar then return end
    local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
    if not targetHum or targetHum.Health <= 0 then return end
    local hrp = targetChar:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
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

    for _, tool in ipairs(tools) do
        if tool.Parent ~= char then tool.Parent = char end
    end
    RunService.Heartbeat:Wait()

    for i = 1, #tools do
        pcall(function() snowRemote:FireServer(origin, direction, targetPos) end)
    end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum:UnequipTools() end) end
    task.wait()
    if oldTool then
        oldTool.Parent = char
        RunService.Heartbeat:Wait()
    end
    giveBoard()
end

local function fireRpgOnce()
    if not rpgRemote then return end
    local char = Player.Character
    if not char then return end
    local oldTool = char:FindFirstChildOfClass("Tool")

    if aimMode == "shiftlock" then
        local tools = getToolsByList(VALID_RPG)
        local rpg = tools[1]
        if not rpg then return end
        local aimPoint = getGroundPositionFromCamera()
        if not aimPoint then return end
        rpg.Parent = char
        task.wait(0.02)
        pcall(function() rpgRemote:FireServer(aimPoint) end)
        pcall(function() if rpgReloadRemote then rpgReloadRemote:FireServer() end end)
        task.wait(0.6)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum:UnequipTools() end
        task.wait()
        if oldTool and oldTool.Parent ~= char then
            oldTool.Parent = char
            RunService.Heartbeat:Wait()
        end
        giveBoard()
        return
    end

    if not TH.aim.SelectedTarget then return end
    local targetChar = TH.aim.SelectedTarget.Character
    if not targetChar then return end
    local targetHum = targetChar:FindFirstChildOfClass("Humanoid")
    if not targetHum or targetHum.Health <= 0 then return end
    local hrp = targetChar:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local tools = getToolsByList(VALID_RPG)
    local rpg = tools[1]
    if not rpg then return end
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
local savedPositions = {
    snow = UDim2.new(0.5, -120, 0.5, -22),
    rpg = UDim2.new(0.5, 20, 0.5, -22),
    combo1 = UDim2.new(0.5, -130, 0.5, -22),
    combo2 = UDim2.new(0.5, 10, 0.5, -22),
}

local function updateAimLockVisuals()
    for _, ref in pairs(aimGuiRefs) do
        if ref and ref.gui and ref.gui.Parent and ref.refresh then ref.refresh() end
    end
end

local function updateModeVisuals()
    local t = Themes[TH.currentTheme]
    if aimMode == "target" then
        AimTargetBtn.BackgroundColor3 = t.accent
        AimTargetBtn.BackgroundTransparency = 0
        AimTargetBtn.TextColor3 = t.tabSelectedText
        tween(AimTargetBtn, 0.15, {Size = UDim2.new(0.5, -3, 0, 34), Position = UDim2.new(0, 0, 0, -1)})
        AimTargetStroke.Color = t.accentLight
        AimTargetStroke.Transparency = 0

        AimShiftBtn.BackgroundColor3 = t.elementBackground
        AimShiftBtn.BackgroundTransparency = 0.35
        AimShiftBtn.TextColor3 = t.subText
        tween(AimShiftBtn, 0.15, {Size = UDim2.new(0.5, -3, 0, 32), Position = UDim2.new(0.5, 3, 0, 0)})
        AimShiftStroke.Color = t.elementStroke
        AimShiftStroke.Transparency = 0.4

        TargetSectionLbl.Visible = true
        TargetSelectBtn.Visible = true
    else
        AimShiftBtn.BackgroundColor3 = t.accent
        AimShiftBtn.BackgroundTransparency = 0
        AimShiftBtn.TextColor3 = t.tabSelectedText
        tween(AimShiftBtn, 0.15, {Size = UDim2.new(0.5, -3, 0, 34), Position = UDim2.new(0.5, 3, 0, -1)})
        AimShiftStroke.Color = t.accentLight
        AimShiftStroke.Transparency = 0

        AimTargetBtn.BackgroundColor3 = t.elementBackground
        AimTargetBtn.BackgroundTransparency = 0.35
        AimTargetBtn.TextColor3 = t.subText
        tween(AimTargetBtn, 0.15, {Size = UDim2.new(0.5, -3, 0, 32), Position = UDim2.new(0, 0, 0, 0)})
        AimTargetStroke.Color = t.elementStroke
        AimTargetStroke.Transparency = 0.4

        TargetSectionLbl.Visible = false
        TargetSelectBtn.Visible = false
        TargetListFrame.Visible = false
        TargetBackdrop.Visible = false
        pcall(clearTargetVisuals)
        if TH.esp and TH.esp.refreshAllEsp then pcall(TH.esp.refreshAllEsp) end
    end
    if aimMode == "target" then
        updateTargetVisuals()
        if TH.esp and TH.esp.refreshAllEsp then pcall(TH.esp.refreshAllEsp) end
    end
end

AimTargetBtn.MouseButton1Click:Connect(function()
    if aimMode == "target" then return end
    aimMode = "target"
    TH.aim.mode = aimMode
    updateModeVisuals()
end)

AimShiftBtn.MouseButton1Click:Connect(function()
    if aimMode == "shiftlock" then return end
    aimMode = "shiftlock"
    TH.aim.mode = aimMode
    updateModeVisuals()
end)

local function createAimGui(id, title, fireFunc)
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
    frame.Position = savedPositions[id]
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
            if dragging then
                isDraggingHub = true
                refreshBlockers()
            end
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
            savedPositions[id] = frame.Position
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if not gui.Parent then return end
        if input ~= dragInput then return end
        local wasClick = not didMove
        dragging = false
        dragInput = nil
        if isDraggingHub then
            isDraggingHub = false
            refreshBlockers()
        end
        if wasClick and isAimLocked then
            if aimMode == "target" and not TH.aim.SelectedTarget then showWarning() return end
            if fireCooldown then return end
            fireCooldown = true
            task.spawn(function() pcall(fireFunc) end)
            task.delay(aimMode == "shiftlock" and (id == "snow" and 0.15 or 0.35) or 1.0, function() fireCooldown = false end)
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
    applyGuiLook(frame, guiAimSize, guiAimAlpha)
    aimGuiRefs[id] = {gui = gui, frame = frame, refresh = refresh}
    return aimGuiRefs[id]
end

local SpawnRow = Instance.new("Frame")
SpawnRow.Size = UDim2.new(1, 0, 0, 36)
SpawnRow.BackgroundTransparency = 1
SpawnRow.ZIndex = 5
SpawnRow.Parent = AimPage
setLO(SpawnRow, 7)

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
        createAimGui("snow", "❄ SNOW", fireSnowOnce)
    else
        SnowAimBtn.Text = "❄  SNOW OFF"
        SnowAimBtn.BackgroundColor3 = t.elementBackground
        SnowAimBtn.TextColor3 = t.accent
        tween(SnowAimStroke, 0.2, {Color = t.accent, Transparency = 0.3})
        if aimGuiRefs["snow"] and aimGuiRefs["snow"].gui then aimGuiRefs["snow"].gui:Destroy(); aimGuiRefs["snow"] = nil end
    end
    if TH._aimGuiSliders then
        for _, s in ipairs(TH._aimGuiSliders) do s.frame.Visible = (snowAimOn or rpgAimOn) end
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
        createAimGui("rpg", "🚀 RPG", fireRpgOnce)
    else
        RpgAimBtn.Text = "🚀  RPG OFF"
        RpgAimBtn.BackgroundColor3 = t.elementBackground
        RpgAimBtn.TextColor3 = t.accent
        tween(RpgAimStroke, 0.2, {Color = t.accent, Transparency = 0.3})
        if aimGuiRefs["rpg"] and aimGuiRefs["rpg"].gui then aimGuiRefs["rpg"].gui:Destroy(); aimGuiRefs["rpg"] = nil end
    end
    if TH._aimGuiSliders then
        for _, s in ipairs(TH._aimGuiSliders) do s.frame.Visible = (snowAimOn or rpgAimOn) end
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
setLO(LockAimBtn, 8)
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
    if TH._aimGuiSliders then
        for _, s in ipairs(TH._aimGuiSliders) do setSliderEnabled(s, not isAimLocked) end
    end
    refreshBlockers()
end)

local autoSnowReload = false
local snowReloading = false
local snowLastRun = 0

local SNOW_POLL      = 1.0
local SNOW_COOLDOWN  = 1.6
local SNOW_AMMO_WAIT = 2.0
local SNOW_AMMO_KEYS = {"Ammo", "ammo", "AmmoCount", "ammoCount", "Ammunition"}

local function findToolByName(name)
    local char = Player.Character
    if char then
        for _, v in ipairs(char:GetChildren()) do
            if v:IsA("Tool") and v.Name == name then return v end
        end
    end
    local bp = Player:FindFirstChild("Backpack")
    if bp then
        for _, v in ipairs(bp:GetChildren()) do
            if v:IsA("Tool") and v.Name == name then return v end
        end
    end
    return nil
end

local function readSnowAmmo(tool)
    if not tool then return nil end
    for _, k in ipairs(SNOW_AMMO_KEYS) do
        local v = tool:GetAttribute(k)
        if type(v) == "number" then return v end
    end
    return nil
end

local function runSnowCycle(golden, snow)
    if snowReloading then return end
    if os.clock() - snowLastRun < SNOW_COOLDOWN then return end

    local char = Player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    local main = snow or golden
    if not main then return end

    snowReloading = true
    snowLastRun = os.clock()

    local oldTool   = char:FindFirstChildOfClass("Tool")
    local goldenWas = golden and golden.Parent == char
    local snowWas   = snow and snow.Parent == char

    if golden and not goldenWas then golden.Parent = char end
    if snow and not snowWas then snow.Parent = char end
    RunService.Heartbeat:Wait()

    local count = 0
    for _, c in ipairs(char:GetChildren()) do
        if c:IsA("Tool") then
            count = count + 1
        end
    end

    if snowReloadRemote then
        pcall(function() snowReloadRemote:FireServer() end)
    else
    end
    task.wait(0.25)

    local charNow = Player.Character
    local bpNow = Player:FindFirstChild("Backpack")
    local alive = (charNow == char) and char.Parent ~= nil

    if alive and bpNow then
        if golden and not goldenWas and golden.Parent == char then golden.Parent = bpNow end
        if snow and not snowWas and snow.Parent == char then snow.Parent = bpNow end

        if oldTool and oldTool.Parent == char then
            pcall(function() hum:EquipTool(oldTool) end)
        end
    end
    RunService.Heartbeat:Wait()

    local deadline = os.clock() + SNOW_AMMO_WAIT
    while os.clock() < deadline do
        local a = readSnowAmmo(main)
        if a and a > 0 then break end
        task.wait(0.1)
    end

    local finalAmmo = readSnowAmmo(main)
    snowReloading = false
end

task.spawn(function()
    while true do
        task.wait(SNOW_POLL)
        if autoSnowReload and not snowReloading then
            local ok, err = pcall(function()
                local golden = findToolByName(GOLDEN_NAME)
                local snow   = findToolByName(SNOW_NAME)
                if not golden and not snow then return end

                local a = readSnowAmmo(snow)
                if a == nil then a = readSnowAmmo(golden) end
                if a ~= nil and a <= 0 then
                    runSnowCycle(golden, snow)
                end
            end)
        end
    end
end)

local AutoReloadRow = Instance.new("Frame")
AutoReloadRow.Size = UDim2.new(1, 0, 0, 22)
AutoReloadRow.BackgroundTransparency = 1
AutoReloadRow.ZIndex = 5
AutoReloadRow.Parent = AimPage
setLO(AutoReloadRow, 9)

local AutoReloadBtn = Instance.new("TextButton")
AutoReloadBtn.Size = UDim2.new(0, 36, 0, 18)
AutoReloadBtn.Position = UDim2.new(0, 0, 0.5, -9)
AutoReloadBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
AutoReloadBtn.BackgroundTransparency = 0
AutoReloadBtn.Text = ""
AutoReloadBtn.BorderSizePixel = 0
AutoReloadBtn.AutoButtonColor = false
AutoReloadBtn.ZIndex = 6
AutoReloadBtn.Parent = AutoReloadRow
addCorner(AutoReloadBtn, 9)

local AutoReloadKnob = Instance.new("Frame")
AutoReloadKnob.Size = UDim2.new(0, 14, 0, 14)
AutoReloadKnob.Position = UDim2.new(0, 2, 0.5, -7)
AutoReloadKnob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
AutoReloadKnob.BorderSizePixel = 0
AutoReloadKnob.ZIndex = 7
AutoReloadKnob.Parent = AutoReloadBtn
addCorner(AutoReloadKnob, 7)

local AutoReloadText = Instance.new("TextLabel")
AutoReloadText.Size = UDim2.new(1, -44, 1, 0)
AutoReloadText.Position = UDim2.new(0, 44, 0, 0)
AutoReloadText.BackgroundTransparency = 1
AutoReloadText.Text = "Auto nạp đạn snow"
AutoReloadText.TextColor3 = tAim.subText
AutoReloadText.Font = Enum.Font.GothamBold
AutoReloadText.TextSize = 9
AutoReloadText.TextXAlignment = Enum.TextXAlignment.Left
AutoReloadText.TextYAlignment = Enum.TextYAlignment.Center
AutoReloadText.ZIndex = 7
AutoReloadText.Parent = AutoReloadRow

AutoReloadBtn.MouseButton1Click:Connect(function()
    autoSnowReload = not autoSnowReload
    if autoSnowReload then
        tween(AutoReloadBtn, 0.15, {BackgroundColor3 = tAim.accent})
        tween(AutoReloadKnob, 0.15, {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
        AutoReloadText.TextColor3 = tAim.accent
    else
        tween(AutoReloadBtn, 0.15, {BackgroundColor3 = Color3.fromRGB(60, 60, 70)})
        tween(AutoReloadKnob, 0.15, {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(200, 200, 200)})
        AutoReloadText.TextColor3 = tAim.subText
    end
end)

local ComboDivider = Instance.new("Frame")
ComboDivider.Size = UDim2.new(1, 0, 0, 1)
ComboDivider.BackgroundColor3 = tAim.elementStroke
ComboDivider.BackgroundTransparency = 0.3
ComboDivider.BorderSizePixel = 0
ComboDivider.ZIndex = 5
ComboDivider.Parent = AimPage
setLO(ComboDivider, 12)

local ComboHeader = Instance.new("TextLabel")
ComboHeader.Size = UDim2.new(1, 0, 0, 20)
ComboHeader.BackgroundTransparency = 1
ComboHeader.Text = "⚡  COMBO"
ComboHeader.TextColor3 = tAim.accent
ComboHeader.Font = Enum.Font.GothamBold
ComboHeader.TextSize = 12
ComboHeader.TextXAlignment = Enum.TextXAlignment.Left
ComboHeader.ZIndex = 5
ComboHeader.Parent = AimPage
setLO(ComboHeader, 13)

local ComboConfigRow = Instance.new("Frame")
ComboConfigRow.Size = UDim2.new(1, 0, 0, 238)
ComboConfigRow.BackgroundTransparency = 1
ComboConfigRow.ZIndex = 5
ComboConfigRow.Parent = AimPage
setLO(ComboConfigRow, 14)

local ConfigLayout = Instance.new("UIListLayout")
ConfigLayout.FillDirection = Enum.FillDirection.Horizontal
ConfigLayout.Padding = UDim.new(0, 6)
ConfigLayout.Parent = ComboConfigRow

local FIXED_SLOTS = 5
local COMBO_SAVE = "TH_ComboDeck.json"
local HttpService = game:GetService("HttpService")
local comboRunning = {[1] = false, [2] = false}

local comboState = {
    [1] = {slots = {"", "", "", "", ""}, toggleOn = false, locked = false, gui = nil, container = nil, slotList = nil, toggleBtn = nil, lockBtn = nil, slotBtns = {}, stroke = nil, btnStroke = nil, lockStroke = nil, guiRefresh = nil},
    [2] = {slots = {"", "", "", "", ""}, toggleOn = false, locked = false, gui = nil, container = nil, slotList = nil, toggleBtn = nil, lockBtn = nil, slotBtns = {}, stroke = nil, btnStroke = nil, lockStroke = nil, guiRefresh = nil},
}

local function canFile() return type(readfile) == "function" and type(writefile) == "function" end

local function saveComboCfg()
    if not canFile() then return end
    task.delay(0.5, function()
        local data = {}
        for i = 1, 2 do data[i] = {slots = comboState[i].slots} end
        pcall(function() writefile(COMBO_SAVE, HttpService:JSONEncode(data)) end)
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
    for i = 1, 2 do
        if type(data[i]) == "table" and type(data[i].slots) == "table" then
            for s = 1, FIXED_SLOTS do
                if type(data[i].slots[s]) == "string" then comboState[i].slots[s] = data[i].slots[s] end
            end
        end
    end
end
loadComboCfg()

local function getToolIcon(tool)
    if not tool or not tool:IsA("Tool") then
        return ""
    end
    local ok, icon = pcall(function()
        return tool.TextureId
    end)
    if ok and type(icon) == "string" and icon ~= "" then
        return icon
    end
    for _, obj in ipairs(tool:GetDescendants()) do
        if obj:IsA("Decal") and obj.Texture ~= "" then
            return obj.Texture
        elseif obj:IsA("Texture") and obj.Texture ~= "" then
            return obj.Texture
        elseif obj:IsA("SpecialMesh") and obj.TextureId ~= "" then
            return obj.TextureId
        elseif obj:IsA("MeshPart") and obj.TextureID ~= "" then
            return obj.TextureID
        end
    end
    return ""
end

local function isHiddenTool(name)
    name = string.lower(name)
    local blockedNames = {
        "tradesign",
        "wallet",
        "knuckles",
        "text",
        "phone"
    }
    for _, blocked in ipairs(blockedNames) do
        if string.find(name, blocked, 1, true) then
            return true
        end
    end
    return false
end

local function listTools()
    local seen, out = {}, {}
    local bp = Player:FindFirstChildOfClass("Backpack")
    local char = Player.Character
    for _, c in ipairs({bp, char}) do
        if c then
            for _, ch in ipairs(c:GetChildren()) do
                if ch:IsA("Tool")
                    and not seen[ch.Name]
                    and not isHiddenTool(ch.Name) then
                    seen[ch.Name] = true
                    table.insert(out, {
                        name = ch.Name,
                        icon = getToolIcon(ch)
                    })
                end
            end
        end
    end
    table.sort(out, function(a, b)
        return a.name < b.name
    end)
    return out
end

local function fireComboOnce(idx)
    if comboRunning[idx] then return end
    comboRunning[idx] = true
    task.spawn(function()
        local char = Player.Character
        if not char then comboRunning[idx] = false return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then comboRunning[idx] = false return end

        local oldTool = char:FindFirstChildOfClass("Tool")
        local origSpeed = hum.WalkSpeed
        local speedConn
        speedConn = RunService.Stepped:Connect(function()
            if hum and hum.Parent then
                if hum.WalkSpeed < origSpeed then
                    hum.WalkSpeed = origSpeed
                end
            end
        end)

        pcall(function()
            for s = 1, FIXED_SLOTS do
                local name = comboState[idx].slots[s]
                if name ~= "" then
                    if not hum or hum.Health <= 0 then break end
                    local tool = findToolByName(name)
                    if tool then
                        if tool.Parent ~= char then
                            hum:EquipTool(tool)
                            task.wait(0.02)
                        end
                        if tool.Parent == char then pcall(function() tool:Activate() end) end
                        task.wait(0.02)
                    end
                end
            end
        end)

        if speedConn then speedConn:Disconnect() end
        comboRunning[idx] = false
    end)
end

local function showToast(text)
    local toast = Instance.new("TextLabel")
    toast.Size = UDim2.new(0, 220, 0, 28)
    toast.Position = UDim2.new(0.5, -110, 0.78, 0)
    toast.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    toast.BackgroundTransparency = 0.1
    toast.Text = text
    toast.TextColor3 = Color3.fromRGB(255, 200, 80)
    toast.Font = Enum.Font.GothamBold
    toast.TextSize = 11
    toast.BorderSizePixel = 0
    toast.ZIndex = 500
    toast.Parent = TH.MainGui
    addCorner(toast, 6)
    task.delay(1.5, function()
        tween(toast, 0.3, {BackgroundTransparency = 1, TextTransparency = 1})
        task.wait(0.35)
        if toast.Parent then toast:Destroy() end
    end)
end

local function openToolPicker(comboIdx, slotIdx, onPicked)
    local picker = Instance.new("Frame")
    picker.Size = UDim2.fromScale(0.55, 0.65)
    picker.Position = UDim2.fromScale(0.225, 0.175)
    picker.BackgroundColor3 = tAim.background
    picker.BorderSizePixel = 0
    picker.ZIndex = 300
    picker.Parent = TH.MainGui
    addCorner(picker, 8)
    addStroke(picker, tAim.accent, 1, 0.3)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -20, 0, 24)
    title.Position = UDim2.fromOffset(10, 4)
    title.BackgroundTransparency = 1
    title.Text = "Combo " .. comboIdx .. " • Slot " .. slotIdx
    title.TextColor3 = tAim.accent
    title.Font = Enum.Font.GothamBold
    title.TextSize = 11
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 301
    title.Parent = picker

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(44, 22)
    closeBtn.Position = UDim2.new(1, -50, 0, 5)
    closeBtn.BackgroundColor3 = tAim.elementBackground
    closeBtn.Text = "Đóng"
    closeBtn.TextColor3 = tAim.text
    closeBtn.TextSize = 10
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.BorderSizePixel = 0
    closeBtn.ZIndex = 301
    closeBtn.Parent = picker
    addCorner(closeBtn, 5)
    closeBtn.MouseButton1Click:Connect(function() picker:Destroy() end)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -12, 1, -36)
    scroll.Position = UDim2.fromOffset(6, 30)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 2
    scroll.ScrollBarImageColor3 = tAim.accent
    scroll.CanvasSize = UDim2.new()
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.ZIndex = 301
    scroll.Parent = picker

    local ll = Instance.new("UIListLayout")
    ll.Padding = UDim.new(0, 3)
    ll.Parent = scroll

    local padScroll = Instance.new("UIPadding")
    padScroll.PaddingTop = UDim.new(0, 4)
    padScroll.PaddingBottom = UDim.new(0, 4)
    padScroll.Parent = scroll

    local function entry(text, value, iconId)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -6, 0, 34)
        b.BackgroundColor3 = tAim.elementBackground
        b.BackgroundTransparency = 0.3
        b.Text = ""
        b.BorderSizePixel = 0
        b.ZIndex = 302
        b.Parent = scroll
        addCorner(b, 4)

        local hasIcon = iconId and iconId ~= ""
        if hasIcon then
            local img = Instance.new("ImageLabel")
            img.Size = UDim2.fromOffset(24, 24)
            img.Position = UDim2.new(0, 8, 0.5, -12)
            img.BackgroundTransparency = 1
            img.Image = iconId
            img.ScaleType = Enum.ScaleType.Fit
            img.ZIndex = 303
            img.Parent = b
        end

        local nameLabel = Instance.new("TextLabel")
        nameLabel.BackgroundTransparency = 1
        nameLabel.Position = UDim2.new(0, hasIcon and 40 or 10, 0, 0)
        nameLabel.Size = UDim2.new(1, hasIcon and -44 or -12, 1, 0)
        nameLabel.Text = text
        nameLabel.TextColor3 = tAim.text
        nameLabel.TextSize = 10
        nameLabel.Font = Enum.Font.Gotham
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.TextYAlignment = Enum.TextYAlignment.Center
        nameLabel.ZIndex = 303
        nameLabel.Parent = b

        b.MouseButton1Click:Connect(function()
            comboState[comboIdx].slots[slotIdx] = value
            onPicked(value, iconId)
            saveComboCfg()
            picker:Destroy()
        end)
    end

    entry("— Xóa —", "", "")
    for _, item in ipairs(listTools()) do
        local isAlreadyUsed = false
        for i, v in ipairs(comboState[comboIdx].slots) do
            if v == item.name and i ~= slotIdx then
                isAlreadyUsed = true
                break
            end
        end
        if not isAlreadyUsed then
            entry(item.name, item.name, item.icon)
        end
    end
end

local function createSlotBtn(idx, slotIdx)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 26)
    container.BackgroundTransparency = 1
    container.ZIndex = 6
    container.LayoutOrder = slotIdx
    container.Parent = comboState[idx].slotList

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 1, 0)
    btn.BackgroundColor3 = tAim.elementBackground
    btn.BackgroundTransparency = 0.2
    btn.Text = ""
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.ZIndex = 6
    btn.Parent = container
    addCorner(btn, 5)

    local contentFrame = Instance.new("Frame")
    contentFrame.Size = UDim2.new(1, -8, 1, 0)
    contentFrame.Position = UDim2.new(0, 8, 0, 0)
    contentFrame.BackgroundTransparency = 1
    contentFrame.ZIndex = 6
    contentFrame.Parent = btn

    local slotImg = Instance.new("ImageLabel")
    slotImg.Size = UDim2.new(0, 20, 0, 20)
    slotImg.Position = UDim2.new(0, 0, 0.5, -10)
    slotImg.BackgroundTransparency = 1
    slotImg.Visible = false
    slotImg.ZIndex = 7
    slotImg.Parent = contentFrame

    local slotText = Instance.new("TextLabel")
    slotText.Size = UDim2.new(1, 0, 1, 0)
    slotText.Position = UDim2.new(0, 0, 0, 0)
    slotText.BackgroundTransparency = 1
    slotText.Text = ""
    slotText.TextColor3 = tAim.text
    slotText.Font = Enum.Font.GothamBold
    slotText.TextSize = 9
    slotText.TextXAlignment = Enum.TextXAlignment.Left
    slotText.TextYAlignment = Enum.TextYAlignment.Center
    slotText.ZIndex = 7
    slotText.Parent = contentFrame

    local function updateIcon()
        local name = comboState[idx].slots[slotIdx]
        if name == "" then
            slotImg.Visible = false
            slotText.Position = UDim2.new(0, 0, 0, 0)
            slotText.Size = UDim2.new(1, 0, 1, 0)
            slotText.Text = "Slot " .. slotIdx .. ": Trống"
            slotText.TextColor3 = tAim.subText
            return
        end

        slotText.Text = name
        slotText.TextColor3 = tAim.text

        local tool = findToolByName(name)
        if not tool then
            slotImg.Visible = false
            slotText.Position = UDim2.new(0, 0, 0, 0)
            slotText.Size = UDim2.new(1, 0, 1, 0)
            return
        end

        local icon = getToolIcon(tool)
        if icon == "" then
            slotImg.Visible = false
            slotText.Position = UDim2.new(0, 0, 0, 0)
            slotText.Size = UDim2.new(1, 0, 1, 0)
            return
        end

        slotImg.Image = icon
        slotImg.Visible = true
        slotText.Position = UDim2.new(0, 28, 0, 0)
        slotText.Size = UDim2.new(1, -28, 1, 0)
    end
    updateIcon()

    btn.MouseButton1Click:Connect(function()
        openToolPicker(idx, slotIdx, function(v, iconId)
            updateIcon()
        end)
    end)

    local delBtn = Instance.new("TextButton")
    delBtn.Size = UDim2.new(0, 16, 0, 16)
    delBtn.Position = UDim2.new(1, -18, 0.5, -8)
    delBtn.BackgroundColor3 = Color3.fromRGB(80, 40, 40)
    delBtn.BackgroundTransparency = 0.2
    delBtn.Text = "✕"
    delBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
    delBtn.TextSize = 10
    delBtn.Font = Enum.Font.GothamBold
    delBtn.BorderSizePixel = 0
    delBtn.AutoButtonColor = false
    delBtn.ZIndex = 6
    delBtn.Parent = container
    addCorner(delBtn, 4)

    delBtn.MouseButton1Click:Connect(function()
        comboState[idx].slots[slotIdx] = ""
        updateIcon()
        saveComboCfg()
    end)

    return container
end

local function rebuildSlots(idx)
    local cfg = comboState[idx]
    for _, b in ipairs(cfg.slotBtns) do
        if b and b.Parent then b:Destroy() end
    end
    cfg.slotBtns = {}
    for s = 1, FIXED_SLOTS do
        cfg.slotBtns[s] = createSlotBtn(idx, s)
    end
end

for idx = 1, 2 do
    local col = Instance.new("Frame")
    col.Size = UDim2.new(0.5, -3, 0, 238)
    col.BackgroundColor3 = tAim.elementBackground
    col.BackgroundTransparency = 0.4
    col.BorderSizePixel = 0
    col.ZIndex = 5
    col.Parent = ComboConfigRow
    addCorner(col, 6)
    local colStroke = addStroke(col, tAim.accent, 1, 0.4)
    comboState[idx].container = col
    comboState[idx].stroke = colStroke

    local colLayout = Instance.new("UIListLayout")
    colLayout.Padding = UDim.new(0, 5)
    colLayout.SortOrder = Enum.SortOrder.LayoutOrder
    colLayout.Parent = col

    local colPad = Instance.new("UIPadding")
    colPad.PaddingTop = UDim.new(0, 6)
    colPad.PaddingBottom = UDim.new(0, 6)
    colPad.PaddingLeft = UDim.new(0, 6)
    colPad.PaddingRight = UDim.new(0, 6)
    colPad.Parent = col

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 16)
    title.BackgroundTransparency = 1
    title.Text = "Combo " .. idx
    title.TextColor3 = tAim.accent
    title.Font = Enum.Font.GothamBold
    title.TextSize = 10
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 6
    title.LayoutOrder = 1
    title.Parent = col

    local slotList = Instance.new("Frame")
    slotList.Size = UDim2.new(1, 0, 0, 24)
    slotList.AutomaticSize = Enum.AutomaticSize.Y
    slotList.BackgroundTransparency = 1
    slotList.ZIndex = 6
    slotList.LayoutOrder = 2
    slotList.Parent = col
    comboState[idx].slotList = slotList

    local slLayout = Instance.new("UIListLayout")
    slLayout.Padding = UDim.new(0, 3)
    slLayout.SortOrder = Enum.SortOrder.LayoutOrder
    slLayout.Parent = slotList

    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(1, 0, 0, 28)
    toggleBtn.BackgroundColor3 = tAim.elementBackground
    toggleBtn.BackgroundTransparency = 0.1
    toggleBtn.Text = "⚡ COMBO " .. idx .. ": OFF"
    toggleBtn.TextColor3 = tAim.accent
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 10
    toggleBtn.BorderSizePixel = 0
    toggleBtn.AutoButtonColor = false
    toggleBtn.ZIndex = 6
    toggleBtn.LayoutOrder = 4
    toggleBtn.Parent = col
    addCorner(toggleBtn, 5)
    local toggleStroke = addStroke(toggleBtn, Color3.fromRGB(255, 255, 255), 1, 0.3)
    comboState[idx].toggleBtn = toggleBtn
    comboState[idx].btnStroke = toggleStroke

    local lockBtn = Instance.new("TextButton")
    lockBtn.Size = UDim2.new(1, 0, 0, 25)
    lockBtn.BackgroundColor3 = tAim.elementBackground
    lockBtn.BackgroundTransparency = 0.1
    lockBtn.Text = "🔓 MỞ KHOÁ COMBO"
    lockBtn.TextColor3 = tAim.accent
    lockBtn.Font = Enum.Font.GothamBold
    lockBtn.TextSize = 9
    lockBtn.BorderSizePixel = 0
    lockBtn.AutoButtonColor = false
    lockBtn.ZIndex = 6
    lockBtn.LayoutOrder = 5
    lockBtn.Parent = col
    addCorner(lockBtn, 5)
    local lockStroke = addStroke(lockBtn, Color3.fromRGB(255, 255, 255), 1, 0.3)
    comboState[idx].lockBtn = lockBtn
    comboState[idx].lockStroke = lockStroke

    lockBtn.MouseButton1Click:Connect(function()
        local cfg = comboState[idx]
        cfg.locked = not cfg.locked
        if cfg.locked then
            lockBtn.Text = "🔒 ĐÃ KHOÁ COMBO"
            lockBtn.BackgroundColor3 = tAim.accent
            lockBtn.TextColor3 = tAim.tabSelectedText
            tween(lockStroke, 0.2, {Color = Color3.fromRGB(255, 255, 255), Transparency = 0})
        else
            lockBtn.Text = "🔓 MỞ KHOÁ COMBO"
            lockBtn.BackgroundColor3 = tAim.elementBackground
            lockBtn.TextColor3 = tAim.accent
            tween(lockStroke, 0.2, {Color = Color3.fromRGB(255, 255, 255), Transparency = 0.3})
        end
        if cfg.guiRefresh then cfg.guiRefresh() end
        if TH._comboGuiSliders then
            local locked = comboState[1].locked and comboState[2].locked
            for _, s in ipairs(TH._comboGuiSliders) do setSliderEnabled(s, not locked) end
        end
        refreshBlockers()
    end)

    toggleBtn.MouseEnter:Connect(function()
        tween(toggleBtn, 0.15, {BackgroundTransparency = 0})
        tween(toggleStroke, 0.15, {Transparency = 0})
    end)
    toggleBtn.MouseLeave:Connect(function()
        if not comboState[idx].toggleOn then
            tween(toggleBtn, 0.15, {BackgroundTransparency = 0.1})
            tween(toggleStroke, 0.15, {Transparency = 0.3})
        end
    end)

    rebuildSlots(idx)
end

local function createComboExecGui(idx)
    if comboState[idx].gui and comboState[idx].gui.Parent then return comboState[idx].gui end

    local gui = Instance.new("ScreenGui")
    gui.Name = "TH_ComboExec_" .. idx
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 2002 + idx
    gui.Parent = PlayerGui

    local accent = tAim.accent
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 120, 0, 44)
    frame.Position = savedPositions["combo" .. idx]
    frame.BackgroundColor3 = tAim.elementBackground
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
    fireBtn.Text = "⚡ COMBO " .. idx
    fireBtn.TextColor3 = accent
    fireBtn.Font = Enum.Font.GothamBold
    fireBtn.TextSize = 13
    fireBtn.BorderSizePixel = 0
    fireBtn.AutoButtonColor = false
    fireBtn.ZIndex = 3
    fireBtn.Parent = frame

    local dragHint = Instance.new("TextLabel")
    dragHint.Size = UDim2.new(0, 14, 0, 14)
    dragHint.Position = UDim2.new(1, -16, 0, 2)
    dragHint.BackgroundTransparency = 1
    dragHint.Text = "✥"
    dragHint.TextColor3 = tAim.subText
    dragHint.Font = Enum.Font.GothamBold
    dragHint.TextSize = 9
    dragHint.ZIndex = 4
    dragHint.Parent = frame

    local dragging, dragInput, dragStart, startPos, didMove = false, nil, nil, nil, false
    fireBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
            dragStart = input.Position
            startPos = frame.Position
            didMove = false
            dragging = not comboState[idx].locked
            if dragging then
                isDraggingHub = true
                refreshBlockers()
            end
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
            savedPositions["combo" .. idx] = frame.Position
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if not gui.Parent then return end
        if input ~= dragInput then return end
        local wasClick = not didMove
        dragging = false
        dragInput = nil
        if isDraggingHub then
            isDraggingHub = false
            refreshBlockers()
        end
        if wasClick and comboState[idx].locked then
            task.spawn(function() fireComboOnce(idx) end)
        end
    end)

    local function refresh()
        if comboState[idx].locked then
            stroke.Color = accent
            stroke.Transparency = 0.05
            dragHint.Text = "🔒"
            dragHint.TextColor3 = accent
            fireBtn.TextColor3 = accent
        else
            stroke.Color = accent
            stroke.Transparency = 0.35
            dragHint.Text = "🔓"
            dragHint.TextColor3 = tAim.subText
            fireBtn.TextColor3 = accent
        end
    end
    refresh()

    applyGuiLook(frame, guiComboSize, guiComboAlpha)
    comboState[idx].gui = gui
    comboState[idx].guiRefresh = refresh
    aimGuiRefs["combo" .. idx] = {gui = gui, frame = frame, refresh = refresh}
    return gui
end

for idx = 1, 2 do
    local cfg = comboState[idx]
    cfg.toggleBtn.MouseButton1Click:Connect(function()
        cfg.toggleOn = not cfg.toggleOn
        if cfg.toggleOn then
            cfg.toggleBtn.Text = "⚡ COMBO " .. idx .. ": ON"
            cfg.toggleBtn.BackgroundColor3 = tAim.accent
            cfg.toggleBtn.TextColor3 = tAim.tabSelectedText
            tween(cfg.btnStroke, 0.2, {Color = Color3.fromRGB(255, 255, 255), Transparency = 0})
            createComboExecGui(idx)
        else
            cfg.toggleBtn.Text = "⚡ COMBO " .. idx .. ": OFF"
            cfg.toggleBtn.BackgroundColor3 = tAim.elementBackground
            cfg.toggleBtn.TextColor3 = tAim.accent
            tween(cfg.btnStroke, 0.2, {Color = Color3.fromRGB(255, 255, 255), Transparency = 0.3})
            if cfg.gui and cfg.gui.Parent then cfg.gui:Destroy() end
            cfg.gui = nil
            aimGuiRefs["combo" .. idx] = nil
        end
        if TH._comboGuiSliders then
            for _, s in ipairs(TH._comboGuiSliders) do
                s.frame.Visible = (comboState[1].toggleOn or comboState[2].toggleOn)
            end
        end
    end)
end

do
    local function refreshAimGuis()
        for _, id in ipairs({"snow", "rpg"}) do
            local ref = aimGuiRefs[id]
            if ref and ref.frame then
                applyGuiLook(ref.frame, guiAimSize, guiAimAlpha)
            end
        end
    end

    local aimSizeSlider = TH.CreateSlider({
        parent = AimPage,
        name = "Size GUI (Aim)",
        min = 60, max = 200, default = guiAimSize, decimals = 0,
        callback = function(v)
            if isAimLocked then return end
            guiAimSize = v
            refreshAimGuis()
        end,
    })
    aimSizeSlider.frame.LayoutOrder = 10
    aimSizeSlider.frame.Visible = (snowAimOn or rpgAimOn)

    local aimAlphaSlider = TH.CreateSlider({
        parent = AimPage,
        name = "Độ đậm GUI (Aim)",
        min = 0, max = 100, default = guiAimAlpha, decimals = 0, suffix = "%",
        callback = function(v)
            if isAimLocked then return end
            guiAimAlpha = v
            refreshAimGuis()
        end,
    })
    aimAlphaSlider.frame.LayoutOrder = 11
    aimAlphaSlider.frame.Visible = (snowAimOn or rpgAimOn)

    makeBlocker(aimSizeSlider)
    makeBlocker(aimAlphaSlider)
    setSliderEnabled(aimSizeSlider, not isAimLocked)
    setSliderEnabled(aimAlphaSlider, not isAimLocked)
    refreshBlockers()

    TH._aimGuiSliders = {aimSizeSlider, aimAlphaSlider}
end

do
    local function refreshComboGuis()
        for idx = 1, 2 do
            local cfg = comboState[idx]
            if cfg.gui and cfg.gui.Parent then
                local frame = cfg.gui:FindFirstChildOfClass("Frame")
                applyGuiLook(frame, guiComboSize, guiComboAlpha)
            end
        end
    end

    local comboSizeSlider = TH.CreateSlider({
        parent = AimPage,
        name = "Size GUI (Combo)",
        min = 60, max = 200, default = guiComboSize, decimals = 0,
        callback = function(v)
            if comboState[1].locked and comboState[2].locked then return end
            guiComboSize = v
            refreshComboGuis()
        end,
    })
    comboSizeSlider.frame.LayoutOrder = 15
    comboSizeSlider.frame.Visible = (comboState[1].toggleOn or comboState[2].toggleOn)

    local comboAlphaSlider = TH.CreateSlider({
        parent = AimPage,
        name = "Độ đậm GUI (Combo)",
        min = 0, max = 100, default = guiComboAlpha, decimals = 0, suffix = "%",
        callback = function(v)
            if comboState[1].locked and comboState[2].locked then return end
            guiComboAlpha = v
            refreshComboGuis()
        end,
    })
    comboAlphaSlider.frame.LayoutOrder = 16
    comboAlphaSlider.frame.Visible = (comboState[1].toggleOn or comboState[2].toggleOn)

    makeBlocker(comboSizeSlider)
    makeBlocker(comboAlphaSlider)
    setSliderEnabled(comboSizeSlider, not (comboState[1].locked and comboState[2].locked))
    setSliderEnabled(comboAlphaSlider, not (comboState[1].locked and comboState[2].locked))
    refreshBlockers()

    TH._comboGuiSliders = {comboSizeSlider, comboAlphaSlider}
end

updateModeVisuals()

table.insert(TH.themeRefreshers, function(t)
    AimHeader.TextColor3 = t.accent
    ModeSectionLbl.TextColor3 = t.subText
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
    if aimMode == "target" then
        AimTargetBtn.BackgroundColor3 = t.accent
        AimTargetBtn.TextColor3 = t.tabSelectedText
        AimTargetStroke.Color = t.accentLight
        AimTargetStroke.Transparency = 0
        AimShiftBtn.BackgroundColor3 = t.elementBackground
        AimShiftBtn.TextColor3 = t.subText
        AimShiftStroke.Color = t.elementStroke
        AimShiftStroke.Transparency = 0.4
    else
        AimShiftBtn.BackgroundColor3 = t.accent
        AimShiftBtn.TextColor3 = t.tabSelectedText
        AimShiftStroke.Color = t.accentLight
        AimShiftStroke.Transparency = 0
        AimTargetBtn.BackgroundColor3 = t.elementBackground
        AimTargetBtn.TextColor3 = t.subText
        AimTargetStroke.Color = t.elementStroke
        AimTargetStroke.Transparency = 0.4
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
    ComboHeader.TextColor3 = t.accent
    ComboDivider.BackgroundColor3 = t.elementStroke
    for idx = 1, 2 do
        local cfg = comboState[idx]
        if cfg.container then
            cfg.container.BackgroundColor3 = t.elementBackground
            if cfg.stroke then cfg.stroke.Color = t.accent end
        end
        for _, b in ipairs(cfg.slotBtns) do
            if b and b.Parent then
                b.BackgroundColor3 = t.elementBackground
            end
        end
        if cfg.toggleBtn then
            if cfg.toggleOn then
                cfg.toggleBtn.BackgroundColor3 = t.accent
                cfg.toggleBtn.TextColor3 = t.tabSelectedText
                if cfg.btnStroke then cfg.btnStroke.Color = Color3.fromRGB(255, 255, 255) end
            else
                cfg.toggleBtn.BackgroundColor3 = t.elementBackground
                cfg.toggleBtn.TextColor3 = t.accent
                if cfg.btnStroke then cfg.btnStroke.Color = Color3.fromRGB(255, 255, 255) end
            end
        end
        if cfg.lockBtn then
            if cfg.locked then
                cfg.lockBtn.BackgroundColor3 = t.accent
                cfg.lockBtn.TextColor3 = t.tabSelectedText
                if cfg.lockStroke then cfg.lockStroke.Color = Color3.fromRGB(255, 255, 255) end
            else
                cfg.lockBtn.BackgroundColor3 = t.elementBackground
                cfg.lockBtn.TextColor3 = t.accent
                if cfg.lockStroke then cfg.lockStroke.Color = Color3.fromRGB(255, 255, 255) end
            end
        end
    end
end)
