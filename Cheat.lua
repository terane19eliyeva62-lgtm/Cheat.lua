--[[
    RAINBOW ULTIMATE HUB
    Steal a Brainrot
    Key: k2khk289
]]

--============================
-- AYARLAR
--============================
local CONFIG = {
    Key = "k2khk289",
    Title = "RAINBOW ULTIMATE HUB",
    Version = "v1.0",
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--============================
-- STATE
--============================
local State = {
    flying = false,
    flySpeed = 60,
    radarOn = false,
    radarMinValue = 10000000,
    radarSound = true,
    savedPositions = {},
    lastPosition = nil,
    stealOrigin = nil,
    stealing = false,
    fpsMode = false,
    rainbowSpeed = 1,
    themeHue = 0,
    menuClosed = false,
    scale = 1,
}

--============================
-- UTILITY
--============================
local function safeCall(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then warn("[RUH] " .. tostring(err)) end
    return ok
end

local function rgbFromHue(h, s, v)
    return Color3.fromHSV(h % 1, s or 1, v or 1)
end

local function formatNumber(n)
    if type(n) ~= "number" then return tostring(n) end
    if n >= 1e9 then return string.format("%.2fB", n / 1e9) end
    if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
    if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
    return tostring(math.floor(n))
end

local function parseValue(text)
    if not text then return 0 end
    text = text:upper():gsub("%s", "")
    local num = tonumber(text:match("[%d%.]+")) or 0
    if text:find("B") then return num * 1e9
    elseif text:find("M") then return num * 1e6
    elseif text:find("K") then return num * 1e3 end
    return num
end

--============================
-- GUI
--============================
if CoreGui:FindFirstChild("RainbowUltimateHub") then
    CoreGui:FindFirstChild("RainbowUltimateHub"):Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RainbowUltimateHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = (gethui and gethui()) or CoreGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 480, 0, 560)
Main.Position = UDim2.new(0.5, -240, 0.5, -280)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
Main.BackgroundTransparency = 0.08
Main.BorderSizePixel = 0
Main.Parent = ScreenGui
Main.Active = true
Main.Draggable = true

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 2
MainStroke.Transparency = 0
MainStroke.Parent = Main

-- gradient border (rainbow)
local BorderGradient = Instance.new("UIGradient")
BorderGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 80)),
    ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 160, 0)),
    ColorSequenceKeypoint.new(0.40, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 255, 120)),
    ColorSequenceKeypoint.new(0.80, Color3.fromRGB(0, 140, 255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(180, 80, 255)),
})
BorderGradient.Parent = MainStroke

local function addGradient(obj, seq)
    local g = Instance.new("UIGradient")
    g.Color = seq
    g.Parent = obj
    return g
end

local rainbowSeq = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 100)),
    ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 200, 0)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(50, 255, 120)),
    ColorSequenceKeypoint.new(0.75, Color3.fromRGB(70, 160, 255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(200, 90, 255)),
})

--============================
-- HEADER
--============================
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 46)
Header.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 14)
HeaderCorner.Parent = Header

local HeaderGradient = addGradient(Header, rainbowSeq)
HeaderGradient.Rotation = 8

local Title = Instance.new("TextLabel")
Title.Text = "🌈 " .. CONFIG.Title
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.BackgroundTransparency = 1
Title.Size = UDim2.new(1, -100, 1, 0)
Title.Position = UDim2.new(0, 14, 0, 0)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local TitleStroke = Instance.new("UIStroke")
TitleStroke.Thickness = 1
TitleStroke.Color = Color3.fromRGB(0, 0, 0)
TitleStroke.Transparency = 0.5
TitleStroke.Parent = Title

-- buttons
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -70, 0.5, -15)
MinBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
MinBtn.Text = "–"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 18
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.AutoButtonColor = true
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 8)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -15)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
CloseBtn.Text = "✕"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.AutoButtonColor = true
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

--============================
-- TABS
--============================
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 34)
TabBar.Position = UDim2.new(0, 10, 0, 54)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Main

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 6)
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Parent = TabBar

local TabContent = Instance.new("Frame")
TabContent.Size = UDim2.new(1, -20, 1, -100)
TabContent.Position = UDim2.new(0, 10, 0, 94)
TabContent.BackgroundTransparency = 1
TabContent.Parent = Main
TabContent.ClipsDescendants = true

local Tabs = {}
local TabPanels = {}

local function selectTab(name)
    for n, panel in pairs(TabPanels) do
        panel.Visible = (n == name)
    end
    for n, btn in pairs(Tabs) do
        local active = (n == name)
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = active and Color3.fromRGB(90, 90, 120) or Color3.fromRGB(40, 40, 50)
        }):Play()
    end
end

local function makeTab(name, icon)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 0, 1, 0)
    btn.AutomaticSize = Enum.AutomaticSize.X
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    btn.Text = (icon or "") .. " " .. name
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.TextColor3 = Color3.fromRGB(230, 230, 240)
    btn.Parent = TabBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    local pad = Instance.new("UIPadding", btn)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    Tabs[name] = btn

    local panel = Instance.new("ScrollingFrame")
    panel.Size = UDim2.new(1, 0, 1, 0)
    panel.BackgroundTransparency = 1
    panel.BorderSizePixel = 0
    panel.ScrollBarThickness = 4
    panel.ScrollBarImageColor3 = Color3.fromRGB(120, 120, 160)
    panel.CanvasSize = UDim2.new(0, 0, 0, 0)
    panel.AutomaticCanvasSize = Enum.AutomaticSize.Y
    panel.Visible = false
    panel.Parent = TabContent
    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 8)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = panel
    local pad = Instance.new("UIPadding", panel)
    pad.PaddingTop = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 6)
    TabPanels[name] = panel

    btn.MouseButton1Click:Connect(function() selectTab(name) end)
    return panel
end

local FlyPanel = makeTab("Fly", "✈️")
local TeleportPanel = makeTab("Teleport", "🎯")
local RadarPanel = makeTab("Radar", "📡")
local BrainrotPanel = makeTab("Brainrots", "🧠")
local SettingsPanel = makeTab("Settings", "⚙️")

--============================
-- COMPONENT HELPERS
--============================
local function makeLabel(parent, text, size)
    local l = Instance.new("TextLabel")
    l.Text = text
    l.Font = Enum.Font.Gotham
    l.TextSize = size or 13
    l.TextColor3 = Color3.fromRGB(220, 220, 230)
    l.BackgroundTransparency = 1
    l.Size = UDim2.new(1, 0, 0, 22)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local function makeButton(parent, text, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 36)
    b.BackgroundColor3 = color or Color3.fromRGB(60, 60, 90)
    b.Text = text
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 13
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.AutoButtonColor = true
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    return b
end

local function makeToggle(parent, text, default, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 36)
    row.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Text = text
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 44, 0, 22)
    btn.Position = UDim2.new(1, -54, 0.5, -11)
    btn.BackgroundColor3 = default and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(70, 70, 90)
    btn.Text = default and "ON" or "OFF"
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Parent = row
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 11)

    local value = default
    btn.MouseButton1Click:Connect(function()
        value = not value
        btn.BackgroundColor3 = value and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(70, 70, 90)
        btn.Text = value and "ON" or "OFF"
        if callback then safeCall(callback, value) end
    end)
    return row
end

local function makeSlider(parent, text, min, max, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 56)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Text = text .. ": " .. tostring(default)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -24, 0, 20)
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -24, 0, 12)
    bar.Position = UDim2.new(0, 12, 0, 32)
    bar.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
    bar.Parent = frame
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 6)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(100, 180, 255)
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 6)

    local value = default
    local dragging = false

    local function update(input)
        local pos = (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
        pos = math.clamp(pos, 0, 1)
        value = min + (max - min) * pos
        fill.Size = UDim2.new(pos, 0, 1, 0)
        lbl.Text = text .. ": " .. string.format("%.1f", value)
        if callback then safeCall(callback, value) end
    end

    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(i)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            update(i)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    return frame
end

local function makeTextBox(parent, placeholder, callback)
    local tb = Instance.new("TextBox")
    tb.Size = UDim2.new(1, 0, 0, 34)
    tb.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    tb.PlaceholderText = placeholder
    tb.Text = ""
    tb.Font = Enum.Font.Gotham
    tb.TextSize = 13
    tb.TextColor3 = Color3.fromRGB(255, 255, 255)
    tb.PlaceholderColor3 = Color3.fromRGB(120, 120, 140)
    tb.ClearTextOnFocus = false
    tb.Parent = parent
    Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 8)
    local pad = Instance.new("UIPadding", tb)
    pad.PaddingLeft = UDim.new(0, 10)
    tb.FocusLost:Connect(function(enter)
        if callback then safeCall(callback, tb.Text) end
    end)
    return tb
end

--============================
-- FLY SYSTEM
--============================
local FlyBodyVelocity, FlyBodyGyro
local FlyParts = {}

local function stopFlying()
    State.flying = false
    if FlyBodyVelocity then FlyBodyVelocity:Destroy() FlyBodyVelocity = nil end
    if FlyBodyGyro then FlyBodyGyro:Destroy() FlyBodyGyro = nil end
    for _, p in pairs(FlyParts) do p:Destroy() end
    FlyParts = {}
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.Velocity = Vector3.zero
    end
end

local function startFlying()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    State.flying = true
    local hrp = char.HumanoidRootPart

    FlyBodyVelocity = Instance.new("BodyVelocity")
    FlyBodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    FlyBodyVelocity.Velocity = Vector3.zero
    FlyBodyVelocity.Parent = hrp

    FlyBodyGyro = Instance.new("BodyGyro")
    FlyBodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    FlyBodyGyro.P = 9e4
    FlyBodyGyro.Parent = hrp

    RunService.Heartbeat:Connect(function()
        if not State.flying then return end
        local c = LocalPlayer.Character
        if not c or not c:FindFirstChild("HumanoidRootPart") then stopFlying() return end
        local root = c.HumanoidRootPart

        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then move -= Vector3.new(0, 1, 0) end

        if move.Magnitude > 0 then move = move.Unit end
        FlyBodyVelocity.Velocity = move * State.flySpeed
        FlyBodyGyro.CFrame = Camera.CFrame
    end)
end

local function makeFlyButton(parent, keyCode, dir)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 60, 0, 60)
    b.Position = UDim2.new(0, dir.X, 0.5, dir.Y)
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
    b.BackgroundTransparency = 0.3
    b.Text = keyCode.Name
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
    table.insert(FlyParts, b)

    local held = false
    b.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then held = true end end)
    b.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then held = false end end)

    RunService.Heartbeat:Connect(function()
        if not State.flying or not FlyBodyVelocity then return end
        if held then
            local c = LocalPlayer.Character
            if not c or not c:FindFirstChild("HumanoidRootPart") then return end
            local cam = Camera.CFrame
            local mv = Vector3.zero
            if keyCode == Enum.KeyCode.W then mv = cam.LookVector
            elseif keyCode == Enum.KeyCode.S then mv = -cam.LookVector
            elseif keyCode == Enum.KeyCode.A then mv = -cam.RightVector
            elseif keyCode == Enum.KeyCode.D then mv = cam.RightVector
            elseif keyCode == Enum.KeyCode.Space then mv = Vector3.new(0,1,0)
            elseif keyCode == Enum.KeyCode.LeftControl then mv = Vector3.new(0,-1,0) end
            FlyBodyVelocity.Velocity = mv * State.flySpeed
        end
    end)
end

-- Fly UI
do
    local status = makeLabel(FlyPanel, "Fly: OFF")
    local toggleFlyBtn = makeButton(FlyPanel, "🚀 START / STOP FLY", Color3.fromRGB(70, 130, 200))
    toggleFlyBtn.MouseButton1Click:Connect(function()
        if State.flying then
            stopFlying()
            status.Text = "Fly: OFF"
            toggleFlyBtn.Text = "🚀 START FLY"
        else
            startFlying()
            status.Text = "Fly: ON"
            toggleFlyBtn.Text = "🛑 STOP FLY"
        end
    end)

    makeSlider(FlyPanel, "Fly Speed", 10, 300, 60, function(v)
        State.flySpeed = v
    end)

    local btns = Instance.new("Frame")
    btns.Size = UDim2.new(1, 0, 0, 220)
    btns.BackgroundTransparency = 1
    btns.Parent = FlyPanel
    makeFlyButton(btns, Enum.KeyCode.W, UDim2.new(0, 130, 0, 10))
    makeFlyButton(btns, Enum.KeyCode.A, UDim2.new(0, 60, 0, 80))
    makeFlyButton(btns, Enum.KeyCode.S, UDim2.new(0, 130, 0, 80))
    makeFlyButton(btns, Enum.KeyCode.D, UDim2.new(0, 200, 0, 80))
    makeFlyButton(btns, Enum.KeyCode.Space, UDim2.new(0, 130, 0, 150))
    makeFlyButton(btns, Enum.KeyCode.LeftControl, UDim2.new(0, 200, 0, 150))
end

--============================
-- TELEPORT SYSTEM
--============================
local function teleportTo(pos)
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = CFrame.new(pos)
    end
end

local function getPos()
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        return char.HumanoidRootPart.Position
    end
    return nil
end

-- Teleport UI
do
    makeLabel(TeleportPanel, "📍 Position Management")

    local saveBtn = makeButton(TeleportPanel, "💾 Save Current Position", Color3.fromRGB(70, 130, 90))
    saveBtn.MouseButton1Click:Connect(function()
        local p = getPos()
        if p then
            State.lastPosition = p
            table.insert(State.savedPositions, {name = "Pos " .. (#State.savedPositions + 1), pos = p})
            local list = TeleportPanel:FindFirstChild("SavedList")
            if list then
                local b = makeButton(list, "➡️ " .. State.savedPositions[#State.savedPositions].name, Color3.fromRGB(60, 90, 140))
                local pos = p
                b.MouseButton1Click:Connect(function() teleportTo(pos) end)
            end
        end
    end)

    local backBtn = makeButton(TeleportPanel, "↩️ Back to Last Position", Color3.fromRGB(140, 90, 60))
    backBtn.MouseButton1Click:Connect(function()
        if State.lastPosition then teleportTo(State.lastPosition) end
    end)

    local baseBtn = makeButton(TeleportPanel, "🏠 Teleport to Own Base (Safe)", Color3.fromRGB(90, 60, 140))
    baseBtn.MouseButton1Click:Connect(function()
        -- raycast down to find floor
        local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local origin = root.Position + Vector3.new(0, 200, 0)
            local ray = Ray.new(origin, Vector3.new(0, -1000, 0))
            local hit = workspace:FindPartOnRay(ray, root.Parent)
            if hit then
                teleportTo(hit.Position + Vector3.new(0, 5, 0))
            end
        end
    end)

    makeLabel(TeleportPanel, "🎯 STEAL & RETURN (Delta cheat)")
    local stealBtn = makeButton(TeleportPanel, "🔥 STEAL: Teleport to Point → Return", Color3.fromRGB(200, 60, 140))
    local stealHint = makeLabel(TeleportPanel, "Click button → tap anywhere to teleport → auto-return")
    stealHint.TextSize = 11

    local stealingMode = false
    local stealTargetPos = nil

    local function returnHome()
        if stealTargetPos then
            teleportTo(stealTargetPos)
            stealTargetPos = nil
        end
    end

    stealBtn.MouseButton1Click:Connect(function()
        if stealingMode then
            stealingMode = false
            returnHome()
            stealBtn.Text = "🔥 STEAL: Teleport to Point → Return"
            stealHint.Text = "Returned to origin"
            return
        end
        stealTargetPos = getPos()
        stealingMode = true
        stealBtn.Text = "❌ CANCEL STEAL"
        stealHint.Text = "Tap anywhere on screen to teleport there!"
    end)

    UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if stealingMode and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then return end
            local pos = input.Position
            local ray = Camera:ViewportPointToRay(pos.X, pos.Y)
            local hit = workspace:FindPartOnRay(Ray.new(ray.Origin, ray.Direction * 5000), char)
            if hit then
                char.HumanoidRootPart.CFrame = CFrame.new(hit.Position + Vector3.new(0, 4, 0))
                stealingMode = false
                stealBtn.Text = "🔥 STEAL: Teleport to Point → Return"
                stealHint.Text = "Teleported! Returning in 2s..."
                task.wait(2)
                returnHome()
                stealHint.Text = "Returned to origin"
            end
        end
    end)

    local savedList = Instance.new("Frame")
    savedList.Name = "SavedList"
    savedList.Size = UDim2.new(1, 0, 0, 0)
    savedList.AutomaticSize = Enum.AutomaticSize.Y
    savedList.BackgroundTransparency = 1
    savedList.Parent = TeleportPanel
    local ll = Instance.new("UIListLayout", savedList)
    ll.Padding = UDim.new(0, 6)
end

--============================
-- BRAINROT RADAR
--============================
local BrainrotData = {}
local radarNotificationQueue = {}

local function isLikelyBrainrotName(name)
    return name and #name > 2 and not name:lower():find("humanoid") and not name:lower():find("part")
end

local function scanBrainrots()
    BrainrotData = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") then
            local head = obj:FindFirstChild("Head") or obj:FindFirstChild("HumanoidRootPart")
            local billboard = obj:FindFirstChild("BillboardGui", true)
            local val = 0
            local displayName = obj.Name

            if billboard then
                for _, t in ipairs(billboard:GetDescendants()) do
                    if t:IsA("TextLabel") then
                        local parsed = parseValue(t.Text)
                        if parsed > val then val = parsed end
                    end
                end
            end

            -- also check attributes for value
            local attrVal = obj:GetAttribute("Value") or obj:GetAttribute("Price") or obj:GetAttribute("Worth")
            if type(attrVal) == "number" and attrVal > val then val = attrVal end

            if head and val > 0 then
                table.insert(BrainrotData, {
                    name = displayName,
                    value = val,
                    position = head.Position,
                    model = obj,
                })
            end
        end
    end
    table.sort(BrainrotData, function(a, b) return a.value > b.value end)
end

local function updateBrainrotList()
    local container = BrainrotPanel:FindFirstChild("BrainrotList")
    if not container then return end
    for _, c in ipairs(container:GetChildren()) do
        if c:IsA("Frame") or c:IsA("TextButton") then c:Destroy() end
    end

    scanBrainrots()

    local count = math.min(#BrainrotData, 30)
    for i = 1, count do
        local d = BrainrotData[i]
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 40)
        frame.BackgroundColor3 = d.value >= 1e8 and Color3.fromRGB(70, 40, 90) or Color3.fromRGB(30, 30, 38)
        frame.Parent = container
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Text = d.name
        nameLbl.Font = Enum.Font.GothamBold
        nameLbl.TextSize = 12
        nameLbl.TextColor3 = d.value >= 1e8 and Color3.fromRGB(255, 200, 255) or Color3.fromRGB(230, 230, 240)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Size = UDim2.new(0.65, 0, 1, 0)
        nameLbl.Position = UDim2.new(0, 8, 0, 0)
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.Parent = frame

        local valLbl = Instance.new("TextLabel")
        valLbl.Text = "$" .. formatNumber(d.value)
        valLbl.Font = Enum.Font.GothamBold
        valLbl.TextSize = 12
        valLbl.TextColor3 = Color3.fromRGB(120, 255, 180)
        valLbl.BackgroundTransparency = 1
        valLbl.Size = UDim2.new(0.35, -60, 1, 0)
        valLbl.Position = UDim2.new(0.65, 0, 0, 0)
        valLbl.TextXAlignment = Enum.TextXAlignment.Right
        valLbl.Parent = frame

        local tpBtn = Instance.new("TextButton")
        tpBtn.Text = "TP"
        tpBtn.Font = Enum.Font.GothamBold
        tpBtn.TextSize = 11
        tpBtn.BackgroundColor3 = Color3.fromRGB(80, 120, 200)
        tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        tpBtn.Size = UDim2.new(0, 44, 0, 26)
        tpBtn.Position = UDim2.new(1, -50, 0.5, -13)
        tpBtn.Parent = frame
        Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 6)
        tpBtn.MouseButton1Click:Connect(function()
            teleportTo(d.position + Vector3.new(0, 4, 0))
        end)
    end

    if #BrainrotData == 0 then
        local lbl = Instance.new("TextLabel")
        lbl.Text = "No brainrots found nearby."
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 12
        lbl.TextColor3 = Color3.fromRGB(150, 150, 170)
        lbl.BackgroundTransparency = 1
        lbl.Size = UDim2.new(1, 0, 0, 30)
        lbl.Parent = container
    end
end

-- Radar notification
local NotificationGui
local function showNotification(name, value)
    if not NotificationGui then
        NotificationGui = Instance.new("ScreenGui")
        NotificationGui.Name = "RUH_Notify"
        NotificationGui.ResetOnSpawn = false
        NotificationGui.Parent = (gethui and gethui()) or CoreGui
    end

    local box = Instance.new("Frame")
    box.Size = UDim2.new(0, 300, 0, 80)
    box.Position = UDim2.new(0, 20, 0.5, 0)
    box.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    box.BackgroundTransparency = 0.1
    box.Parent = NotificationGui
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 12)

    local stroke = Instance.new("UIStroke", box)
    stroke.Thickness = 2
    local grad = addGradient(stroke, rainbowSeq)
    table.insert(FlyParts, grad) -- not really but harmless

    local lbl = Instance.new("TextLabel")
    lbl.Text = "🧠 " .. name .. "\n$" .. formatNumber(value)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 14
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -20, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.TextWrapped = true
    lbl.Parent = box

    if State.radarSound then
        local s = Instance.new("Sound")
        s.SoundId = "rbxassetid://9112854440"
        s.Volume = 0.7
        s.Parent = SoundService
        s:Play()
        game:GetService("Debris"):AddItem(s, 2)
    end

    TweenService:Create(box, TweenInfo.new(0.4), {
        Position = UDim2.new(0, 20, 0.3, 0)
    }):Play()

    task.delay(3, function()
        TweenService:Create(box, TweenInfo.new(0.4), {
            Position = UDim2.new(0, -320, 0.3, 0),
            BackgroundTransparency = 1,
        }):Play()
        task.wait(0.5)
        box:Destroy()
    end)
end

-- Radar UI
do
    makeToggle(RadarPanel, "Enable Radar (auto-scan)", false, function(on)
        State.radarOn = on
    end)

    makeSlider(RadarPanel, "Min Value (M)", 1, 100, 10, function(v)
        State.radarMinValue = v * 1e6
    end)

    makeToggle(RadarPanel, "Notification Sound", true, function(on)
        State.radarSound = on
    end)

    local scanBtn = makeButton(RadarPanel, "🔍 Scan Now", Color3.fromRGB(90, 130, 90))
    scanBtn.MouseButton1Click:Connect(updateBrainrotList)

    task.spawn(function()
        local seen = {}
        while true do
            task.wait(3)
            if State.radarOn then
                local clone = {}
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("Model") then
                        local head = obj:FindFirstChild("Head") or obj:FindFirstChild("HumanoidRootPart")
                        local billboard = obj:FindFirstChild("BillboardGui", true)
                        local val = 0
                        if billboard then
                            for _, t in ipairs(billboard:GetDescendants()) do
                                if t:IsA("TextLabel") then
                                    local p = parseValue(t.Text)
                                    if p > val then val = p end
                                end
                            end
                        end
                        if val >= State.radarMinValue and head then
                            local id = obj
                            if not seen[id] then
                                seen[id] = true
                                showNotification(obj.Name, val)
                            end
                        end
                    end
                end
            end
        end
    end)
end

-- Brainrot Panel
do
    makeLabel(BrainrotPanel, "🧠 Brainrot List (click TP to teleport)")
    local scanBtn2 = makeButton(BrainrotPanel, "🔄 Refresh List", Color3.fromRGB(90, 130, 90))
    scanBtn2.MouseButton1Click:Connect(updateBrainrotList)

    local list = Instance.new("Frame")
    list.Name = "BrainrotList"
    list.Size = UDim2.new(1, 0, 0, 0)
    list.AutomaticSize = Enum.AutomaticSize.Y
    list.BackgroundTransparency = 1
    list.Parent = BrainrotPanel
    local ll = Instance.new("UIListLayout", list)
    ll.Padding = UDim.new(0, 6)

    updateBrainrotList()
end

--============================
-- SETTINGS
--============================
do
    makeLabel(SettingsPanel, "⚙️ Settings")

    makeToggle(SettingsPanel, "Performance Mode (reduce effects)", false, function(on)
        State.fpsMode = on
        Main.BackgroundTransparency = on and 0.25 or 0.08
        MainStroke.Transparency = on and 0.6 or 0
    end)

    makeSlider(SettingsPanel, "Menu Scale", 0.7, 1.5, 1, function(v)
        State.scale = v
        Main.Size = UDim2.new(0, 480 * v, 0, 560 * v)
    end)

    makeSlider(SettingsPanel, "Rainbow Speed", 0.1, 3, 1, function(v)
        State.rainbowSpeed = v
    end)

    local resetBtn = makeButton(SettingsPanel, "↺ Reset Menu Position", Color3.fromRGB(120, 90, 90))
    resetBtn.MouseButton1Click:Connect(function()
        Main.Position = UDim2.new(0.5, -240 * State.scale, 0.5, -280 * State.scale)
    end)
end

--============================
-- KEY SYSTEM
--============================
local function openKeyPrompt()
    local KeyGui = Instance.new("ScreenGui")
    KeyGui.Name = "RUH_KeyPrompt"
    KeyGui.ResetOnSpawn = false
    KeyGui.Parent = (gethui and gethui()) or CoreGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 320, 0, 160)
    frame.Position = UDim2.new(0.5, -160, 0.5, -80)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
    frame.Parent = KeyGui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
    local st = Instance.new("UIStroke", frame)
    st.Thickness = 2
    local gr = addGradient(st, rainbowSeq)

    local tl = Instance.new("TextLabel")
    tl.Text = "🔐 Enter Key"
    tl.Font = Enum.Font.GothamBold
    tl.TextSize = 16
    tl.TextColor3 = Color3.fromRGB(255, 255, 255)
    tl.BackgroundTransparency = 1
    tl.Size = UDim2.new(1, 0, 0, 30)
    tl.Position = UDim2.new(0, 0, 0, 10)
    tl.Parent = frame

    local tb = Instance.new("TextBox")
    tb.Size = UDim2.new(1, -40, 0, 38)
    tb.Position = UDim2.new(0, 20, 0, 55)
    tb.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    tb.PlaceholderText = "k2khk289"
    tb.Text = ""
    tb.Font = Enum.Font.Gotham
    tb.TextSize = 14
    tb.TextColor3 = Color3.fromRGB(255, 255, 255)
    tb.Parent = frame
    Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 8)

    local ok = Instance.new("TextButton")
    ok.Size = UDim2.new(1, -40, 0, 36)
    ok.Position = UDim2.new(0, 20, 0, 105)
    ok.BackgroundColor3 = Color3.fromRGB(90, 140, 220)
    ok.Text = "UNLOCK"
    ok.Font = Enum.Font.GothamBold
    ok.TextSize = 13
    ok.TextColor3 = Color3.fromRGB(255, 255, 255)
    ok.Parent = frame
    Instance.new("UICorner", ok).CornerRadius = UDim.new(0, 8)

    ok.MouseButton1Click:Connect(function()
        if tb.Text == CONFIG.Key then
            KeyGui:Destroy()
            Main.Visible = true
        else
            tb.Text = ""
            tb.PlaceholderText = "Wrong key!"
        end
    end)
end

Main.Visible = false
openKeyPrompt()

--============================
-- HEADER BUTTONS
--============================
local minimized = false
local origSize = Main.Size
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        Main.Size = UDim2.new(0, 480 * State.scale, 0, 46)
        TabBar.Visible = false
        TabContent.Visible = false
        MinBtn.Text = "+"
    else
        Main.Size = origSize
        TabBar.Visible = true
        TabContent.Visible = true
        MinBtn.Text = "–"
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

--============================
-- HUD: FPS / PING
--============================
do
    local hud = Instance.new("TextLabel")
    hud.Name = "HUD"
    hud.Size = UDim2.new(0, 180, 0, 26)
    hud.Position = UDim2.new(0, 10, 0, 10)
    hud.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    hud.BackgroundTransparency = 0.35
    hud.Text = "FPS: --  |  Ping: --"
    hud.Font = Enum.Font.GothamBold
    hud.TextSize = 12
    hud.TextColor3 = Color3.fromRGB(255, 255, 255)
    hud.Parent = ScreenGui
    Instance.new("UICorner", hud).CornerRadius = UDim.new(0, 8)

    task.spawn(function()
        local frames, last = 0, tick()
        RunService.RenderStepped:Connect(function()
            frames = frames + 1
            local now = tick()
            if now - last >= 1 then
                local fps = frames / (now - last)
                local ping = 0
                pcall(function()
                    ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
                end)
                hud.Text = string.format("FPS: %d  |  Ping: %d ms", math.floor(fps), ping)
                frames = 0
                last = now
            end
        end)
    end)
end

--============================
-- RGB LOOP
--============================
do
    local hue = 0
    RunService.RenderStepped:Connect(function(dt)
        if State.fpsMode then return end
        hue = (hue + dt * 0.2 * State.rainbowSpeed) % 1
        if BorderGradient then BorderGradient.Rotation = (BorderGradient.Rotation + dt * 20 * State.rainbowSpeed) % 360 end
    end)
end

--============================
-- START
--============================
selectTab("Fly")
print("[RAINBOW ULTIMATE HUB] Loaded. Key = " .. CONFIG.Key)
