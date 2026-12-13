-- TEUNGHEUI GUI - Loader
-- Upload core.lua, home.lua, fight.lua, aim.lua, esp.lua, customize.lua to the same GitHub folder.
local base = "https://raw.githubusercontent.com/nuxwtghieux/obf-codebaddies/refs/heads/main/"

local function loadFile(name)
    local url=base..name
    local ok,src=pcall(function() return game:HttpGet(url) end)
    if not ok then warn("[TH] HttpGet fail: "..name.." | "..tostring(src)); return false end
    local fn,err=loadstring(src)
    if not fn then warn("[TH] Syntax error: "..name.." | "..tostring(err)); return false end
    local runOk,runErr=pcall(fn)
    if not runOk then warn("[TH] Runtime error: "..name.." | "..tostring(runErr)); return false end
    return true
end

for _,name in ipairs({"core.lua","home.lua","fight.lua","aim.lua","esp.lua","customize.lua"}) do
    if not loadFile(name) then return end
end
print("[TH] GUI modules loaded successfully")
