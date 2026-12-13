-- TEUNGHEUI GUI - Core (UI-only modular build)
-- Shared environment: getgenv() when available, otherwise _G.
local env = (getgenv and getgenv()) or _G
if env.TeungHeuiUI and env.TeungHeuiUI.Gui and env.TeungHeuiUI.Gui.Parent then
    pcall(function() env.TeungHeuiUI.Gui:Destroy() end)
end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local themes = {
    Gold = {background=Color3.fromRGB(10,10,12), panel=Color3.fromRGB(22,22,27), element=Color3.fromRGB(24,24,29), stroke=Color3.fromRGB(55,55,63), text=Color3.fromRGB(245,245,248), sub=Color3.fromRGB(155,155,165), accent=Color3.fromRGB(212,175,55), accentLight=Color3.fromRGB(255,215,120)},
    Glass = {background=Color3.fromRGB(40,60,100), panel=Color3.fromRGB(70,100,145), element=Color3.fromRGB(100,135,185), stroke=Color3.fromRGB(200,225,255), text=Color3.fromRGB(255,255,255), sub=Color3.fromRGB(215,230,245), accent=Color3.fromRGB(120,220,255), accentLight=Color3.fromRGB(200,240,255)},
    Christmas = {background=Color3.fromRGB(15,32,22), panel=Color3.fromRGB(22,42,28), element=Color3.fromRGB(32,55,38), stroke=Color3.fromRGB(70,100,75), text=Color3.fromRGB(255,245,230), sub=Color3.fromRGB(190,210,180), accent=Color3.fromRGB(220,45,50), accentLight=Color3.fromRGB(255,200,80)},
    White = {background=Color3.fromRGB(248,248,252), panel=Color3.fromRGB(238,238,245), element=Color3.fromRGB(245,245,250), stroke=Color3.fromRGB(205,205,215), text=Color3.fromRGB(25,25,35), sub=Color3.fromRGB(110,110,125), accent=Color3.fromRGB(200,160,45), accentLight=Color3.fromRGB(230,195,75)},
}
local themeName = env.TeungHeuiTheme or "Gold"
if not themes[themeName] then themeName = "Gold" end
local theme = themes[themeName]

local function corner(obj, radius)
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,radius or 8); c.Parent=obj; return c
end
local function stroke(obj, color, thickness, transparency)
    local s=Instance.new("UIStroke"); s.Color=color or theme.stroke; s.Thickness=thickness or 1; s.Transparency=transparency or 0; s.Parent=obj; return s
end
local function tween(obj, duration, props)
    local t=TweenService:Create(obj,TweenInfo.new(duration or .2,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props); t:Play(); return t
end

local oldBlur=Lighting:FindFirstChild("TeungHeuiBlur"); if oldBlur then oldBlur:Destroy() end
local gui=Instance.new("ScreenGui"); gui.Name="TeungHeuiGui"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true; gui.DisplayOrder=999; gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling; gui.Parent=playerGui
local main=Instance.new("Frame"); main.Name="MainFrame"; main.Size=UDim2.fromOffset(560,310); main.Position=UDim2.new(.5,-280,.5,-155); main.BackgroundColor3=theme.background; main.BorderSizePixel=0; main.ClipsDescendants=true; main.Active=true; main.Parent=gui; corner(main,14); stroke(main,theme.accent,1.2,.35)
local top=Instance.new("Frame"); top.Name="TitleBar"; top.Size=UDim2.new(1,0,0,40); top.BackgroundColor3=theme.panel; top.BorderSizePixel=0; top.Parent=main; corner(top,14)
local title=Instance.new("TextLabel"); title.BackgroundTransparency=1; title.Position=UDim2.fromOffset(16,0); title.Size=UDim2.new(1,-100,1,0); title.Font=Enum.Font.GothamBold; title.Text="TEUNGHEUI  ◆  v.6.9.1"; title.TextColor3=theme.accent; title.TextSize=13; title.TextXAlignment=Enum.TextXAlignment.Left; title.Parent=top
local function circleButton(name,x,color)
    local b=Instance.new("TextButton"); b.Name=name; b.Size=UDim2.fromOffset(15,15); b.Position=UDim2.new(1,x,0.5,-7); b.BackgroundColor3=theme.element; b.Text=""; b.AutoButtonColor=false; b.BorderSizePixel=0; b.Parent=top; corner(b,99); stroke(b,theme.stroke,1,.3)
    b.MouseEnter:Connect(function() tween(b,.18,{BackgroundColor3=color}) end); b.MouseLeave:Connect(function() tween(b,.18,{BackgroundColor3=theme.element}) end)
    return b
end
local minimize=circleButton("MinimizeBtn",-48,theme.accent)
local close=circleButton("CloseBtn",-26,Color3.fromRGB(220,70,70))
local sidebar=Instance.new("ScrollingFrame"); sidebar.Name="Sidebar"; sidebar.Size=UDim2.new(0,130,1,-50); sidebar.Position=UDim2.fromOffset(8,44); sidebar.BackgroundColor3=theme.panel; sidebar.BackgroundTransparency=.2; sidebar.BorderSizePixel=0; sidebar.ScrollBarThickness=2; sidebar.CanvasSize=UDim2.new(); sidebar.Parent=main; corner(sidebar,10); stroke(sidebar,theme.stroke,1,.55)
local sideLayout=Instance.new("UIListLayout"); sideLayout.Padding=UDim.new(0,4); sideLayout.SortOrder=Enum.SortOrder.LayoutOrder; sideLayout.Parent=sidebar
local sidePad=Instance.new("UIPadding"); sidePad.PaddingTop=UDim.new(0,8); sidePad.PaddingLeft=UDim.new(0,6); sidePad.PaddingRight=UDim.new(0,6); sidePad.PaddingBottom=UDim.new(0,8); sidePad.Parent=sidebar
sideLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() sidebar.CanvasSize=UDim2.new(0,0,0,sideLayout.AbsoluteContentSize.Y+16) end)
local content=Instance.new("Frame"); content.Name="ContentArea"; content.Size=UDim2.new(1,-146,1,-50); content.Position=UDim2.fromOffset(146,44); content.BackgroundColor3=theme.background; content.BackgroundTransparency=.2; content.BorderSizePixel=0; content.ClipsDescendants=true; content.Parent=main; corner(content,10); stroke(content,theme.stroke,1,.5)
local pages,buttons={},{}
local function setPage(key)
    for name,page in pairs(pages) do page.Visible=(name==key) end
    for name,data in pairs(buttons) do
        local active=(name==key)
        tween(data.button,.18,{BackgroundColor3=active and theme.accent or theme.panel,TextColor3=active and theme.background or theme.text})
        tween(data.mark,.18,{Size=active and UDim2.new(0,2,0,16) or UDim2.new(0,2,0,0)})
    end
end
local function createPage(key)
    local page=Instance.new("ScrollingFrame"); page.Name=key.."Page"; page.Size=UDim2.new(1,0,1,0); page.BackgroundTransparency=1; page.BorderSizePixel=0; page.ScrollBarThickness=2; page.ScrollBarImageColor3=theme.accent; page.CanvasSize=UDim2.new(); page.ScrollingDirection=Enum.ScrollingDirection.Y; page.Visible=false; page.Parent=content
    local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,6); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Parent=page
    local pad=Instance.new("UIPadding"); pad.PaddingTop=UDim.new(0,10); pad.PaddingBottom=UDim.new(0,10); pad.PaddingLeft=UDim.new(0,12); pad.PaddingRight=UDim.new(0,12); pad.Parent=page
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() page.CanvasSize=UDim2.new(0,0,0,layout.AbsoluteContentSize.Y+20) end)
    pages[key]=page; return page
end
local function createMenu(label,key)
    local b=Instance.new("TextButton"); b.Name=key.."Button"; b.Size=UDim2.new(1,0,0,26); b.BackgroundColor3=theme.panel; b.Text=label; b.TextColor3=theme.text; b.Font=Enum.Font.GothamMedium; b.TextSize=11; b.TextXAlignment=Enum.TextXAlignment.Left; b.BorderSizePixel=0; b.AutoButtonColor=false; b.Parent=sidebar; corner(b,7); stroke(b,theme.stroke,1,.55)
    local p=Instance.new("UIPadding"); p.PaddingLeft=UDim.new(0,12); p.Parent=b
    local mark=Instance.new("Frame"); mark.Size=UDim2.new(0,2,0,0); mark.Position=UDim2.new(0,0,.5,0); mark.AnchorPoint=Vector2.new(0,.5); mark.BackgroundColor3=theme.accent; mark.BorderSizePixel=0; mark.Parent=b; corner(mark,2)
    b.MouseButton1Click:Connect(function() setPage(key) end); buttons[key]={button=b,mark=mark}
end
for _,entry in ipairs({{"Trang chủ","Home"},{"Fight","Fight"},{"AIM","Aim"},{"ESP","Esp"},{"Tùy chỉnh","Customize"}}) do createMenu(entry[1],entry[2]) end
local function addCard(page,titleText,bodyText)
    local card=Instance.new("Frame"); card.Size=UDim2.new(1,0,0,58); card.BackgroundColor3=theme.element; card.BackgroundTransparency=.25; card.BorderSizePixel=0; card.Parent=page; corner(card,8); stroke(card,theme.stroke,1,.4)
    local h=Instance.new("TextLabel"); h.BackgroundTransparency=1; h.Position=UDim2.fromOffset(10,7); h.Size=UDim2.new(1,-20,0,18); h.Font=Enum.Font.GothamBold; h.TextSize=11; h.TextXAlignment=Enum.TextXAlignment.Left; h.TextColor3=theme.accent; h.Text=titleText; h.Parent=card
    local d=Instance.new("TextLabel"); d.BackgroundTransparency=1; d.Position=UDim2.fromOffset(10,27); d.Size=UDim2.new(1,-20,0,22); d.Font=Enum.Font.Gotham; d.TextSize=10; d.TextXAlignment=Enum.TextXAlignment.Left; d.TextColor3=theme.sub; d.TextWrapped=true; d.Text=bodyText or ""; d.Parent=card
    return card
end
local dragging,dragStart,startPos=false,nil,nil
top.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true; dragStart=input.Position; startPos=main.Position end end)
UserInputService.InputChanged:Connect(function(input) if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then local delta=input.Position-dragStart; main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y) end end)
UserInputService.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
local minimized=false
minimize.MouseButton1Click:Connect(function() minimized=not minimized; content.Visible=not minimized; sidebar.Visible=not minimized; main.Size=minimized and UDim2.fromOffset(560,40) or UDim2.fromOffset(560,310) end)
close.MouseButton1Click:Connect(function() gui:Destroy(); env.TeungHeuiUI=nil end)

env.TeungHeuiUI={Gui=gui,Main=main,Theme=theme,CreatePage=createPage,AddCard=function(page,titleText,bodyText) return addCard(page,titleText,bodyText) end,SetPage=setPage,Player=player}
print("[TH] Core UI loaded")
