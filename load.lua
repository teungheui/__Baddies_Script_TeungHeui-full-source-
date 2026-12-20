local TH = getgenv().TeungHeui
assert(TH and TH.MainGui, "")

local Players = TH.Players
local TweenService = TH.TweenService
local Themes = TH.Themes
local tween = TH.tween
local addCorner = TH.addCorner
local addStroke = TH.addStroke

local LoadPage = TH.CreatePage("Load")
local tLoad = Themes[TH.currentTheme]

local LoadHeader = Instance.new("TextLabel")
LoadHeader.Size = UDim2.new(1, 0, 0, 20)
LoadHeader.BackgroundTransparency = 1
LoadHeader.Text = "⏳  LOADING"
LoadHeader.TextColor3 = tLoad.accent
LoadHeader.Font = Enum.Font.GothamBold
LoadHeader.TextSize = 12
LoadHeader.TextXAlignment = Enum.TextXAlignment.Left
LoadHeader.ZIndex = 5
LoadHeader.Parent = LoadPage
LoadHeader.LayoutOrder = 1

local LoadPanel = Instance.new("Frame")
LoadPanel.Size = UDim2.new(1, 0, 0, 120)
LoadPanel.BackgroundColor3 = tLoad.elementBackground
LoadPanel.BackgroundTransparency = 0.3
LoadPanel.BorderSizePixel = 0
LoadPanel.ZIndex = 5
LoadPanel.Parent = LoadPage
LoadPanel.LayoutOrder = 2
addCorner(LoadPanel, 8)
local LoadPanelStroke = addStroke(LoadPanel, tLoad.elementStroke, 1, 0.4)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -24, 0, 22)
TitleLbl.Position = UDim2.new(0, 12, 0, 10)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "Teh Community"
TitleLbl.TextColor3 = tLoad.accent
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 14
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 6
TitleLbl.Parent = LoadPanel

local SubLbl = Instance.new("TextLabel")
SubLbl.Size = UDim2.new(1, -24, 0, 14)
SubLbl.Position = UDim2.new(0, 12, 0, 34)
SubLbl.BackgroundTransparency = 1
SubLbl.Text = "Đang khởi tạo..."
SubLbl.TextColor3 = tLoad.subText
SubLbl.Font = Enum.Font.Gotham
SubLbl.TextSize = 10
SubLbl.TextXAlignment = Enum.TextXAlignment.Left
SubLbl.ZIndex = 6
SubLbl.Parent = LoadPanel

local FileLbl = Instance.new("TextLabel")
FileLbl.Size = UDim2.new(1, -110, 0, 16)
FileLbl.Position = UDim2.new(0, 12, 0, 56)
FileLbl.BackgroundTransparency = 1
FileLbl.Text = "Đang tải: —"
FileLbl.TextColor3 = tLoad.text
FileLbl.Font = Enum.Font.GothamBold
FileLbl.TextSize = 10
FileLbl.TextXAlignment = Enum.TextXAlignment.Left
FileLbl.ZIndex = 6
FileLbl.Parent = LoadPanel

local PercentLbl = Instance.new("TextLabel")
PercentLbl.Size = UDim2.new(0, 80, 0, 16)
PercentLbl.Position = UDim2.new(1, -92, 0, 56)
PercentLbl.BackgroundTransparency = 1
PercentLbl.Text = "0%"
PercentLbl.TextColor3 = tLoad.accent
PercentLbl.Font = Enum.Font.GothamBold
PercentLbl.TextSize = 10
PercentLbl.TextXAlignment = Enum.TextXAlignment.Right
PercentLbl.ZIndex = 6
PercentLbl.Parent = LoadPanel

local BarBg = Instance.new("Frame")
BarBg.Size = UDim2.new(1, -24, 0, 6)
BarBg.Position = UDim2.new(0, 12, 0, 78)
BarBg.BackgroundColor3 = tLoad.elementStroke
BarBg.BorderSizePixel = 0
BarBg.ZIndex = 6
BarBg.Parent = LoadPanel
addCorner(BarBg, 3)

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.BackgroundColor3 = tLoad.accent
BarFill.BorderSizePixel = 0
BarFill.ZIndex = 7
BarFill.Parent = BarBg
addCorner(BarFill, 3)

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -24, 0, 14)
StatusLbl.Position = UDim2.new(0, 12, 0, 94)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Text = "Vui lòng chờ..."
StatusLbl.TextColor3 = tLoad.subText
StatusLbl.Font = Enum.Font.Gotham
StatusLbl.TextSize = 9
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.ZIndex = 6
StatusLbl.Parent = LoadPanel

local LoadState = {
    total = 0,
    done = 0,
    failed = 0,
    running = false,
    current = "",
    files = {},
}

TH.Load = TH.Load or {}
TH.Load.state = LoadState

local function formatPct()
    if LoadState.total <= 0 then return "0%" end
    local pct = math.clamp(LoadState.done / LoadState.total, 0, 1)
    return string.format("%d%%", math.floor(pct * 100))
end

local function refreshUI()
    FileLbl.Text = "Đang tải: " .. (LoadState.current ~= "" and LoadState.current or "—")
    PercentLbl.Text = formatPct()
    local pct = LoadState.total > 0 and math.clamp(LoadState.done / LoadState.total, 0, 1) or 0
    tween(BarFill, 0.2, {Size = UDim2.new(pct, 0, 1, 0)})
end

function TH.Load.setStatus(text, color)
    StatusLbl.Text = text
    if color then
        StatusLbl.TextColor3 = color
    else
        StatusLbl.TextColor3 = Themes[TH.currentTheme].subText
    end
end

function TH.Load.setSub(text)
    SubLbl.Text = text
end

function TH.Load.setFile(name)
    LoadState.current = name or ""
    refreshUI()
end

function TH.Load.setProgress(done, total)
    LoadState.done = done or 0
    LoadState.total = total or LoadState.total
    refreshUI()
end

function TH.Load.start(files)
    LoadState.files = files or {}
    LoadState.total = #LoadState.files
    LoadState.done = 0
    LoadState.failed = 0
    LoadState.running = true
    refreshUI()
    TH.Load.setStatus("Bắt đầu tải...", nil)
end

function TH.Load.finish()
    LoadState.running = false
    TH.Load.setStatus("Hoàn tất! (" .. (LoadState.total - LoadState.failed) .. "/" .. LoadState.total .. " thành công)", Color3.fromRGB(120, 255, 140))
    TH.Load.setFile("—")
    PercentLbl.Text = "100%"
    tween(BarFill, 0.3, {Size = UDim2.new(1, 0, 1, 0)})
end

function TH.Load.fail(name)
    LoadState.failed = LoadState.failed + 1
    TH.Load.setStatus("Lỗi: " .. name, Color3.fromRGB(255, 90, 90))
end

function TH.Load.step(name)
    LoadState.current = name or ""
    LoadState.done = LoadState.done + 1
    refreshUI()
end

TH.Load.tick = function()
    task.wait(0.05)
end

table.insert(TH.themeRefreshers, function(t)
    LoadHeader.TextColor3 = t.accent
    LoadPanel.BackgroundColor3 = t.elementBackground
    LoadPanel.BackgroundTransparency = math.min(1, t.elementTransparency + 0.05)
    LoadPanelStroke.Color = t.elementStroke
    TitleLbl.TextColor3 = t.accent
    SubLbl.TextColor3 = t.subText
    FileLbl.TextColor3 = t.text
    PercentLbl.TextColor3 = t.accent
    BarBg.BackgroundColor3 = t.elementStroke
    BarFill.BackgroundColor3 = t.accent
    StatusLbl.TextColor3 = t.subText
end)

TH.SetActivePage("Load")
