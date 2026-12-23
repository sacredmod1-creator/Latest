local function isEnemy(player)
    if not player or player == LocalPlayer then return false end
    local char = player.Character
    if not char then return false end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end

    local myTeam = LocalPlayer.Team
    local theirTeam = player.Team

    if myTeam == nil or theirTeam == nil then
        return true
    end

    if myTeam == theirTeam then return false end

    if LocalPlayer.TeamColor and player.TeamColor and LocalPlayer.TeamColor == player.TeamColor then
        return false
    end

    return true
end

local function getEnemyColor(player)
    if lockedTargetPlayer == player then
        return c_gold
    end
    if LocalPlayer and LocalPlayer.Team ~= nil and player and player.Team ~= nil and player.TeamColor then
        return player.TeamColor.Color
    end
    return c_lblue
end

local function getEquippedWeaponName(player)
    local char = player.Character
    if char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then return tool.Name end
        local equipped = char:FindFirstChild("EquippedTool")
        if equipped and equipped:IsA("ValueBase") and tostring(equipped.Value) ~= "" then
            return tostring(equipped.Value)
        end
    end
    local status = player:FindFirstChild("Status")
    if status then
        local wep = status:FindFirstChild("Weapon")
        if wep and wep:IsA("ValueBase") and tostring(wep.Value) ~= "" then
            return tostring(wep.Value)
        end
    end
    return ""
end

-- True 3D ESP (BoxHandleAdornment + BillboardGui)
local espCache = {}
do
    local leftover = Workspace:FindFirstChild("SACRED_3D_ESP")
    if leftover then pcall(function() leftover:Destroy() end) end
end
local esp3DFolder = Instance.new("Folder")
esp3DFolder.Name = "SACRED_3D_ESP"
esp3DFolder.Parent = Workspace

local function removeESP(player)
    local d = espCache[player]
    if d then
        if d.Box3D then pcall(function() d.Box3D:Destroy() end) end
        if d.Billboard then pcall(function() d.Billboard:Destroy() end) end
        espCache[player] = nil
    end
end

local function createESP(player)
    local box3D = Instance.new("BoxHandleAdornment")
    box3D.Name = "Box3D_" .. player.Name
    box3D.AlwaysOnTop = true
    box3D.ZIndex = 5
    box3D.Size = Vector3.new(4.2, 5.8, 3.0)
    box3D.Color3 = c_lblue
    box3D.Transparency = 0.65
    box3D.Visible = false
    box3D.Parent = esp3DFolder

    local bb = Instance.new("BillboardGui")
    bb.Name = "Tag3D_" .. player.Name
    bb.AlwaysOnTop = true
    bb.Size = UDim2.new(0, 150, 0, 42)
    bb.StudsOffset = Vector3.new(0, 3.8, 0)
    bb.Enabled = false
    bb.Parent = esp3DFolder

    local nameL = Instance.new("TextLabel")
    nameL.Size = UDim2.new(1, 0, 0, 14)
    nameL.Position = UDim2.new(0, 0, 0, 0)
    nameL.BackgroundTransparency = 1
    nameL.Font = Enum.Font.GothamBold
    nameL.TextSize = 11
    nameL.TextColor3 = c_text
    nameL.TextStrokeTransparency = 0
    nameL.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameL.Text = player.Name
    nameL.Parent = bb

    local hpBarBg = Instance.new("Frame")
    hpBarBg.Size = UDim2.new(0.76, 0, 0, 5)
    hpBarBg.Position = UDim2.new(0.12, 0, 0, 15)
    hpBarBg.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    hpBarBg.BackgroundTransparency = 0.2
    hpBarBg.BorderSizePixel = 0
    hpBarBg.Parent = bb

    local hpBarFill = Instance.new("Frame")
    hpBarFill.Size = UDim2.new(1, 0, 1, 0)
    hpBarFill.BackgroundColor3 = Color3.fromRGB(70, 225, 110)
    hpBarFill.BorderSizePixel = 0
    hpBarFill.Parent = hpBarBg

    local infoL = Instance.new("TextLabel")
    infoL.Size = UDim2.new(1, 0, 0, 13)
    infoL.Position = UDim2.new(0, 0, 0, 22)
    infoL.BackgroundTransparency = 1
    infoL.Font = Enum.Font.Gotham
    infoL.TextSize = 10
    infoL.TextColor3 = c_lblue
    infoL.TextStrokeTransparency = 0
    infoL.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    infoL.Text = "100HP | 0m"
    infoL.Parent = bb

    espCache[player] = {
        Box3D = box3D,
        Billboard = bb,
        NameLabel = nameL,
        HpBarBg = hpBarBg,
        HpBarFill = hpBarFill,
        InfoLabel = infoL
    }
end

local function hidePlayerESP(d)
    if not d then return end
    if d.Box3D then
        d.Box3D.Visible = false
        d.Box3D.Adornee = nil
    end
    if d.Billboard then
        d.Billboard.Enabled = false
        d.Billboard.Adornee = nil
    end
end

local espAccum = 0
local function updateESP3D(dt)
    espAccum = espAccum + dt
    if espAccum < 0.03 then return end
    espAccum = 0

    if not cfg.espEnabled then
        if next(espCache) then
            for p in pairs(espCache) do removeESP(p) end
        end
        return
    end

    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

    for _, p in ipairs(Players:GetPlayers()) do
        if isEnemy(p) then
            local char = p.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local head = char and char:FindFirstChild("Head")

            if hum and root and head then
                if not espCache[p] then
                    createESP(p)
                end
                local d = espCache[p]

                local dist = myRoot and math.floor((myRoot.Position - root.Position).Magnitude) or 0
                if myRoot and dist > cfg.espMaxDist then
                    hidePlayerESP(d)
                else
                    local isLocked = (lockedTargetPlayer == p)
                    local col = (isLocked and c_gold) or (cfg.teamColorESP and getEnemyColor(p) or c_lblue)

                    d.Box3D.Adornee = root
                    d.Box3D.Color3 = col
                    d.Box3D.Transparency = isLocked and 0.45 or 0.68
                    d.Box3D.Visible = true

                    d.Billboard.Adornee = head
                    d.Billboard.Enabled = true

                    d.NameLabel.TextColor3 = isLocked and c_gold or c_text

                    local maxHp = math.max(hum.MaxHealth, 1)
                    local pct = math.clamp(hum.Health / maxHp, 0, 1)
                    local hpNum = math.max(0, math.floor(hum.Health + 0.5))

                    d.HpBarBg.Visible = cfg.espHealthEnabled
                    if cfg.espHealthEnabled then
                        d.HpBarFill.Size = UDim2.new(pct, 0, 1, 0)
                        d.HpBarFill.BackgroundColor3 = Color3.fromRGB(235, 65, 65):Lerp(Color3.fromRGB(70, 225, 110), pct)
                    end

                    local parts = {}
                    if cfg.espHealthEnabled then
                        table.insert(parts, tostring(hpNum) .. "HP")
                    end
                    if myRoot then
                        table.insert(parts, tostring(dist) .. "m")
                    end
                    local wepName = cfg.espWeaponEnabled and getEquippedWeaponName(p) or ""
                    if wepName ~= "" then
                        table.insert(parts, wepName)
                    end

                    d.InfoLabel.Text = table.concat(parts, " | ")
                    d.InfoLabel.TextColor3 = col
                    d.InfoLabel.Visible = (#parts > 0)
                end
            else
                hidePlayerESP(espCache[p])
            end
        elseif espCache[p] then
            removeESP(p)
        end
    end
end

trackConn(RunService.RenderStepped:Connect(updateESP3D))

-- Custom Crosshair + Hitmarker / Kill Sound
local CrosshairHolder = Instance.new("Frame")
CrosshairHolder.Name = "SACREDCrosshair"
CrosshairHolder.Size = UDim2.new(0, 24, 0, 24)
CrosshairHolder.AnchorPoint = Vector2.new(0.5, 0.5)
CrosshairHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
CrosshairHolder.BackgroundTransparency = 1
CrosshairHolder.Visible = false
CrosshairHolder.ZIndex = 8
CrosshairHolder.Parent = OverlayGui

local chDot = Instance.new("Frame", CrosshairHolder)
chDot.Size = UDim2.new(0, 4, 0, 4)
chDot.AnchorPoint = Vector2.new(0.5, 0.5)
chDot.Position = UDim2.new(0.5, 0, 0.5, 0)
chDot.BackgroundColor3 = c_lblue
chDot.BorderSizePixel = 0
Instance.new("UICorner", chDot).CornerRadius = UDim.new(1, 0)

local chH = Instance.new("Frame", CrosshairHolder)
chH.Size = UDim2.new(0, 14, 0, 2)
chH.AnchorPoint = Vector2.new(0.5, 0.5)
chH.Position = UDim2.new(0.5, 0, 0.5, 0)
chH.BackgroundColor3 = c_lblue
chH.BorderSizePixel = 0

local chV = Instance.new("Frame", CrosshairHolder)
chV.Size = UDim2.new(0, 2, 0, 14)
chV.AnchorPoint = Vector2.new(0.5, 0.5)
chV.Position = UDim2.new(0.5, 0, 0.5, 0)
chV.BackgroundColor3 = c_lblue
chV.BorderSizePixel = 0

local HitmarkerFrame = Instance.new("Frame")
HitmarkerFrame.Name = "Hitmarker"
HitmarkerFrame.Size = UDim2.new(0, 22, 0, 22)
HitmarkerFrame.AnchorPoint = Vector2.new(0.5, 0.5)
HitmarkerFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
HitmarkerFrame.BackgroundTransparency = 1
HitmarkerFrame.Visible = false
HitmarkerFrame.ZIndex = 9
HitmarkerFrame.Parent = OverlayGui

local hmLine1 = Instance.new("Frame", HitmarkerFrame)
hmLine1.Size = UDim2.new(0, 18, 0, 2)
hmLine1.AnchorPoint = Vector2.new(0.5, 0.5)
hmLine1.Position = UDim2.new(0.5, 0, 0.5, 0)
hmLine1.Rotation = 45
hmLine1.BorderSizePixel = 0

local hmLine2 = Instance.new("Frame", HitmarkerFrame)
hmLine2.Size = UDim2.new(0, 18, 0, 2)
hmLine2.AnchorPoint = Vector2.new(0.5, 0.5)
hmLine2.Position = UDim2.new(0.5, 0, 0.5, 0)
hmLine2.Rotation = -45
hmLine2.BorderSizePixel = 0

local killSound = Instance.new("Sound")
killSound.Name = "SACREDKillSound"
killSound.SoundId = "rbxassetid://4817809188"
killSound.Volume = 0.7
killSound.Parent = ScreenGui

local function triggerHitVisual(isKill)
    if cfg.hitmarkerEnabled then
        local col = isKill and Color3.fromRGB(255, 65, 65) or Color3.fromRGB(255, 255, 255)
        hmLine1.BackgroundColor3 = col
        hmLine2.BackgroundColor3 = col
        HitmarkerFrame.Visible = true
        task.delay(0.14, function()
            if HitmarkerFrame then HitmarkerFrame.Visible = false end
        end)
    end
    if isKill and cfg.killSoundEnabled then
        pcall(function()
            killSound.TimePosition = 0
            killSound:Play()
        end)
    end
end

local trackedHumanoids = {}
local function hookPlayerHealth(player)
    if player == LocalPlayer then return end
    local function onChar(char)
        local hum = char:WaitForChild("Humanoid", 5)
        if not hum or trackedHumanoids[hum] then return end
        trackedHumanoids[hum] = true
        local lastHp = hum.Health
        trackConn(hum.HealthChanged:Connect(function(newHp)
            if newHp < lastHp and isEnemy(player) then
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local theirRoot = char:FindFirstChild("HumanoidRootPart")
                if myRoot and theirRoot and (myRoot.Position - theirRoot.Position).Magnitude <= 500 then
                    triggerHitVisual(newHp <= 0)
                end
            end
            lastHp = newHp
        end))
    end
    if player.Character then task.spawn(onChar, player.Character) end
    trackConn(player.CharacterAdded:Connect(onChar))
end

for _, p in ipairs(Players:GetPlayers()) do hookPlayerHealth(p) end
trackConn(Players.PlayerAdded:Connect(hookPlayerHealth))

-- Aimbot + FOV
local aimbotBind = Enum.UserInputType.MouseButton2
local isBindHeld = false

local fovCircle = Instance.new("Frame")
fovCircle.Name = "FOVCircle"
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.BackgroundTransparency = 1
fovCircle.BorderSizePixel = 0
fovCircle.Visible = false
fovCircle.ZIndex = 3
fovCircle.Parent = OverlayGui
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)

local fovStroke = Instance.new("UIStroke", fovCircle)
fovStroke.Thickness = 1.5
fovStroke.Color = c_lpurple
fovStroke.Transparency = 0.25

local function updateFOVCircle()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local cx, cy = cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5
    CrosshairHolder.Visible = cfg.customCrosshair
    CrosshairHolder.Position = UDim2.new(0, cx, 0, cy)
    HitmarkerFrame.Position = UDim2.new(0, cx, 0, cy)

    fovCircle.Visible = cfg.aimbotEnabled
    if not cfg.aimbotEnabled then return end
    local diameter = cfg.aimbotFOV * 2
    fovCircle.Size = UDim2.new(0, diameter, 0, diameter)
    fovCircle.Position = UDim2.new(0, cx, 0, cy)
    fovStroke.Color = lockedTargetPlayer and c_gold or c_lpurple
end

local function matchesBind(input)
    if typeof(aimbotBind) == "EnumItem" then
        if aimbotBind.EnumType == Enum.KeyCode then
            return input.KeyCode == aimbotBind
        elseif aimbotBind.EnumType == Enum.UserInputType then
            return input.UserInputType == aimbotBind
        end
    end
    return false
end

trackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if matchesBind(input) then
        isBindHeld = true
    end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
    if matchesBind(input) then
        isBindHeld = false
        if cfg.aimbotMode == "HoldBind" then
            lockedTargetPlayer = nil
        end
    end
end))

local function isAimbotActive()
    if not cfg.aimbotEnabled then return false end
    if cfg.aimbotMode == "Always" then
        return true
    elseif cfg.aimbotMode == "MobileToggle" then
        return mobileAimToggleOn
    else
        return isBindHeld
    end
end

local function getAimPart(char)
    if not char then return nil end
    if cfg.aimbotPartMode == "Head" then
        return char:FindFirstChild("Head") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
    else
        return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
    end
end

local function isPartVisible(cam, targetPart, targetChar)
    if not cfg.aimbotVisibleOnly then return true end
    local origin = cam.CFrame.Position
    local direction = targetPart.Position - origin

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ignoreList = {}
    if LocalPlayer and LocalPlayer.Character then
        table.insert(ignoreList, LocalPlayer.Character)
    end
    if targetChar then
        table.insert(ignoreList, targetChar)
    end
    params.FilterDescendantsInstances = ignoreList

    local result = Workspace:Raycast(origin, direction, params)
    if not result then
        return true
    end
    return result.Instance:IsDescendantOf(targetChar)
end

local function getValidPartForPlayer(cam, player)
    if not isEnemy(player) then return nil end
    local char = player.Character
    local part = getAimPart(char)
    if not part then return nil end
    local sp, on = cam:WorldToViewportPoint(part.Position)
    if not on then return nil end
    local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
    if d <= cfg.aimbotFOV and isPartVisible(cam, part, char) then
        return part, d
    end
    return nil
end

local function getTargetEnemy()
    local cam = Workspace.CurrentCamera
    if not cam then return nil end

    if cfg.stickyLockEnabled and lockedTargetPlayer then
        local stickyPart = getValidPartForPlayer(cam, lockedTargetPlayer)
        if stickyPart then
            return stickyPart
        else
            lockedTargetPlayer = nil
        end
    end

    local closestPart, closestPlayer, shortest = nil, nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        local part, d = getValidPartForPlayer(cam, p)
        if part and d < shortest then
            shortest = d
            closestPart = part
            closestPlayer = p
        end
    end

    lockedTargetPlayer = cfg.stickyLockEnabled and closestPlayer or nil
    return closestPart
end

RunService:BindToRenderStep("SACREDAim", Enum.RenderPriority.Camera.Value + 1, function()
    updateFOVCircle()
    if not isAimbotActive() then
        lockedTargetPlayer = nil
        return
    end
    local target = getTargetEnemy()
    if not target then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local alpha = (1 - (cfg.aimbotSmooth / 100)) * 0.45
    if alpha < 0.02 then alpha = 0.02 end
    cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, target.Position), alpha)
end)

-- Triggerbot
local lastTriggerTime = 0
local isTriggerFiring = false

-- FIX #3: Never fake mouse input on a touch device. VirtualInputManager / mouse1click
-- switches Roblox to Mouse+Keyboard input mode, which hides the thumbstick/jump
-- button (character "won't walk") and produces ghost touches. Use Tool:Activate()
-- first; synthetic mouse is only used on PC.
local function fireOnce()
    local char = LocalPlayer.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
        task.wait(0.03)
        pcall(function() tool:Deactivate() end)
        return
    end

    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        return
    end

    if type(mouse1click) == "function" then
        pcall(mouse1click)
        return
    end
    local okVim, vim = pcall(function() return game:GetService("VirtualInputManager") end)
    if okVim and vim then
        local cam = Workspace.CurrentCamera
        local x = cam and (cam.ViewportSize.X * 0.5) or 0
        local y = cam and (cam.ViewportSize.Y * 0.5) or 0
        pcall(function()
            vim:SendMouseButtonEvent(x, y, 0, true, game, 1)
            task.wait(0.02)
            vim:SendMouseButtonEvent(x, y, 0, false, game, 1)
        end)
    end
end

local function checkTriggerbot()
    if not cfg.triggerbotEnabled or isTriggerFiring then return end
    local now = tick()
    if (now - lastTriggerTime) < (cfg.triggerDelayMs / 1000) then return end

    local cam = Workspace.CurrentCamera
    if not cam then return end

    local origin = cam.CFrame.Position
    local direction = cam.CFrame.LookVector * 600

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    if LocalPlayer and LocalPlayer.Character then
        params.FilterDescendantsInstances = {LocalPlayer.Character}
    end

    local result = Workspace:Raycast(origin, direction, params)
    if not result or not result.Instance then return end

    local hitModel = result.Instance:FindFirstAncestorOfClass("Model")
    if not hitModel then return end

    local hitPlayer = Players:GetPlayerFromCharacter(hitModel)
    if hitPlayer and isEnemy(hitPlayer) then
        lastTriggerTime = now
        isTriggerFiring = true
        task.spawn(function()
            fireOnce()
            isTriggerFiring = false
        end)
    end
end

trackConn(RunService.Heartbeat:Connect(checkTriggerbot))

-- Weapon Mods
local origWeaponStats = {}
local function applyWeaponMods()
    local weaponsFolder = ReplicatedStorage:FindFirstChild("Weapons")
    if not weaponsFolder then return end

    for _, wep in ipairs(weaponsFolder:GetChildren()) do
        if not origWeaponStats[wep] then
            origWeaponStats[wep] = {}
        end
        local saved = origWeaponStats[wep]

        for _, valObj in ipairs(wep:GetDescendants()) do
            if valObj:IsA("NumberValue") or valObj:IsA("IntValue") then
                local n = string.lower(valObj.Name)
                if string.find(n, "recoil") or string.find(n, "kick") then
                    if saved[valObj] == nil then saved[valObj] = valObj.Value end
                    valObj.Value = cfg.noRecoilEnabled and 0 or saved[valObj]
                elseif string.find(n, "spread") then
                    if saved[valObj] == nil then saved[valObj] = valObj.Value end
                    valObj.Value = cfg.noSpreadEnabled and 0 or saved[valObj]
                elseif n == "firerate" or n == "firetime" or n == "cooldown" then
                    if saved[valObj] == nil then saved[valObj] = valObj.Value end
                    valObj.Value = cfg.rapidFireEnabled and math.max(0.02, saved[valObj] * 0.35) or saved[valObj]
                end
            elseif valObj:IsA("BoolValue") then
                local n = string.lower(valObj.Name)
                if n == "auto" and cfg.rapidFireEnabled then
                    if saved[valObj] == nil then saved[valObj] = valObj.Value end
                    valObj.Value = true
                elseif n == "auto" and not cfg.rapidFireEnabled and saved[valObj] ~= nil then
                    valObj.Value = saved[valObj]
                end
            end
        end
    end
end

-- Hitbox Expander
local originalSizes = {}
local originalCollide = {}
local hitboxAccum = 0

local function resetHitbox()
    for part, size in pairs(originalSizes) do
        if part and part.Parent then
            pcall(function()
                part.Size = size
                if originalCollide[part] ~= nil then
                    part.CanCollide = originalCollide[part]
                end
            end)
        end
    end
    originalSizes = {}
    originalCollide = {}
end

local function applyHitbox(dt)
    if not cfg.hitboxEnabled then
        if next(originalSizes) then resetHitbox() end
        return
    end
    hitboxAccum = hitboxAccum + dt
    if hitboxAccum < 0.1 then return end
    hitboxAccum = 0

    for _, p in ipairs(Players:GetPlayers()) do
        if isEnemy(p) then
            local char = p.Character
            if char then
                for _, part in ipairs(char:GetChildren()) do
                    if part:IsA("BasePart") and (part.Name == "Torso" or part.Name == "UpperTorso" or part.Name == "LowerTorso" or part.Name == "Head") then
                        if not originalSizes[part] then
                            originalSizes[part] = part.Size
                            originalCollide[part] = part.CanCollide
                        end
                        local orig = originalSizes[part]
                        part.Size = Vector3.new(orig.X * cfg.hitboxSize, orig.Y * cfg.hitboxSize, orig.Z * cfg.hitboxSize)
                        part.CanCollide = false
                    end
                end
            end
        end
    end
end

trackConn(RunService.Heartbeat:Connect(applyHitbox))

-- FIX #4: Enlarged enemy parts were colliding with YOUR character and blocking it
-- ("ayaw lumakad"). The Humanoid keeps flipping CanCollide back to true, so force it
-- off on Stepped, i.e. right BEFORE every physics step.
trackConn(RunService.Stepped:Connect(function()
    for part in pairs(originalSizes) do
        if part.Parent and part.CanCollide then
            part.CanCollide = false
        end
    end
end))

-- Movement & Anti-AFK (Strictly active ONLY when toggled ON)
-- FIX #5: Defaults used to be captured when the character spawned and restored
-- blindly later. If the game had WalkSpeed/JumpPower at 0 (frozen/lobby/round start)
-- at that moment, switching a hack off "restored" 0 and the character could not move.
-- Now: capture right before we first change a value, restore only what we changed.
local wasSpeedActive = false
local wasJumpActive = false
local savedHumanoidDefaults = setmetatable({}, { __mode = "k" })

local function getHumanoid()
    local char = LocalPlayer.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function getDefaults(hum)
    local d = savedHumanoidDefaults[hum]
    if not d then
        d = {}
        savedHumanoidDefaults[hum] = d
    end
    return d
end

local function restoreSpeed(hum)
    if not wasSpeedActive then return end
    wasSpeedActive = false
    local d = savedHumanoidDefaults[hum]
    if d and d.WalkSpeed ~= nil then
        hum.WalkSpeed = d.WalkSpeed
        d.WalkSpeed = nil
    end
end

local function restoreJump(hum)
    if not wasJumpActive then return end
    wasJumpActive = false
    local d = savedHumanoidDefaults[hum]
    if d and d.UseJumpPower ~= nil then
        hum.UseJumpPower = d.UseJumpPower
        if d.UseJumpPower then
            hum.JumpPower = d.JumpPower
        else
            hum.JumpHeight = d.JumpHeight
        end
        d.UseJumpPower = nil
    end
end

local function restoreMovement()
    local hum = getHumanoid()
    if hum then
        restoreSpeed(hum)
        restoreJump(hum)
    end
    wasSpeedActive = false
    wasJumpActive = false
end

local function applyMovement()
    local hum = getHumanoid()
    if not hum or hum.Health <= 0 then return end

    if cfg.speedEnabled then
        if not wasSpeedActive then
            getDefaults(hum).WalkSpeed = hum.WalkSpeed
            wasSpeedActive = true
        end
        if hum.WalkSpeed ~= cfg.walkSpeed then
            hum.WalkSpeed = cfg.walkSpeed
        end
    else
        restoreSpeed(hum)
    end

    if cfg.jumpEnabled then
        if not wasJumpActive then
            local d = getDefaults(hum)
            d.UseJumpPower = hum.UseJumpPower
            d.JumpPower = hum.JumpPower
            d.JumpHeight = hum.JumpHeight
            wasJumpActive = true
        end
        if not hum.UseJumpPower then hum.UseJumpPower = true end
        if hum.JumpPower ~= cfg.jumpPower then
            hum.JumpPower = cfg.jumpPower
        end
    else
        restoreJump(hum)
    end
end

-- New character = new Humanoid: forget "active" state so defaults are re-captured fresh.
trackConn(LocalPlayer.CharacterAdded:Connect(function()
    wasSpeedActive = false
    wasJumpActive = false
end))

trackConn(RunService.Heartbeat:Connect(applyMovement))

trackConn(UserInputService.JumpRequest:Connect(function()
    if not cfg.infJumpEnabled then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end))

-- Mobile-safe AFK handling: never synthesize mouse/touch input.
-- No synthetic input is sent while handling idle events.
trackConn(LocalPlayer.Idled:Connect(function()
    if cfg.antiAfkEnabled then
        showToast("Idle detected — no synthetic input sent")
    end
end))

trackConn(Players.PlayerRemoving:Connect(function(p)
    if lockedTargetPlayer == p then lockedTargetPlayer = nil end
    removeESP(p)
end))

-- Build Menu Sections
