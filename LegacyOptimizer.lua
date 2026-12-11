-- ============================================
-- FFlag Injector v9 — by @realz29001
-- FULL FIX
-- ============================================

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local Stats             = game:GetService("Stats")
local CoreGui           = game:GetService("CoreGui")
local HttpService       = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

local uiParent = PlayerGui
pcall(function()
    if gethui then uiParent = gethui()
    elseif cloneref then uiParent = cloneref(CoreGui) end
end)

local hasSetFFlag = pcall(function() return setfflag ~= nil end) and setfflag ~= nil
local hasGetFFlag = pcall(function() return getfflag ~= nil end) and getfflag ~= nil

print("[v9] setfflag=" .. tostring(hasSetFFlag) .. " getfflag=" .. tostring(hasGetFFlag))

local viewport = workspace.CurrentCamera.ViewportSize
local scaleFactor = math.clamp(viewport.Y / 900, 0.65, 1.15)

local function makeCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function normalizeValue(v)
    if type(v) == "boolean" then return v and "True" or "False" end
    if type(v) == "number" then
        if v == math.floor(v) then return tostring(math.floor(v)) end
        return tostring(v)
    end
    return tostring(v)
end

-- ============================================
-- DRAG — fix: text con Active=false để không chặn
-- ============================================
local function makeDraggable(frame, handle)
    local dragging = false
    local dragStart, frameStart

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or
           input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = UserInputService:GetMouseLocation()
            frameStart = frame.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and
           input.UserInputType ~= Enum.UserInputType.Touch then return end
        local cur = UserInputService:GetMouseLocation()
        local d = cur - dragStart
        frame.Position = UDim2.new(
            frameStart.X.Scale, frameStart.X.Offset + d.X,
            frameStart.Y.Scale, frameStart.Y.Offset + d.Y
        )
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or
           input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            dragStart = nil
            frameStart = nil
        end
    end)
end

-- ============================================
-- PARSE
-- ============================================
local VALID_PREFIXES = {"FFlag", "FInt", "DFFlag", "DFInt", "FString", "DFString", "FLog"}
local function isValidFFlagKey(k)
    if type(k) ~= "string" or k == "" then return false end
    for _, p in ipairs(VALID_PREFIXES) do
        if k:sub(1, #p) == p and #k > #p then return true end
    end
    return false
end

local function parseInput(input)
    if not input or input == "" then return nil, "Input is empty" end
    local trimmed = input:gsub("^%s+", ""):gsub("%s+$", "")
    if trimmed:sub(1, 1) == "{" then
        local ok, decoded = pcall(function() return HttpService:JSONDecode(trimmed) end)
        if not ok then return nil, "Invalid JSON" end
        if type(decoded) ~= "table" then return nil, "JSON root must be {}" end
        local result = {}
        for k, v in pairs(decoded) do
            if isValidFFlagKey(tostring(k)) then
                result[tostring(k)] = normalizeValue(v)
            end
        end
        if next(result) == nil then return nil, "No valid FFlag keys" end
        return result
    end
    local result = {}
    local badLines = {}
    local lineNum = 0
    for line in input:gmatch("[^\r\n]+") do
        lineNum = lineNum + 1
        local clean = line:gsub("^%s+", ""):gsub("%s+$", ""):gsub(",%s*$", "")
        if clean ~= "" and not clean:match("^%-%-") and not clean:match("^//") then
            local k, v = clean:match('^"?([^":=]+)"?%s*[:=]%s*"?(.-)"?$')
            if k and v and k ~= "" and v ~= "" then
                k = k:gsub("^%s+", ""):gsub("%s+$", ""):gsub('"', "")
                v = v:gsub("^%s+", ""):gsub("%s+$", ""):gsub('"', "")
                if isValidFFlagKey(k) then result[k] = v
                else table.insert(badLines, lineNum) end
            elseif clean ~= "" then
                table.insert(badLines, lineNum)
            end
        end
    end
    if #badLines > 0 then
        return nil, "Invalid line(s): " .. table.concat(badLines, ", ", 1, math.min(#badLines, 5))
    end
    if next(result) == nil then return nil, "No valid FFlag keys" end
    return result
end

local function valuesMatch(a, b)
    if a == b then return true end
    local na, nb = tonumber(a), tonumber(b)
    if na and nb then return math.abs(na - nb) < 0.0001 end
    return tostring(a):lower() == tostring(b):lower()
end

-- ============================================
-- APPLY — dùng task.wait thay Heartbeat
-- ============================================
local function applyFlags(flagsTable)
    if not hasSetFFlag then return 0, 0, 0, {}, {} end
    local keys = {}
    local results = {}
    for k, v in pairs(flagsTable) do
        table.insert(keys, k)
        local setOk = pcall(function() setfflag(k, tostring(v)) end)
        results[k] = { set = setOk, expected = tostring(v), actual = nil }
    end
    task.wait(0.3)

    if not hasGetFFlag then
        return #keys, 0, #keys, results, {}
    end
    local ok, inactive, unknown = 0, 0, 0
    local inactiveList = {}
    for _, k in ipairs(keys) do
        local expected = tostring(flagsTable[k])
        local readOk, actual = pcall(function() return getfflag(k) end)
        results[k].actual = actual
        if not readOk or actual == nil then
            unknown = unknown + 1
        elseif valuesMatch(tostring(actual), expected) then
            ok = ok + 1
        else
            pcall(function() setfflag(k, expected) end)
            task.wait(0.05)
            local readOk2, actual2 = pcall(function() return getfflag(k) end)
            results[k].actual = actual2
            if readOk2 and valuesMatch(tostring(actual2), expected) then
                ok = ok + 1
            else
                inactive = inactive + 1
                table.insert(inactiveList, { k = k, expected = expected, actual = tostring(actual2) })
                print("[v9] INACTIVE " .. k .. " expected=" .. expected .. " actual=" .. tostring(actual2))
            end
        end
    end
    print("[v9] Result ok=" .. ok .. " inactive=" .. inactive .. " unknown=" .. unknown)
    return ok, inactive, unknown, results, inactiveList
end

-- ============================================
-- BUILD MAIN
-- ============================================
local function buildMainGui()
    local mainGui = Instance.new("ScreenGui")
    mainGui.Name = "FFlagInjectorV9_" .. tostring(math.random(100000,999999))
    mainGui.ResetOnSpawn = false
    mainGui.IgnoreGuiInset = true
    mainGui.DisplayOrder = 999999
    mainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() mainGui.Parent = uiParent end)

    local window = Instance.new("Frame")
    window.Size = UDim2.new(0, 480, 0, 480)
    window.Position = UDim2.new(0.5, -240, 0.5, -240)
    window.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    window.BackgroundTransparency = 0.05
    window.BorderSizePixel = 0
    window.Active = true
    window.ZIndex = 1
    window.Parent = mainGui
    makeCorner(window, 10)

    local windowScale = Instance.new("UIScale")
    windowScale.Scale = 0.85 * scaleFactor
    windowScale.Parent = window
    TweenService:Create(windowScale, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Scale = scaleFactor
    }):Play()

    local windowStroke = Instance.new("UIStroke")
    windowStroke.Thickness = 1
    windowStroke.Color = Color3.fromRGB(255, 255, 255)
    windowStroke.Transparency = 0.75
    windowStroke.Parent = window

    -- ===== TITLE BAR =====
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 38)
    titleBar.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    titleBar.BorderSizePixel = 0
    titleBar.Active = true
    titleBar.ZIndex = 10
    titleBar.Parent = window
    makeCorner(titleBar, 10)

    -- Fix góc dưới titlebar vuông
    local titleFix = Instance.new("Frame")
    titleFix.Size = UDim2.new(1, 0, 0, 10)
    titleFix.Position = UDim2.new(0, 0, 1, -10)
    titleFix.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    titleFix.BorderSizePixel = 0
    titleFix.ZIndex = 10
    titleFix.Parent = titleBar

    -- Text con: Active = false để không chặn input drag
    local titleText = Instance.new("TextLabel")
    titleText.Size = UDim2.new(0, 130, 1, 0)
    titleText.Position = UDim2.new(0, 12, 0, 0)
    titleText.BackgroundTransparency = 1
    titleText.Text = "FFlag Injector"
    titleText.Font = Enum.Font.GothamBold
    titleText.TextSize = 14
    titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleText.TextXAlignment = Enum.TextXAlignment.Left
    titleText.Active = false       -- QUAN TRỌNG
    titleText.ZIndex = 11
    titleText.Parent = titleBar

    local betaBadge = Instance.new("Frame")
    betaBadge.Size = UDim2.new(0, 36, 0, 15)
    betaBadge.Position = UDim2.new(0, 142, 0.5, -7.5)
    betaBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    betaBadge.BorderSizePixel = 0
    betaBadge.Active = false       -- QUAN TRỌNG
    betaBadge.ZIndex = 11
    betaBadge.Parent = titleBar
    makeCorner(betaBadge, 999)

    local betaLabel = Instance.new("TextLabel")
    betaLabel.Size = UDim2.new(1, 0, 1, 0)
    betaLabel.BackgroundTransparency = 1
    betaLabel.Text = "BETA"
    betaLabel.Font = Enum.Font.GothamBold
    betaLabel.TextSize = 9
    betaLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
    betaLabel.Active = false       -- QUAN TRỌNG
    betaLabel.ZIndex = 11
    betaLabel.Parent = betaBadge

    local credit = Instance.new("TextLabel")
    credit.Size = UDim2.new(0, 140, 1, 0)
    credit.Position = UDim2.new(0, 184, 0, 0)
    credit.BackgroundTransparency = 1
    credit.Text = "by @realz29001"
    credit.Font = Enum.Font.Gotham
    credit.TextSize = 10
    credit.TextColor3 = Color3.fromRGB(140, 140, 140)
    credit.TextXAlignment = Enum.TextXAlignment.Left
    credit.Active = false          -- QUAN TRỌNG
    credit.ZIndex = 11
    credit.Parent = titleBar

    -- Nút minimize/close: Active = true (cần click)
    local function makeBtn(glyph, pos, color)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, 24, 0, 24)
        btn.Position = pos
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.Active = true
        btn.ZIndex = 100
        btn.Parent = titleBar
        makeCorner(btn, 6)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = glyph
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 13
        lbl.TextColor3 = color
        lbl.Active = false
        lbl.ZIndex = 101
        lbl.Parent = btn
        return btn
    end
    local minimizeBtn = makeBtn("–", UDim2.new(1, -60, 0.5, -12), Color3.fromRGB(230, 230, 230))
    local closeBtn = makeBtn("✕", UDim2.new(1, -32, 0.5, -12), Color3.fromRGB(255, 255, 255))

    makeDraggable(window, titleBar)

    -- ===== TABS =====
    local tabsBar = Instance.new("Frame")
    tabsBar.Size = UDim2.new(1, -24, 0, 32)
    tabsBar.Position = UDim2.new(0, 12, 0, 46)
    tabsBar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    tabsBar.BorderSizePixel = 0
    tabsBar.ZIndex = 20
    tabsBar.Parent = window
    makeCorner(tabsBar, 6)

    local function makeTab(text, xPos, xSize)
        local tab = Instance.new("TextButton")
        tab.Size = UDim2.new(xSize, -4, 1, -4)
        tab.Position = UDim2.new(xPos, 2, 0, 2)
        tab.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        tab.BackgroundTransparency = 1
        tab.BorderSizePixel = 0
        tab.Text = ""
        tab.AutoButtonColor = false
        tab.ZIndex = 21
        tab.Parent = tabsBar
        makeCorner(tab, 4)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.TextColor3 = Color3.fromRGB(150, 150, 150)
        lbl.ZIndex = 22
        lbl.Active = false
        lbl.Parent = tab
        return tab, lbl
    end

    local fflagsTab, fflagsLbl = makeTab("FFLAGS", 0, 0.5)
    local settingsTab, settingsLbl = makeTab("SETTINGS", 0.5, 0.5)

    -- ===== FFLAGS PAGE =====
    local fflagsPage = Instance.new("Frame")
    fflagsPage.Size = UDim2.new(1, -24, 1, -132)
    fflagsPage.Position = UDim2.new(0, 12, 0, 84)
    fflagsPage.BackgroundTransparency = 1
    fflagsPage.Visible = true
    fflagsPage.ZIndex = 5
    fflagsPage.Parent = window

    local inputLabel = Instance.new("TextLabel")
    inputLabel.Size = UDim2.new(1, 0, 0, 14)
    inputLabel.BackgroundTransparency = 1
    inputLabel.Text = "Paste FFLAGS (JSON or key = value)"
    inputLabel.Font = Enum.Font.GothamBold
    inputLabel.TextSize = 9
    inputLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
    inputLabel.TextXAlignment = Enum.TextXAlignment.Left
    inputLabel.ZIndex = 6
    inputLabel.Active = false
    inputLabel.Parent = fflagsPage

    local inputScroll = Instance.new("ScrollingFrame")
    inputScroll.Size = UDim2.new(1, 0, 1, -52)
    inputScroll.Position = UDim2.new(0, 0, 0, 20)
    inputScroll.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    inputScroll.BorderSizePixel = 0
    inputScroll.ScrollBarThickness = 5
    inputScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
    inputScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    inputScroll.ZIndex = 6
    inputScroll.Parent = fflagsPage
    makeCorner(inputScroll, 6)

    local inputBox = Instance.new("TextBox")
    inputBox.Size = UDim2.new(1, -20, 1, -12)
    inputBox.Position = UDim2.new(0, 8, 0, 6)
    inputBox.BackgroundTransparency = 1
    inputBox.Text = ""
    inputBox.PlaceholderText = 'FIntRenderShadowIntensity = 0'
    inputBox.PlaceholderColor3 = Color3.fromRGB(70, 70, 70)
    inputBox.Font = Enum.Font.Code
    inputBox.TextSize = 12
    inputBox.TextColor3 = Color3.fromRGB(220, 220, 220)
    inputBox.TextXAlignment = Enum.TextXAlignment.Left
    inputBox.TextYAlignment = Enum.TextYAlignment.Top
    inputBox.TextWrapped = true
    inputBox.MultiLine = true
    inputBox.ClearTextOnFocus = false
    inputBox.ZIndex = 7
    inputBox.Parent = inputScroll

    local btnRow = Instance.new("Frame")
    btnRow.Size = UDim2.new(1, 0, 0, 28)
    btnRow.Position = UDim2.new(0, 0, 1, -28)
    btnRow.BackgroundTransparency = 1
    btnRow.ZIndex = 6
    btnRow.Parent = fflagsPage

    local function makeActionBtn(text, xPos, xSize, bg, fg)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(xSize, -4, 1, 0)
        btn.Position = UDim2.new(xPos, 2, 0, 0)
        btn.BackgroundColor3 = bg
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.ZIndex = 8
        btn.Parent = btnRow
        makeCorner(btn, 5)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = text
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 11
        lbl.TextColor3 = fg
        lbl.ZIndex = 9
        lbl.Active = false
        lbl.Parent = btn
        return btn
    end

    local clearBtn = makeActionBtn("CLEAR", 0, 0.32, Color3.fromRGB(25, 25, 25), Color3.fromRGB(255, 255, 255))
    local applyBtn = makeActionBtn("APPLY FFLAGS", 0.32, 0.68, Color3.fromRGB(255, 255, 255), Color3.fromRGB(0, 0, 0))

    -- ===== SETTINGS PAGE =====
    local settingsPage = Instance.new("Frame")
    settingsPage.Size = UDim2.new(1, -24, 1, -132)
    settingsPage.Position = UDim2.new(0, 12, 0, 84)
    settingsPage.BackgroundTransparency = 1
    settingsPage.Visible = false
    settingsPage.ZIndex = 5
    settingsPage.Parent = window

    local settingsScroll = Instance.new("ScrollingFrame")
    settingsScroll.Size = UDim2.new(1, 0, 1, 0)
    settingsScroll.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    settingsScroll.BorderSizePixel = 0
    settingsScroll.ScrollBarThickness = 5
    settingsScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
    settingsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    settingsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    settingsScroll.ZIndex = 6
    settingsScroll.Parent = settingsPage
    makeCorner(settingsScroll, 6)

    local settingsList = Instance.new("UIListLayout")
    settingsList.Padding = UDim.new(0, 6)
    settingsList.SortOrder = Enum.SortOrder.LayoutOrder
    settingsList.Parent = settingsScroll

    local settingsPad = Instance.new("UIPadding")
    settingsPad.PaddingTop = UDim.new(0, 8)
    settingsPad.PaddingBottom = UDim.new(0, 8)
    settingsPad.PaddingLeft = UDim.new(0, 10)
    settingsPad.PaddingRight = UDim.new(0, 10)
    settingsPad.Parent = settingsScroll

    local function makeRow(name)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -4, 0, 30)
        row.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        row.BorderSizePixel = 0
        row.ZIndex = 7
        row.Parent = settingsScroll
        makeCorner(row, 5)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.55, 0, 1, 0)
        lbl.Position = UDim2.new(0, 10, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = name
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 11
        lbl.TextColor3 = Color3.fromRGB(220, 220, 220)
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 8
        lbl.Active = false
        lbl.Parent = row
        return row
    end

    local function makeToggle(row, default, onChange)
        local state = default
        local tg = Instance.new("Frame")
        tg.Size = UDim2.new(0, 30, 0, 15)
        tg.Position = UDim2.new(1, -40, 0.5, -7.5)
        tg.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(50, 50, 50)
        tg.BorderSizePixel = 0
        tg.ZIndex = 8
        tg.Parent = row
        makeCorner(tg, 999)
        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 11, 0, 11)
        knob.Position = state and UDim2.new(1, -13, 0.5, -5.5) or UDim2.new(0, 2, 0.5, -5.5)
        knob.BackgroundColor3 = state and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(180, 180, 180)
        knob.BorderSizePixel = 0
        knob.ZIndex = 9
        knob.Parent = tg
        makeCorner(knob, 999)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 1, 0)
        btn.BackgroundTransparency = 1
        btn.Text = ""
        btn.ZIndex = 10
        btn.Parent = tg
        local function setState(v)
            state = v
            TweenService:Create(tg, TweenInfo.new(0.2), {
                BackgroundColor3 = v and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(50, 50, 50)
            }):Play()
            TweenService:Create(knob, TweenInfo.new(0.2), {
                Position = v and UDim2.new(1, -13, 0.5, -5.5) or UDim2.new(0, 2, 0.5, -5.5),
                BackgroundColor3 = v and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(180, 180, 180)
            }):Play()
            if onChange then onChange(v) end
        end
        btn.MouseButton1Click:Connect(function() setState(not state) end)
        return setState
    end

    local function makeInput(row, default, onChange)
        local box = Instance.new("TextBox")
        box.Size = UDim2.new(0, 130, 0, 22)
        box.Position = UDim2.new(1, -140, 0.5, -11)
        box.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        box.BorderSizePixel = 0
        box.Text = tostring(default)
        box.Font = Enum.Font.Code
        box.TextSize = 11
        box.TextColor3 = Color3.fromRGB(255, 255, 255)
        box.ClearTextOnFocus = false
        box.ZIndex = 9
        box.Parent = row
        makeCorner(box, 4)
        box.FocusLost:Connect(function()
            if onChange then onChange(box.Text) end
        end)
        return box
    end

    local msaaValue = "0"
    makeInput(makeRow("Force MSAA samples"), "0", function(v) msaaValue = v end)
    local gfxValue = "1"
    makeInput(makeRow("Force Graphics Quality"), "1", function(v) gfxValue = v end)
    local targetFps = "9999"
    makeInput(makeRow("Target FPS"), "9999", function(v) targetFps = v end)
    local disableShadows = false
    makeToggle(makeRow("Disable Shadows"), false, function(v) disableShadows = v end)
    local disableTextures = false
    makeToggle(makeRow("Disable Textures"), false, function(v) disableTextures = v end)
    local disablePostFX = false
    makeToggle(makeRow("Disable PostFX"), false, function(v) disablePostFX = v end)
    local setStatsVisible
    makeToggle(makeRow("Display FPS and Ping"), false, function(v)
        if setStatsVisible then setStatsVisible(v) end
    end)

    local r8 = Instance.new("Frame")
    r8.Size = UDim2.new(1, -4, 0, 30)
    r8.BackgroundTransparency = 1
    r8.ZIndex = 7
    r8.Parent = settingsScroll

    local applySetBtn = Instance.new("TextButton")
    applySetBtn.Size = UDim2.new(1, 0, 1, 0)
    applySetBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    applySetBtn.BorderSizePixel = 0
    applySetBtn.Text = ""
    applySetBtn.AutoButtonColor = false
    applySetBtn.ZIndex = 9
    applySetBtn.Parent = r8
    makeCorner(applySetBtn, 5)
    local applySetLbl = Instance.new("TextLabel")
    applySetLbl.Size = UDim2.new(1, 0, 1, 0)
    applySetLbl.BackgroundTransparency = 1
    applySetLbl.Text = "APPLY SETTINGS"
    applySetLbl.Font = Enum.Font.GothamBold
    applySetLbl.TextSize = 11
    applySetLbl.TextColor3 = Color3.fromRGB(0, 0, 0)
    applySetLbl.ZIndex = 10
    applySetLbl.Active = false
    applySetLbl.Parent = applySetBtn

    -- ===== TAB SWITCH — chỉ gọi 1 lần, không defer =====
    local currentTab = 0
    local function setTab(idx)
        if idx == currentTab then return end
        currentTab = idx
        if idx == 1 then
            fflagsPage.Visible = true
            settingsPage.Visible = false
            fflagsTab.BackgroundTransparency = 0
            fflagsTab.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            settingsTab.BackgroundTransparency = 1
            fflagsLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            settingsLbl.TextColor3 = Color3.fromRGB(150, 150, 150)
        else
            fflagsPage.Visible = false
            settingsPage.Visible = true
            settingsTab.BackgroundTransparency = 0
            settingsTab.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
            fflagsTab.BackgroundTransparency = 1
            settingsLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            fflagsLbl.TextColor3 = Color3.fromRGB(150, 150, 150)
        end
    end
    fflagsTab.MouseButton1Click:Connect(function() setTab(1) end)
    settingsTab.MouseButton1Click:Connect(function() setTab(2) end)
    setTab(1)

    -- ===== TOAST =====
    local toast = Instance.new("Frame")
    toast.Size = UDim2.new(0, 280, 0, 40)
    toast.Position = UDim2.new(0.5, -140, 1, 10)
    toast.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    toast.BorderSizePixel = 0
    toast.Visible = false
    toast.ZIndex = 200
    toast.Parent = window
    makeCorner(toast, 6)
    local toastStroke = Instance.new("UIStroke")
    toastStroke.Thickness = 1
    toastStroke.Color = Color3.fromRGB(120, 220, 140)
    toastStroke.Transparency = 0.3
    toastStroke.Parent = toast
    local toastLbl = Instance.new("TextLabel")
    toastLbl.Size = UDim2.new(1, -16, 1, 0)
    toastLbl.Position = UDim2.new(0, 8, 0, 0)
    toastLbl.BackgroundTransparency = 1
    toastLbl.Text = ""
    toastLbl.Font = Enum.Font.GothamBold
    toastLbl.TextSize = 10
    toastLbl.TextColor3 = Color3.fromRGB(120, 220, 140)
    toastLbl.TextWrapped = true
    toastLbl.ZIndex = 201
    toastLbl.Active = false
    toastLbl.Parent = toast

    local toastToken = 0
    local function showToast(text, color)
        toastToken = toastToken + 1
        local myToken = toastToken
        toastLbl.Text = text
        toastLbl.TextColor3 = color
        toastStroke.Color = color
        toast.Visible = true
        toast.Position = UDim2.new(0.5, -140, 1, 10)
        TweenService:Create(toast, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = UDim2.new(0.5, -140, 1, -50)
        }):Play()
        task.delay(3.5, function()
            if myToken == toastToken and toast.Visible then
                local tw = TweenService:Create(toast, TweenInfo.new(0.22), {
                    Position = UDim2.new(0.5, -140, 1, 10)
                })
                tw:Play()
                tw.Completed:Wait()
                if myToken == toastToken then toast.Visible = false end
            end
        end)
    end

    -- ===== APPLY FFLAGS =====
    applyBtn.MouseButton1Click:Connect(function()
        if not hasSetFFlag then
            showToast("executor không có setfflag", Color3.fromRGB(255, 90, 90))
            return
        end
        if inputBox.Text == "" then
            showToast("input rỗng", Color3.fromRGB(255, 90, 90))
            return
        end
        local flags, err = parseInput(inputBox.Text)
        if not flags then
            showToast(err or "parse error", Color3.fromRGB(255, 90, 90))
            return
        end
        local count = 0
        for _ in pairs(flags) do count = count + 1 end
        local ok, inactive, unknown, _, inactiveList = applyFlags(flags)
        if inactive > 0 and inactiveList and inactiveList[1] then
            local f = inactiveList[1]
            showToast("INACTIVE " .. f.k .. " set=" .. f.expected .. " got=" .. f.actual, Color3.fromRGB(255, 150, 60))
        elseif ok > 0 and unknown == 0 then
            showToast("fflags applied ✓ " .. ok .. "/" .. count, Color3.fromRGB(120, 220, 140))
        elseif ok > 0 then
            showToast("applied " .. ok .. "/" .. count, Color3.fromRGB(120, 220, 140))
        elseif unknown > 0 then
            showToast("set " .. unknown .. " flags (no verify)", Color3.fromRGB(255, 210, 80))
        end
    end)

    clearBtn.MouseButton1Click:Connect(function()
        inputBox.Text = ""
        showToast("cleared", Color3.fromRGB(180, 180, 180))
    end)

    applySetBtn.MouseButton1Click:Connect(function()
        if not hasSetFFlag then
            showToast("executor không có setfflag", Color3.fromRGB(255, 90, 90))
            return
        end
        local setFlags = {}
        setFlags["FIntDebugForceMSAASamples"] = msaaValue
        setFlags["DFIntDebugFRMQualityLevelOverride"] = gfxValue
        if targetFps and targetFps ~= "" then
            local n = tonumber(targetFps) or 9999
            if n > 9999 then n = 9999 end
            if n < 30 then n = 30 end
            setFlags["DFIntTaskSchedulerTargetFps"] = tostring(n)
        end
        if disableShadows then setFlags["FIntRenderShadowIntensity"] = "0" end
        if disableTextures then setFlags["DFIntTextureQualityOverride"] = "0" end
        if disablePostFX then setFlags["DisablePostFx"] = "True" end
        local ok, inactive = applyFlags(setFlags)
        if inactive > 0 then
            showToast("settings INACTIVE: " .. inactive, Color3.fromRGB(255, 150, 60))
        else
            showToast("settings applied ✓", Color3.fromRGB(120, 220, 140))
        end
    end)

    -- ===== MINIMIZE =====
    local miniIcon = Instance.new("TextButton")
    miniIcon.Size = UDim2.new(0, 44, 0, 44)
    miniIcon.Position = UDim2.new(1, -60, 1, -60)
    miniIcon.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    miniIcon.BackgroundTransparency = 0.1
    miniIcon.BorderSizePixel = 0
    miniIcon.Text = ""
    miniIcon.AutoButtonColor = false
    miniIcon.Visible = false
    miniIcon.Active = true
    miniIcon.Parent = mainGui
    makeCorner(miniIcon, 22)
    local miniStroke = Instance.new("UIStroke")
    miniStroke.Thickness = 1
    miniStroke.Color = Color3.fromRGB(255, 255, 255)
    miniStroke.Transparency = 0.5
    miniStroke.Parent = miniIcon
    local miniLbl = Instance.new("TextLabel")
    miniLbl.Size = UDim2.new(1, 0, 1, 0)
    miniLbl.BackgroundTransparency = 1
    miniLbl.Text = "⚡"
    miniLbl.Font = Enum.Font.Gotham
    miniLbl.TextSize = 20
    miniLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    miniLbl.Active = false
    miniLbl.Parent = miniIcon

    makeDraggable(miniIcon, miniIcon)

    local miniMoved = false
    local miniStart = nil
    miniIcon.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            miniMoved = false
            miniStart = i.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if miniStart and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            if (i.Position - miniStart).Magnitude > 5 then miniMoved = true end
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            miniStart = nil
        end
    end)
    miniIcon.MouseButton1Click:Connect(function()
        if not miniMoved then
            window.Visible = true
            miniIcon.Visible = false
            windowScale.Scale = 0.9 * scaleFactor
            TweenService:Create(windowScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Scale = scaleFactor
            }):Play()
        end
    end)

    minimizeBtn.MouseButton1Click:Connect(function()
        window.Visible = false
        miniIcon.Visible = true
    end)
    closeBtn.MouseButton1Click:Connect(function()
        mainGui:Destroy()
    end)

    -- ===== COUNTER =====
    local counterGui = Instance.new("ScreenGui")
    counterGui.Name = "CounterV9_" .. tostring(math.random(100000,999999))
    counterGui.ResetOnSpawn = false
    counterGui.IgnoreGuiInset = true
    counterGui.DisplayOrder = 999998
    counterGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() counterGui.Parent = uiParent end)

    local counter = Instance.new("Frame")
    counter.Size = UDim2.new(0, 110, 0, 36)
    counter.Position = UDim2.new(1, -130, 0, 16)
    counter.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    counter.BackgroundTransparency = 0.1
    counter.BorderSizePixel = 0
    counter.Active = true
    counter.Visible = false
    counter.Parent = counterGui
    makeCorner(counter, 9)

    local counterScale = Instance.new("UIScale")
    counterScale.Scale = scaleFactor
    counterScale.Parent = counter

    local cStroke = Instance.new("UIStroke")
    cStroke.Thickness = 1
    cStroke.Color = Color3.fromRGB(255, 255, 255)
    cStroke.Transparency = 0.6
    cStroke.Parent = counter

    local fpsRow = Instance.new("Frame")
    fpsRow.Size = UDim2.new(1, -12, 0, 14)
    fpsRow.Position = UDim2.new(0, 6, 0, 4)
    fpsRow.BackgroundTransparency = 1
    fpsRow.Active = false
    fpsRow.Parent = counter
    local fpsIco = Instance.new("TextLabel")
    fpsIco.Size = UDim2.new(0, 12, 1, 0)
    fpsIco.BackgroundTransparency = 1
    fpsIco.Text = "⚡"
    fpsIco.Font = Enum.Font.Gotham
    fpsIco.TextSize = 9
    fpsIco.TextColor3 = Color3.fromRGB(255, 255, 255)
    fpsIco.TextXAlignment = Enum.TextXAlignment.Left
    fpsIco.Active = false
    fpsIco.Parent = fpsRow
    local fpsV = Instance.new("TextLabel")
    fpsV.Size = UDim2.new(0, 60, 1, 0)
    fpsV.Position = UDim2.new(1, -60, 0, 0)
    fpsV.BackgroundTransparency = 1
    fpsV.Text = "--"
    fpsV.Font = Enum.Font.GothamBold
    fpsV.TextSize = 10
    fpsV.TextColor3 = Color3.fromRGB(255, 255, 255)
    fpsV.TextXAlignment = Enum.TextXAlignment.Right
    fpsV.Active = false
    fpsV.Parent = fpsRow

    local pingRow = Instance.new("Frame")
    pingRow.Size = UDim2.new(1, -12, 0, 14)
    pingRow.Position = UDim2.new(0, 6, 0, 18)
    pingRow.BackgroundTransparency = 1
    pingRow.Active = false
    pingRow.Parent = counter
    local pingIco = Instance.new("TextLabel")
    pingIco.Size = UDim2.new(0, 12, 1, 0)
    pingIco.BackgroundTransparency = 1
    pingIco.Text = "📶"
    pingIco.Font = Enum.Font.Gotham
    pingIco.TextSize = 8
    pingIco.TextColor3 = Color3.fromRGB(255, 255, 255)
    pingIco.TextXAlignment = Enum.TextXAlignment.Left
    pingIco.Active = false
    pingIco.Parent = pingRow
    local pingV = Instance.new("TextLabel")
    pingV.Size = UDim2.new(0, 60, 1, 0)
    pingV.Position = UDim2.new(1, -60, 0, 0)
    pingV.BackgroundTransparency = 1
    pingV.Text = "--"
    pingV.Font = Enum.Font.GothamBold
    pingV.TextSize = 10
    pingV.TextColor3 = Color3.fromRGB(255, 255, 255)
    pingV.TextXAlignment = Enum.TextXAlignment.Right
    pingV.Active = false
    pingV.Parent = pingRow

    makeDraggable(counter, counter)

    local counterVisible = false
    setStatsVisible = function(v)
        counterVisible = v
        if v then
            counter.Visible = true
            counter.BackgroundTransparency = 1
            counterScale.Scale = 0.5 * scaleFactor
            TweenService:Create(counter, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play()
            TweenService:Create(counterScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Scale = scaleFactor
            }):Play()
        else
            TweenService:Create(counter, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
            local tw = TweenService:Create(counterScale, TweenInfo.new(0.2), {Scale = 0.5 * scaleFactor})
            tw:Play()
            tw.Completed:Connect(function() counter.Visible = false end)
        end
    end

    local frames = 0
    RunService.RenderStepped:Connect(function() frames = frames + 1 end)
    task.spawn(function()
        while counterGui.Parent do
            task.wait(1)
            if counterVisible then
                fpsV.Text = tostring(frames)
                frames = 0
                local p = 0
                pcall(function()
                    p = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
                end)
                pingV.Text = p .. "ms"
            end
        end
    end)
end

-- ============================================
-- NOTIFY EXECUTOR
-- ============================================
local function notifyExecutor()
    local g = Instance.new("ScreenGui")
    g.Name = "Notif_" .. tostring(math.random(100000,999999))
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    g.DisplayOrder = 2147483647
    g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() g.Parent = uiParent end)

    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 320, 0, 90)
    card.Position = UDim2.new(0.5, -160, 0, -100)
    card.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    card.BorderSizePixel = 0
    card.Parent = g
    makeCorner(card, 10)
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Transparency = 0.3
    stroke.Parent = card

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -24, 0, 20)
    title.Position = UDim2.new(0, 12, 0, 12)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = card

    local msg = Instance.new("TextLabel")
    msg.Size = UDim2.new(1, -24, 0, 44)
    msg.Position = UDim2.new(0, 12, 0, 34)
    msg.BackgroundTransparency = 1
    msg.Font = Enum.Font.Gotham
    msg.TextSize = 11
    msg.TextWrapped = true
    msg.TextXAlignment = Enum.TextXAlignment.Left
    msg.TextYAlignment = Enum.TextYAlignment.Top
    msg.Parent = card

    if hasSetFFlag then
        stroke.Color = Color3.fromRGB(120, 220, 140)
        title.Text = "✓ FFlag Supported"
        title.TextColor3 = Color3.fromRGB(120, 220, 140)
        msg.Text = "Executor có setfflag. Tab FFLAGS hoạt động đầy đủ. getfflag: " .. tostring(hasGetFFlag)
    else
        stroke.Color = Color3.fromRGB(255, 90, 90)
        title.Text = "✕ FFlag Not Supported"
        title.TextColor3 = Color3.fromRGB(255, 90, 90)
        msg.Text = "Executor không có setfflag (Arceus X). Chỉ counter FPS/Ping hoạt động."
    end

    TweenService:Create(card, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -160, 0, 20)
    }):Play()

    task.delay(4, function()
        local tw = TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(0.5, -160, 0, -100)
        })
        tw:Play()
        tw.Completed:Connect(function() g:Destroy() end)
    end)
end

-- ============================================
-- LOADER
-- ============================================
local loaderGui = Instance.new("ScreenGui")
loaderGui.Name = "Loader_" .. tostring(math.random(100000,999999))
loaderGui.ResetOnSpawn = false
loaderGui.IgnoreGuiInset = true
loaderGui.DisplayOrder = 2147483647
loaderGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() loaderGui.Parent = uiParent end)

local lb = Instance.new("Frame")
lb.Size = UDim2.new(1, 0, 1, 0)
lb.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
lb.BackgroundTransparency = 0.5
lb.BorderSizePixel = 0
lb.Parent = loaderGui

local lc = Instance.new("Frame")
lc.Size = UDim2.new(0, 260, 0, 84)
lc.Position = UDim2.new(0.5, -130, 0.5, -42)
lc.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
lc.BorderSizePixel = 0
lc.Parent = loaderGui
makeCorner(lc, 10)

local ls = Instance.new("UIScale")
ls.Scale = 0.85
ls.Parent = lc
TweenService:Create(ls, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

local lst = Instance.new("UIStroke")
lst.Thickness = 1
lst.Color = Color3.fromRGB(255, 255, 255)
lst.Transparency = 0.5
lst.Parent = lc

local lt = Instance.new("TextLabel")
lt.Size = UDim2.new(1, -24, 0, 16)
lt.Position = UDim2.new(0, 12, 0, 12)
lt.BackgroundTransparency = 1
lt.Text = "FFlag Injector"
lt.Font = Enum.Font.GothamBold
lt.TextSize = 13
lt.TextColor3 = Color3.fromRGB(255, 255, 255)
lt.TextXAlignment = Enum.TextXAlignment.Left
lt.Parent = lc

local lcr = Instance.new("TextLabel")
lcr.Size = UDim2.new(1, -24, 0, 12)
lcr.Position = UDim2.new(0, 12, 0, 30)
lcr.BackgroundTransparency = 1
lcr.Text = "by @realz29001"
lcr.Font = Enum.Font.Gotham
lcr.TextSize = 10
lcr.TextColor3 = Color3.fromRGB(150, 150, 150)
lcr.TextXAlignment = Enum.TextXAlignment.Left
lcr.Parent = lc

local lbb = Instance.new("Frame")
lbb.Size = UDim2.new(1, -24, 0, 3)
lbb.Position = UDim2.new(0, 12, 0, 56)
lbb.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
lbb.BorderSizePixel = 0
lbb.ClipsDescendants = true
lbb.Parent = lc
makeCorner(lbb, 999)

local lbf = Instance.new("Frame")
lbf.Size = UDim2.new(0, 0, 1, 0)
lbf.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
lbf.BorderSizePixel = 0
lbf.Parent = lbb
makeCorner(lbf, 999)

task.spawn(function()
    local start = tick()
    while true do
        local p = math.min((tick() - start) / 1.6, 1)
        lbf.Size = UDim2.new(p, 0, 1, 0)
        if p >= 1 then break end
        task.wait(0.02)
    end
    task.wait(0.2)
    TweenService:Create(lc, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
    TweenService:Create(ls, TweenInfo.new(0.35), {Scale = 0.9}):Play()
    TweenService:Create(lb, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
    TweenService:Create(lst, TweenInfo.new(0.35), {Transparency = 1}):Play()
    for _, c in ipairs(lc:GetDescendants()) do
        if c:IsA("TextLabel") then
            TweenService:Create(c, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
        elseif c:IsA("Frame") and c ~= lc then
            pcall(function() TweenService:Create(c, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play() end)
        end
    end
    task.wait(0.45)
    loaderGui:Destroy()
    notifyExecutor()
    task.wait(0.2)
    buildMainGui()
end)

print("[v9] Loaded — by @realz29001")