-- TEUNGHEUI GUI - Customize tab (UI-only)
local env=(getgenv and getgenv()) or _G
local TH=env.TeungHeuiUI
if not TH then warn("[TH] Run core.lua first"); return end
local page=TH.CreatePage("Customize")
TH.AddCard(page,"Tùy chỉnh giao diện","Các lựa chọn theme sẽ được bổ sung trong phần UI-only.")
TH.AddCard(page,"Theme hiện tại",env.TeungHeuiTheme or "Gold")
print("[TH] Customize tab loaded")
