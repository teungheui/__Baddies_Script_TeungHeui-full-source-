-- TEUNGHEUI GUI - Aim tab (UI-only placeholder)
local env=(getgenv and getgenv()) or _G
local TH=env.TeungHeuiUI
if not TH then warn("[TH] Run core.lua first"); return end
local page=TH.CreatePage("Aim")
TH.AddCard(page,"AIM","Khu vực giao diện AIM.")
TH.AddCard(page,"Thông tin","Các chức năng tự động nhắm/tác động gameplay không có trong bản này.")
print("[TH] Aim tab loaded")
