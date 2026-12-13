-- TEUNGHEUI GUI - Home tab (UI-only)
local env=(getgenv and getgenv()) or _G
local TH=env.TeungHeuiUI
if not TH then warn("[TH] Run core.lua first"); return end
local page=TH.CreatePage("Home")
TH.AddCard(page,"Thông tin người chơi",TH.Player.DisplayName.."  (@"..TH.Player.Name..")")
TH.AddCard(page,"Trạng thái hệ thống","Giao diện đã khởi tạo thành công.")
TH.AddCard(page,"Phiên bản","TEUNGHEUI  v.6.9.1")
TH.SetPage("Home")
print("[TH] Home tab loaded")
