local function shutdown()
    eggRunning.throw = false
    eggRunning.equip = false
    eggRunning.train = false
    eggRunning.upgrade = false
    cfg.hitboxEnabled = false
    cfg.speedEnabled = false
    cfg.jumpEnabled = false
    cfg.infJumpEnabled = false
    cfg.noRecoilEnabled = false
    cfg.noSpreadEnabled = false
    cfg.rapidFireEnabled = false
    cfg.triggerbotEnabled = false
    mobileAimToggleOn = false
    lockedTargetPlayer = nil
    activeSlider = nil
    activeDragState = nil
    pcall(syncMobileAimBtn)
    pcall(resetHitbox)
    pcall(restoreMovement)
    pcall(applyWeaponMods)
    for p in pairs(espCache) do removeESP(p) end
    for _, tw in ipairs(activeTweens) do pcall(function() tw:Cancel() end) end
    for _, conn in ipairs(connections) do pcall(function() conn:Disconnect() end) end
    pcall(function() RunService:UnbindFromRenderStep("SACREDAim") end)
    pcall(function() esp3DFolder:Destroy() end)
    pcall(function() ScreenGui:Destroy() end)
    pcall(function() OverlayGui:Destroy() end)
    if genv.SACRED_CLEANUP == shutdown then
        genv.SACRED_CLEANUP = nil
    end
end

-- Registered so the NEXT execution can fully stop this instance (see FIX #1).
genv.SACRED_CLEANUP = shutdown

trackConn(CloseBtn.MouseButton1Click:Connect(shutdown))
