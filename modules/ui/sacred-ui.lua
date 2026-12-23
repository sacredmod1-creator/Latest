local function showToast(msg)
    local Toast = Instance.new("Frame")
    Toast.Size = UDim2.new(0, 230, 0, 32)
    Toast.Position = UDim2.new(0.5, -115, 0, -40)
    Toast.BackgroundColor3 = c_bg
    Toast.BackgroundTransparency = 0.15
    Toast.BorderSizePixel = 0
    Toast.ZIndex = 50
    Toast.Parent = ScreenGui
    Instance.new("UICorner", Toast).CornerRadius = UDim.new(0, 8)

    local s = Instance.new("UIStroke", Toast)
    s.Thickness = 1.5
    s.Color = c_lblue

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -12, 1, 0)
    t.Position = UDim2.new(0, 6, 0, 0)
    t.BackgroundTransparency = 1
    t.Font = Enum.Font.GothamBold
    t.TextSize = 11
    t.TextColor3 = c_text
    t.Text = msg
    t.ZIndex = 51
    t.Parent = Toast

    TweenService:Create(Toast, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, -115, 0, 14)}):Play()
    task.delay(2.6, function()
        if Toast and Toast.Parent then
            local out = TweenService:Create(Toast, TweenInfo.new(0.25), {Position = UDim2.new(0.5, -115, 0, -40)})
            out:Play()
            out.Completed:Wait()
            if Toast then Toast:Destroy() end
        end
    end)
end

local function spinStroke(stroke, speed)
    local g = Instance.new("UIGradient", stroke)
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, c_blue),
        ColorSequenceKeypoint.new(0.35, c_blue),
        ColorSequenceKeypoint.new(0.50, c_lpurple),
        ColorSequenceKeypoint.new(0.65, c_purple),
        ColorSequenceKeypoint.new(1.00, c_purple)
    })
    local tw = TweenService:Create(g, TweenInfo.new(speed, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1, false, 0), {Rotation = 360})
    tw:Play()
    table.insert(activeTweens, tw)
end

local function clampToScreen(guiObj, targetX, targetY)
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(800, 450)
    local sz = guiObj.AbsoluteSize
    local maxX = math.max(0, vp.X - sz.X)
    local maxY = math.max(0, vp.Y - sz.Y)
    return math.clamp(targetX, 0, maxX), math.clamp(targetY, 0, maxY)
end

local activeSlider = nil
local dragStates = {}

local function sameTouch(a, b)
    if not a or not b then return false end
    if a == b then return true end
    local okA, idA = pcall(function() return a.TouchId end)
    local okB, idB = pcall(function() return b.TouchId end)
    return okA and okB and idA ~= nil and idA == idB
end
local activeDragState = nil

local function finishDrag(state)
    if not state or activeDragState ~= state then return end
    local wasTap = not state.moved
    state.active = false
    state.input = nil
    activeDragState = nil
    if wasTap and state.onTap then
        state.onTap()
    end
end

-- Drag only from the assigned handle. Touch tracking is tied to the exact
-- InputObject so joystick / movement touches elsewhere are never captured.
local function setupDraggable(hitTarget, moveTarget, onTapCallback)
    local state = {
        active = false,
        moved = false,
        input = nil,
        startMouse = Vector2.zero,
        startAbsPos = Vector2.zero,
        moveTarget = moveTarget,
        onTap = onTapCallback
    }
    dragStates[hitTarget] = state

    trackConn(hitTarget.InputBegan:Connect(function(input)
        if activeSlider or activeDragState then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        state.active = true
        state.moved = false
        state.input = input
        state.startMouse = Vector2.new(input.Position.X, input.Position.Y)
        state.startAbsPos = moveTarget.AbsolutePosition
        activeDragState = state

    end))
end

trackConn(UserInputService.InputChanged:Connect(function(input)
    local slider = activeSlider
    if slider then
        if slider.inputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement then
            slider.update(input.Position)
            return
        elseif slider.inputType == Enum.UserInputType.Touch and input.UserInputType == Enum.UserInputType.Touch and sameTouch(input, slider.input) then
            slider.update(input.Position)
            return
        end
    end

    local st = activeDragState
    if not st or not st.active then return end
    if st.input and st.input.UserInputType == Enum.UserInputType.Touch then
        if input.UserInputType ~= Enum.UserInputType.Touch or not sameTouch(input, st.input) then return end
    elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
        return
    end

    local cur = Vector2.new(input.Position.X, input.Position.Y)
    local delta = cur - st.startMouse
    if delta.Magnitude >= 8 then
        st.moved = true
    end
    if st.moved and st.moveTarget and st.moveTarget.Parent then
        local nx, ny = clampToScreen(st.moveTarget, st.startAbsPos.X + delta.X, st.startAbsPos.Y + delta.Y)
        st.moveTarget.Position = UDim2.new(0, nx, 0, ny)
    end
end))

local function finishSlider(expectedInput)
    local slider = activeSlider
    if not slider then return end
    if expectedInput and slider.input ~= expectedInput then return end
    activeSlider = nil
    saveConfig()
end

local function finishTouchInput(input)
    if not input or input.UserInputType ~= Enum.UserInputType.Touch then return end
    local slider = activeSlider
    if slider and slider.inputType == Enum.UserInputType.Touch and sameTouch(input, slider.input) then
        finishSlider(slider.input)
    end
    local st = activeDragState
    if st and st.input and st.input.UserInputType == Enum.UserInputType.Touch and sameTouch(input, st.input) then
        finishDrag(st)
    end
end

trackConn(UserInputService.TouchEnded:Connect(finishTouchInput))

trackConn(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        finishTouchInput(input)
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
        finishSlider(input)
        local st = activeDragState
        if st and st.input and st.input.UserInputType == Enum.UserInputType.MouseButton1 then
            finishDrag(st)
        end
    end
end))

-- FIX #2: Safety net for stuck drag/slider locks. If the engine never delivers the
-- "end" event (touch cancelled, app backgrounded...) activeDragState/activeSlider
-- stayed set forever and every later tap on the icon/aim button was ignored.
do
    local function inputEnded(inp)
        if not inp then return false end
        local ok, state = pcall(function() return inp.UserInputState end)
        return ok and (state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel)
    end
    trackConn(RunService.Heartbeat:Connect(function()
        local st = activeDragState
        if st and inputEnded(st.input) then finishDrag(st) end
        local sl = activeSlider
        if sl and inputEnded(sl.input) then finishSlider(sl.input) end
    end))
end

local LOGO_PATHS = {
    "SacredRoblox.png",
    "assets/SacredRoblox.png",
    "images/SacredRoblox.png"
}

local logoAsset = nil
local logoLoadError = "getcustomasset is unavailable in this Delta build"
local assetLoader = nil

if type(getcustomasset) == "function" then
    assetLoader = getcustomasset
elseif type(getsynasset) == "function" then
    assetLoader = getsynasset
end

if assetLoader then
    for _, candidatePath in ipairs(LOGO_PATHS) do
        local exists = true
        if type(isfile) == "function" then
            local okFile, fileExists = pcall(isfile, candidatePath)
            exists = okFile and fileExists == true
        end
        if exists then
            local okAsset, result = pcall(assetLoader, candidatePath)
            if okAsset and type(result) == "string" and result ~= "" then
                logoAsset = result
                break
            else
                logoLoadError = tostring(result)
            end
        else
            logoLoadError = "File not found in Delta workspace: " .. candidatePath
        end
    end
end

if not logoAsset then
    warn("[SACRED] Logo unavailable. Put SacredRoblox.png in Delta's WORKSPACE root (not /storage/emulated/0/Delta). Details: " .. logoLoadError)
end

local ToggleIcon = Instance.new("ImageButton")
ToggleIcon.Name = "SACREDToggle"
ToggleIcon.Size = UDim2.new(0, 44, 0, 44)
ToggleIcon.Position = UDim2.new(0, 14, 0, 104)
ToggleIcon.BackgroundColor3 = c_bg
ToggleIcon.BackgroundTransparency = 0.08
ToggleIcon.BorderSizePixel = 0
ToggleIcon.Image = logoAsset or ""
ToggleIcon.ImageTransparency = logoAsset and 0 or 1
ToggleIcon.ScaleType = Enum.ScaleType.Fit
ToggleIcon.AutoButtonColor = false
ToggleIcon.Visible = true
ToggleIcon.ZIndex = 20
ToggleIcon.Parent = ScreenGui
Instance.new("UICorner", ToggleIcon).CornerRadius = UDim.new(1, 0)

local IconFallback = Instance.new("TextLabel")
IconFallback.Name = "FallbackLetter"
IconFallback.Size = UDim2.fromScale(1, 1)
IconFallback.BackgroundTransparency = 1
IconFallback.Text = "S"
IconFallback.Font = Enum.Font.GothamBlack
IconFallback.TextSize = 22
IconFallback.TextColor3 = c_lblue
IconFallback.Visible = not logoAsset
IconFallback.ZIndex = 21
IconFallback.Parent = ToggleIcon

local IconStroke = Instance.new("UIStroke", ToggleIcon)
IconStroke.Thickness = 1.6
IconStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
IconStroke.Color = c_purple
IconStroke.Transparency = 0.02
spinStroke(IconStroke, 3)

local mobileAimToggleOn = false
local lockedTargetPlayer = nil

local MobileAimBtn = Instance.new("TextButton")
MobileAimBtn.Name = "MobileAimButton"
MobileAimBtn.Size = UDim2.new(0, 76, 0, 34)
MobileAimBtn.Position = UDim2.new(0.75, 0, 0.56, 0)
MobileAimBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
MobileAimBtn.BackgroundTransparency = 0.2
MobileAimBtn.BorderSizePixel = 0
MobileAimBtn.Font = Enum.Font.GothamBold
MobileAimBtn.TextSize = 11
MobileAimBtn.TextColor3 = c_text
MobileAimBtn.Text = "AIM: OFF"
MobileAimBtn.AutoButtonColor = false
MobileAimBtn.Visible = false
MobileAimBtn.ZIndex = 15
MobileAimBtn.Parent = ScreenGui
Instance.new("UICorner", MobileAimBtn).CornerRadius = UDim.new(0, 8)

local MobileAimStroke = Instance.new("UIStroke", MobileAimBtn)
MobileAimStroke.Thickness = 2
MobileAimStroke.Color = c_lpurple

local function syncMobileAimBtn()
    MobileAimBtn.Visible = GAME_MODE == "ARSENAL" and cfg.aimbotEnabled and (cfg.aimbotMode == "MobileToggle")
    MobileAimBtn.Text = mobileAimToggleOn and "AIM: ON" or "AIM: OFF"
    MobileAimBtn.TextColor3 = mobileAimToggleOn and c_lblue or c_text
    MobileAimStroke.Color = mobileAimToggleOn and c_lblue or c_lpurple
    if not mobileAimToggleOn and cfg.aimbotMode == "MobileToggle" then
        lockedTargetPlayer = nil
    end
end

setupDraggable(MobileAimBtn, MobileAimBtn, function()
    mobileAimToggleOn = not mobileAimToggleOn
    syncMobileAimBtn()
end)

local OPEN_SIZE = UDim2.new(0, 292, 0, 332)
local MIN_SIZE = UDim2.new(0, 292, 0, 40)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "SACREDMain"
MainFrame.Size = OPEN_SIZE
MainFrame.Position = UDim2.new(0.5, -146, 0.5, -166)
MainFrame.BackgroundColor3 = c_bg
MainFrame.BackgroundTransparency = 0.08
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Visible = false
MainFrame.ZIndex = 10
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 13)

local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Thickness = 2
MainStroke.Transparency = 0.05
spinStroke(MainStroke, 4)

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = c_tab
Header.BackgroundTransparency = 0.04
Header.BorderSizePixel = 0
Header.ZIndex = 11
Header.Parent = MainFrame
local HeaderGradient = Instance.new("UIGradient")
HeaderGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 17, 65)),
    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(22, 12, 42)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 16, 78))
})
HeaderGradient.Rotation = 0
HeaderGradient.Parent = Header

local Title = Instance.new("TextLabel")
Title.Text = (GAME_MODE == "THROW_EGG" and "SACRED  //  THROW EGG INTO SPACE" or "SACRED ROBLOX  //  " .. SCRIPT_VERSION)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 11
Title.Position = UDim2.new(0, 39, 0, 0)
Title.Size = UDim2.new(1, -103, 1, 0)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.BackgroundTransparency = 1
Title.TextColor3 = c_lblue
Title.ZIndex = 12
Title.Parent = Header

local HeaderLogo = Instance.new("ImageLabel")
HeaderLogo.Name = "SacredHeaderLogo"
HeaderLogo.Size = UDim2.new(0, 24, 0, 24)
HeaderLogo.Position = UDim2.new(0, 8, 0, 8)
HeaderLogo.BackgroundTransparency = 1
HeaderLogo.Image = logoAsset or ""
HeaderLogo.ImageTransparency = logoAsset and 0 or 1
HeaderLogo.ScaleType = Enum.ScaleType.Fit
HeaderLogo.ZIndex = 13
HeaderLogo.Parent = Header

local HeaderFallback = Instance.new("TextLabel")
HeaderFallback.Size = UDim2.fromScale(1, 1)
HeaderFallback.BackgroundTransparency = 1
HeaderFallback.Text = "S"
HeaderFallback.Font = Enum.Font.GothamBlack
HeaderFallback.TextSize = 15
HeaderFallback.TextColor3 = c_lblue
HeaderFallback.Visible = not logoAsset
HeaderFallback.ZIndex = 14
HeaderFallback.Parent = HeaderLogo

local MinBtn = Instance.new("TextButton")
MinBtn.Text = "−"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.TextColor3 = c_text
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -64, 0, 6)
MinBtn.BackgroundTransparency = 1
MinBtn.ZIndex = 12
MinBtn.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Text = "✕"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.TextColor3 = c_text
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -32, 0, 6)
CloseBtn.BackgroundTransparency = 1
CloseBtn.ZIndex = 12
CloseBtn.Parent = Header

local TabBar = Instance.new("Frame")
TabBar.Name = "SacredTabs"
TabBar.Size = UDim2.new(1, -14, 0, 29)
TabBar.Position = UDim2.new(0, 7, 0, 44)
TabBar.BackgroundTransparency = 1
TabBar.ZIndex = 12
TabBar.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Padding = UDim.new(0, 4)
TabLayout.Parent = TabBar

local PageHolder = Instance.new("Frame")
PageHolder.Name = "PageHolder"
PageHolder.Size = UDim2.new(1, -14, 1, -80)
PageHolder.Position = UDim2.new(0, 7, 0, 76)
PageHolder.BackgroundTransparency = 1
PageHolder.ClipsDescendants = true
PageHolder.ZIndex = 11
PageHolder.Parent = MainFrame

local Pages = {}
local TabButtons = {}
local function createPage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "Page"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = c_lblue
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.ZIndex = 11
    page.Parent = PageHolder
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 5)
    layout.Parent = page
    Pages[name] = page
    return page
end

local VisualPage, AimPage, WeaponPage, PlayerPage, GamePage
local AccountPage = createPage("ACCOUNT")
local tabNames
if GAME_MODE == "THROW_EGG" then
    GamePage = createPage("GAME")
    tabNames = {"GAME", "ACCOUNT"}
else
    VisualPage = createPage("VISUAL")
    AimPage = createPage("AIM")
    WeaponPage = createPage("WEAPON")
    PlayerPage = createPage("PLAYER")
    tabNames = {"VISUAL", "AIM", "WEAPON", "PLAYER", "ACCOUNT"}
end

local function selectTab(name)
    for pageName, page in pairs(Pages) do
        page.Visible = pageName == name
    end
    for tabName, button in pairs(TabButtons) do
        button.BackgroundColor3 = tabName == name and c_purple or Color3.fromRGB(25, 22, 25)
        button.TextColor3 = tabName == name and Color3.fromRGB(255,255,255) or c_text
    end
end

for i, name in ipairs(tabNames) do
    local button = Instance.new("TextButton")
    button.Name = name .. "Tab"
    button.LayoutOrder = i
    button.Size = UDim2.new(1 / #tabNames, -4, 1, 0)
    button.BackgroundColor3 = Color3.fromRGB(25, 22, 25)
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.TextSize = 9
    button.Text = name
    button.TextColor3 = c_text
    button.AutoButtonColor = false
    button.ZIndex = 13
    button.Parent = TabBar
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
    TabButtons[name] = button
    trackConn(button.MouseButton1Click:Connect(function() selectTab(name) end))
end
selectTab(tabNames[1])

setupDraggable(Header, MainFrame, nil)

local isMinimized = false
local function setMinimized(min)
    isMinimized = min
    TweenService:Create(MainFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = min and MIN_SIZE or OPEN_SIZE}):Play()
    MinBtn.Text = min and "+" or "−"
    TabBar.Visible = not min
    PageHolder.Visible = not min
end

trackConn(MinBtn.MouseButton1Click:Connect(function()
    setMinimized(not isMinimized)
end))

setupDraggable(ToggleIcon, ToggleIcon, function()
    local nextVis = not MainFrame.Visible
    MainFrame.Visible = nextVis
    ToggleIcon.Visible = true
    if nextVis then
        if isMinimized then setMinimized(false) end
        local nx, ny = clampToScreen(MainFrame, MainFrame.AbsolutePosition.X, MainFrame.AbsolutePosition.Y)
        MainFrame.Position = UDim2.new(0, nx, 0, ny)
    end
end)

local uiSetters = {}

local function createSectionHeader(parent, text)
    local Lbl = Instance.new("TextLabel")
    Lbl.Size = UDim2.new(1, -6, 0, 18)
    Lbl.BackgroundTransparency = 1
    Lbl.Font = Enum.Font.GothamBold
    Lbl.TextSize = 11
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.TextColor3 = c_lpurple
    Lbl.Text = "  " .. string.upper(text)
    Lbl.ZIndex = 12
    Lbl.Parent = parent
end



local function makeAccountInfoRow(parent, titleText, initialText)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -6, 0, 42)
    row.BackgroundColor3 = c_tab
    row.BackgroundTransparency = 0.08
    row.BorderSizePixel = 0
    row.ZIndex = 12
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 9)
    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.fromOffset(10, 3)
    title.Size = UDim2.new(1, -20, 0, 15)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 9
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = c_lblue
    title.Text = titleText
    title.ZIndex = 13
    title.Parent = row
    local value = Instance.new("TextLabel")
    value.Name = "Value"
    value.BackgroundTransparency = 1
    value.Position = UDim2.fromOffset(10, 18)
    value.Size = UDim2.new(1, -20, 0, 19)
    value.Font = Enum.Font.Gotham
    value.TextSize = 11
    value.TextXAlignment = Enum.TextXAlignment.Left
    value.TextColor3 = c_text
    value.Text = initialText
    value.TextTruncate = Enum.TextTruncate.AtEnd
    value.ZIndex = 13
    value.Parent = row
    return value
end

local function formatKeyExpiry(details)
    if details and details.expiresAt == nil then return "Never expires" end
    local seconds = tonumber(details and details.remainingSeconds)
    if seconds == nil then return "Unavailable — refresh status" end
    if seconds <= 0 then return "EXPIRED" end
    local days = math.floor(seconds / 86400)
    local hours = math.floor((seconds % 86400) / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = seconds % 60
    return string.format("%dd %02dh %02dm %02ds remaining", days, hours, minutes, secs)
end

createSectionHeader(AccountPage, "LICENSE / KEY DETAILS")
local keyStatusValue = makeAccountInfoRow(AccountPage, "STATUS", "Checking...")
local keyExpiryValue = makeAccountInfoRow(AccountPage, "TIME LEFT", formatKeyExpiry(keyDetails))
local keyDateValue = makeAccountInfoRow(AccountPage, "EXPIRES AT (UTC)", tostring(keyDetails.expiresAt or "Never"))
local keyLabelValue = makeAccountInfoRow(AccountPage, "LICENSE", tostring(keyDetails.label or "SACRED ROBLOX"))

local keyRefresh = Instance.new("TextButton")
keyRefresh.Size = UDim2.new(1, -6, 0, 34)
keyRefresh.BackgroundColor3 = c_purple
keyRefresh.BorderSizePixel = 0
keyRefresh.Text = "REFRESH KEY STATUS"
keyRefresh.TextColor3 = Color3.new(1, 1, 1)
keyRefresh.Font = Enum.Font.GothamBold
keyRefresh.TextSize = 11
keyRefresh.ZIndex = 12
keyRefresh.Parent = AccountPage
Instance.new("UICorner", keyRefresh).CornerRadius = UDim.new(0, 8)

local function updateAccountDetails(details)
    keyDetails = details or keyDetails or {}
    keyStatusValue.Text = "ACTIVE"
    keyStatusValue.TextColor3 = Color3.fromRGB(120, 235, 160)
    keyExpiryValue.Text = formatKeyExpiry(keyDetails)
    keyDateValue.Text = tostring(keyDetails.expiresAt or "Never")
    keyLabelValue.Text = tostring(keyDetails.label or "SACRED ROBLOX")
end

local function refreshAccountStatus()
    if not activeKey then
        keyStatusValue.Text = "KEY NOT AVAILABLE"
        keyStatusValue.TextColor3 = Color3.fromRGB(255, 130, 150)
        return
    end
    keyRefresh.Active = false
    keyRefresh.Text = "CHECKING..."
    local valid, result = fetchSacredKeyStatus(activeKey)
    if valid then
        updateAccountDetails(result)
    else
        keyStatusValue.Text = tostring(result)
        keyStatusValue.TextColor3 = Color3.fromRGB(255, 130, 150)
        if result == "Key expired" or result == "Key revoked" or result == "Device limit reached" then
            keyExpiryValue.Text = "No longer valid"
        end
    end
    keyRefresh.Text = "REFRESH KEY STATUS"
    keyRefresh.Active = true
end

trackConn(keyRefresh.Activated:Connect(refreshAccountStatus))
updateAccountDetails(keyDetails)
task.spawn(function()
    while ScreenGui.Parent do
        refreshAccountStatus()
        task.wait(60)
    end
end)


local function createToggle(parent, key, name, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -6, 0, 34)
    Frame.BackgroundColor3 = c_tab
    Frame.BackgroundTransparency = 0.08
    Frame.BorderSizePixel = 0
    Frame.ZIndex = 12
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 9)

    local Label = Instance.new("TextLabel")
    Label.Text = name
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 12
    Label.TextColor3 = c_text
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.Size = UDim2.new(0.72, 0, 1, 0)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.BackgroundTransparency = 1
    Label.ZIndex = 13
    Label.Parent = Frame

    local SwitchBtn = Instance.new("TextButton")
    SwitchBtn.Size = UDim2.new(0, 38, 0, 20)
    SwitchBtn.Position = UDim2.new(1, -46, 0.5, -10)
    SwitchBtn.BackgroundColor3 = cfg[key] and c_purple or Color3.fromRGB(30, 30, 40)
    SwitchBtn.BorderSizePixel = 0
    SwitchBtn.Text = ""
    SwitchBtn.ZIndex = 13
    SwitchBtn.Parent = Frame
    Instance.new("UICorner", SwitchBtn).CornerRadius = UDim.new(1, 0)

    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 16, 0, 16)
    Circle.Position = cfg[key] and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    Circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Circle.BorderSizePixel = 0
    Circle.ZIndex = 14
    Circle.Parent = SwitchBtn
    Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

    local function applyVisual(state, instant)
        local targetPos = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        local targetColor = state and c_purple or Color3.fromRGB(35, 29, 32)
        if instant then
            Circle.Position = targetPos
            SwitchBtn.BackgroundColor3 = targetColor
        else
            TweenService:Create(Circle, TweenInfo.new(0.15), {Position = targetPos}):Play()
            TweenService:Create(SwitchBtn, TweenInfo.new(0.15), {BackgroundColor3 = targetColor}):Play()
        end
    end

    uiSetters[key] = function(val)
        cfg[key] = val
        applyVisual(val, true)
        if callback then callback(val) end
    end

    trackConn(SwitchBtn.MouseButton1Click:Connect(function()
        cfg[key] = not cfg[key]
        applyVisual(cfg[key], false)
        saveConfig()
        if callback then callback(cfg[key]) end
    end))
end

local function createCycleButton(parent, key, name, options, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -6, 0, 34)
    Frame.BackgroundColor3 = c_tab
    Frame.BackgroundTransparency = 0.08
    Frame.BorderSizePixel = 0
    Frame.ZIndex = 12
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 9)

    local Label = Instance.new("TextLabel")
    Label.Text = name
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 12
    Label.TextColor3 = c_text
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.Size = UDim2.new(0.5, 0, 1, 0)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.BackgroundTransparency = 1
    Label.ZIndex = 13
    Label.Parent = Frame

    local idx = 1
    for i, opt in ipairs(options) do
        if opt == cfg[key] then idx = i break end
    end

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 118, 0, 22)
    Btn.Position = UDim2.new(1, -126, 0.5, -11)
    Btn.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
    Btn.BorderSizePixel = 0
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 11
    Btn.TextColor3 = c_lblue
    Btn.Text = tostring(options[idx])
    Btn.ZIndex = 13
    Btn.Parent = Frame
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)

    uiSetters[key] = function(val)
        for i, opt in ipairs(options) do
            if opt == val then idx = i break end
        end
        cfg[key] = options[idx]
        Btn.Text = tostring(options[idx])
        if callback then callback(options[idx]) end
    end

    trackConn(Btn.MouseButton1Click:Connect(function()
        idx = (idx % #options) + 1
        cfg[key] = options[idx]
        Btn.Text = tostring(options[idx])
        saveConfig()
        if callback then callback(options[idx]) end
    end))
end

local function createSlider(parent, key, name, min, max, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -6, 0, 36)
    Frame.BackgroundColor3 = c_tab
    Frame.BackgroundTransparency = 0.08
    Frame.BorderSizePixel = 0
    Frame.ZIndex = 12
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 9)

    local default = math.clamp(cfg[key], min, max)
    local Label = Instance.new("TextLabel")
    Label.Text = name .. ": " .. tostring(default)
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 12
    Label.TextColor3 = c_text
    Label.Position = UDim2.new(0, 10, 0, 1)
    Label.Size = UDim2.new(1, -20, 0, 16)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.BackgroundTransparency = 1
    Label.ZIndex = 13
    Label.Parent = Frame

    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(1, -20, 0, 6)
    slider.Position = UDim2.new(0, 10, 0, 23)
    slider.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    slider.BorderSizePixel = 0
    slider.ZIndex = 13
    slider.Parent = Frame
    Instance.new("UICorner", slider).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    local pct = (default - min) / (max - min)
    fill.Size = UDim2.new(pct, 0, 1, 0)
    fill.BackgroundColor3 = c_blue
    fill.BorderSizePixel = 0
    fill.ZIndex = 14
    fill.Parent = slider
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local function setValue(v)
        v = math.clamp(math.floor(v + 0.5), min, max)
        cfg[key] = v
        local p = (v - min) / (max - min)
        fill.Size = UDim2.new(p, 0, 1, 0)
        Label.Text = name .. ": " .. tostring(v)
        if callback then callback(v) end
    end

    uiSetters[key] = setValue

    local function update(p)
        local absPos = slider.AbsolutePosition.X
        local absSize = slider.AbsoluteSize.X
        if absSize <= 0 then return end
        local newPct = math.clamp((p.X - absPos) / absSize, 0, 1)
        setValue(min + (max - min) * newPct)
    end

    trackConn(slider.InputBegan:Connect(function(input)
        if activeSlider then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        activeSlider = {
            update = update,
            input = input,
            inputType = input.UserInputType
        }
        update(input.Position)
    end))
end

local function createActionButton(parent, name, btnText, callback)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -6, 0, 34)
    Frame.BackgroundColor3 = c_tab
    Frame.BackgroundTransparency = 0.08
    Frame.BorderSizePixel = 0
    Frame.ZIndex = 12
    Frame.Parent = parent
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 9)

    local Label = Instance.new("TextLabel")
    Label.Text = name
    Label.Font = Enum.Font.Gotham
    Label.TextSize = 12
    Label.TextColor3 = c_text
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.Size = UDim2.new(0.55, 0, 1, 0)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.BackgroundTransparency = 1
    Label.ZIndex = 13
    Label.Parent = Frame

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 105, 0, 22)
    Btn.Position = UDim2.new(1, -113, 0.5, -11)
    Btn.BackgroundColor3 = Color3.fromRGB(35, 25, 48)
    Btn.BorderSizePixel = 0
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 11
    Btn.TextColor3 = c_lpurple
    Btn.Text = btnText
    Btn.ZIndex = 13
    Btn.Parent = Frame
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)

    trackConn(Btn.MouseButton1Click:Connect(function()
        if callback then callback() end
    end))
end

