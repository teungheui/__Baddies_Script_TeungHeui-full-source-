-- TEUNGHEUI GUI - ESP tab (UI-only placeholder)
local env=(getgenv and getgenv()) or _G
local TH=env.TeungHeuiUI
if not TH then warn("[TH] Run core.lua first"); return end
local page=TH.CreatePage("Esp")
TH.AddCard(page,"ESP","Khu vực giao diện ESP.")
TH.AddCard(page,"Thông tin","Các chức năng theo dõi/hiển thị người chơi trong gameplay không có trong bản này.")
print("[TH] ESP tab loaded")
