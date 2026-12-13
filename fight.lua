-- TEUNGHEUI GUI - Fight tab (UI-only placeholder)
local env=(getgenv and getgenv()) or _G
local TH=env.TeungHeuiUI
if not TH then warn("[TH] Run core.lua first"); return end
local page=TH.CreatePage("Fight")
TH.AddCard(page,"Fight","Khu vực giao diện Fight.")
TH.AddCard(page,"Thông tin","Các nút chức năng gameplay đã được lược bỏ trong bản GUI-only.")
print("[TH] Fight tab loaded")
