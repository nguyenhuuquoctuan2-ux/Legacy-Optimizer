-- ============================================
-- FFlag Injector v4 — by @realz29001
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

-- ============================================
-- SCALE
-- ============================================
local viewport = workspace.CurrentCamera.ViewportSize
local scaleFactor = math.clamp(viewport.Y / 900, 0.65, 1.15)

-- ============================================
-- HELPERS
-- ============================================
local function makeCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function makeIconBtn(parent, glyph, sizePx, posUDim2, color, bgColor)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, sizePx, 0, sizePx)
    btn.Position = posUDim2
    btn.BackgroundColor3 = bgColor or Color3.fromRGB(40,40,40)
    btn.BackgroundTransparency = bgColor and 0 or 0.4
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = parent
    makeCorner(btn, 6)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = glyph
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = math.floor(sizePx * 0.55)
    lbl.TextColor3 = color or Color3.fromRGB(255,255,255)
    lbl.TextXAlignment = Enum.TextXAlignment.Center
    lbl.TextYAlignment = Enum.TextYAlignment.Center
    lbl.Parent = btn
    return btn, lbl
end

-- Drag helper — dùng AbsolutePosition, không phụ thuộc parent
local function makeDraggable(frame, handle)
    handle = handle or frame
    local dragging = false
    local dragStart = Vector2.new(0, 0)
    local frameStart = UDim2.new(0, 0, 0, 0)

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = Vector2.new(input.Position.X, input.Position.Y)
            frameStart = frame.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local cur = Vector2.new(input.Position.X, input.Position.Y)
        local d = cur - dragStart
        frame.Position = UDim2.new(
            frameStart.X.Scale, frameStart.X.Offset + d.X,
            frameStart.Y.Scale, frameStart.Y.Offset + d.Y
        )
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ============================================
-- PARSE (bỏ safe mode)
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
    if not input or input == "" then return nil, "Input is empty", {} end
    local warnings = {}

    local trimmed = input:gsub("^%s+", ""):gsub("%s+$", "")
    if trimmed:sub(1, 1) == "{" then
        local ok, decoded = pcall(function()
            return HttpService:JSONDecode(trimmed)
        end)
        if not ok then
            return nil, "Invalid JSON format", {}
        end
        if type(decoded) ~= "table" then
            return nil, "JSON root must be object { }", {}
        end

        local result = {}
        local invalidKeys = 0
        for k, v in pairs(decoded) do
            local key = tostring(k)
            if not isValidFFlagKey(key) then
                invalidKeys = invalidKeys + 1
            else
                local val = tostring(v)
                if val == "" or val == "nil" then
                    table.insert(warnings, "Empty value: " .. key)
                else
                    result[key] = val
                end
            end
        end
        if invalidKeys > 0 then
            table.insert(warnings, invalidKeys .. " invalid key(s) skipped")
        end
        if next(result) == nil then
            return nil, "No valid FFlag keys", warnings
        end
        return result, nil, warnings
    end

    -- key = value hoặc key: value
    local result = {}
    local badLines = {}
    local lineNum = 0
    for line in input:gmatch("[^\r\n]+") do
        lineNum = lineNum + 1
        local clean = line:gsub("^%s+", ""):gsub("%s+$", "")
        if clean ~= "" and not clean:match("^%-%-") and not clean:match("^//") then
            clean = clean:gsub(",%s*$", ""):gsub('^"', ""):gsub('"$', "")
            local k, v = clean:match('^"?([^":=]+)"?%s*[:=]%s*"?(.-)"?$')
            if not k or not v or k == "" or v == "" then
                table.insert(badLines, lineNum)
            else
                k = k:gsub("^%s+", ""):gsub("%s+$", ""):gsub('"', "")
                v = v:gsub("^%s+", ""):gsub("%s+$", ""):gsub('"', "")
                if not isValidFFlagKey(k) then
                    table.insert(badLines, lineNum)
                else
                    result[k] = v
                end
            end
        end
    end
    if #badLines > 0 then
        local preview = table.concat(badLines, ", ", 1, math.min(#badLines, 5))
        return nil, "Invalid line(s): " .. preview, warnings
    end
    if next(result) == nil then
        return nil, "No valid FFlag keys", warnings
    end
    return result, nil, warnings
end

-- Apply flags — set, đợi 0.3s, verify, nếu khác thì set lại 1 lần
local function applyFlags(flagsTable)
    if not hasSetFFlag then return 0, 0, 0, { ["__executor__"] = "no setfflag" } end

    local keys = {}
    for k, v in pairs(flagsTable) do
        pcall(function() setfflag(k, tostring(v)) end)
        table.insert(keys, k)
    end

    -- Delay ngắn để engine nhận
    task.wait(0.25)

    -- Verify từng cái
    local ok, inactive, unknown = 0, 0, 0
    local failedSet = {}

    for _, k in ipairs(keys) do
        local expected = tostring(flagsTable[k])
        if hasGetFFlag then
            local readOk, actual = pcall(function() return getfflag(k) end)
            if not readOk then
                unknown = unknown + 1
            else
                local a, b = tostring(actual or ""), expected
                if a:lower() == b:lower() then
                    ok = ok + 1
                else
                    -- Thử set lại 1 lần
                    pcall(function() setfflag(k, b) end)
                    task.wait(0.05)
                    local readOk2, actual2 = pcall(function() return getfflag(k) end)
                    if readOk2 and tostring(actual2 or ""):lower() == b:lower() then
                        ok = ok + 1
                    else
                        inactive = inactive + 1
                    end
                end
            end
        else
            unknown = unknown + 1
        end
    end

    return ok, inactive, unknown, failedSet
end

-- ============================================
-- LOADER
-- ============================================
local loaderGui = Instance.new("ScreenGui")
loaderGui.Name = "FFLagLoader"
loaderGui.ResetOnSpawn = false
loaderGui.IgnoreGuiInset = true
loaderGui.DisplayOrder = 2147483647
loaderGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() loaderGui.Parent = uiParent end)

local loaderBackdrop = Instance.new("Frame")
loaderBackdrop.Size = UDim2.new(1, 0, 1, 0)
loaderBackdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
loaderBackdrop.BackgroundTransparency = 0.5
loaderBackdrop.BorderSizePixel = 0
loaderBackdrop.Parent = loaderGui

local loaderCard = Instance.new("Frame")
loaderCard.Size = UDim2.new(0, 260, 0, 84)
loaderCard.Position = UDim2.new(0.5, -130, 0.5, -42)
loaderCard.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
loaderCard.BorderSizePixel = 0
loaderCard.Parent = loaderGui
makeCorner(loaderCard, 10)

local loaderScale = Instance.new("UIScale")
loaderScale.Scale = 0.85
loaderScale.Parent = loaderCard
TweenService:Create(loaderScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Scale = 1
}):Play()

local loaderStroke = Instance.new("UIStroke")
loaderStroke.Thickness = 1
loaderStroke.Color = Color3.fromRGB(255, 255, 255)
loaderStroke.Transparency = 0.5
loaderStroke.Parent = loaderCard

local loaderTitle = Instance.new("TextLabel")
loaderTitle.Size = UDim2.new(1, -24, 0, 16)
loaderTitle.Position = UDim2.new(0, 12, 0, 12)
loaderTitle.BackgroundTransparency = 1
loaderTitle.Text = "FFlag Injector"
loaderTitle.Font = Enum.Font.GothamBold
loaderTitle.TextSize = 13
loaderTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
loaderTitle.TextXAlignment = Enum.TextXAlignment.Left
loaderTitle.Parent = loaderCard

local loaderCredit = Instance.new("TextLabel")
loaderCredit.Size = UDim2.new(1, -24, 0, 12)
loaderCredit.Position = UDim2.new(0, 12, 0, 30)
loaderCredit.BackgroundTransparency = 1
loaderCredit.Text = "by @realz29001"
loaderCredit.Font = Enum.Font.Gotham
loaderCredit.TextSize = 10
loaderCredit.TextColor3 = Color3.fromRGB(150, 150, 150)
loaderCredit.TextXAlignment = Enum.TextXAlignment.Left
loaderCredit.Parent = loaderCard

local loaderBarBg = Instance.new("Frame")
loaderBarBg.Size = UDim2.new(1, -24, 0, 3)
loaderBarBg.Position = UDim2.new(0, 12, 0, 56)
loaderBarBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
loaderBarBg.BorderSizePixel = 0
loaderBarBg.ClipsDescendants = true
loaderBarBg.Parent = loaderCard
makeCorner(loaderBarBg, 999)

local loaderBarFill = Instance.new("Frame")
loaderBarFill.Size = UDim2.new(0, 0, 1, 0)
loaderBarFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
loaderBarFill.BorderSizePixel = 0
loaderBarFill.Parent = loaderBarBg
makeCorner(loaderBarFill, 999)

task.spawn(function()
    local start = tick()
    local dur = 1.8
    while true do
        local p = math.min((tick() - start) / dur, 1)
        loaderBarFill.Size = UDim2.new(p, 0, 1, 0)
        if p >= 1 then break end
        task.wait(0.02)
    end
    task.wait(0.15)
    TweenService:Create(loaderCard, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
    TweenService:Create(loaderScale, TweenInfo.new(0.35), {Scale = 0.9}):Play()
    TweenService:Create(loaderBackdrop, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
    TweenService:Create(loaderStroke, TweenInfo.new(0.35), {Transparency = 1}):Play()
    for _, c in ipairs(loaderCard:GetDescendants()) do
        if c:IsA("TextLabel") then
            TweenService:Create(c, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
        elseif c:IsA("Frame") and c ~= loaderCard then
            pcall(function() TweenService:Create(c, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play() end)
        end
    end
    task.wait(0.4)
    loaderGui:Destroy()
end)

-- ============================================
-- MAIN GUI
-- ============================================
local mainGui = Instance.new("ScreenGui")
mainGui.Name = "FFlagInjectorV4_" .. tostring(math.random(100000,999999))
mainGui.ResetOnSpawn = false
mainGui.IgnoreGuiInset = true
mainGui.DisplayOrder = 2147483647
mainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() mainGui.Parent = uiParent end)

local window = Instance.new("Frame")
window.Name = "Window"
window.Size = UDim2.new(0, 480, 0, 480)
window.Position = UDim2.new(0.5, -240, 0.5, -240)
window.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
window.BackgroundTransparency = 0.05
window.BorderSizePixel = 0
window.Active = true
window.ClipsDescendants = false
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

-- ====== TITLE BAR ======
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 38)
titleBar.BackgroundTransparency = 1
titleBar.BorderSizePixel = 0
titleBar.Parent = window

-- DRAG OVERLAY — frame vô hình phủ lên titlebar, z-index cao
local dragOverlay = Instance.new("TextButton")
dragOverlay.Size = UDim2.new(1, -70, 1, 0)
dragOverlay.Position = UDim2.new(0, 0, 0, 0)
dragOverlay.BackgroundTransparency = 1
dragOverlay.Text = ""
dragOverlay.ZIndex = 5
dragOverlay.AutoButtonColor = false
dragOverlay.Parent = titleBar

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(0, 130, 1, 0)
titleText.Position = UDim2.new(0, 12, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "FFlag Injector"
titleText.Font = Enum.Font.GothamBold
titleText.TextSize = 14
titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.ZIndex = 3
titleText.Parent = titleBar

local betaBadge = Instance.new("Frame")
betaBadge.Size = UDim2.new(0, 36, 0, 15)
betaBadge.Position = UDim2.new(0, 142, 0.5, -7.5)
betaBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
betaBadge.BorderSizePixel = 0
betaBadge.ZIndex = 3
betaBadge.Parent = titleBar
makeCorner(betaBadge, 999)

local betaLabel = Instance.new("TextLabel")
betaLabel.Size = UDim2.new(1, 0, 1, 0)
betaLabel.BackgroundTransparency = 1
betaLabel.Text = "BETA"
betaLabel.Font = Enum.Font.GothamBold
betaLabel.TextSize = 9
betaLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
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
credit.ZIndex = 3
credit.Parent = titleBar

-- Nút thu nhỏ + tắt (ZIndex cao hơn overlay)
local minimizeBtn, minLbl = makeIconBtn(titleBar, "–", 24, UDim2.new(1, -60, 0.5, -12), Color3.fromRGB(230, 230, 230), Color3.fromRGB(30, 30, 30))
local closeBtn, closeLbl = makeIconBtn(titleBar, "✕", 24, UDim2.new(1, -32, 0.5, -12), Color3.fromRGB(255, 255, 255), Color3.fromRGB(30, 30, 30))
minimizeBtn.ZIndex = 10
closeBtn.ZIndex = 10
minLbl.ZIndex = 10
closeLbl.ZIndex = 10

-- Drag window qua overlay
makeDraggable(window, dragOverlay)

-- Divider
local divider1 = Instance.new("Frame")
divider1.Size = UDim2.new(1, 0, 0, 1)
divider1.Position = UDim2.new(0, 0, 0, 38)
divider1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
divider1.BackgroundTransparency = 0.85
divider1.BorderSizePixel = 0
divider1.Parent = window

-- ====== TABS ======
local tabsBar = Instance.new("Frame")
tabsBar.Size = UDim2.new(1, -24, 0, 28)
tabsBar.Position = UDim2.new(0, 12, 0, 46)
tabsBar.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
tabsBar.BorderSizePixel = 0
tabsBar.Parent = window
makeCorner(tabsBar, 6)

local tabIndicator = Instance.new("Frame")
tabIndicator.Size = UDim2.new(0.5, -4, 1, -4)
tabIndicator.Position = UDim2.new(0, 2, 0, 2)
tabIndicator.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
tabIndicator.BorderSizePixel = 0
tabIndicator.Parent = tabsBar
makeCorner(tabIndicator, 4)

local function makeTab(name, xPos, xSize)
    local tab = Instance.new("TextButton")
    tab.Size = UDim2.new(xSize, -2, 1, -4)
    tab.Position = UDim2.new(xPos, 2, 0, 2)
    tab.BackgroundTransparency = 1
    tab.Text = ""
    tab.AutoButtonColor = false
    tab.ZIndex = 2
    tab.Parent = tabsBar
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 10
    lbl.TextColor3 = Color3.fromRGB(150, 150, 150)
    lbl.ZIndex = 2
    lbl.Parent = tab
    return tab, lbl
end

local fflagsTab, fflagsTabLbl = makeTab("FFLAGS", 0, 0.5)
local settingsTab, settingsTabLbl = makeTab("SETTINGS", 0.5, 0.5)

-- ====== FFLAGS PAGE (to hơn) ======
local fflagsPage = Instance.new("Frame")
fflagsPage.Size = UDim2.new(1, -24, 1, -128)
fflagsPage.Position = UDim2.new(0, 12, 0, 80)
fflagsPage.BackgroundTransparency = 1
fflagsPage.Parent = window

local inputLabel = Instance.new("TextLabel")
inputLabel.Size = UDim2.new(1, 0, 0, 14)
inputLabel.BackgroundTransparency = 1
inputLabel.Text = "Paste FFLAGS (JSON or key = value)"
inputLabel.Font = Enum.Font.GothamBold
inputLabel.TextSize = 9
inputLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
inputLabel.TextXAlignment = Enum.TextXAlignment.Left
inputLabel.Parent = fflagsPage

local inputScroll = Instance.new("ScrollingFrame")
inputScroll.Size = UDim2.new(1, 0, 1, -52)
inputScroll.Position = UDim2.new(0, 0, 0, 20)
inputScroll.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
inputScroll.BorderSizePixel = 0
inputScroll.ScrollBarThickness = 5
inputScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
inputScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
inputScroll.Parent = fflagsPage
makeCorner(inputScroll, 6)

local inputBox = Instance.new("TextBox")
inputBox.Size = UDim2.new(1, -20, 1, -12)
inputBox.Position = UDim2.new(0, 8, 0, 6)
inputBox.BackgroundTransparency = 1
inputBox.Text = ""
inputBox.PlaceholderText = '{\n  "DFIntTaskSchedulerTargetFps": "9999",\n  "FFlagDebugSkyGray": "True"\n}'
inputBox.PlaceholderColor3 = Color3.fromRGB(70, 70, 70)
inputBox.Font = Enum.Font.Code
inputBox.TextSize = 12
inputBox.TextColor3 = Color3.fromRGB(220, 220, 220)
inputBox.TextXAlignment = Enum.TextXAlignment.Left
inputBox.TextYAlignment = Enum.TextYAlignment.Top
inputBox.TextWrapped = true
inputBox.MultiLine = true
inputBox.ClearTextOnFocus = false
inputBox.Parent = inputScroll

-- Update canvas theo text thực tế
local function updateCanvas()
    local textHeight = 20
    local lineCount = 1
    for _ in inputBox.Text:gmatch("\n") do lineCount = lineCount + 1 end
    textHeight = math.max(inputScroll.AbsoluteSize.Y - 12, lineCount * 16 + 20)
    inputScroll.CanvasSize = UDim2.new(0, 0, 0, textHeight)
end
inputBox:GetPropertyChangedSignal("Text"):Connect(updateCanvas)
inputScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateCanvas)
task.defer(updateCanvas)

local btnRow = Instance.new("Frame")
btnRow.Size = UDim2.new(1, 0, 0, 28)
btnRow.Position = UDim2.new(0, 0, 1, -28)
btnRow.BackgroundTransparency = 1
btnRow.Parent = fflagsPage

local function makeButton(text, xPos, xSize, bg, fg, parent)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(xSize, -4, 1, 0)
    btn.Position = UDim2.new(xPos, 2, 0, 0)
    btn.BackgroundColor3 = bg
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ClipsDescendants = true
    btn.Parent = parent or btnRow
    makeCorner(btn, 5)
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Transparency = 0.7
    stroke.Parent = btn
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextColor3 = fg or Color3.fromRGB(255, 255, 255)
    lbl.Parent = btn

    -- Hover animation
    local origSize = btn.Size
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {
            Size = UDim2.new(origSize.X.Scale, origSize.X.Offset + 1, origSize.Y.Scale, origSize.Y.Offset + 1)
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {Size = origSize}):Play()
    end)

    return btn, lbl, stroke
end

local clearBtn, clearLbl = makeButton("CLEAR", 0, 0.32, Color3.fromRGB(25, 25, 25), Color3.fromRGB(255, 255, 255))
local applyBtn, applyLbl = makeButton("APPLY FFLAGS", 0.32, 0.68, Color3.fromRGB(255, 255, 255), Color3.fromRGB(0, 0, 0))

-- ====== SETTINGS PAGE ======
local settingsPage = Instance.new("Frame")
settingsPage.Size = UDim2.new(1, -24, 1, -128)
settingsPage.Position = UDim2.new(0, 12, 0, 80)
settingsPage.BackgroundTransparency = 1
settingsPage.Visible = false
settingsPage.Parent = window

local settingsScroll = Instance.new("ScrollingFrame")
settingsScroll.Size = UDim2.new(1, 0, 1, 0)
settingsScroll.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
settingsScroll.BorderSizePixel = 0
settingsScroll.ScrollBarThickness = 5
settingsScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
settingsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
settingsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
settingsScroll.Parent = settingsPage
makeCorner(settingsScroll, 6)

local settingsList = Instance.new("UIListLayout")
settingsList.Padding = UDim.new(0, 6)
settingsList.SortOrder = Enum.SortOrder.LayoutOrder
settingsList.Parent = settingsScroll

local settingsPadding = Instance.new("UIPadding")
settingsPadding.PaddingTop = UDim.new(0, 8)
settingsPadding.PaddingBottom = UDim.new(0, 8)
settingsPadding.PaddingLeft = UDim.new(0, 10)
settingsPadding.PaddingRight = UDim.new(0, 10)
settingsPadding.Parent = settingsScroll

local function makeSettingRow(name)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -4, 0, 30)
    row.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    row.BorderSizePixel = 0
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
    tg.Parent = row
    makeCorner(tg, 999)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 11, 0, 11)
    knob.Position = state and UDim2.new(1, -13, 0.5, -5.5) or UDim2.new(0, 2, 0.5, -5.5)
    knob.BackgroundColor3 = state and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(180, 180, 180)
    knob.BorderSizePixel = 0
    knob.Parent = tg
    makeCorner(knob, 999)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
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

-- Dropdown với menu thả + tam giác ▼
local function makeDropdown(row, options, default, onChange)
    local idx = 1
    for i, o in ipairs(options) do if o == default then idx = i; break end end

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 130, 0, 22)
    btn.Position = UDim2.new(1, -140, 0.5, -11)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ClipsDescendants = true
    btn.Parent = row
    makeCorner(btn, 4)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -24, 1, 0)
    lbl.Position = UDim2.new(0, 8, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = tostring(options[idx])
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = btn

    -- Mũi tên tam giác ▼ (dùng 3 frame tạo tam giác)
    local arrowFrame = Instance.new("Frame")
    arrowFrame.Size = UDim2.new(0, 8, 0, 5)
    arrowFrame.Position = UDim2.new(1, -14, 0.5, -2.5)
    arrowFrame.BackgroundTransparency = 1
    arrowFrame.Parent = btn

    local tri1 = Instance.new("Frame")
    tri1.Size = UDim2.new(0, 4, 0, 4)
    tri1.Position = UDim2.new(0, 0, 0, 1)
    tri1.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    tri1.BorderSizePixel = 0
    tri1.Rotation = 45
    tri1.Parent = arrowFrame

    local tri2 = Instance.new("Frame")
    tri2.Size = UDim2.new(0, 4, 0, 4)
    tri2.Position = UDim2.new(0, 4, 0, 1)
    tri2.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    tri2.BorderSizePixel = 0
    tri2.Rotation = 45
    tri2.Parent = arrowFrame

    -- Menu container (nằm ngoài row, trong window)
    local menu = Instance.new("Frame")
    menu.Size = UDim2.new(0, 130, 0, 0)
    menu.Position = UDim2.new(0, 0, 1, 2)
    menu.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    menu.BorderSizePixel = 0
    menu.Visible = false
    menu.ZIndex = 50
    menu.Parent = btn
    makeCorner(menu, 4)
    local menuStroke = Instance.new("UIStroke")
    menuStroke.Thickness = 1
    menuStroke.Color = Color3.fromRGB(255, 255, 255)
    menuStroke.Transparency = 0.7
    menuStroke.Parent = menu

    local menuList = Instance.new("UIListLayout")
    menuList.Padding = UDim.new(0, 1)
    menuList.SortOrder = Enum.SortOrder.LayoutOrder
    menuList.Parent = menu

    local menuOpen = false
    local itemButtons = {}

    for i, opt in ipairs(options) do
        local item = Instance.new("TextButton")
        item.Size = UDim2.new(1, 0, 0, 20)
        item.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        item.BorderSizePixel = 0
        item.Text = ""
        item.AutoButtonColor = false
        item.LayoutOrder = i
        item.ZIndex = 51
        item.Parent = menu
        local itemLbl = Instance.new("TextLabel")
        itemLbl.Size = UDim2.new(1, -16, 1, 0)
        itemLbl.Position = UDim2.new(0, 8, 0, 0)
        itemLbl.BackgroundTransparency = 1
        itemLbl.Text = tostring(opt)
        itemLbl.Font = Enum.Font.Gotham
        itemLbl.TextSize = 11
        itemLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
        itemLbl.TextXAlignment = Enum.TextXAlignment.Left
        itemLbl.ZIndex = 51
        itemLbl.Parent = item

        item.MouseEnter:Connect(function()
            TweenService:Create(item, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(55, 55, 55)}):Play()
        end)
        item.MouseLeave:Connect(function()
            TweenService:Create(item, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(30, 30, 30)}):Play()
        end)

        item.MouseButton1Click:Connect(function()
            idx = i
            lbl.Text = tostring(opt)
            if onChange then onChange(opt) end
            -- Đóng menu
            local tw = TweenService:Create(menu, TweenInfo.new(0.15), {Size = UDim2.new(0, 130, 0, 0)})
            tw:Play()
            tw.Completed:Connect(function()
                menu.Visible = false
                menuOpen = false
            end)
            -- Xoay mũi tên về lại
            TweenService:Create(tri1, TweenInfo.new(0.15), {Rotation = 45}):Play()
            TweenService:Create(tri2, TweenInfo.new(0.15), {Rotation = 45}):Play()
        end)
        table.insert(itemButtons, item)
    end

    local function openMenu()
        menuOpen = true
        menu.Visible = true
        menu.Size = UDim2.new(0, 130, 0, 0)
        local targetH = #options * 21 + 2
        TweenService:Create(menu, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 130, 0, targetH)
        }):Play()
        TweenService:Create(tri1, TweenInfo.new(0.15), {Rotation = 225}):Play()
        TweenService:Create(tri2, TweenInfo.new(0.15), {Rotation = 225}):Play()
    end

    local function closeMenu()
        menuOpen = false
        local tw = TweenService:Create(menu, TweenInfo.new(0.15), {Size = UDim2.new(0, 130, 0, 0)})
        tw:Play()
        tw.Completed:Connect(function()
            menu.Visible = false
        end)
        TweenService:Create(tri1, TweenInfo.new(0.15), {Rotation = 45}):Play()
        TweenService:Create(tri2, TweenInfo.new(0.15), {Rotation = 45}):Play()
    end

    btn.MouseButton1Click:Connect(function()
        if menuOpen then closeMenu() else openMenu() end
    end)

    return options[idx]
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
    box.Parent = row
    makeCorner(box, 4)
    box.FocusLost:Connect(function()
        if onChange then onChange(box.Text) end
    end)
    return box
end

-- Settings items
local msaaValue = "0"
local r2 = makeSettingRow("Force MSAA samples")
makeDropdown(r2, {"0", "1", "2", "4"}, "0", function(v) msaaValue = v end)

local gfxValue = "1"
local r3 = makeSettingRow("Force Graphics Quality")
makeDropdown(r3, {"1", "2", "3", "4", "5", "6", "7", "8", "9", "10"}, "1", function(v) gfxValue = v end)

local targetFps = "9999"
local r4 = makeSettingRow("Target FPS")
makeInput(r4, "9999", function(v) targetFps = v end)

local disableShadows = false
local r5 = makeSettingRow("Disable Shadows")
makeToggle(r5, false, function(v) disableShadows = v end)

local disableTextures = false
local r6 = makeSettingRow("Disable Textures")
makeToggle(r6, false, function(v) disableTextures = v end)

local disablePostFX = false
local r7 = makeSettingRow("Disable PostFX")
makeToggle(r7, false, function(v) disablePostFX = v end)

-- Display FPS/Ping toggle
local displayStats = true
local rStats = makeSettingRow("Display FPS and Ping")
local setStatsVisible
local statsToggle = makeToggle(rStats, true, function(v)
    displayStats = v
    if setStatsVisible then setStatsVisible(v) end
end)

-- Apply button
local r8 = Instance.new("Frame")
r8.Size = UDim2.new(1, -4, 0, 30)
r8.BackgroundTransparency = 1
r8.Parent = settingsScroll

local applySetBtn = Instance.new("TextButton")
applySetBtn.Size = UDim2.new(1, 0, 1, 0)
applySetBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
applySetBtn.BorderSizePixel = 0
applySetBtn.Text = ""
applySetBtn.AutoButtonColor = false
applySetBtn.ClipsDescendants = true
applySetBtn.Parent = r8
makeCorner(applySetBtn, 5)

local applySetLbl = Instance.new("TextLabel")
applySetLbl.Size = UDim2.new(1, 0, 1, 0)
applySetLbl.BackgroundTransparency = 1
applySetLbl.Text = "APPLY SETTINGS"
applySetLbl.Font = Enum.Font.GothamBold
applySetLbl.TextSize = 11
applySetLbl.TextColor3 = Color3.fromRGB(0, 0, 0)
applySetLbl.Parent = applySetBtn

-- ====== TAB ANIMATION ======
local currentTab = 1
local function setTab(idx)
    if idx == currentTab then return end
    currentTab = idx

    TweenService:Create(tabIndicator, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Position = idx == 1 and UDim2.new(0, 2, 0, 2) or UDim2.new(0.5, 2, 0, 2)
    }):Play()

    local showPage = idx == 1 and fflagsPage or settingsPage
    local hidePage = idx == 1 and settingsPage or fflagsPage

    if hidePage.Visible then hidePage.Visible = false end
    showPage.Visible = true
    showPage.Position = UDim2.new(0, 12 + (idx == 1 and -8 or 8), 0, 80)
    TweenService:Create(showPage, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 12, 0, 80)
    }):Play()

    fflagsTabLbl.TextColor3 = idx == 1 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 150)
    settingsTabLbl.TextColor3 = idx == 2 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(150, 150, 150)
end
fflagsTab.MouseButton1Click:Connect(function() setTab(1) end)
settingsTab.MouseButton1Click:Connect(function() setTab(2) end)
setTab(1)

-- ====== TOAST ======
local toastFrame = Instance.new("Frame")
toastFrame.Size = UDim2.new(0, 220, 0, 30)
toastFrame.Position = UDim2.new(0.5, -110, 1, 10)
toastFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
toastFrame.BorderSizePixel = 0
toastFrame.Visible = false
toastFrame.ZIndex = 100
toastFrame.Parent = window
makeCorner(toastFrame, 6)

local toastStroke = Instance.new("UIStroke")
toastStroke.Thickness = 1
toastStroke.Color = Color3.fromRGB(120, 220, 140)
toastStroke.Transparency = 0.3
toastStroke.Parent = toastFrame

local toastLbl = Instance.new("TextLabel")
toastLbl.Size = UDim2.new(1, -16, 1, 0)
toastLbl.Position = UDim2.new(0, 8, 0, 0)
toastLbl.BackgroundTransparency = 1
toastLbl.Text = ""
toastLbl.Font = Enum.Font.GothamBold
toastLbl.TextSize = 11
toastLbl.TextColor3 = Color3.fromRGB(120, 220, 140)
toastLbl.TextWrapped = true
toastLbl.ZIndex = 101
toastLbl.Parent = toastFrame

local toastToken = 0
local function showToast(text, color)
    toastToken = toastToken + 1
    local myToken = toastToken
    toastLbl.Text = text
    toastLbl.TextColor3 = color
    toastStroke.Color = color
    toastFrame.Visible = true
    toastFrame.Position = UDim2.new(0.5, -110, 1, 10)
    TweenService:Create(toastFrame, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -110, 1, -40)
    }):Play()
    task.delay(2.2, function()
        if myToken == toastToken and toastFrame.Visible then
            local tw = TweenService:Create(toastFrame, TweenInfo.new(0.22), {
                Position = UDim2.new(0.5, -110, 1, 10)
            })
            tw:Play()
            tw.Completed:Wait()
            if myToken == toastToken then toastFrame.Visible = false end
        end
    end)
end

local function pulseButton(btn)
    TweenService:Create(btn, TweenInfo.new(0.1), {
        Size = UDim2.new(btn.Size.X.Scale, btn.Size.X.Offset - 3, btn.Size.Y.Scale, btn.Size.Y.Offset - 2)
    }):Play()
    task.delay(0.1, function()
        TweenService:Create(btn, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(btn.Size.X.Scale, btn.Size.X.Offset + 3, btn.Size.Y.Scale, btn.Size.Y.Offset + 2)
        }):Play()
    end)
end

local function shimmerButton(btn)
    local sh = Instance.new("Frame")
    sh.Size = UDim2.new(0, 40, 1, 0)
    sh.Position = UDim2.new(-0.3, 0, 0, 0)
    sh.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    sh.BackgroundTransparency = 0.5
    sh.BorderSizePixel = 0
    sh.ZIndex = 5
    sh.Parent = btn
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = sh
    local tw = TweenService:Create(sh, TweenInfo.new(0.6), {
        Position = UDim2.new(1.3, 0, 0, 0)
    })
    tw:Play()
    tw.Completed:Connect(function() sh:Destroy() end)
end

-- ====== BUTTON LOGIC ======
clearBtn.MouseButton1Click:Connect(function()
    pulseButton(clearBtn)
    inputBox.Text = ""
    showToast("cleared", Color3.fromRGB(180, 180, 180))
end)

applyBtn.MouseButton1Click:Connect(function()
    pulseButton(applyBtn)
    shimmerButton(applyBtn)

    if not hasSetFFlag then
        showToast("setfflag not supported", Color3.fromRGB(255, 90, 90))
        return
    end
    if inputBox.Text == "" then
        showToast("input is empty", Color3.fromRGB(255, 90, 90))
        return
    end

    local flags, err, warnings = parseInput(inputBox.Text)
    if not flags then
        showToast(err or "parse error", Color3.fromRGB(255, 90, 90))
        return
    end

    local count = 0
    for _ in pairs(flags) do count = count + 1 end

    local ok, inactive, unknown, failedSet = applyFlags(flags)

    if failedSet and next(failedSet) ~= nil then
        local first
        for k in pairs(failedSet) do first = k; break end
        showToast("UNSUPPORTED FFLAG: " .. tostring(first), Color3.fromRGB(255, 90, 90))
    elseif inactive and inactive > 0 then
        showToast("INACTIVE: " .. inactive .. "/" .. count .. " not applied", Color3.fromRGB(255, 150, 60))
    elseif unknown and unknown > 0 and ok == 0 then
        showToast("UNVERIFIED (" .. count .. " set)", Color3.fromRGB(255, 210, 80))
    else
        showToast("fflags applied ✓ " .. ok .. "/" .. count, Color3.fromRGB(120, 220, 140))
    end

    if warnings and #warnings > 0 and not (inactive and inactive > 0) then
        task.delay(2.4, function()
            showToast(warnings[1], Color3.fromRGB(255, 180, 100))
        end)
    end
end)

applySetBtn.MouseButton1Click:Connect(function()
    pulseButton(applySetBtn)
    shimmerButton(applySetBtn)

    if not hasSetFFlag then
        showToast("setfflag not supported", Color3.fromRGB(255, 90, 90))
        return
    end

    local setFlags = {}
    setFlags["FIntDebugForceMSAASamples"] = msaaValue
    setFlags["DFIntDebugFRMQualityLevelOverride"] = gfxValue
    setFlags["FIntDebugFRMOptionalMSAALevelOverride"] = "1"

    if targetFps and targetFps ~= "" then
        local n = tonumber(targetFps) or 9999
        if n > 9999 then n = 9999 end
        if n < 30 then n = 30 end
        setFlags["DFIntTaskSchedulerTargetFps"] = tostring(n)
        setFlags["FIntTaskSchedulerTargetFps"] = tostring(n)
    end
    if disableShadows then
        setFlags["FFlagDisableShadows"] = "True"
        setFlags["FIntRenderShadowIntensity"] = "0"
        setFlags["DFIntShadowQuality"] = "0"
    end
    if disableTextures then
        setFlags["FFlagDisableTextures"] = "True"
        setFlags["DFIntTextureQualityOverride"] = "0"
    end
    if disablePostFX then
        setFlags["FFlagDisablePostFx"] = "True"
        setFlags["DisablePostFx"] = "True"
    end

    local ok, inactive, unknown, failedSet = applyFlags(setFlags)
    if failedSet and next(failedSet) ~= nil then
        showToast("UNSUPPORTED setting", Color3.fromRGB(255, 90, 90))
    elseif inactive and inactive > 0 then
        showToast("settings INACTIVE: " .. inactive, Color3.fromRGB(255, 150, 60))
    else
        showToast("settings applied ✓", Color3.fromRGB(120, 220, 140))
    end
end)

-- ====== MINIMIZE ======
local miniIcon = Instance.new("TextButton")
miniIcon.Size = UDim2.new(0, 44, 0, 44)
miniIcon.Position = UDim2.new(1, -60, 1, -60)
miniIcon.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
miniIcon.BackgroundTransparency = 0.1
miniIcon.BorderSizePixel = 0
miniIcon.Text = ""
miniIcon.AutoButtonColor = false
miniIcon.Visible = false
miniIcon.Parent = mainGui
makeCorner(miniIcon, 22)

local miniIconStroke = Instance.new("UIStroke")
miniIconStroke.Thickness = 1
miniIconStroke.Color = Color3.fromRGB(255, 255, 255)
miniIconStroke.Transparency = 0.5
miniIconStroke.Parent = miniIcon

local miniIconLabel = Instance.new("TextLabel")
miniIconLabel.Size = UDim2.new(1, 0, 1, 0)
miniIconLabel.BackgroundTransparency = 1
miniIconLabel.Text = "⚡"
miniIconLabel.Font = Enum.Font.Gotham
miniIconLabel.TextSize = 20
miniIconLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
miniIconLabel.Parent = miniIcon

makeDraggable(miniIcon, miniIcon)

local miniMoved = false
miniIcon.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        miniMoved = false
        task.delay(0.1, function() end)
        local startPos = i.Position
        local conn
        conn = UserInputService.InputChanged:Connect(function(inp)
            if (inp.Position - startPos).Magnitude > 5 then miniMoved = true end
        end)
        task.delay(0.2, function() if conn then conn:Disconnect() end end)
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

-- ============================================
-- COUNTER FPS/PING (toggle từ Settings)
-- ============================================
local counterGui = Instance.new("ScreenGui")
counterGui.Name = "FFlagCounter_" .. tostring(math.random(100000,999999))
counterGui.ResetOnSpawn = false
counterGui.IgnoreGuiInset = true
counterGui.DisplayOrder = 2147483647
counterGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() counterGui.Parent = uiParent end)

local counter = Instance.new("Frame")
counter.Size = UDim2.new(0, 110, 0, 36)
counter.Position = UDim2.new(1, -130, 0, 16)
counter.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
counter.BackgroundTransparency = 0.1
counter.BorderSizePixel = 0
counter.Active = true
counter.Visible = true
counter.Parent = counterGui
makeCorner(counter, 9)

local counterScale = Instance.new("UIScale")
counterScale.Scale = scaleFactor
counterScale.Parent = counter

local counterStroke = Instance.new("UIStroke")
counterStroke.Thickness = 1
counterStroke.Color = Color3.fromRGB(255, 255, 255)
counterStroke.Transparency = 0.6
counterStroke.Parent = counter

local fpsRow = Instance.new("Frame")
fpsRow.Size = UDim2.new(1, -12, 0, 14)
fpsRow.Position = UDim2.new(0, 6, 0, 4)
fpsRow.BackgroundTransparency = 1
fpsRow.Parent = counter

local fpsIcon = Instance.new("TextLabel")
fpsIcon.Size = UDim2.new(0, 12, 1, 0)
fpsIcon.BackgroundTransparency = 1
fpsIcon.Text = "⚡"
fpsIcon.Font = Enum.Font.Gotham
fpsIcon.TextSize = 9
fpsIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
fpsIcon.TextXAlignment = Enum.TextXAlignment.Left
fpsIcon.Parent = fpsRow

local fpsV = Instance.new("TextLabel")
fpsV.Size = UDim2.new(0, 60, 1, 0)
fpsV.Position = UDim2.new(1, -60, 0, 0)
fpsV.BackgroundTransparency = 1
fpsV.Text = "--"
fpsV.Font = Enum.Font.GothamBold
fpsV.TextSize = 10
fpsV.TextColor3 = Color3.fromRGB(255, 255, 255)
fpsV.TextXAlignment = Enum.TextXAlignment.Right
fpsV.Parent = fpsRow

local pingRow = Instance.new("Frame")
pingRow.Size = UDim2.new(1, -12, 0, 14)
pingRow.Position = UDim2.new(0, 6, 0, 18)
pingRow.BackgroundTransparency = 1
pingRow.Parent = counter

local pingIcon = Instance.new("TextLabel")
pingIcon.Size = UDim2.new(0, 12, 1, 0)
pingIcon.BackgroundTransparency = 1
pingIcon.Text = "📶"
pingIcon.Font = Enum.Font.Gotham
pingIcon.TextSize = 8
pingIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
pingIcon.TextXAlignment = Enum.TextXAlignment.Left
pingIcon.Parent = pingRow

local pingV = Instance.new("TextLabel")
pingV.Size = UDim2.new(0, 60, 1, 0)
pingV.Position = UDim2.new(1, -60, 0, 0)
pingV.BackgroundTransparency = 1
pingV.Text = "--"
pingV.Font = Enum.Font.GothamBold
pingV.TextSize = 10
pingV.TextColor3 = Color3.fromRGB(255, 255, 255)
pingV.TextXAlignment = Enum.TextXAlignment.Right
pingV.Parent = pingRow

makeDraggable(counter, counter)

local counterVisible = true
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

print("[FFlag Injector v4] Loaded — by @realz29001")