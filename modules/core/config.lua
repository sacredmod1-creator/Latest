

local SCRIPT_VERSION = "v.3.6.2"
local CONFIG_FILE = "SACRED_Config_v3_6_2.json"

local c_bg = Color3.fromRGB(10, 7, 22)
local c_tab = Color3.fromRGB(22, 14, 42)
local c_purple = Color3.fromRGB(151, 55, 255)
local c_lblue = Color3.fromRGB(220, 183, 255)
local c_lpurple = Color3.fromRGB(91, 35, 175)
local c_text = Color3.fromRGB(248, 243, 255)
local c_blue = Color3.fromRGB(180, 75, 255)
local c_gold = Color3.fromRGB(255, 205, 255)

local activeTweens = {}
local connections = {}

local function trackConn(conn)
    table.insert(connections, conn)
    return conn
end

-- Speedhack and JumpHack default strictly OFF
local defaultConfig = {
    espEnabled = false,
    espHealthEnabled = true,
    espWeaponEnabled = true,
    teamColorESP = true,
    espMaxDist = 350,

    aimbotEnabled = false,
    aimbotMode = "MobileToggle",
    aimbotPartMode = "Head",
    stickyLockEnabled = true,
    aimbotVisibleOnly = true,
    aimbotSmooth = 50,
    aimbotFOV = 150,

    triggerbotEnabled = false,
    triggerDelayMs = 60,

    noRecoilEnabled = false,
    noSpreadEnabled = false,
    rapidFireEnabled = false,

    hitboxEnabled = false,
    hitboxSize = 2,

    customCrosshair = false,
    hitmarkerEnabled = true,
    killSoundEnabled = true,

    speedEnabled = false,
    walkSpeed = 24,
    jumpEnabled = false,
    jumpPower = 65,
    infJumpEnabled = false,
    antiAfkEnabled = false,
    eggAutoThrow = false,
    eggEquipBest = false,
    eggTrain = false,
    eggUpgradeAll = false
}

local cfg = {}
for k, v in pairs(defaultConfig) do cfg[k] = v end

local function loadConfig()
    if type(isfile) == "function" and type(readfile) == "function" then
        local ok, exists = pcall(isfile, CONFIG_FILE)
        if ok and exists then
            local okRead, raw = pcall(readfile, CONFIG_FILE)
            if okRead and raw then
                local okDec, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
                if okDec and type(decoded) == "table" then
                    for k, v in pairs(decoded) do
                        if defaultConfig[k] ~= nil and type(v) == type(defaultConfig[k]) then
                            cfg[k] = v
                        end
                    end
                end
            end
        end
    end
    -- Always start speedhack and jumphack OFF until user turns them ON
    cfg.speedEnabled = false
    cfg.jumpEnabled = false
end

local function saveConfig()
    if type(writefile) == "function" then
        pcall(function()
            writefile(CONFIG_FILE, HttpService:JSONEncode(cfg))
        end)
    end
end

loadConfig()
if GAME_MODE == "THROW_EGG" then
    for k, v in pairs(defaultConfig) do cfg[k] = v end
end

for _, oldName in ipairs({"XevrynXen_UI", "XevrynXen_Overlay", "SACRED_UI", "SACRED_Overlay"}) do
    local old = gui_parent:FindFirstChild(oldName)
    if old then old:Destroy() end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SACRED_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 1002
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

pcall(function() syn.protect_gui(ScreenGui) end)
pcall(function() protect_gui(ScreenGui) end)
pcall(function() getgenv().protect_gui(ScreenGui) end)

ScreenGui.Parent = gui_parent

local OverlayGui = Instance.new("ScreenGui")
OverlayGui.Name = "SACRED_Overlay"
OverlayGui.ResetOnSpawn = false
OverlayGui.IgnoreGuiInset = true
OverlayGui.DisplayOrder = 1000
OverlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

pcall(function() syn.protect_gui(OverlayGui) end)
pcall(function() protect_gui(OverlayGui) end)
pcall(function() getgenv().protect_gui(OverlayGui) end)

OverlayGui.Parent = gui_parent

