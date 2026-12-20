local TH = getgenv().TeungHeui
assert(TH and TH.MainGui, "")

local Players = TH.Players
local Player = TH.Player
local Themes = TH.Themes
local tween = TH.tween
local addCorner = TH.addCorner
local addStroke = TH.addStroke
local Version = TH.Version

local MarketplaceService = game:GetService("MarketplaceService")

local HomePage = TH.CreatePage("Home")
local t0 = Themes[TH.currentTheme]

local ProfileRow = Instance.new("Frame")
ProfileRow.Size = UDim2.new(1, 0, 0, 54)
ProfileRow.BackgroundColor3 = t0.elementBackground
ProfileRow.BackgroundTransparency = 0.35
ProfileRow.BorderSizePixel = 0
ProfileRow.ZIndex = 5
ProfileRow.Parent = HomePage
addCorner(ProfileRow, 8)
local ProfileStroke = addStroke(ProfileRow, t0.elementStroke, 1, 0.4)

local AvatarFrame = Instance.new("Frame")
AvatarFrame.Size = UDim2.new(0, 42, 0, 42)
AvatarFrame.Position = UDim2.new(0, 10, 0.5, 0)
AvatarFrame.AnchorPoint = Vector2.new(0, 0.5)
AvatarFrame.BackgroundColor3 = t0.elementBackground
AvatarFrame.BorderSizePixel = 0
AvatarFrame.ZIndex = 6
AvatarFrame.Parent = ProfileRow
addCorner(AvatarFrame, 999)
addStroke(AvatarFrame, t0.accent, 1.5, 0.1)

local AvatarImage = Instance.new("ImageLabel")
AvatarImage.Size = UDim2.new(1, -4, 1, -4)
AvatarImage.Position = UDim2.new(0.5, 0, 0.5, 0)
AvatarImage.AnchorPoint = Vector2.new(0.5, 0.5)
AvatarImage.BackgroundTransparency = 1
AvatarImage.Image = "rbxthumb://type=AvatarHeadShot&id=" .. Player.UserId .. "&w=150&h=150"
AvatarImage.ZIndex = 7
AvatarImage.Parent = AvatarFrame
addCorner(AvatarImage, 999)

local DisplayNameLabel = Instance.new("TextLabel")
DisplayNameLabel.Size = UDim2.new(1, -70, 0, 18)
DisplayNameLabel.Position = UDim2.new(0, 62, 0, 8)
DisplayNameLabel.BackgroundTransparency = 1
DisplayNameLabel.Text = Player.DisplayName
DisplayNameLabel.TextColor3 = t0.accent
DisplayNameLabel.Font = Enum.Font.GothamBold
DisplayNameLabel.TextSize = 13
DisplayNameLabel.TextXAlignment = Enum.TextXAlignment.Left
DisplayNameLabel.ZIndex = 6
DisplayNameLabel.Parent = ProfileRow

local UsernameLabel = Instance.new("TextLabel")
UsernameLabel.Size = UDim2.new(1, -70, 0, 14)
UsernameLabel.Position = UDim2.new(0, 62, 0, 28)
UsernameLabel.BackgroundTransparency = 1
UsernameLabel.Text = "@" .. Player.Name
UsernameLabel.TextColor3 = t0.subText
UsernameLabel.Font = Enum.Font.Gotham
UsernameLabel.TextSize = 11
UsernameLabel.TextXAlignment = Enum.TextXAlignment.Left
UsernameLabel.ZIndex = 6
UsernameLabel.Parent = ProfileRow

local StatusHeader = Instance.new("TextLabel")
StatusHeader.Size = UDim2.new(1, 0, 0, 18)
StatusHeader.BackgroundTransparency = 1
StatusHeader.Text = "◆  Trạng thái hệ thống"
StatusHeader.TextColor3 = t0.accent
StatusHeader.Font = Enum.Font.GothamBold
StatusHeader.TextSize = 11
StatusHeader.TextXAlignment = Enum.TextXAlignment.Left
StatusHeader.ZIndex = 5
StatusHeader.Parent = HomePage

local StatusRows = {}
local function CreateStatusRow(labelText, valueText)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 22)
    row.BackgroundColor3 = Themes[TH.currentTheme].elementBackground
    row.BackgroundTransparency = 0.4
    row.BorderSizePixel = 0
    row.ZIndex = 5
    row.Parent = HomePage
    addCorner(row, 6)
    local s = addStroke(row, Themes[TH.currentTheme].elementStroke, 1, 0.55)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.5, -14, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = Themes[TH.currentTheme].subText
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 10
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 6
    lbl.Parent = row
    local val = Instance.new("TextLabel")
    val.Size = UDim2.new(0.5, -14, 1, 0)
    val.Position = UDim2.new(0.5, 2, 0, 0)
    val.BackgroundTransparency = 1
    val.Text = valueText or "—"
    val.TextColor3 = Themes[TH.currentTheme].accent
    val.Font = Enum.Font.GothamBold
    val.TextSize = 10
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.ZIndex = 6
    val.Parent = row
    table.insert(StatusRows, {row = row, stroke = s, label = lbl, value = val})
    return row, val
end

CreateStatusRow("Phiên bản", Version)
CreateStatusRow("Updated On", "20-12-2026")
CreateStatusRow("Admin", "TeungHeui🌻")

local GameHeader = Instance.new("TextLabel")
GameHeader.Size = UDim2.new(1, 0, 0, 18)
GameHeader.BackgroundTransparency = 1
GameHeader.Text = "◆  Thông tin game"
GameHeader.TextColor3 = t0.accent
GameHeader.Font = Enum.Font.GothamBold
GameHeader.TextSize = 11
GameHeader.TextXAlignment = Enum.TextXAlignment.Left
GameHeader.ZIndex = 5
GameHeader.Parent = HomePage

local GameNameLabel = Instance.new("TextLabel")
GameNameLabel.Size = UDim2.new(1, 0, 0, 20)
GameNameLabel.BackgroundTransparency = 1
GameNameLabel.Text = "🎮  Đang quét..."
GameNameLabel.TextColor3 = t0.text
GameNameLabel.Font = Enum.Font.GothamBold
GameNameLabel.TextSize = 11
GameNameLabel.TextXAlignment = Enum.TextXAlignment.Left
GameNameLabel.ZIndex = 5
GameNameLabel.Parent = HomePage

task.spawn(function()
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId, Enum.InfoType.Asset)
    end)
    if ok and info and info.Name and info.Name ~= "" then
        GameNameLabel.Text = "🎮  " .. info.Name
    elseif game.Name ~= "" then
        GameNameLabel.Text = "🎮  " .. game.Name
    else
        GameNameLabel.Text = "🎮  Baddies 💅🏻"
    end
end)

CreateStatusRow("Place ID", tostring(game.PlaceId))
CreateStatusRow("Người chơi trực tuyến", tostring(#Players:GetPlayers()))
local _, TimeLabel = CreateStatusRow("Thời gian hiện tại", "")
TimeLabel.Text = os.date("%H:%M:%S")

task.spawn(function()
    while task.wait(1) do
        if TimeLabel and TimeLabel.Parent then
            TimeLabel.Text = os.date("%H:%M:%S")
        else
            break
        end
    end
end)

table.insert(TH.themeRefreshers, function(t)
    StatusHeader.TextColor3 = t.accent
    GameHeader.TextColor3 = t.accent
    ProfileRow.BackgroundColor3 = t.elementBackground
    ProfileRow.BackgroundTransparency = t.elementTransparency
    ProfileStroke.Color = t.elementStroke
    DisplayNameLabel.TextColor3 = t.accent
    UsernameLabel.TextColor3 = t.subText
    for _, r in ipairs(StatusRows) do
        r.row.BackgroundColor3 = t.elementBackground
        r.row.BackgroundTransparency = math.min(1, t.elementTransparency + 0.05)
        r.stroke.Color = t.elementStroke
        r.label.TextColor3 = t.subText
        r.value.TextColor3 = t.accent
    end
    GameNameLabel.TextColor3 = t.text
    if HotkeyHint then
        HotkeyHint.TextColor3 = t.subText
    end
end)

TH.SetActivePage("Home")
