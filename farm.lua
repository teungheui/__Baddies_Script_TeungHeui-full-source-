local SlayPage = TH.CreatePage("Slay")
local tSlay = Themes[TH.currentTheme]

local SlayHeader = Instance.new("TextLabel")
SlayHeader.Size = UDim2.new(1, 0, 0, 20)
SlayHeader.BackgroundTransparency = 1
SlayHeader.Text = "💅🏻  FARM SLAY"
SlayHeader.TextColor3 = tSlay.accent
SlayHeader.Font = Enum.Font.GothamBold
SlayHeader.TextSize = 12
SlayHeader.TextXAlignment = Enum.TextXAlignment.Left
SlayHeader.ZIndex = 5
SlayHeader.Parent = SlayPage
SlayHeader.LayoutOrder = 1

local SlayDivider = Instance.new("Frame")
SlayDivider.Size = UDim2.new(1, 0, 0, 1)
SlayDivider.BackgroundColor3 = tSlay.elementStroke
SlayDivider.BackgroundTransparency = 0.4
SlayDivider.BorderSizePixel = 0
SlayDivider.ZIndex = 5
SlayDivider.Parent = SlayPage
SlayDivider.LayoutOrder = 2

local ModeRow = Instance.new("Frame")
ModeRow.Size = UDim2.new(1, 0, 0, 30)
ModeRow.BackgroundTransparency = 1
ModeRow.ZIndex = 5
ModeRow.Parent = SlayPage
ModeRow.LayoutOrder = 3

local MainModeBtn = Instance.new("TextButton")
MainModeBtn.Size = UDim2.new(0.5, -4, 1, 0)
MainModeBtn.Position = UDim2.new(0, 0, 0, 0)
MainModeBtn.BackgroundColor3 = tSlay.elementBackground
MainModeBtn.BackgroundTransparency = 0.3
MainModeBtn.Text = "Main"
MainModeBtn.TextColor3 = tSlay.text
MainModeBtn.Font = Enum.Font.GothamBold
MainModeBtn.TextSize = 10
MainModeBtn.BorderSizePixel = 0
MainModeBtn.AutoButtonColor = false
MainModeBtn.ZIndex = 6
MainModeBtn.Parent = ModeRow
addCorner(MainModeBtn, 6)
addStroke(MainModeBtn, tSlay.elementStroke, 1, 0.4)

local CloneModeBtn = Instance.new("TextButton")
CloneModeBtn.Size = UDim2.new(0.5, -4, 1, 0)
CloneModeBtn.Position = UDim2.new(0.5, 4, 0, 0)
CloneModeBtn.BackgroundColor3 = tSlay.elementBackground
CloneModeBtn.BackgroundTransparency = 0.3
CloneModeBtn.Text = "Clone"
CloneModeBtn.TextColor3 = tSlay.text
CloneModeBtn.Font = Enum.Font.GothamBold
CloneModeBtn.TextSize = 10
CloneModeBtn.BorderSizePixel = 0
CloneModeBtn.AutoButtonColor = false
CloneModeBtn.ZIndex = 6
CloneModeBtn.Parent = ModeRow
addCorner(CloneModeBtn, 6)
addStroke(CloneModeBtn, tSlay.elementStroke, 1, 0.4)

local MainPanel = Instance.new("Frame")
MainPanel.Size = UDim2.new(1, 0, 0, 0)
MainPanel.BackgroundTransparency = 1
MainPanel.ZIndex = 5
MainPanel.Parent = SlayPage
MainPanel.LayoutOrder = 4
MainPanel.Visible = false

local ClonePanel = Instance.new("Frame")
ClonePanel.Size = UDim2.new(1, 0, 0, 0)
ClonePanel.BackgroundTransparency = 1
ClonePanel.ZIndex = 5
ClonePanel.Parent = SlayPage
ClonePanel.LayoutOrder = 5
ClonePanel.Visible = false

local mainUILayout = Instance.new("UIListLayout")
mainUILayout.SortOrder = Enum.SortOrder.LayoutOrder
mainUILayout.Padding = UDim.new(0, 6)
mainUILayout.Parent = MainPanel

local cloneUILayout = Instance.new("UIListLayout")
cloneUILayout.SortOrder = Enum.SortOrder.LayoutOrder
cloneUILayout.Padding = UDim.new(0, 6)
cloneUILayout.Parent = ClonePanel

local function autoSizePanel(panel, layout)
    local c = Instance.new("UICallback")
end

MainPanel.AutomaticSize = Enum.AutomaticSize.Y
ClonePanel.AutomaticSize = Enum.AutomaticSize.Y

local function createWebhookButton()
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = tSlay.elementBackground
    btn.BackgroundTransparency = 0.3
    btn.Text = "＋  Add Webhook"
    btn.TextColor3 = tSlay.text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 10
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.ZIndex = 6
    btn.Parent = MainPanel
    addCorner(btn, 6)
    addStroke(btn, tSlay.elementStroke, 1, 0.4)
    return btn
end

local function createWebhookInput()
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 76)
    frame.BackgroundTransparency = 1
    frame.ZIndex = 6
    frame.Parent = MainPanel

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, 0, 0, 32)
    box.Position = UDim2.new(0, 0, 0, 0)
    box.BackgroundColor3 = tSlay.elementBackground
    box.BackgroundTransparency = 0.3
    box.PlaceholderText = "Dán webhook URL..."
    box.Text = ""
    box.TextColor3 = tSlay.text
    box.Font = Enum.Font.Gotham
    box.TextSize = 10
    box.ClearTextOnFocus = false
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.BorderSizePixel = 0
    box.ZIndex = 7
    box.Parent = frame
    addCorner(box, 6)
    addStroke(box, tSlay.elementStroke, 1, 0.4)

    local saveBtn = Instance.new("TextButton")
    saveBtn.Size = UDim2.new(0.5, -3, 0, 28)
    saveBtn.Position = UDim2.new(0, 0, 0, 38)
    saveBtn.BackgroundColor3 = tSlay.accent
    saveBtn.BackgroundTransparency = 0.2
    saveBtn.Text = "Save"
    saveBtn.TextColor3 = Color3.new(1, 1, 1)
    saveBtn.Font = Enum.Font.GothamBold
    saveBtn.TextSize = 10
    saveBtn.BorderSizePixel = 0
    saveBtn.ZIndex = 7
    saveBtn.Parent = frame
    addCorner(saveBtn, 6)

    local cancelBtn = Instance.new("TextButton")
    cancelBtn.Size = UDim2.new(0.5, -3, 0, 28)
    cancelBtn.Position = UDim2.new(0.5, 3, 0, 38)
    cancelBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    cancelBtn.Text = "Cancel"
    cancelBtn.TextColor3 = Color3.new(1, 1, 1)
    cancelBtn.Font = Enum.Font.GothamBold
    cancelBtn.TextSize = 10
    cancelBtn.BorderSizePixel = 0
    cancelBtn.ZIndex = 7
    cancelBtn.Parent = frame
    addCorner(cancelBtn, 6)

    return frame, box, saveBtn, cancelBtn
end

local function createToggleRow(text, parent, order)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 30)
    row.BackgroundColor3 = tSlay.elementBackground
    row.BackgroundTransparency = 0.3
    row.BorderSizePixel = 0
    row.ZIndex = 5
    row.LayoutOrder = order
    row.Parent = parent
    addCorner(row, 6)
    addStroke(row, tSlay.elementStroke, 1, 0.4)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = tSlay.text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 6
    lbl.Parent = row

    local sw = Instance.new("TextButton")
    sw.Size = UDim2.new(0, 34, 0, 18)
    sw.Position = UDim2.new(1, -44, 0.5, -9)
    sw.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    sw.Text = ""
    sw.BorderSizePixel = 0
    sw.AutoButtonColor = false
    sw.ZIndex = 6
    sw.Parent = row
    addCorner(sw, 9)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0, 2, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    knob.BorderSizePixel = 0
    knob.ZIndex = 7
    knob.Parent = sw
    addCorner(knob, 7)

    return row, lbl, sw, knob
end

local currentMode = nil
local mainRunning = false
local cloneRunning = false
local webhookURL = ""
local mainThread = nil
local cloneThread = nil
local cloneConn = nil
local floatingGui = nil

local function updateModeVisuals()
    if currentMode == "main" then
        tween(MainModeBtn, 0.15, {BackgroundColor3 = tSlay.accent, BackgroundTransparency = 0.2})
        MainModeBtn.TextColor3 = Color3.new(1, 1, 1)
        tween(CloneModeBtn, 0.15, {BackgroundColor3 = tSlay.elementBackground, BackgroundTransparency = 0.3})
        CloneModeBtn.TextColor3 = tSlay.text
    elseif currentMode == "clone" then
        tween(CloneModeBtn, 0.15, {BackgroundColor3 = tSlay.accent, BackgroundTransparency = 0.2})
        CloneModeBtn.TextColor3 = Color3.new(1, 1, 1)
        tween(MainModeBtn, 0.15, {BackgroundColor3 = tSlay.elementBackground, BackgroundTransparency = 0.3})
        MainModeBtn.TextColor3 = tSlay.text
    else
        tween(MainModeBtn, 0.15, {BackgroundColor3 = tSlay.elementBackground, BackgroundTransparency = 0.3})
        MainModeBtn.TextColor3 = tSlay.text
        tween(CloneModeBtn, 0.15, {BackgroundColor3 = tSlay.elementBackground, BackgroundTransparency = 0.3})
        CloneModeBtn.TextColor3 = tSlay.text
    end
end

local function updateToggleVisuals(sw, knob, lbl, on, accent)
    if on then
        tween(sw, 0.15, {BackgroundColor3 = accent})
        tween(knob, 0.15, {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.new(1, 1, 1)})
        lbl.TextColor3 = accent
    else
        tween(sw, 0.15, {BackgroundColor3 = Color3.fromRGB(60, 60, 70)})
        tween(knob, 0.15, {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Color3.fromRGB(200, 200, 200)})
        lbl.TextColor3 = tSlay.text
    end
end

local function getRequestFn()
    if typeof(request) == "function" then return request end
    if typeof(http_request) == "function" then return http_request end
    if syn and typeof(syn.request) == "function" then return syn.request end
    if http and typeof(http.request) == "function" then return http.request end
    return nil
end

local function getSlayValue()
    local stats = Player:FindFirstChild("leaderstats")
    if stats then
        local s = stats:FindFirstChild("Slays")
        if s then return s.Value end
    end
    return 0
end

local function buildEmbedPayload()
    local total = getSlayValue()
    local farmed = total - (TH.slayStart or total)
    local elapsed = os.time() - (TH.farmStart or os.time())
    local h = math.floor(elapsed / 3600)
    local m = math.floor((elapsed % 3600) / 60)
    local now = os.date("!%Y-%m-%dT%H:%M:%SZ", os.time())
    return {
        username = "TeH Community",
        avatar_url = "https://cdn.upanhlaylink.com/i/RZ1wIk6t.jpg",
        embeds = {{
            title = "˚₊‧꒰ა 📊 **SLAY FARMING PROGRESS** 📊 ໒꒱ ‧₊˚",
            description = string.format(
                "💅 Total Slay goal: `%d\n`💥 Slay farmed: `%d\n`⏰ Time spent: `%d` hours `%d` minutes\n\n╭─────── ⋅ʚ♡ɞ⋅ ───────╮\n 🕒 Last updated: `%s\n`╰─────── ⋅ʚ♡ɞ⋅ ───────╯",
                total, farmed, h, m, os.date("%H:%M:%S")
            ),
            color = tonumber("a8d8ff", 16),
            author = {
                name = "TeH Notification🔔",
                icon_url = "https://cdn.upanhlaylink.com/i/RZ1wIk6t.jpg"
            },
            footer = {text = "TeH Notification🔔"},
            timestamp = now,
            image = {url = "https://cdn.upanhlaylink.com/i/f5JtuURe.gif"}
        }}
    }
end

local function sendWebhook()
    if webhookURL == "" then return end
    local req = getRequestFn()
    if not req then return end
    local data = buildEmbedPayload()
    local ok, body = pcall(function() return TH.HttpService:JSONEncode(data) end)
    if not ok then return end
    local url = webhookURL
    if string.find(url, "?") then url = url .. "&wait=true" else url = url .. "?wait=true" end
    pcall(function()
        req({
            Url = url,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = body
        })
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
    frame.BackgroundColor3 = tSlay.elementBackground
    frame.BackgroundTransparency = 0.15
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.ClipsDescendants = true
    addCorner(frame, 10)
    addStroke(frame, tSlay.accent, 1.5, 0.3)

    local title = Instance.new("TextLabel", frame)
    title.Size = UDim2.new(1, -16, 0, 24)
    title.Position = UDim2.new(0, 8, 0, 4)
    title.BackgroundTransparency = 1
    title.Text = "📊 SLAY FARMING"
    title.TextColor3 = tSlay.accent
    title.Font = Enum.Font.GothamBold
    title.TextSize = 11
    title.TextXAlignment = Enum.TextXAlignment.Left

    local line1 = Instance.new("TextLabel", frame)
    line1.Size = UDim2.new(1, -16, 0, 16)
    line1.Position = UDim2.new(0, 8, 0, 30)
    line1.BackgroundTransparency = 1
    line1.Text = "Total: 0"
    line1.TextColor3 = tSlay.text
    line1.Font = Enum.Font.Gotham
    line1.TextSize = 10
    line1.TextXAlignment = Enum.TextXAlignment.Left

    local line2 = Instance.new("TextLabel", frame)
    line2.Size = UDim2.new(1, -16, 0, 16)
    line2.Position = UDim2.new(0, 8, 0, 48)
    line2.BackgroundTransparency = 1
    line2.Text = "Farmed: 0"
    line2.TextColor3 = tSlay.text
    line2.Font = Enum.Font.Gotham
    line2.TextSize = 10
    line2.TextXAlignment = Enum.TextXAlignment.Left

    local line3 = Instance.new("TextLabel", frame)
    line3.Size = UDim2.new(1, -16, 0, 16)
    line3.Position = UDim2.new(0, 8, 0, 66)
    line3.BackgroundTransparency = 1
    line3.Text = "Time: 00:00:00"
    line3.TextColor3 = tSlay.text
    line3.Font = Enum.Font.Gotham
    line3.TextSize = 10
    line3.TextXAlignment = Enum.TextXAlignment.Left

    local line4 = Instance.new("TextLabel", frame)
    line4.Size = UDim2.new(1, -16, 0, 16)
    line4.Position = UDim2.new(0, 8, 0, 84)
    line4.BackgroundTransparency = 1
    line4.Text = "Updated: --:--:--"
    line4.TextColor3 = tSlay.text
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
            local total = getSlayValue()
            local farmed = total - (TH.slayStart or total)
            local elapsed = os.time() - (TH.farmStart or os.time())
            line1.Text = "Total: " .. tostring(total)
            line2.Text = "Farmed: " .. tostring(farmed)
            line3.Text = string.format("Time: %02d:%02d:%02d", math.floor(elapsed / 3600), math.floor((elapsed % 3600) / 60), math.floor(elapsed % 60))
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

local function hasActiveFeature()
    return mainRunning or cloneRunning
end

local function confirmSwitch(targetMode, callback)
    if not hasActiveFeature() then
        callback()
        return
    end
    local confirmGui = Instance.new("ScreenGui")
    confirmGui.Name = "SlayConfirmGui"
    confirmGui.ResetOnSpawn = false
    confirmGui.DisplayOrder = 999999
    pcall(function() confirmGui.Parent = game:GetService("CoreGui") end)
    if not confirmGui.Parent then confirmGui.Parent = Player:WaitForChild("PlayerGui") end

    local box = Instance.new("Frame", confirmGui)
    box.Size = UDim2.new(0, 260, 0, 130)
    box.Position = UDim2.new(0.5, -130, 0.5, -65)
    box.BackgroundColor3 = tSlay.elementBackground
    box.BackgroundTransparency = 0.1
    box.BorderSizePixel = 0
    addCorner(box, 10)
    addStroke(box, tSlay.accent, 1.5, 0.3)

    local msg = Instance.new("TextLabel", box)
    msg.Size = UDim2.new(1, -20, 0, 50)
    msg.Position = UDim2.new(0, 10, 0, 12)
    msg.BackgroundTransparency = 1
    msg.Text = "Tính năng đang chạy.\nBạn có chắc muốn chuyển qua " .. targetMode .. " không?"
    msg.TextColor3 = tSlay.text
    msg.Font = Enum.Font.Gotham
    msg.TextSize = 11
    msg.TextWrapped = true

    local yesBtn = Instance.new("TextButton", box)
    yesBtn.Size = UDim2.new(0.5, -6, 0, 30)
    yesBtn.Position = UDim2.new(0, 10, 1, -40)
    yesBtn.BackgroundColor3 = tSlay.accent
    yesBtn.Text = "Có"
    yesBtn.TextColor3 = Color3.new(1, 1, 1)
    yesBtn.Font = Enum.Font.GothamBold
    yesBtn.TextSize = 11
    yesBtn.BorderSizePixel = 0
    addCorner(yesBtn, 6)

    local noBtn = Instance.new("TextButton", box)
    noBtn.Size = UDim2.new(0.5, -6, 0, 30)
    noBtn.Position = UDim2.new(0.5, -4, 1, -40)
    noBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    noBtn.Text = "Không"
    noBtn.TextColor3 = Color3.new(1, 1, 1)
    noBtn.Font = Enum.Font.GothamBold
    noBtn.TextSize = 11
    noBtn.BorderSizePixel = 0
    addCorner(noBtn, 6)

    yesBtn.MouseButton1Click:Connect(function()
        confirmGui:Destroy()
        callback()
    end)
    noBtn.MouseButton1Click:Connect(function()
        confirmGui:Destroy()
    end)
end

local webhookBtn = createWebhookButton()
webhookBtn.Visible = false

local webhookFrame, webhookBox, webhookSave, webhookCancel = createWebhookInput()
webhookFrame.Visible = false
webhookFrame.LayoutOrder = 0

local mainToggleRow, mainToggleLbl, mainToggleSw, mainToggleKnob = createToggleRow("🟢  Main Slay", MainPanel, 1)
mainToggleRow.Visible = false

local cloneToggleRow, cloneToggleLbl, cloneToggleSw, cloneToggleKnob = createToggleRow("🟢  Clone Slay", ClonePanel, 1)

local function refreshMainPanel()
    webhookBtn.Visible = true
    webhookFrame.Visible = false
    mainToggleRow.Visible = true
end

local function refreshClonePanel()
    cloneToggleRow.Visible = true
end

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
        TH.slayStart = getSlayValue()
        TH.farmStart = os.time()
        sendWebhook()
    end
end)

webhookCancel.MouseButton1Click:Connect(function()
    webhookFrame.Visible = false
    webhookBtn.Visible = true
end)

local function stopMainSlay()
    mainRunning = false
    if mainThread then task.cancel(mainThread); mainThread = nil end
    destroyFloatingGui()
    updateToggleVisuals(mainToggleSw, mainToggleKnob, mainToggleLbl, false, tSlay.accent)
end

local function startMainSlay()
    if webhookURL == "" then return end
    mainRunning = true
    updateToggleVisuals(mainToggleSw, mainToggleKnob, mainToggleLbl, true, tSlay.accent)
    createFloatingGui()
    TH.slayStart = getSlayValue()
    TH.farmStart = os.time()
    sendWebhook()
    mainThread = task.spawn(function()
        while mainRunning do
            task.wait(10)
            if mainRunning then sendWebhook() end
        end
    end)
end

mainToggleSw.MouseButton1Click:Connect(function()
    if mainRunning then
        stopMainSlay()
    else
        startMainSlay()
    end
end)

local function stopCloneSlay()
    cloneRunning = false
    if cloneThread then task.cancel(cloneThread); cloneThread = nil end
    if cloneConn then cloneConn:Disconnect(); cloneConn = nil end
    updateToggleVisuals(cloneToggleSw, cloneToggleKnob, cloneToggleLbl, false, tSlay.accent)
end

local function startCloneSlay()
    cloneRunning = true
    updateToggleVisuals(cloneToggleSw, cloneToggleKnob, cloneToggleLbl, true, tSlay.accent)
    cloneThread = task.spawn(function()
        while cloneRunning do
            task.wait(0.05)
        end
    end)
end

cloneToggleSw.MouseButton1Click:Connect(function()
    if cloneRunning then
        stopCloneSlay()
    else
        startCloneSlay()
    end
end)

local function switchMode(mode)
    if currentMode == mode then return end
    confirmSwitch(mode, function()
        if currentMode == "main" then
            stopMainSlay()
            MainPanel.Visible = false
        elseif currentMode == "clone" then
            stopCloneSlay()
            ClonePanel.Visible = false
        end
        currentMode = mode
        if mode == "main" then
            MainPanel.Visible = true
            refreshMainPanel()
        else
            ClonePanel.Visible = true
            refreshClonePanel()
        end
        updateModeVisuals()
    end)
end

MainModeBtn.MouseButton1Click:Connect(function()
    switchMode("main")
end)

CloneModeBtn.MouseButton1Click:Connect(function()
    switchMode("clone")
end)

table.insert(TH.themeRefreshers, function(t)
    SlayHeader.TextColor3 = t.accent
    MainModeBtn.BackgroundColor3 = currentMode == "main" and t.accent or t.elementBackground
    CloneModeBtn.BackgroundColor3 = currentMode == "clone" and t.accent or t.elementBackground
    MainModeBtn.TextColor3 = currentMode == "main" and Color3.new(1,1,1) or t.text
    CloneModeBtn.TextColor3 = currentMode == "clone" and Color3.new(1,1,1) or t.text
    if mainToggleLbl then mainToggleLbl.TextColor3 = mainRunning and t.accent or t.text end
    if cloneToggleLbl then cloneToggleLbl.TextColor3 = cloneRunning and t.accent or t.text end
end)
