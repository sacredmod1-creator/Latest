local eggRunning = {
    throw = false,
    equip = false,
    train = false,
    upgrade = false,
    trail = false,
    bench = false
}

trackConn(ScreenGui.Destroying:Connect(function()
    for key in pairs(eggRunning) do
        eggRunning[key] = false
    end
end))

if GAME_MODE == "THROW_EGG" then
    createSectionHeader(GamePage, "THROW EGG INTO SPACE")

    local function getAct()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        return remotes and remotes:FindFirstChild("Act")
    end

    local function getEggState()
        local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
        local tossClient = scripts and scripts:FindFirstChild("TossClient")
        local stateModule = tossClient and tossClient:FindFirstChild("State")
        if not stateModule then return nil end
        local ok, state = pcall(require, stateModule)
        return ok and state or nil
    end

    local function startManagedLoop(key, interval, callback)
        if eggRunning[key] then return end
        eggRunning[key] = true
        task.spawn(function()
            while eggRunning[key] do
                local ok, err = pcall(callback)
                if not ok then
                    warn("[SACRED Egg] " .. tostring(err))
                end
                task.wait(interval)
            end
        end)
    end

    createToggle(GamePage, "eggAutoThrow", "Auto Throw", function(enabled)
        eggRunning.throw = false
        if not enabled then return end
        startManagedLoop("throw", 1, function()
            local act = getAct()
            local character = LocalPlayer.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if not act or not root then return end
            act:FireServer("start", root.CFrame * CFrame.Angles(math.pi, -1.4288990497589, -math.pi))
            task.wait(0.1)
            if eggRunning.throw then
                act:FireServer("throw", {t = 99, frame = 1, lucky = true})
            end
        end)
    end)

    createToggle(GamePage, "eggEquipBest", "Equip Best", function(enabled)
        eggRunning.equip = false
        if not enabled then return end
        startManagedLoop("equip", 2, function()
            local act = getAct()
            if act then act:FireServer("equipBest") end
        end)
    end)

    createToggle(GamePage, "eggTrain", "x2 Train", function(enabled)
        eggRunning.train = false
        if not enabled then return end
        startManagedLoop("train", 0.2, function()
            local act = getAct()
            local bubble = LocalPlayer:GetAttribute("CurlBubble")
            if act and type(bubble) == "number" and bubble > 0 then
                act:FireServer("curlBoost", bubble)
            end
        end)
    end)

    local function upgradeEggGame(target)
        local act = getAct()
        if not act then return end

        local state = getEggState()
        local data = state and state.data
        if data then
            local shared = ReplicatedStorage:FindFirstChild("Shared")
            local trailsModule = shared and shared:FindFirstChild("Trails")
            if (not target or target == "trail") and trailsModule then
                local ok, trails = pcall(require, trailsModule)
                if ok and trails and type(trails.nextToBuy) == "function" then
                    local nextTrail = trails.nextToBuy(data)
                    if nextTrail then
                        act:FireServer("trail", {id = nextTrail.id})
                    end
                end
            end

            local configModule = shared and shared:FindFirstChild("Config")
            if configModule then
                local ok, config = pcall(require, configModule)
                if ok and config then
                    if not target or target == "bench" then
                        local tier = config.benchTier(data)
                        local nextBench = config.Benches[tier + 1]
                        if nextBench and (data.Cash or 0) >= nextBench.cost then
                            act:FireServer("upgrade", "Bench")
                        end
                    end
                end
            end
        end
    end

    createToggle(GamePage, "eggUpgradeAll", "Upgrade All", function(enabled)
        eggRunning.upgrade = false
        if not enabled then return end
        startManagedLoop("upgrade", 1, upgradeEggGame)
    end)

    createToggle(GamePage, "eggBuyTrails", "Buy Trails", function(enabled)
        eggRunning.trail = false
        if enabled then startManagedLoop("trail", 2, function() upgradeEggGame("trail") end) end
    end)

    createToggle(GamePage, "eggUpgradeBench", "Upgrade Bench", function(enabled)
        eggRunning.bench = false
        if enabled then startManagedLoop("bench", 2, function() upgradeEggGame("bench") end) end
    end)

    createActionButton(GamePage, "Collect All", "COLLECT ALL", function()
        local ok, err = pcall(function()
            local plotView = LocalPlayer:WaitForChild("PlotView", 10)
            if not plotView then
                showToast("PlotView unavailable")
                return
            end

            local act = getAct()
            if not act then
                showToast("Act remote unavailable")
                return
            end

            act:FireServer("collectAll")
            showToast("Collect request sent")
        end)

        if not ok then
            warn("[SACRED Egg] Collect All failed: " .. tostring(err))
            showToast("Collect failed: " .. tostring(err))
        end
    end)

    createActionButton(GamePage, "Sell All Pets", "SELL ALL", function()
        local act = getAct()
        local character = LocalPlayer.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local map = Workspace:FindFirstChild("Map")
        local hub = map and map:FindFirstChild("Hub")
        local kiosks = hub and hub:FindFirstChild("Kiosks")
        local sell = kiosks and kiosks:FindFirstChild("Sell")
        local zone = sell and sell:FindFirstChild("Zone")
        if not act or not root or not zone then
            showToast("Sell area or remote unavailable")
            return
        end

        local originalCFrame = root.CFrame
        root.CFrame = zone.CFrame
        task.wait(0.2)
        root.CFrame = originalCFrame

        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local menus = playerGui and playerGui:FindFirstChild("TossMenus")
        local sellMenu = menus and menus:FindFirstChild("Sell Pets")
        local body = sellMenu and sellMenu:FindFirstChild("Body")
        local pets = body and body:FindFirstChild("Pets")
        if not pets then
            showToast("Pet list unavailable")
            return
        end

        local ids = {}
        for _, item in ipairs(pets:GetChildren()) do
            local id = item.Name:match("^Pet(%d+)$")
            if id then table.insert(ids, tonumber(id)) end
        end
        act:FireServer("sellMany", {lines = {}, ids = ids})
        showToast("Sell request sent")
    end)

    createActionButton(GamePage, "Upgrade Bench", "RUN ONCE", function()
        local ok, err = pcall(function() upgradeEggGame("bench") end)
        showToast(ok and "Bench upgrade request sent" or ("Upgrade failed: " .. tostring(err)))
    end)
