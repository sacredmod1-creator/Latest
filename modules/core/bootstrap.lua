-- SACRED Roblox loader v1.9.0
-- GET KEY opens the portal with the stable device identifier prefilled.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local gui_parent = LocalPlayer:WaitForChild("PlayerGui")

-- FIX #1: Tear down any previous run of this script before starting a new one.
-- Re-executing used to leave the OLD Heartbeat/RenderStepped loops alive (speed,
-- hitbox, triggerbot, aim...) fighting the new instance = stuck/frozen character.
local genv = (type(getgenv) == "function" and getgenv()) or _G
if type(genv.SACRED_CLEANUP) == "function" then
    pcall(genv.SACRED_CLEANUP)
    genv.SACRED_CLEANUP = nil
end

local KEY_API = "https://sacred-roblox.onrender.com/api/keys/verify"
local KEY_PORTAL = "https://sacred-roblox.onrender.com/"
local KEY_STORE = "SACRED_Roblox_Key_v1.txt"
local DEVICE_STORE = "SACRED_Device_v1.txt"
local function getSacredDeviceId()
    local hwidFn = (type(gethwid) == "function" and gethwid) or (type(get_hwid) == "function" and get_hwid)
    if hwidFn then
        local ok, value = pcall(hwidFn)
        if ok and value and tostring(value) ~= "" then return tostring(value):sub(1, 256) end
    end
    if type(isfile) == "function" and type(readfile) == "function" then
        local ok, exists = pcall(isfile, DEVICE_STORE)
        if ok and exists then
            local readOk, value = pcall(readfile, DEVICE_STORE)
            if readOk and type(value) == "string" and #value >= 16 then return value:sub(1, 256) end
        end
    end
    if type(writefile) == "function" then
        local generated = "SACRED:" .. HttpService:GenerateGUID(false) .. ":" .. tostring(LocalPlayer.UserId)
        local wrote = pcall(writefile, DEVICE_STORE, generated)
        if wrote then return generated:sub(1, 256) end
    end
    return "ROBLOX:" .. tostring(LocalPlayer.UserId)
end
local SACRED_DEVICE_ID = getSacredDeviceId()
local SACRED_TELEGRAM = "https://t.me/sacredbs"
local SACRED_YOUTUBE = "https://youtube.com/@sacredbs12?si=XAPw9uf5IQclbYWG"

local function verifySacredKey(key)
    local requestFn = (syn and syn.request) or http_request or request
    if type(requestFn) ~= "function" then return false, "Executor HTTP request is unavailable." end
    local ok, response = pcall(function()
        return requestFn({
            Url = KEY_API, Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode({ key = key, device = SACRED_DEVICE_ID })
        })
    end)
    if not ok or type(response) ~= "table" then return false, "Could not reach SACRED key server." end
    local status = tonumber(response.StatusCode)
    if status and status >= 500 then return false, "Key server is temporarily unavailable." end
    local decodedOk, data = pcall(function() return HttpService:JSONDecode(response.Body or "{}") end)
    if not decodedOk or type(data) ~= "table" then return false, "Invalid server response." end
    if data.valid == true then return true, data end
    return false, tostring(data.reason or data.error or "Key rejected.")
end

local function fetchSacredKeyStatus(key)
    local requestFn = (syn and syn.request) or http_request or request
    if type(requestFn) ~= "function" then return false, "Executor HTTP request is unavailable." end
    local ok, response = pcall(function()
        return requestFn({
            Url = KEY_API:gsub("/verify$", "/status"), Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode({ key = key, device = SACRED_DEVICE_ID })
        })
    end)
    if not ok or type(response) ~= "table" then return false, "Could not reach SACRED key server." end
    local decodedOk, data = pcall(function() return HttpService:JSONDecode(response.Body or "{}") end)
    if not decodedOk or type(data) ~= "table" then return false, "Invalid server response." end
    if data.valid == true then return true, data end
    return false, tostring(data.reason or data.error or "Key rejected.")
end

local function recoverSacredKey()
    local requestFn = (syn and syn.request) or http_request or request
    if type(requestFn) ~= "function" then return false, "Executor HTTP request is unavailable." end
    local ok, response = pcall(function()
        return requestFn({
            Url = KEY_API:gsub("/verify$", "/recover"), Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = HttpService:JSONEncode({ device = SACRED_DEVICE_ID })
        })
    end)
    if not ok or type(response) ~= "table" then return false, "Could not reach SACRED key server." end
    local decodedOk, data = pcall(function() return HttpService:JSONDecode(response.Body or "{}") end)
    if not decodedOk or type(data) ~= "table" or type(data.key) ~= "string" then
        return false, tostring(type(data) == "table" and (data.error or data.reason) or "No saved key found.")
    end
    local valid, details = verifySacredKey(data.key)
    if not valid then return false, details end
    if type(writefile) == "function" then pcall(writefile, KEY_STORE, data.key) end
    return true, data.key, details
end

local function requestSacredKey()
    local savedKey = nil
    if type(isfile) == "function" and type(readfile) == "function" then
        local ok, exists = pcall(isfile, KEY_STORE)
        if ok and exists then
            local readOk, value = pcall(readfile, KEY_STORE)
            if readOk and type(value) == "string" then savedKey = value end
        end
    end
    if savedKey then
        local valid, details = verifySacredKey(savedKey)
        if valid then genv.SACRED_ACTIVE_KEY = savedKey; genv.SACRED_KEY_DETAILS = details; return true, details end
        if type(deletefile) == "function" then pcall(deletefile, KEY_STORE) end
    end
    local recovered, recoveredKey, recoveredDetails = recoverSacredKey()
    if recovered then
        genv.SACRED_ACTIVE_KEY = recoveredKey
        genv.SACRED_KEY_DETAILS = recoveredDetails
        return true, recoveredDetails
    end

    local keyGui = Instance.new("ScreenGui")
    keyGui.Name = "SACRED_Key_Verification"
    keyGui.ResetOnSpawn = false
    keyGui.DisplayOrder = 999999
    keyGui.Parent = gui_parent

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(310, 252)
    frame.Position = UDim2.new(0.5, -155, 0.5, -126)
    frame.BackgroundColor3 = Color3.fromRGB(15, 9, 25)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Parent = keyGui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = Color3.fromRGB(151, 55, 255)
    stroke.Thickness = 1.5

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -24, 0, 34)
    title.Position = UDim2.fromOffset(12, 12)
    title.BackgroundTransparency = 1
    title.Text = "SACRED ROBLOX — KEY CHECK"
    title.TextColor3 = Color3.fromRGB(230, 205, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.Parent = frame

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -28, 0, 40)
    input.Position = UDim2.fromOffset(14, 58)
    input.BackgroundColor3 = Color3.fromRGB(31, 22, 44)
    input.TextColor3 = Color3.new(1, 1, 1)
    input.PlaceholderText = "Enter your SACRED key"
    input.Text = ""
    input.ClearTextOnFocus = false
    input.Font = Enum.Font.Gotham
    input.TextSize = 12
    input.Parent = frame
    Instance.new("UICorner", input).CornerRadius = UDim.new(0, 8)

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -28, 0, 24)
    status.Position = UDim2.fromOffset(14, 104)
    status.BackgroundTransparency = 1
    status.Text = "Use GET KEY to open the SACRED key portal."
    status.TextColor3 = Color3.fromRGB(190, 170, 210)
    status.Font = Enum.Font.Gotham
    status.TextSize = 10
    status.Parent = frame

    local submit = Instance.new("TextButton")
    submit.Size = UDim2.new(1, -28, 0, 36)
    submit.Position = UDim2.fromOffset(14, 140)
    submit.BackgroundColor3 = Color3.fromRGB(125, 45, 205)
    submit.Text = "VERIFY KEY"
    submit.TextColor3 = Color3.new(1, 1, 1)
    submit.Font = Enum.Font.GothamBold
    submit.TextSize = 12
    submit.Parent = frame
    Instance.new("UICorner", submit).CornerRadius = UDim.new(0, 8)

    local getKey = Instance.new("TextButton")
    getKey.Size = UDim2.new(1, -28, 0, 38)
    getKey.Position = UDim2.fromOffset(14, 184)
    getKey.BackgroundColor3 = Color3.fromRGB(42, 35, 62)
    getKey.Text = "GET KEY"
    getKey.TextColor3 = Color3.new(1, 1, 1)
    getKey.Font = Enum.Font.GothamBold
    getKey.TextSize = 10
    getKey.Parent = frame
    Instance.new("UICorner", getKey).CornerRadius = UDim.new(0, 8)
    getKey.Activated:Connect(function()
        local portalUrl = KEY_PORTAL .. "#device=" .. HttpService:UrlEncode(SACRED_DEVICE_ID)
        local openFn = (syn and syn.open_url) or openurl or open_url
        local opened = false
        if type(openFn) == "function" then
            local ok = pcall(openFn, portalUrl)
            opened = ok
        end
        if opened then
            status.Text = "Portal opened. Complete the community steps to get your key."
        else
            local clipboard = setclipboard or toclipboard
            if type(clipboard) == "function" then
                local ok = pcall(clipboard, portalUrl)
                status.Text = ok and "Portal link copied. Open it in your browser." or "Could not open the portal."
            else
                status.Text = "Open the SACRED portal in your browser."
            end
        end
        status.TextColor3 = Color3.fromRGB(160, 205, 255)
    end)

    local completed = false
    local accepted = false
    submit.Activated:Connect(function()
        if completed then return end
        submit.Active = false
        submit.Text = "CHECKING..."
        status.Text = "Connecting to SACRED server..."
        local valid, result = verifySacredKey(input.Text)
        if valid then
            accepted = true
            genv.SACRED_ACTIVE_KEY = input.Text
            genv.SACRED_KEY_DETAILS = result
            if type(writefile) == "function" then pcall(writefile, KEY_STORE, input.Text) end
            completed = true
            keyGui:Destroy()
        else
            status.Text = result
            status.TextColor3 = Color3.fromRGB(255, 130, 150)
            submit.Text = "TRY AGAIN"
            submit.Active = true
        end
    end)
    repeat task.wait() until completed
    return accepted
end

local keyAccepted, initialKeyDetails = requestSacredKey()
if not keyAccepted then return end
local activeKey = genv.SACRED_ACTIVE_KEY
local keyDetails = initialKeyDetails or genv.SACRED_KEY_DETAILS or {}

