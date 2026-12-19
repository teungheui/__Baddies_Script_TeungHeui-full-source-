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

local function clearEspContainer(plr)
    if EspContainers[plr] then
        for _, obj in pairs(EspContainers[plr]) do if obj and obj.Parent then obj:Destroy() end end
        EspContainers[plr] = nil
    end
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

    if EspState.Health or (EspState.Name and not isTarget) then
        local bb = Instance.new("BillboardGui")
        bb.Name = "TH_InfoEsp"
        bb.Size = UDim2.new(0, 160, 0, 40)
        bb.StudsOffset = Vector3.new(0, 2.8, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = head
        bb.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        bb.Parent = head
        if EspState.Name and not isTarget then
            local nameLbl = Instance.new("TextLabel")
            nameLbl.Size = UDim2.new(1, 0, 0, 18)
            nameLbl.Position = UDim2.new(0, 0, 0, 0)
            nameLbl.BackgroundTransparency = 1
            nameLbl.Text = plr.DisplayName
            nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            nameLbl.TextStrokeTransparency = 0
            nameLbl.TextStrokeColor3 = Color3.fromRGB(40, 40, 40)
            nameLbl.Font = Enum.Font.GothamBold
            nameLbl.TextSize = 14
            nameLbl.ZIndex = 10
            nameLbl.Parent = bb
        end
        if EspState.Health and hum then
            local healthBg = Instance.new("Frame")
            healthBg.Size = UDim2.new(0.7, 0, 0, 5)
            healthBg.Position = UDim2.new(0.15, 0, 0, isTarget and 0 or 20)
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

local PvpEspData = {}
local PvpColors = {
    on = Color3.fromRGB(80, 230, 120),
    off = Color3.fromRGB(240, 80, 80),
    unknown = Color3.fromRGB(200, 200, 200),
}
local PvpShowDistance = true
local PvpMaxDistance = 1000

local function GetPvpState(plr)
    local chars = workspace:FindFirstChild("Characters")
    if not chars then return "UNKNOWN" end
    local model = chars:FindFirstChild(plr.Name)
    if not model then
        for _, child in ipairs(chars:GetChildren()) do
            if child:GetAttribute("Player") == plr or child:GetAttribute("UserId") == plr.UserId then
                model = child
                break
            end
        end
    end
    if not model then return "UNKNOWN" end
    local gui = nil
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BillboardGui") and d.Name == "PVPOFFGUI" then
            gui = d
            break
        end
    end
    if not gui then return "ON" end
    if gui.Enabled == false then return "ON" end
    local text = nil
    for _, d in ipairs(gui:GetDescendants()) do
        if d:IsA("TextLabel") and d.Visible and d.Text ~= "" then
            text = d.Text
            break
        end
    end
    if not text then return "ON" end
    local lower = string.lower(text)
    if string.find(lower, "off", 1, true) then return "OFF" end
    if string.find(lower, "on", 1, true) then return "ON" end
    return "OFF"
end

local function DestroyPvpEsp(plr)
    local data = PvpEspData[plr]
    if data and data.gui and data.gui.Parent then data.gui:Destroy() end
    PvpEspData[plr] = nil
end

local function ClearPvpEsp()
    local list = {}
    for plr in pairs(PvpEspData) do table.insert(list, plr) end
    for _, plr in ipairs(list) do DestroyPvpEsp(plr) end
end

local function CreatePvpEsp(plr)
    if PvpEspData[plr] then return PvpEspData[plr] end
    local gui = Instance.new("BillboardGui")
    gui.Name = "TH_PvpEsp"
    gui.AlwaysOnTop = true
    gui.Size = UDim2.new(0, 200, 0, 20)
    gui.StudsOffset = Vector3.new(0, 3.5, 0)
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = TH.PlayerGui
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = ""
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextStrokeTransparency = 0.3
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.TextSize = 16
    label.Font = Enum.Font.GothamBold
    label.TextXAlignment = Enum.TextXAlignment.Center
    label.ZIndex = 10
    label.Parent = gui
    PvpEspData[plr] = {gui = gui, label = label}
    return PvpEspData[plr]
end

local function UpdatePvpEsp()
    local list = {}
    for plr in pairs(PvpEspData) do table.insert(list, plr) end
    for _, plr in ipairs(list) do
        if not plr.Parent then DestroyPvpEsp(plr) end
    end
    local myChar = Player.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Player then
            local char = plr.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if char and root and hum and hum.Health > 0 then
                local data = CreatePvpEsp(plr)
                data.gui.Adornee = char
                local dist = nil
                if myRoot then dist = (root.Position - myRoot.Position).Magnitude end
                if dist and dist > PvpMaxDistance then
                    data.gui.Enabled = false
                else
                    data.gui.Enabled = true
                    local state = GetPvpState(plr)
                    local distText = ""
                    if PvpShowDistance and dist then distText = string.format(" [%d]", math.floor(dist)) end
                    local name = plr.DisplayName ~= "" and plr.DisplayName or plr.Name
                    if state == "ON" then
                        data.label.Text = name .. " | PVP: ON" .. distText
                        data.label.TextColor3 = PvpColors.on
                    elseif state == "OFF" then
                        data.label.Text = name .. " | PVP: OFF" .. distText
                        data.label.TextColor3 = PvpColors.off
                    else
                        data.label.Text = name .. " | PVP: ?" .. distText
                        data.label.TextColor3 = PvpColors.unknown
                    end
                end
            else
                DestroyPvpEsp(plr)
            end
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.2)
        if EspState.Pvp then
            pcall(UpdatePvpEsp)
        elseif next(PvpEspData) ~= nil then
            ClearPvpEsp()
        end
    end
end)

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
        elseif def.key == "Pvp" then
            if state then UpdatePvpEsp() else ClearPvpEsp() end
        else
            refreshAllEsp()
        end
    end)
end

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function() task.wait(0.5) if plr ~= Player then createEspForPlayer(plr) end end)
end)
Players.PlayerRemoving:Connect(function(plr) clearEspContainer(plr) end)
Player.CharacterAdded:Connect(function()
    task.wait(0.5)
    refreshAllEsp()
    if TH.aim.SelectedTarget then TH.aim.updateTargetVisuals() end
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
