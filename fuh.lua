--!nocheck
-- Sovereign Hub - Roblox executor cheat for "Sovereign"
-- Executor: Synapse X / Fluxus / KRNL / Solara / Delta / Xeno (any Luau executor; Drawing optional)
-- Usage: paste the whole file into the executor, attach, execute.
-- Panel: drag the title bar. F1 hides/shows. Aimbot: hold RIGHT MOUSE. Fly: WASD, Space up, LeftShift down.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local Player = Players.LocalPlayer
if not Player then return end

local okVU, VirtualUser = pcall(function() return game:GetService("VirtualUser") end)

local CFG = {
    -- aimbot
    aimbot = false,
    fov = 160,
    smoothness = 6,
    -- esp
    esp = false,
    espNames = true,
    -- movement
    speedOn = false,
    speed = 40,
    jumpOn = false,
    jumpPower = 90,
    infJump = false,
    fly = false,
    flySpeed = 90,
    noclip = false,
    -- misc
    fullbright = false,
    antiAfk = true,
    autoCollect = false,
    collectNames = { "coin", "gold", "gem", "chest", "resource", "orb", "shard", "pickup", "cash", "crate" },
}

-- ============================================================
-- RUNTIME
-- ============================================================

local function teleportTo(plr)
    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local tchar = plr.Character
    local troot = tchar and tchar:FindFirstChild("HumanoidRootPart")
    if root and troot then
        root.CFrame = troot.CFrame * CFrame.new(0, 0, 3)
    end
end

local lightingSaved = nil
local function setFullbright(on)
    if on then
        if not lightingSaved then
            lightingSaved = {
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                Brightness = Lighting.Brightness,
                GlobalShadows = Lighting.GlobalShadows,
                ClockTime = Lighting.ClockTime,
                FogEnd = Lighting.FogEnd,
            }
        end
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness = 2
        Lighting.GlobalShadows = false
        Lighting.ClockTime = 14
        Lighting.FogEnd = 1e9
    elseif lightingSaved then
        for k, v in pairs(lightingSaved) do
            Lighting[k] = v
        end
        lightingSaved = nil
    end
end

local flyConn = nil
local function stopFly()
    if flyConn then
        flyConn:Disconnect()
        flyConn = nil
    end
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = false end
end

local function startFly()
    stopFly()
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = true end
    flyConn = RunService.RenderStepped:Connect(function(dt)
        if not CFG.fly then return end
        local c = Player.Character
        local root = c and c:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local h = c:FindFirstChildOfClass("Humanoid")
        if h then h.PlatformStand = true end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move = move - Vector3.new(0, 1, 0) end
        if move.Magnitude > 0 then
            move = move.Unit * CFG.flySpeed * dt
        end
        root.CFrame = root.CFrame + move
        root.AssemblyLinearVelocity = Vector3.zero
    end)
end

local noclipRestore = {}
local function updateNoclip()
    local char = Player.Character
    if not char then return end
    if CFG.noclip then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                noclipRestore[part] = true
                part.CanCollide = false
            end
        end
    elseif next(noclipRestore) then
        for part in pairs(noclipRestore) do
            if part.Parent then
                pcall(function() part.CanCollide = true end)
            end
        end
        table.clear(noclipRestore)
    end
end

local savedSpeed, savedJumpPower, savedUseJumpPower = nil, nil, nil

RunService.Heartbeat:Connect(function()
    local char = Player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            if CFG.speedOn then hum.WalkSpeed = CFG.speed end
            if CFG.jumpOn then
                hum.UseJumpPower = true
                hum.JumpPower = CFG.jumpPower
            end
        end
        updateNoclip()
    end
end)

UserInputService.JumpRequest:Connect(function()
    if not CFG.infJump then return end
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

if okVU and VirtualUser then
    Player.Idled:Connect(function()
        if not CFG.antiAfk then return end
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end)
end

task.spawn(function()
    while true do
        task.wait(0.1)
        if CFG.autoCollect then
            local char = Player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then
                local lookup = {}
                for _, n in ipairs(CFG.collectNames) do
                    lookup[string.lower(n)] = true
                end
                local best, bestDist = nil, math.huge
                for _, desc in ipairs(workspace:GetDescendants()) do
                    if desc:IsA("BasePart") and lookup[string.lower(desc.Name)] then
                        local d = (root.Position - desc.Position).Magnitude
                        if d < bestDist then
                            best, bestDist = desc, d
                        end
                    end
                end
                if best then
                    root.CFrame = CFrame.new(best.Position + Vector3.new(0, 4, 0))
                end
            end
        end
    end
end)

-- ============================================================
-- ESP
-- ============================================================

local espState = {}

local function destroyESP(st)
    if st.highlight then st.highlight:Destroy() end
    if st.billboard then st.billboard:Destroy() end
end

local function createBillboard(head, plr)
    local bb = Instance.new("BillboardGui")
    bb.Name = "SOV_ESP_TAG"
    bb.Adornee = head
    bb.Size = UDim2.fromOffset(240, 36)
    bb.StudsOffset = Vector3.new(0, 2.2, 0)
    bb.AlwaysOnTop = true
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextStrokeTransparency = 0.4
    label.Text = plr.Name
    label.Parent = bb
    bb.Parent = head
    return bb, label
end

RunService.RenderStepped:Connect(function()
    for plr, st in pairs(espState) do
        if not plr.Parent then
            destroyESP(st)
            espState[plr] = nil
        end
    end

    if not CFG.esp then
        for plr, st in pairs(espState) do
            destroyESP(st)
            espState[plr] = nil
        end
        return
    end

    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == Player then continue end
        local target = plr.Character
        if not target then
            local st = espState[plr]
            if st then
                destroyESP(st)
                espState[plr] = nil
            end
            continue
        end

        local head = target:FindFirstChild("Head")
        local st = espState[plr]
        if not st or st.character ~= target then
            if st then destroyESP(st) end
            st = { character = target }
            local hl = Instance.new("Highlight")
            hl.Name = "SOV_ESP"
            hl.Adornee = target
            hl.FillColor = Color3.fromRGB(255, 70, 70)
            hl.FillTransparency = 0.72
            hl.OutlineColor = Color3.fromRGB(255, 170, 170)
            hl.OutlineSize = 2
            pcall(function() hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end)
            hl.Parent = target
            st.highlight = hl
            if head then
                st.billboard, st.label = createBillboard(head, plr)
            end
            espState[plr] = st
        end

        if not st.billboard and head then
            st.billboard, st.label = createBillboard(head, plr)
        end
        if st.label then
            st.label.Visible = CFG.espNames
            if CFG.espNames and head and root then
                local dist = math.floor((root.Position - head.Position).Magnitude)
                st.label.Text = string.format("%s  [%d]", plr.Name, dist)
            end
        end
    end
end)

-- ============================================================
-- AIMBOT + FOV CIRCLE
-- ============================================================

local fovCircle = nil
do
    pcall(function()
        if Drawing then
            local c = Drawing.new("Circle")
            c.Thickness = 1
            c.NumSides = 64
            c.Transparency = 1
            c.Color = Color3.fromRGB(255, 255, 255)
            c.Filled = false
            c.Visible = false
            fovCircle = c
        end
    end)
end

RunService.RenderStepped:Connect(function()
    local cam = workspace.CurrentCamera
    if not cam then return end

    if fovCircle then
        if CFG.aimbot then
            fovCircle.Visible = true
            fovCircle.Radius = CFG.fov
            fovCircle.Position = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
        else
            fovCircle.Visible = false
        end
    end

    if not CFG.aimbot then return end
    if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end

    local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
    local bestPos, bestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == Player then continue end
        local char = plr.Character
        if not char then continue end
        local head = char:FindFirstChild("Head")
        if not head then continue end
        local screen, onScreen = cam:WorldToViewportPoint(head.Position)
        if not onScreen then continue end
        local d = (Vector2.new(screen.X, screen.Y) - center).Magnitude
        if d <= CFG.fov and d < bestDist then
            bestPos, bestDist = head.Position, d
        end
    end

    if bestPos then
        local goal = CFrame.new(cam.CFrame.Position, bestPos)
        local alpha = 1 / math.clamp(CFG.smoothness, 1, 100)
        cam.CFrame = cam.CFrame:Lerp(goal, alpha)
    end
end)

-- ============================================================
-- GUI
-- ============================================================

local COL = {
    bg = Color3.fromRGB(16, 18, 24),
    bar = Color3.fromRGB(22, 25, 34),
    row = Color3.fromRGB(28, 32, 44),
    text = Color3.fromRGB(233, 236, 244),
    muted = Color3.fromRGB(150, 156, 172),
    accent = Color3.fromRGB(88, 101, 242),
    track = Color3.fromRGB(45, 49, 62),
    on = Color3.fromRGB(56, 160, 96),
    off = Color3.fromRGB(48, 52, 66),
}

local function make(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        inst[k] = v
    end
    inst.Parent = parent
    return inst
end

local function corner(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = inst
    return c
end

local function getGuiParent()
    local ok, hui = pcall(function() if gethui then return gethui() end end)
    if ok and hui then return hui end
    local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and cg then return cg end
    return Player:WaitForChild("PlayerGui")
end

pcall(function()
    local old = getGuiParent():FindFirstChild("SovereignHub")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "SovereignHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local parented = pcall(function() gui.Parent = getGuiParent() end)
if not parented then gui.Parent = Player:WaitForChild("PlayerGui") end

local main = make("Frame", {
    Size = UDim2.fromOffset(500, 420),
    Position = UDim2.new(0.5, -250, 0.5, -210),
    BackgroundColor3 = COL.bg,
    BorderSizePixel = 0,
    Active = true,
}, gui)
corner(main, 10)
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(46, 51, 68)
stroke.Thickness = 1
stroke.Parent = main

local titleBar = make("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = COL.bar,
    BorderSizePixel = 0,
    Active = true,
}, main)
corner(titleBar, 10)
make("TextLabel", {
    Size = UDim2.new(1, -80, 1, 0),
    Position = UDim2.new(0, 12, 0, 0),
    BackgroundTransparency = 1,
    Text = "Sovereign Hub  |  F1 hide",
    TextColor3 = COL.text,
    TextSize = 14,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, titleBar)
local closeBtn = make("TextButton", {
    Size = UDim2.fromOffset(24, 24),
    Position = UDim2.new(1, -30, 0.5, -12),
    BackgroundColor3 = Color3.fromRGB(72, 36, 40),
    Text = "x",
    TextColor3 = COL.text,
    TextSize = 14,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
}, titleBar)
corner(closeBtn, 6)
closeBtn.MouseButton1Click:Connect(function()
    gui.Enabled = false
end)

local dragging, dragStart, startPos = false, nil, nil
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local tabBar = make("Frame", {
    Size = UDim2.new(1, -24, 0, 30),
    Position = UDim2.new(0, 12, 0, 42),
    BackgroundTransparency = 1,
}, main)
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)
tabLayout.Parent = tabBar

local content = make("Frame", {
    Size = UDim2.new(1, -24, 1, -90),
    Position = UDim2.new(0, 12, 0, 78),
    BackgroundTransparency = 1,
}, main)

local pages = {}
local tabButtons = {}

local function makePage(name)
    local page = make("ScrollingFrame", {
        Name = name,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Color3.fromRGB(90, 96, 114),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.PaddingBottom = UDim.new(0, 12)
    pad.Parent = page
    return page
end

local function addTab(name)
    local page = makePage(name)
    pages[name] = page
    local btn = make("TextButton", {
        Size = UDim2.fromOffset(86, 28),
        BackgroundColor3 = COL.off,
        Text = name,
        TextColor3 = COL.text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
    }, tabBar)
    corner(btn, 6)
    tabButtons[name] = btn
    btn.MouseButton1Click:Connect(function()
        for n, p in pairs(pages) do
            p.Visible = (n == name)
        end
        for n, b in pairs(tabButtons) do
            b.BackgroundColor3 = (n == name) and COL.accent or COL.off
        end
    end)
    return page
end

local orders = setmetatable({}, { __mode = "k" })
local function stamp(parent, inst)
    orders[parent] = (orders[parent] or 0) + 1
    inst.LayoutOrder = orders[parent]
    return inst
end

local function addSection(parent, text)
    local lbl = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = COL.muted,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
    stamp(parent, lbl)
    return lbl
end

local function addToggle(parent, labelText, key, callback)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
    }, parent)
    stamp(parent, row)
    make("TextLabel", {
        Size = UDim2.new(1, -84, 1, 0),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = COL.text,
        TextSize = 14,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local btn = make("TextButton", {
        Size = UDim2.fromOffset(60, 24),
        Position = UDim2.new(1, -60, 0.5, -12),
        BackgroundColor3 = COL.off,
        Text = "",
        TextColor3 = COL.text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
    }, row)
    corner(btn, 6)
    local function refresh()
        btn.Text = CFG[key] and "ON" or "OFF"
        btn.BackgroundColor3 = CFG[key] and COL.on or COL.off
    end
    refresh()
    btn.MouseButton1Click:Connect(function()
        CFG[key] = not CFG[key]
        refresh()
        if callback then callback(CFG[key]) end
    end)
    return row
end

local function addSlider(parent, labelText, key, min, max, step, callback)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
    }, parent)
    stamp(parent, row)
    make("TextLabel", {
        Size = UDim2.new(0, 110, 1, 0),
        BackgroundTransparency = 1,
        Text = labelText,
        TextColor3 = COL.text,
        TextSize = 14,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    local valueLabel = make("TextLabel", {
        Size = UDim2.new(0, 48, 1, 0),
        Position = UDim2.new(1, -48, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(CFG[key]),
        TextColor3 = COL.muted,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    local track = make("Frame", {
        Size = UDim2.new(1, -174, 0, 8),
        Position = UDim2.new(0, 118, 0.5, -4),
        BackgroundColor3 = COL.track,
        BorderSizePixel = 0,
    }, row)
    corner(track, 4)
    local fill = make("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = COL.accent,
        BorderSizePixel = 0,
    }, track)
    corner(fill, 4)

    local function setValue(raw)
        local v = math.clamp(raw, min, max)
        v = math.floor(v / step + 0.5) * step
        CFG[key] = v
        local alpha = (v - min) / (max - min)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        valueLabel.Text = tostring(v)
        if callback then callback(v) end
    end
    setValue(CFG[key])

    local draggingThis = false
    local function updateFromX(x)
        local alpha = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        setValue(min + (max - min) * alpha)
    end
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingThis = true
            updateFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if draggingThis and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingThis = false
        end
    end)
    return row
end

-- ---- Main ----
local mainPage = addTab("Main")
addSection(mainPage, "MOVEMENT")
addToggle(mainPage, "Speed hack", "speedOn", function(on)
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if on then
        savedSpeed = hum.WalkSpeed
    elseif savedSpeed then
        hum.WalkSpeed = savedSpeed
        savedSpeed = nil
    end
end)
addSlider(mainPage, "Walkspeed", "speed", 16, 300, 1)
addToggle(mainPage, "Jump hack", "jumpOn", function(on)
    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if on then
        savedJumpPower = hum.JumpPower
        savedUseJumpPower = hum.UseJumpPower
    elseif savedJumpPower then
        hum.JumpPower = savedJumpPower
        hum.UseJumpPower = savedUseJumpPower
        savedJumpPower = nil
    end
end)
addSlider(mainPage, "Jump power", "jumpPower", 50, 400, 1)
addToggle(mainPage, "Infinite jump", "infJump")
addSection(mainPage, "FLIGHT")
addToggle(mainPage, "Fly (WASD / Space / Shift)", "fly", function(on)
    if on then startFly() else stopFly() end
end)
addSlider(mainPage, "Fly speed", "flySpeed", 20, 400, 1)
addToggle(mainPage, "Noclip", "noclip")
addSection(mainPage, "MISC")
addToggle(mainPage, "Fullbright", "fullbright", function(on)
    setFullbright(on)
end)
addToggle(mainPage, "Anti-AFK", "antiAfk")
addToggle(mainPage, "Auto-collect pickups", "autoCollect")

-- ---- Aimbot ----
local aimPage = addTab("Aimbot")
addSection(aimPage, "AIMBOT  -  hold RIGHT MOUSE to lock")
addToggle(aimPage, "Aimbot", "aimbot")
addSlider(aimPage, "FOV radius", "fov", 30, 600, 1)
addSlider(aimPage, "Smoothness", "smoothness", 1, 30, 1)

-- ---- ESP ----
local espPage = addTab("ESP")
addSection(espPage, "PLAYER ESP")
addToggle(espPage, "ESP highlight", "esp")
addToggle(espPage, "Name + distance tag", "espNames")

-- ---- Players ----
local playersPage = addTab("Players")
local refreshRow = make("Frame", {
    Size = UDim2.new(1, 0, 0, 30),
    BackgroundTransparency = 1,
}, playersPage)
stamp(playersPage, refreshRow)
local refreshBtn = make("TextButton", {
    Size = UDim2.fromOffset(120, 26),
    Position = UDim2.new(0, 0, 0, 2),
    BackgroundColor3 = COL.off,
    Text = "Refresh list",
    TextColor3 = COL.text,
    TextSize = 13,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
}, refreshRow)
corner(refreshBtn, 6)

local playerButtons = {}
local function refreshPlayers()
    for _, b in ipairs(playerButtons) do
        b:Destroy()
    end
    table.clear(playerButtons)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Player then
            local b = make("TextButton", {
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundColor3 = COL.row,
                Text = string.format("%s  (@%s)  -  teleport", plr.DisplayName, plr.Name),
                TextColor3 = COL.text,
                TextSize = 13,
                Font = Enum.Font.GothamMedium,
                AutoButtonColor = false,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, playersPage)
            corner(b, 6)
            local pad = Instance.new("UIPadding")
            pad.PaddingLeft = UDim.new(0, 10)
            pad.Parent = b
            stamp(playersPage, b)
            b.MouseButton1Click:Connect(function()
                teleportTo(plr)
            end)
            table.insert(playerButtons, b)
        end
    end
end
refreshBtn.MouseButton1Click:Connect(refreshPlayers)
Players.PlayerAdded:Connect(function()
    task.wait(0.15)
    refreshPlayers()
end)
Players.PlayerRemoving:Connect(function()
    task.wait(0.15)
    refreshPlayers()
end)
refreshPlayers()

pages["Main"].Visible = true
tabButtons["Main"].BackgroundColor3 = COL.accent

UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.F1 then
        gui.Enabled = not gui.Enabled
    end
end)

print("[Sovereign Hub] loaded - F1 toggles the panel")
