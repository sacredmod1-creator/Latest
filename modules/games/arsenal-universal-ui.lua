else

createToggle(VisualPage, "espEnabled", "3D ESP (Box + Health)", nil)
createToggle(VisualPage, "espHealthEnabled", "ESP Health Bar", nil)
createToggle(VisualPage, "espWeaponEnabled", "ESP Enemy Weapon", nil)
createToggle(VisualPage, "teamColorESP", "Team Color ESP", nil)
createSlider(VisualPage, "espMaxDist", "ESP Max Distance (m)", 50, 500, nil)
createToggle(VisualPage, "customCrosshair", "Custom Crosshair", nil)
createToggle(VisualPage, "hitmarkerEnabled", "Visual Hitmarker", nil)
createToggle(VisualPage, "killSoundEnabled", "Hit / Kill Sound", nil)

createSectionHeader(AimPage, "Combat & Aim")
createToggle(AimPage, "aimbotEnabled", "Aimbot + FOV", function(v)
    if not v then
        mobileAimToggleOn = false
        lockedTargetPlayer = nil
    end
    syncMobileAimBtn()
    updateFOVCircle()
end)
createCycleButton(AimPage, "aimbotMode", "Aim Mode", {"MobileToggle", "Always", "HoldBind"}, function()
    lockedTargetPlayer = nil
    syncMobileAimBtn()
end)
createCycleButton(AimPage, "aimbotPartMode", "Aim Part", {"Head", "Torso"}, nil)
createToggle(AimPage, "stickyLockEnabled", "Sticky Target Lock", function(v)
    if not v then lockedTargetPlayer = nil end
end)
createToggle(AimPage, "aimbotVisibleOnly", "Aim Visible Only", nil)
createSlider(AimPage, "aimbotSmooth", "Aim Smooth %", 0, 100, nil)
createSlider(AimPage, "aimbotFOV", "Aim FOV", 20, 400, function()
    updateFOVCircle()
end)
createToggle(AimPage, "triggerbotEnabled", "Triggerbot (Auto-Fire)", nil)
createSlider(AimPage, "triggerDelayMs", "Trigger Delay (ms)", 0, 300, nil)
createToggle(AimPage, "hitboxEnabled", "Hitbox Expander", function(v)
    if not v then resetHitbox() end
end)
createSlider(AimPage, "hitboxSize", "Hitbox Size", 1, 10, nil)

createSectionHeader(WeaponPage, "Weapon Mods")
createToggle(WeaponPage, "noRecoilEnabled", "No Recoil", applyWeaponMods)
createToggle(WeaponPage, "noSpreadEnabled", "No Spread", applyWeaponMods)
createToggle(WeaponPage, "rapidFireEnabled", "Rapid Fire", applyWeaponMods)

createSectionHeader(PlayerPage, "Movement & Utility")
-- Movement is applied/restored every Heartbeat by applyMovement(); the callbacks just
-- trigger it immediately so toggling feels instant.
createToggle(PlayerPage, "speedEnabled", "Speedhack Toggle", function()
    applyMovement()
end)
createSlider(PlayerPage, "walkSpeed", "WalkSpeed", 16, 60, nil)
createToggle(PlayerPage, "jumpEnabled", "Jumphack Toggle", function()
    applyMovement()
end)
createSlider(PlayerPage, "jumpPower", "JumpPower", 50, 150, nil)
createToggle(PlayerPage, "infJumpEnabled", "Infinite Jump", nil)
createToggle(PlayerPage, "antiAfkEnabled", "Anti-AFK", nil)

createActionButton(PlayerPage, "Current Server", "Rejoin", function()
    showToast("Rejoining server...")
    pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end)
end)

createActionButton(PlayerPage, "Find New Lobby", "Server Hop", function()
    showToast("Searching new server...")
    task.spawn(function()
        local ok, res = pcall(function()
            return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=50"))
        end)
        if ok and res and res.data then
            for _, srv in ipairs(res.data) do
                if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
                    return
                end
            end
        end
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end)
end)

createActionButton(PlayerPage, "Saved Settings", "Reset Config", function()
    for k, v in pairs(defaultConfig) do
        if uiSetters[k] then
            uiSetters[k](v)
        else
            cfg[k] = v
        end
    end
    lockedTargetPlayer = nil
    mobileAimToggleOn = false
    syncMobileAimBtn()
    resetHitbox()
    restoreMovement()
    applyWeaponMods()
    saveConfig()
    showToast("SACRED config reset")
end)

end

-- FIX #6 ("ghost touch"): make every menu surface sink input. Plain Frames have
-- Active = false, so taps/drags on the menu ALSO went through to the game: they
-- spun the camera, grabbed the thumbstick or fired your weapon.
MainFrame.Active = true
for _, obj in ipairs(MainFrame:GetDescendants()) do
    if obj:IsA("Frame") or obj:IsA("ScrollingFrame") then
        obj.Active = true
    end
end

-- Startup state (speed/jump hacks start OFF, nothing has been changed yet)
applyWeaponMods()
syncMobileAimBtn()
updateFOVCircle()
showToast(GAME_MODE == "THROW_EGG" and "SACRED Egg profile loaded" or ("SACRED " .. SCRIPT_VERSION .. " Loaded"))

