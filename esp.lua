local TH = getgenv().TeungHeui
assert(TH and TH.MainGui, "")

local Players = TH.Players
local Player = TH.Player
local Themes = TH.Themes
local tween = TH.tween
local addCorner = TH.addCorner

local EspPage = TH.CreatePage("Esp")
local tEsp = Themes[TH.currentTheme]
local function setLO(obj, n) if obj and obj:IsA("GuiObject") then obj.LayoutOrder = n end end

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
local EspStrokeThickness = 2

local function addStrokeToLbl(lbl, thickness)
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(0, 0, 0)
    s.Thickness = thickness
    s.Transparency = 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    s.Parent = lbl
    return s
end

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
            nameLbl.TextStrokeTransparency = 1
            nameLbl.Font = Enum.Font.GothamBold
            nameLbl.TextSize = 16
            nameLbl.ZIndex = 10
            nameLbl.LayoutOrder = 1
            nameLbl.Parent = nameRow
            local nameStroke = addStrokeToLbl(nameLbl, EspStrokeThickness)
            PvpLabels[plr] = PvpLabels[plr] or {}
            PvpLabels[plr].nameLabel = nameLbl
            PvpLabels[plr].nameStroke = nameStroke
        end

        if EspState.Pvp then
            local pvpLbl = Instance.new("TextLabel")
            pvpLbl.Size = UDim2.new(0, 0, 1, 0)
            pvpLbl.AutomaticSize = Enum.AutomaticSize.X
            pvpLbl.BackgroundTransparency = 1
            pvpLbl.Text = ""
            pvpLbl.TextColor3 = Color3.fromRGB(200, 200, 200)
            pvpLbl.TextStrokeTransparency = 1
            pvpLbl.Font = Enum.Font.GothamBold
            pvpLbl.TextSize = 16
            pvpLbl.ZIndex = 10
            pvpLbl.LayoutOrder = 2
            pvpLbl.Parent = nameRow
            local pvpStroke = addStrokeToLbl(pvpLbl, EspStrokeThickness)
            PvpLabels[plr] = PvpLabels[plr] or {}
            PvpLabels[plr].pvpLabel = pvpLbl
            PvpLabels[plr].pvpStroke = pvpStroke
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

local EspToggleDefs = {
    {key = "Outline", label = "ESP Outline", order = 1},
    {key = "Name", label = "ESP Tên", order = 2},
    {key = "Health", label = "ESP Máu", order = 3},
    {key = "Cash", label = "ESP Tiền", order = 4},
    {key = "Pvp", label = "ESP PVP", order = 5},
}
local EspToggleRows = {}
for _, def in ipairs(EspToggleDefs) do
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 22)
    row.BackgroundColor3 = tEsp.elementBackground
    row.BackgroundTransparency = 0.4
    row.BorderSizePixel = 0
    row.ZIndex = 5
    row.Parent = EspPage
    setLO(row, 2 + def.order)
    addCorner(row, 4)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -50, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = def.label
    lbl.TextColor3 = tEsp.text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 6
    lbl.Parent = row
    local toggleBg = Instance.new("Frame")
    toggleBg.Size = UDim2.new(0, 28, 0, 14)
    toggleBg.Position = UDim2.new(1, -36, 0.5, -7)
    toggleBg.BackgroundColor3 = tEsp.elementStroke
    toggleBg.BorderSizePixel = 0
    toggleBg.ZIndex = 6
    toggleBg.Parent = row
    addCorner(toggleBg, 999)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 10, 0, 10)
    knob.Position = UDim2.new(0, 2, 0.5, -5)
    knob.BackgroundColor3 = tEsp.subText
    knob.BorderSizePixel = 0
    knob.ZIndex = 7
    knob.Parent = toggleBg
    addCorner(knob, 999)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.ZIndex = 8
    btn.Parent = row
    local state = false
    local rowData = {row = row, lbl = lbl, toggleBg = toggleBg, knob = knob, state = false}
    table.insert(EspToggleRows, rowData)
    btn.MouseButton1Click:Connect(function()
        state = not state
        EspState[def.key] = state
        rowData.state = state
        local t = Themes[TH.currentTheme]
        if state then
            tween(toggleBg, 0.15, {BackgroundColor3 = t.accent})
            tween(knob, 0.15, {Position = UDim2.new(1, -12, 0.5, -5), BackgroundColor3 = t.tabSelectedText})
        else
            tween(toggleBg, 0.15, {BackgroundColor3 = t.elementStroke})
            tween(knob, 0.15, {Position = UDim2.new(0, 2, 0.5, -5), BackgroundColor3 = t.subText})
        end
        if def.key == "Cash" then
            if state then scanCash() else clearCashEsp() end
        else
            refreshAllEsp()
        end
    end)
end

local StrokeSlider = TH.CreateSlider({
    parent = EspPage,
    name = "Độ đậm chữ ESP Tên",
    min = 0, max = 5, default = EspStrokeThickness, decimals = 1,
    callback = function(v)
        EspStrokeThickness = v
        for _, data in pairs(PvpLabels) do
            if data.nameStroke and data.nameStroke.Parent then data.nameStroke.Thickness = v end
            if data.pvpStroke and data.pvpStroke.Parent then data.pvpStroke.Thickness = v end
        end
    end,
})
setLO(StrokeSlider.frame, 8)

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
    for _, r in ipairs(EspToggleRows) do
        r.row.BackgroundColor3 = t.elementBackground
        r.lbl.TextColor3 = t.text
        if r.state then
            r.toggleBg.BackgroundColor3 = t.accent
            r.knob.BackgroundColor3 = t.tabSelectedText
        else
            r.toggleBg.BackgroundColor3 = t.elementStroke
            r.knob.BackgroundColor3 = t.subText
        end
    end
end)
