local TH = getgenv().TeungHeui
assert(TH and TH.MainGui, "")

local Players = TH.Players
local Player = TH.Player
local RunService = TH.RunService
local Themes = TH.Themes
local tween = TH.tween
local addCorner = TH.addCorner
local addStroke = TH.addStroke

local EspPage = TH.CreatePage("Esp")
local tEsp = Themes[TH.currentTheme]
local function setLO(obj, n) if obj and obj:IsA("GuiObject") then obj.LayoutOrder = n end end

local BASE_GUI_W = 100
local BASE_GUI_H = 44
local BASE_CORNER = 10
local BASE_STROKE = 2

local espGuiSize = 100
local espGuiAlpha = 5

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

local EspHeader = Instance.new("TextLabel")
EspHeader.Size = UDim2.new(1, 0, 0, 20)
EspHeader.BackgroundTransparency = 1
EspHeader.Text = "👁  ESP"
EspHeader.TextColor3 = tEsp.accent
EspHeader.Font = Enum.Font.GothamBold
EspHeader.TextSize = 12
EspHeader.TextXAlignment = Enum.TextXAlignment.Left
EspHeader.ZIndex = 5
EspHeader.Parent = EspPage
setLO(EspHeader, 1)

local EspState = TH.esp.EspState
local EspContainers = {}
local PvpLabels = {}

local function GetPvpState(plr)
    local CharactersFolder = workspace:FindFirstChild("Characters")
    if not CharactersFolder then return "UNKNOWN" end
    local Model = CharactersFolder:FindFirstChild(plr.Name)
    if not Model then
        for _, child in ipairs(CharactersFolder:GetChildren()) do
            if child:GetAttribute("Player") == plr or child:GetAttribute("UserId") == plr.UserId then
                Model = child
                break
            end
        end
    end
    if not Model then return "UNKNOWN" end
    local Gui = nil
    for _, d in ipairs(Model:GetDescendants()) do
        if d:IsA("BillboardGui") and d.Name == "PVPOFFGUI" then
            Gui = d
            break
        end
    end
    if not Gui then return "ON" end
    if Gui.Enabled == false then return "ON" end
    local Text = nil
    local HasVisibleLabel = false
    for _, d in ipairs(Gui:GetDescendants()) do
        if d:IsA("TextLabel") then
            if d.Visible and d.Text ~= "" then
                HasVisibleLabel = true
                Text = d.Text
                break
            end
        end
    end
    if not HasVisibleLabel or not Text then return "ON" end
    local Lower = string.lower(Text)
    if string.find(Lower, "off", 1, true) then return "OFF" end
    if string.find(Lower, "on", 1, true) then return "ON" end
    return "OFF"
end

local function clearEspContainer(plr)
    if EspContainers[plr] then
        for _, obj in pairs(EspContainers[plr]) do
            if obj and obj.Parent then obj:Destroy() end
        end
        EspContainers[plr] = nil
    end
    PvpLabels[plr] = nil
end

local function createEspForPlayer(plr)
    if plr == Player then return end
    clearEspContainer(plr)
    local char = plr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    if not hrp or not head then return end
    local objs = {}
    local hum = char:FindFirstChildOfClass("Humanoid")
    local isTarget = (plr == TH.aim.SelectedTarget)

    if EspState.Outline and not isTarget then
        local hl = Instance.new("Highlight")
        hl.Name = "TH_Outline"
        hl.Adornee = char
        hl.FillColor = Color3.fromRGB(255, 255, 255)
        hl.FillTransparency = 1
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = char
        table.insert(objs, hl)
    end

    if EspState.Health or (EspState.Name and not isTarget) or EspState.Pvp then
        local bb = Instance.new("BillboardGui")
        bb.Name = "TH_InfoEsp"
        bb.Size = UDim2.new(0, 220, 0, 40)
        bb.StudsOffset = Vector3.new(0, 2.8, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = head
        bb.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        bb.Parent = head

        local nameRow = Instance.new("Frame")
        nameRow.Size = UDim2.new(1, 0, 0, 22)
        nameRow.Position = UDim2.new(0, 0, 0, 0)
        nameRow.BackgroundTransparency = 1
        nameRow.ZIndex = 10
        nameRow.Parent = bb

        local ll = Instance.new("UIListLayout")
        ll.FillDirection = Enum.FillDirection.Horizontal
        ll.HorizontalAlignment = Enum.HorizontalAlignment.Center
        ll.VerticalAlignment = Enum.VerticalAlignment.Center
        ll.Padding = UDim.new(0, 4)
        ll.SortOrder = Enum.SortOrder.LayoutOrder
        ll.Parent = nameRow

        if EspState.Name and not isTarget then
            local nameLbl = Instance.new("TextLabel")
            nameLbl.Size = UDim2.new(0, 0, 1, 0)
            nameLbl.AutomaticSize = Enum.AutomaticSize.X
            nameLbl.BackgroundTransparency = 1
            nameLbl.Text = plr.DisplayName
            nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            nameLbl.TextTransparency = 0
            nameLbl.TextStrokeTransparency = 0
            nameLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            nameLbl.Font = Enum.Font.GothamBold
            nameLbl.TextSize = 14
            nameLbl.ZIndex = 10
            nameLbl.LayoutOrder = 1
            nameLbl.Parent = nameRow
            PvpLabels[plr] = PvpLabels[plr] or {}
            PvpLabels[plr].nameLabel = nameLbl
        end

        if EspState.Pvp then
            local pvpLbl = Instance.new("TextLabel")
            pvpLbl.Size = UDim2.new(0, 0, 1, 0)
            pvpLbl.AutomaticSize = Enum.AutomaticSize.X
            pvpLbl.BackgroundTransparency = 1
            pvpLbl.Text = ""
            pvpLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
            pvpLbl.TextTransparency = 0
            pvpLbl.TextStrokeTransparency = 0
            pvpLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            pvpLbl.Font = Enum.Font.GothamBold
            pvpLbl.TextSize = 14
            pvpLbl.ZIndex = 10
            pvpLbl.LayoutOrder = 2
            pvpLbl.Parent = nameRow
            PvpLabels[plr] = PvpLabels[plr] or {}
            PvpLabels[plr].pvpLabel = pvpLbl
        end

        if EspState.Health and hum then
            local healthBg = Instance.new("Frame")
            healthBg.Size = UDim2.new(0.7, 0, 0, 5)
            healthBg.Position = UDim2.new(0.15, 0, 0, isTarget and 0 or 24)
            healthBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            healthBg.BorderSizePixel = 0
            healthBg.ZIndex = 10
            healthBg.Parent = bb
            addCorner(healthBg, 2)
            local fill = Instance.new("Frame")
            fill.Name = "Fill"
            fill.Size = UDim2.new(1, 0, 1, 0)
            fill.BackgroundColor3 = Color3.fromRGB(80, 220, 100)
            fill.BorderSizePixel = 0
            fill.ZIndex = 11
            fill.Parent = healthBg
            addCorner(fill, 2)
            local function updateHealth()
                local pct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                fill.Size = UDim2.new(pct, 0, 1, 0)
                if pct > 0.6 then fill.BackgroundColor3 = Color3.fromRGB(80, 220, 100)
                elseif pct > 0.3 then fill.BackgroundColor3 = Color3.fromRGB(255, 200, 60)
                else fill.BackgroundColor3 = Color3.fromRGB(255, 70, 70) end
            end
            updateHealth()
            hum.HealthChanged:Connect(updateHealth)
        end
        table.insert(objs, bb)
    end
    EspContainers[plr] = objs
end

local function refreshAllEsp()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Player then
            createEspForPlayer(plr)
        end
    end
end

TH.esp.createEspForPlayer = createEspForPlayer
TH.esp.refreshAllEsp = refreshAllEsp

task.spawn(function()
    while true do
        task.wait(0.25)
        if EspState.Pvp then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= Player then
                    local data = PvpLabels[plr]
                    if data and data.pvpLabel and data.pvpLabel.Parent then
                        local state = GetPvpState(plr)
                        if state == "ON" then
                            data.pvpLabel.Text = "ON"
                            data.pvpLabel.TextColor3 = Color3.fromRGB(80, 230, 120)
                        elseif state == "OFF" then
                            data.pvpLabel.Text = "OFF"
                            data.pvpLabel.TextColor3 = Color3.fromRGB(240, 80, 80)
                        else
                            data.pvpLabel.Text = "?"
                            data.pvpLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
                        end
                    end
                end
            end
        end
    end
end)

local cashEspParts = {}
local function createCashEsp(part)
    if not part or not part:IsA("BasePart") then return end
    if cashEspParts[part] then return end
    local hl = Instance.new("Highlight")
    hl.Name = "TH_CashEsp"
    hl.Adornee = part
    hl.FillColor = Color3.fromRGB(80, 255, 120)
    hl.FillTransparency = 1
    hl.OutlineColor = Color3.fromRGB(80, 255, 120)
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = part
    cashEspParts[part] = hl
    hl.Destroying:Connect(function() cashEspParts[part] = nil end)
end
local function scanCash()
    for _, obj in ipairs(workspace:GetDescendants()) do if obj:IsA("BasePart") and obj.Name == "Cash" then createCashEsp(obj) end end
end
local function clearCashEsp()
    for part, hl in pairs(cashEspParts) do if hl and hl.Parent then hl:Destroy() end end
    cashEspParts = {}
end
workspace.DescendantAdded:Connect(function(obj) if EspState.Cash and obj:IsA("BasePart") and obj.Name == "Cash" then createCashEsp(obj) end end)

local espHubGui = nil
local espHubFrame = nil
local espHubBtn = nil
local espHubStroke = nil
local espGuiVisible = false
local espEnabled = false
local savedEspPos = UDim2.new(0.5, -50, 0.5, -22)

local function SyncEspHub()
    if not espHubBtn or not espHubFrame or not espHubStroke then return end
    espHubBtn.Text = espEnabled and "ON" or "OFF"
    if espEnabled then
        tween(espHubFrame, 0.2, {BackgroundColor3 = Color3.fromRGB(30, 40, 30)})
        tween(espHubStroke, 0.2, {Color = Color3.fromRGB(100, 255, 100), Transparency = 0.05})
        espHubBtn.TextColor3 = Color3.fromRGB(100, 255, 100)
    else
        tween(espHubFrame, 0.2, {BackgroundColor3 = Color3.fromRGB(24, 24, 29)})
        tween(espHubStroke, 0.2, {Color = Color3.fromRGB(212, 175, 55), Transparency = 0.35})
        espHubBtn.TextColor3 = Color3.fromRGB(212, 175, 55)
    end
end

local function CreateEspHubGui()
    if espHubGui and espHubGui.Parent then return espHubGui end

    local gui = Instance.new("ScreenGui")
    gui.Name = "EspHub"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = Player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 100, 0, 44)
    frame.Position = savedEspPos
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
    btn.Text = espEnabled and "ON" or "OFF"
    btn.TextColor3 = espEnabled and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(212, 175, 55)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Parent = frame

    local dragHint = Instance.new("TextLabel")
    dragHint.Size = UDim2.new(0, 12, 0, 12)
    dragHint.Position = UDim2.new(1, -14, 0, 2)
    dragHint.BackgroundTransparency = 1
    dragHint.Text = "👁"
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
            dragging = true
        end
    end)

    TH.UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            if delta.Magnitude > 5 then
                didMove = true
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                savedEspPos = frame.Position
            end
        end
    end)

    TH.UserInputService.InputEnded:Connect(function(input)
        if input == dragInput then
            local wasClick = not didMove
            dragging = false
            dragInput = nil
            if wasClick then
                espEnabled = not espEnabled
                SyncEspHub()
            end
        end
    end)

    espHubGui = gui
    espHubFrame = frame
    espHubBtn = btn
    espHubStroke = stroke
    applyGuiLook(frame, espGuiSize, espGuiAlpha)
    SyncEspHub()
    return gui
end

local espSizeSlider = TH.CreateSlider({
    parent = EspPage,
    name = "Size GUI (ESP)",
    min = 60, max = 200, default = espGuiSize, decimals = 0,
    callback = function(v)
        espGuiSize = v
        if espHubFrame then
            applyGuiLook(espHubFrame, espGuiSize, espGuiAlpha)
        end
    end,
})
espSizeSlider.frame.LayoutOrder = 7
espSizeSlider.frame.Visible = espGuiVisible

local espAlphaSlider = TH.CreateSlider({
    parent = EspPage,
    name = "Độ đậm GUI (ESP)",
    min = 0, max = 100, default = espGuiAlpha, decimals = 0, suffix = "%",
    callback = function(v)
        espGuiAlpha = v
        if espHubFrame then
            applyGuiLook(espHubFrame, espGuiSize, espGuiAlpha)
        end
    end,
})
espAlphaSlider.frame.LayoutOrder = 8
espAlphaSlider.frame.Visible = espGuiVisible

local EspToggleDefs = {
    {key = "Outline", label = "ESP Outline", order = 2},
    {key = "Name", label = "ESP Tên", order = 3},
    {key = "Health", label = "ESP Máu", order = 4},
    {key = "Cash", label = "ESP Tiền", order = 5},
    {key = "Pvp", label = "ESP PVP", order = 6},
}

for _, def in ipairs(EspToggleDefs) do
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 30)
    row.BackgroundColor3 = tEsp.elementBackground
    row.BackgroundTransparency = 0.3
    row.BorderSizePixel = 0
    row.ZIndex = 5
    row.Parent = EspPage
    setLO(row, 2 + def.order)
    addCorner(row, 6)
    addStroke(row, tEsp.elementStroke, 1, 0.4)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = def.label
    lbl.TextColor3 = tEsp.text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 6
    lbl.Parent = row

    local switch = Instance.new("TextButton")
    switch.Size = UDim2.new(0, 34, 0, 18)
    switch.Position = UDim2.new(1, -44, 0.5, -9)
    switch.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    switch.Text = ""
    switch.BorderSizePixel = 0
    switch.AutoButtonColor = false
    switch.ZIndex = 10
    switch.Parent = row
    addCorner(switch, 9)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0, 2, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    knob.BorderSizePixel = 0
    knob.ZIndex = 11
    knob.Parent = switch
    addCorner(knob, 7)

    local state = false
    switch.MouseButton1Click:Connect(function()
        state = not state
        EspState[def.key] = state
        local t = Themes[TH.currentTheme]
        if state then
            tween(switch, 0.15, {BackgroundColor3 = t.accent})
            tween(knob, 0.15, {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
            lbl.TextColor3 = t.accent
        else
            tween(switch, 0.15, {BackgroundColor3 = Color3.fromRGB(60, 60, 70)})
            tween(knob, 0.15, {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(200, 200, 200)})
            lbl.TextColor3 = t.text
        end
        if def.key == "Cash" then
            if state then scanCash() else clearCashEsp() end
        else
            refreshAllEsp()
        end
    end)
end

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        task.wait(0.5)
        if plr ~= Player then
            createEspForPlayer(plr)
        end
    end)
    task.wait(0.5)
    if plr ~= Player then
        createEspForPlayer(plr)
    end
end)
Players.PlayerRemoving:Connect(function(plr) clearEspContainer(plr) end)
Player.CharacterAdded:Connect(function()
    task.wait(0.5)
    refreshAllEsp()
    if TH.aim.SelectedTarget then TH.aim.updateTargetVisuals() end
end)

for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= Player then
        createEspForPlayer(plr)
    end
end
task.spawn(function()
    task.wait(1)
    refreshAllEsp()
end)

table.insert(TH.themeRefreshers, function(t)
    EspHeader.TextColor3 = t.accent
end)
