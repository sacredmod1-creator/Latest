local function selectGameMode()
    local old = gui_parent:FindFirstChild("SACRED_ModeSelector")
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "SACRED_ModeSelector"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1000000
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = gui_parent

    local dim = Instance.new("Frame")
    dim.Name = "Backdrop"
    dim.Size = UDim2.fromScale(1, 1)
    dim.BackgroundColor3 = Color3.fromRGB(4, 3, 10)
    dim.BackgroundTransparency = 1
    dim.BorderSizePixel = 0
    dim.Parent = gui
    TweenService:Create(dim, TweenInfo.new(0.22), {BackgroundTransparency = 0.28}):Play()

    local frame = Instance.new("Frame")
    frame.Name = "SelectorCard"
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Size = UDim2.fromOffset(370, 292)
    frame.Position = UDim2.fromScale(0.5, 0.53)
    frame.BackgroundColor3 = Color3.fromRGB(12, 9, 24)
    frame.BorderSizePixel = 0
    frame.Parent = dim
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 18)

    local frameGradient = Instance.new("UIGradient")
    frameGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(23, 14, 43)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(11, 9, 23)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(19, 11, 35))
    })
    frameGradient.Rotation = 35
    frameGradient.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(145, 76, 235)
    stroke.Thickness = 1.4
    stroke.Transparency = 0.12
    stroke.Parent = frame

    local scale = Instance.new("UIScale")
    scale.Scale = 0.94
    scale.Parent = frame
    TweenService:Create(scale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
    TweenService:Create(frame, TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.fromScale(0.5, 0.5)}):Play()

    local topLine = Instance.new("Frame")
    topLine.Size = UDim2.new(1, -42, 0, 2)
    topLine.Position = UDim2.fromOffset(21, 58)
    topLine.BackgroundColor3 = Color3.fromRGB(160, 90, 255)
    topLine.BorderSizePixel = 0
    topLine.Parent = frame
    Instance.new("UICorner", topLine).CornerRadius = UDim.new(1, 0)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -70, 0, 28)
    title.Position = UDim2.fromOffset(22, 17)
    title.BackgroundTransparency = 1
    title.Text = "S A C R E D"
    title.TextColor3 = Color3.fromRGB(246, 235, 255)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 19
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local subtitle = Instance.new("TextLabel")
    subtitle.Size = UDim2.new(1, -44, 0, 18)
    subtitle.Position = UDim2.fromOffset(22, 39)
    subtitle.BackgroundTransparency = 1
    if SACRED_DETECTED_ROUTE then
        subtitle.Text = "DETECTED: " .. tostring(SACRED_DETECTED_ROUTE.name) .. "  /  " .. tostring(SACRED_DETECTED_ROUTE.source)
    else
        subtitle.Text = "NO REGISTERED ROUTE  •  SELECT YOUR PROFILE"
    end
    subtitle.TextColor3 = Color3.fromRGB(166, 145, 190)
    subtitle.Font = Enum.Font.GothamMedium
    subtitle.TextSize = 9
    subtitle.TextXAlignment = Enum.TextXAlignment.Left
    subtitle.Parent = frame

    local close = Instance.new("TextButton")
    close.Name = "Close"
    close.Size = UDim2.fromOffset(26, 26)
    close.Position = UDim2.new(1, -39, 0, 16)
    close.BackgroundColor3 = Color3.fromRGB(35, 23, 53)
    close.BorderSizePixel = 0
    close.Text = "×"
    close.TextColor3 = Color3.fromRGB(220, 205, 235)
    close.Font = Enum.Font.GothamBold
    close.TextSize = 18
    close.Parent = frame
    Instance.new("UICorner", close).CornerRadius = UDim.new(0, 8)

    local selected = nil
    local function makeChoice(y, mode, heading, description, tag, accent)
        local button = Instance.new("TextButton")
        button.Name = mode .. "Choice"
        button.Size = UDim2.new(1, -42, 0, 76)
        button.Position = UDim2.fromOffset(21, y)
        button.BackgroundColor3 = Color3.fromRGB(27, 19, 43)
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = ""
        button.Parent = frame
        Instance.new("UICorner", button).CornerRadius = UDim.new(0, 12)

        local outline = Instance.new("UIStroke")
        outline.Color = accent
        outline.Thickness = 1
        outline.Transparency = 0.48
        outline.Parent = button

        local rail = Instance.new("Frame")
        rail.Size = UDim2.new(0, 3, 1, -22)
        rail.Position = UDim2.fromOffset(11, 11)
        rail.BackgroundColor3 = accent
        rail.BorderSizePixel = 0
        rail.Parent = button
        Instance.new("UICorner", rail).CornerRadius = UDim.new(1, 0)

        local headingLabel = Instance.new("TextLabel")
        headingLabel.Size = UDim2.new(1, -92, 0, 22)
        headingLabel.Position = UDim2.fromOffset(25, 13)
        headingLabel.BackgroundTransparency = 1
        headingLabel.Text = heading
        headingLabel.TextColor3 = Color3.fromRGB(249, 245, 255)
        headingLabel.Font = Enum.Font.GothamBold
        headingLabel.TextSize = 12
        headingLabel.TextXAlignment = Enum.TextXAlignment.Left
        headingLabel.Parent = button

        local descriptionLabel = Instance.new("TextLabel")
        descriptionLabel.Size = UDim2.new(1, -80, 0, 18)
        descriptionLabel.Position = UDim2.fromOffset(25, 38)
        descriptionLabel.BackgroundTransparency = 1
        descriptionLabel.Text = description
        descriptionLabel.TextColor3 = Color3.fromRGB(174, 160, 193)
        descriptionLabel.Font = Enum.Font.Gotham
        descriptionLabel.TextSize = 9
        descriptionLabel.TextXAlignment = Enum.TextXAlignment.Left
        descriptionLabel.Parent = button

        local tagLabel = Instance.new("TextLabel")
        tagLabel.AnchorPoint = Vector2.new(1, 0.5)
        tagLabel.Size = UDim2.fromOffset(62, 20)
        tagLabel.Position = UDim2.new(1, -13, 0.5, 0)
        tagLabel.BackgroundColor3 = accent
        tagLabel.BackgroundTransparency = 0.82
        tagLabel.BorderSizePixel = 0
        tagLabel.Text = tag
        tagLabel.TextColor3 = Color3.fromRGB(230, 215, 255)
        tagLabel.Font = Enum.Font.GothamBold
        tagLabel.TextSize = 8
        tagLabel.Parent = button
        Instance.new("UICorner", tagLabel).CornerRadius = UDim.new(0, 6)

        button.MouseEnter:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(39, 26, 59)}):Play()
            TweenService:Create(outline, TweenInfo.new(0.12), {Transparency = 0.05, Thickness = 1.5}):Play()
        end)
        button.MouseLeave:Connect(function()
            TweenService:Create(button, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(27, 19, 43)}):Play()
            TweenService:Create(outline, TweenInfo.new(0.12), {Transparency = 0.48, Thickness = 1}):Play()
        end)
        button.Activated:Connect(function()
            if selected then return end
            selected = mode
            button.Text = ""
            TweenService:Create(button, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(51, 31, 76)}):Play()
            task.delay(0.12, function()
                if gui.Parent then gui:Destroy() end
            end)
        end)
    end

    makeChoice(78, "ARSENAL", "ARSENAL  /  UNIVERSAL", "General SACRED profile and tools", "UNIVERSAL", Color3.fromRGB(160, 95, 255))
    makeChoice(164, "THROW_EGG", "THROW EGG INTO SPACE", "Egg progression, pets, trails and upgrades", "GAME MODE", Color3.fromRGB(80, 205, 255))

    local footer = Instance.new("TextLabel")
    footer.Size = UDim2.new(1, -42, 0, 16)
    footer.Position = UDim2.new(0, 21, 1, -24)
    footer.BackgroundTransparency = 1
    footer.Text = "SACRED  •  PROFILE SELECTOR"
    footer.TextColor3 = Color3.fromRGB(112, 99, 132)
    footer.Font = Enum.Font.GothamMedium
    footer.TextSize = 8
    footer.Parent = frame

    close.Activated:Connect(function()
        selected = nil
        gui:Destroy()
    end)

    repeat task.wait() until selected ~= nil or not gui.Parent
    return selected
end

local GAME_MODE = selectGameMode()
if not GAME_MODE then return end
