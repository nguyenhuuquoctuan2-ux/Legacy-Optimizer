-- ============================================
-- FFlag Injector v3 — by @realz29001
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

-- ============================================
-- VALIDATE / PARSE / SANITIZE
-- ============================================
local VALID_PREFIXES = {"FFlag", "FInt", "DFFlag", "DFInt", "FString", "DFString", "FLog"}

local function isValidFFlagKey(k)
    if type(k) ~= "string" or k == "" then return false end
    for _, p in ipairs(VALID_PREFIXES) do
        if k:sub(1, #p) == p and #k > #p then return true end
    end
    return false
end

local DANGEROUS_PREFIXES = {"DELETED", "IDKWHY", "DELETEFFLAG", "DELETEFINT"}
local SKIP_PATTERNS = {"FStringPartTexturePackTable", "FStringTerrainMaterialTable"}

local function isDangerousKey(k)
    for _, p in ipairs(DANGEROUS_PREFIXES) do
        if k:sub(1, #p) == p then return true end
    end
    for _, p in ipairs(SKIP_PATTERNS) do
        if k:find(p, 1, true) then return true end
    end
    return false
end

local function sanitizeValue(k, v)
    if k:find("TaskSchedulerTargetFps") or k:find("MaxFramerate") or
       k:find("RenderFRMTargetFps") or k:find("FRMMinimumFps") or
       k:find("FRMMaximumFps") or k:find("RobloxGuiFpsCap") then
        local n = tonumber(v)
        if n and n > 9999 then return "9999" end
        if n and n < 1 then return "1" end
    end
    if k:sub(1, 1) == "F" or k:sub(1, 2) == "DF" then
        local n = tonumber(v)
        if n and n > 2147483647 then return "2147483647" end
        if n and n < -2147483648 then return "-2147483648" end
    end
    return v
end

-- Parse trả về (table, errorMessage, warningsList)
local function parseInput(input, safeMode)
    if not input or input == "" then return nil, "Input is empty", {} end
    local warnings = {}

    -- Thử JSON
    local trimmed = input:gsub("^%s+", ""):gsub("%s+$", "")
    if trimmed:sub(1, 1) == "{" then
        local ok, decoded = pcall(function()
            return HttpService:JSONDecode(trimmed)
        end)
        if not ok then
            return nil, "Invalid JSON format — check braces/quotes", {}
        end
        if type(decoded) ~= "table" then
            return nil, "JSON root must be an object { }", {}
        end

        local result = {}
        local invalidCount = 0
        local firstInvalid = nil
        for k, v in pairs(decoded) do
            local key = tostring(k)
            if not isValidFFlagKey(key) then
                invalidCount = invalidCount + 1
                if not firstInvalid then firstInvalid = key end
            elseif safeMode and isDangerousKey(key) then
                table.insert(warnings, "Skipped dangerous: " .. key)
            else
                local val = tostring(v)
                if val == "" or val == "nil" then
                    table.insert(warnings, "Empty value skipped: " .. key)
                else
                    if safeMode then val = sanitizeValue(key, val) end
                    result[key] = val
                end
            end
        end
        if invalidCount > 0 then
            table.insert(warnings, invalidCount .. " invalid key(s), first: " .. tostring(firstInvalid))
        end
        if next(result) == nil then
            return nil, "No valid FFlag keys found", warnings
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
                elseif safeMode and isDangerousKey(k) then
                    table.insert(warnings, "Skipped dangerous: " .. k)
                else
                    if safeMode then v = sanitizeValue(k, v) end
                    result[k] = v
                end
            end
        end
    end

    if #badLines > 0 then
        local preview = table.concat(badLines, ", ", 1, math.min(#badLines, 5))
        if #badLines > 5 then preview = preview .. "..." end
        return nil, "Invalid format at line(s): " .. preview, warnings
    end
    if next(result) == nil then
        return nil, "No valid FFlag keys found", warnings
    end
    return result, nil, warnings
end

-- Apply + verify thật
-- Trả về: appliedOk, appliedInactive, appliedUnknown, failedSet
local function applyFlags(flagsTable)
    if not hasSetFFlag then return 0, 0, 0, { ["__executor__"] = "no setfflag" } end
    local ok, inactive, unknown = 0, 0, 0
    local failedSet = {}

    for k, v in pairs(flagsTable) do
        local setOk = pcall(function() setfflag(k, tostring(v)) end)
        if not setOk then
            failedSet[k] = "setfflag raised error"
        else
            if hasGetFFlag then
                local readOk, actual = pcall(function() return getfflag(k) end)
                if not readOk then
                    unknown = unknown + 1
                else
                    -- Normalize so sánh
                    local a, b = tostring(actual or ""), tostring(v)
                    -- Roblox đôi khi lưu lowercase/uppercase khác nhau, trim
                    if a:lower() == b:lower() then
                        ok = ok + 1
                    else
                        inactive = inactive + 1
                    end
                end
            else
                unknown = unknown + 1
            end
        end
    end
    return ok, inactive, unknown, failedSet
end

-- ============================================
-- MAIN GUI
-- ============================================
local mainGui = Instance.new("ScreenGui")
mainGui.Name = "FFlagInjectorV3_" .. tostring(math.random(100000,999999))
mainGui.ResetOnSpawn = false
mainGui.IgnoreGuiInset = true
mainGui.DisplayOrder = 2147483647
mainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() mainGui.Parent = uiParent end)

local window = Instance.new("Frame")
window.Name = "Window"
window.Size = UDim2.new(0, 470, 0, 440)
window.Position = UDim2.new(0.5, -235, 0.5, -220)
window.BackgroundColor3 = Color3.fromRGB(0,0,0)
window.BackgroundTransparency = 0.05
window.BorderSizePixel = 0
window.Active = true
window.ClipsDescendants = false
window.Parent = mainGui
makeCorner(window, 10)

local windowScale = Instance.new("UIScale")
windowScale.Scale = 1
windowScale.Parent = window
-- ANIMATION KHI CHẠY: scale từ 0.85 -> 1
windowScale.Scale = 0.85 * scaleFactor
TweenService:Create(windowScale, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Scale = scaleFactor
}):Play()

local windowStroke = Instance.new("UIStroke")
windowStroke.Thickness = 1
windowStroke.Color = Color3.fromRGB(255,255,255)
windowStroke.Transparency = 0.75
windowStroke.Parent = window

-- ====== TITLE BAR ======
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 38)
titleBar.BackgroundTransparency = 1
titleBar.BorderSizePixel = 0
titleBar.Parent = window

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(0, 130, 1, 0)
titleText.Position = UDim2.new(0, 12, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "FFlag Injector"
titleText.Font = Enum.Font.GothamBold
titleText.TextSize = 14
titleText.TextColor3 = Color3.fromRGB(255,255,255)
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

local betaBadge = Instance.new("Frame")
betaBadge.Size = UDim2.new(0, 36, 0, 15)
betaBadge.Position = UDim2.new(0, 142, 0.5, -7.5)
betaBadge.BackgroundColor3 = Color3.fromRGB(255,255,255)
betaBadge.BorderSizePixel = 0
betaBadge.Parent = titleBar
makeCorner(betaBadge, 999)

local betaLabel = Instance.new("TextLabel")
betaLabel.Size = UDim2.new(1, 0, 1, 0)
betaLabel.BackgroundTransparency = 1
betaLabel.Text = "BETA"
betaLabel.Font = Enum.Font.GothamBold
betaLabel.TextSize = 9
betaLabel.TextColor3 = Color3.fromRGB(0,0,0)
betaLabel.Parent = betaBadge

local credit = Instance.new("TextLabel")
credit.Size = UDim2.new(0, 140, 1, 0)
credit.Position = UDim2.new(0, 184, 0, 0)
credit.BackgroundTransparency = 1
credit.Text = "by @realz29001"
credit.Font = Enum.Font.Gotham
credit.TextSize = 10
credit.TextColor3 = Color3.fromRGB(140,140,140)
credit.TextXAlignment = Enum.TextXAlignment.Left
credit.Parent = titleBar

-- Nút thu nhỏ + tắt (TO HƠN, CÓ NỀN)
local minimizeBtn, minLbl = makeIconBtn(titleBar, "–", 24, UDim2.new(1, -60, 0.5, -12), Color3.fromRGB(230,230,230), Color3.fromRGB(30,30,30))
local closeBtn, closeLbl = makeIconBtn(titleBar, "✕", 24, UDim2.new(1, -32, 0.5, -12), Color3.fromRGB(255,255,255), Color3.fromRGB(30,30,30))

-- Divider
local divider1 = Instance.new("Frame")
divider1.Size = UDim2.new(1, 0, 0, 1)
divider1.Position = UDim2.new(0, 0, 0, 38)
divider1.BackgroundColor3 = Color3.fromRGB(255,255,255)
divider1.BackgroundTransparency = 0.85
divider1.BorderSizePixel = 0
divider1.Parent = window

-- ====== TABS ======
local tabsBar = Instance.new("Frame")
tabsBar.Size = UDim2.new(1, -24, 0, 28)
tabsBar.Position = UDim2.new(0, 12, 0, 46)
tabsBar.BackgroundColor3 = Color3.fromRGB(15,15,15)
tabsBar.BorderSizePixel = 0
tabsBar.Parent = window
makeCorner(tabsBar, 6)

local tabIndicator = Instance.new("Frame")
tabIndicator.Size = UDim2.new(0.5, -4, 1, -4)
tabIndicator.Position = UDim2.new(0, 2, 0, 2)
tabIndicator.BackgroundColor3 = Color3.fromRGB(45,45,45)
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
    lbl.TextColor3 = Color3.fromRGB(150,150,150)
    lbl.ZIndex = 2
    lbl.Parent = tab
    return tab, lbl
end

local fflagsTab, fflagsTabLbl = makeTab("FFLAGS", 0, 0.5)
local settingsTab, settingsTabLbl = makeTab("SETTINGS", 0.5, 0.5)

-- ====== FFLAGS PAGE ======
local fflagsPage = Instance.new("Frame")
fflagsPage.Size = UDim2.new(1, -24, 0, 284)
fflagsPage.Position = UDim2.new(0, 12, 0, 80)
fflagsPage.BackgroundTransparency = 1
fflagsPage.Parent = window

local inputLabel = Instance.new("TextLabel")
inputLabel.Size = UDim2.new(1, 0, 0, 14)
inputLabel.BackgroundTransparency = 1
inputLabel.Text = "Paste FFLAGS (JSON or key = value)"
inputLabel.Font = Enum.Font.GothamBold
inputLabel.TextSize = 9
inputLabel.TextColor3 = Color3.fromRGB(150,150,150)
inputLabel.TextXAlignment = Enum.TextXAlignment.Left
inputLabel.Parent = fflagsPage

local inputScroll = Instance.new("ScrollingFrame")
inputScroll.Size = UDim2.new(1, 0, 1, -50)
inputScroll.Position = UDim2.new(0, 0, 0, 20)
inputScroll.BackgroundColor3 = Color3.fromRGB(10,10,10)
inputScroll.BorderSizePixel = 0
inputScroll.ScrollBarThickness = 4
inputScroll.ScrollBarImageColor3 = Color3.fromRGB(255,255,255)
inputScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
inputScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
inputScroll.Parent = fflagsPage
makeCorner(inputScroll, 6)

local inputBox = Instance.new("TextBox")
inputBox.Size = UDim2.new(1, -12, 0, 0)
inputBox.Position = UDim2.new(0, 6, 0, 6)
inputBox.BackgroundTransparency = 1
inputBox.Text = ""
inputBox.PlaceholderText = '{\n  "DFIntTaskSchedulerTargetFps": "9999",\n  "FFlagDebugSkyGray": "True"\n}'
inputBox.PlaceholderColor3 = Color3.fromRGB(70,70,70)
inputBox.Font = Enum.Font.Code
inputBox.TextSize = 12
inputBox.TextColor3 = Color3.fromRGB(220,220,220)
inputBox.TextXAlignment = Enum.TextXAlignment.Left
inputBox.TextYAlignment = Enum.TextYAlignment.Top
inputBox.TextWrapped = true
inputBox.MultiLine = true
inputBox.ClearTextOnFocus = false
inputBox.AutomaticSize = Enum.AutomaticSize.Y
inputBox.Parent = inputScroll

inputBox:GetPropertyChangedSignal("Text"):Connect(function()
    inputScroll.CanvasSize = UDim2.new(0, 0, 0, inputBox.AbsoluteSize.Y + 12)
end)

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
    stroke.Color = Color3.fromRGB(255,255,255)
    stroke.Transparency = 0.7
    stroke.Parent = btn
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextColor3 = fg or Color3.fromRGB(255,255,255)
    lbl.Parent = btn
    return btn, lbl, stroke
end

local clearBtn, clearLbl = makeButton("CLEAR", 0, 0.32, Color3.fromRGB(25,25,25), Color3.fromRGB(255,255,255))
local applyBtn, applyLbl = makeButton("APPLY FFLAGS", 0.32, 0.68, Color3.fromRGB(255,255,255), Color3.fromRGB(0,0,0))

-- ====== SETTINGS PAGE ======
local settingsPage = Instance.new("Frame")
settingsPage.Size = UDim2.new(1, -24, 0, 284)
settingsPage.Position = UDim2.new(0, 12, 0, 80)
settingsPage.BackgroundTransparency = 1
settingsPage.Visible = false
settingsPage.Parent = window

local settingsScroll = Instance.new("ScrollingFrame")
settingsScroll.Size = UDim2.new(1, 0, 1, 0)
settingsScroll.BackgroundColor3 = Color3.fromRGB(10,10,10)
settingsScroll.BorderSizePixel = 0
settingsScroll.ScrollBarThickness = 4
settingsScroll.ScrollBarImageColor3 = Color3.fromRGB(255,255,255)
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
    row.BackgroundColor3 = Color3.fromRGB(20,20,20)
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
    lbl.TextColor3 = Color3.fromRGB(220,220,220)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row
    return row
end

local function makeToggle(row, default, onChange)
    local state = default
    local tg = Instance.new("Frame")
    tg.Size = UDim2.new(0, 30, 0, 15)
    tg.Position = UDim2.new(1, -40, 0.5, -7.5)
    tg.BackgroundColor3 = state and Color3.fromRGB(255,255,255) or Color3.fromRGB(50,50,50)
    tg.BorderSizePixel = 0
    tg.Parent = row
    makeCorner(tg, 999)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 11, 0, 11)
    knob.Position = state and UDim2.new(1, -13, 0.5, -5.5) or UDim2.new(0, 2, 0.5, -5.5)
    knob.BackgroundColor3 = state and Color3.fromRGB(0,0,0) or Color3.fromRGB(180,180,180)
    knob.BorderSizePixel = 0
    knob.Parent = tg
    makeCorner(knob, 999)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,0,1,0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = tg
    local function setState(v)
        state = v
        TweenService:Create(tg, TweenInfo.new(0.2), {
            BackgroundColor3 = v and Color3.fromRGB(255,255,255) or Color3.fromRGB(50,50,50)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.2), {
            Position = v and UDim2.new(1, -13, 0.5, -5.5) or UDim2.new(0, 2, 0.5, -5.5),
            BackgroundColor3 = v and Color3.fromRGB(0,0,0) or Color3.fromRGB(180,180,180)
        }):Play()
        if onChange then onChange(v) end
    end
    btn.MouseButton1Click:Connect(function() setState(not state) end)
    return setState
end

local function makeDropdown(row, options, default, onChange)
    local idx = 1
    for i, o in ipairs(options) do if o == default then idx = i; break end end
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 130, 0, 22)
    btn.Position = UDim2.new(1, -140, 0.5, -11)
    btn.BackgroundColor3 = Color3.fromRGB(35,35,35)
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = row
    makeCorner(btn, 4)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -12, 1, 0)
    lbl.Position = UDim2.new(0, 6, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = tostring(options[idx])
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.TextColor3 = Color3.fromRGB(255,255,255)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = btn
    local arrow = Instance.new("TextLabel")
    arrow.Size = UDim2.new(0, 12, 1, 0)
    arrow.Position = UDim2.new(1, -14, 0, 0)
    arrow.BackgroundTransparency = 1
    arrow.Text = "▾"
    arrow.Font = Enum.Font.Gotham
    arrow.TextSize = 10
    arrow.TextColor3 = Color3.fromRGB(180,180,180)
    arrow.Parent = btn
    local function cycle()
        idx = idx + 1
        if idx > #options then idx = 1 end
        lbl.Text = tostring(options[idx])
        if onChange then onChange(options[idx]) end
    end
    btn.MouseButton1Click:Connect(cycle)
    return options[idx]
end

local function makeInput(row, default, onChange)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0, 130, 0, 22)
    box.Position = UDim2.new(1, -140, 0.5, -11)
    box.BackgroundColor3 = Color3.fromRGB(35,35,35)
    box.BorderSizePixel = 0
    box.Text = tostring(default)
    box.Font = Enum.Font.Code
    box.TextSize = 11
    box.TextColor3 = Color3.fromRGB(255,255,255)
    box.ClearTextOnFocus = false
    box.Parent = row
    makeCorner(box, 4)
    box.FocusLost:Connect(function()
        if onChange then onChange(box.Text) end
    end)
    return box
end

-- Settings items
local safeMode = true
local r1 = makeSettingRow("Safe Mode")
makeToggle(r1, true, function(v) safeMode = v end)

local msaaValue = "0"
local r2 = makeSettingRow("Force MSAA samples")
makeDropdown(r2, {"0","1","2","4"}, "0", function(v) msaaValue = v end)

local gfxValue = "1"
local r3 = makeSettingRow("Force Graphics Quality")
makeDropdown(r3, {"1","2","3","4","5","6","7","8","9","10"}, "1", function(v) gfxValue = v end)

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

-- Apply button
local r8 = Instance.new("Frame")
r8.Size = UDim2.new(1, -4, 0, 30)
r8.BackgroundTransparency = 1
r8.Parent = settingsScroll

local applySetBtn = Instance.new("TextButton")
applySetBtn.Size = UDim2.new(1, 0, 1, 0)
applySetBtn.BackgroundColor3 = Color3.fromRGB(255,255,255)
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
applySetLbl.TextColor3 = Color3.fromRGB(0,0,0)
applySetLbl.Parent = applySetBtn

-- ====== TAB ANIMATION ======
local currentTab = 1
local function setTab(idx)
    if idx == currentTab then return end
    currentTab = idx

    -- Slide indicator
    TweenService:Create(tabIndicator, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Position = idx == 1 and UDim2.new(0, 2, 0, 2) or UDim2.new(0.5, 2, 0, 2)
    }):Play()

    -- Fade + slide pages
    local showPage = idx == 1 and fflagsPage or settingsPage
    local hidePage = idx == 1 and settingsPage or fflagsPage

    if hidePage.Visible then
        hidePage.Visible = false
    end
    showPage.Visible = true
    showPage.Position = UDim2.new(0, 12 + (idx == 1 and -8 or 8), 0, 80)
    TweenService:Create(showPage, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 12, 0, 80)
    }):Play()

    fflagsTabLbl.TextColor3 = idx == 1 and Color3.fromRGB(255,255,255) or Color3.fromRGB(150,150,150)
    settingsTabLbl.TextColor3 = idx == 2 and Color3.fromRGB(255,255,255) or Color3.fromRGB(150,150,150)
end
fflagsTab.MouseButton1Click:Connect(function() setTab(1) end)
settingsTab.MouseButton1Click:Connect(function() setTab(2) end)
setTab(1)

-- ====== TOAST ======
local toastFrame = Instance.new("Frame")
toastFrame.Size = UDim2.new(0, 200, 0, 30)
toastFrame.Position = UDim2.new(0.5, -100, 1, 10)
toastFrame.BackgroundColor3 = Color3.fromRGB(0,0,0)
toastFrame.BorderSizePixel = 0
toastFrame.Visible = false
toastFrame.ZIndex = 100
toastFrame.Parent = window
makeCorner(toastFrame, 6)

local toastStroke = Instance.new("UIStroke")
toastStroke.Thickness = 1
toastStroke.Color = Color3.fromRGB(120,220,140)
toastStroke.Transparency = 0.3
toastStroke.Parent = toastFrame

local toastLbl = Instance.new("TextLabel")
toastLbl.Size = UDim2.new(1, -16, 1, 0)
toastLbl.Position = UDim2.new(0, 8, 0, 0)
toastLbl.BackgroundTransparency = 1
toastLbl.Text = ""
toastLbl.Font = Enum.Font.GothamBold
toastLbl.TextSize = 11
toastLbl.TextColor3 = Color3.fromRGB(120,220,140)
toastLbl.TextWrapped = true
toastLbl.ZIndex = 101
toastLbl.Parent = toastFrame

local toastTween
local toastToken = 0
local function showToast(text, color)
    toastToken = toastToken + 1
    local myToken = toastToken
    if toastTween then pcall(function() toastTween:Cancel() end) end
    toastLbl.Text = text
    toastLbl.TextColor3 = color
    toastStroke.Color = color
    toastFrame.Visible = true
    toastFrame.Position = UDim2.new(0.5, -100, 1, 10)
    TweenService:Create(toastFrame, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -100, 1, -40)
    }):Play()
    task.delay(2.2, function()
        if myToken == toastToken and toastFrame.Visible then
            toastTween = TweenService:Create(toastFrame, TweenInfo.new(0.22), {
                Position = UDim2.new(0.5, -100, 1, 10)
            })
            toastTween:Play()
            toastTween.Completed:Wait()
            if myToken == toastToken then toastFrame.Visible = false end
        end
    end)
end

-- ====== BUTTON ANIMATIONS ======
local function pulseButton(btn)
    local tween = TweenService:Create(btn, TweenInfo.new(0.1), {
        Size = UDim2.new(btn.Size.X.Scale, btn.Size.X.Offset - 3, btn.Size.Y.Scale, btn.Size.Y.Offset - 2)
    })
    tween:Play()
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
    sh.BackgroundColor3 = Color3.fromRGB(255,255,255)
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
    showToast("cleared", Color3.fromRGB(180,180,180))
end)

applyBtn.MouseButton1Click:Connect(function()
    pulseButton(applyBtn)
    shimmerButton(applyBtn)

    if not hasSetFFlag then
        showToast("setfflag not supported", Color3.fromRGB(255,90,90))
        return
    end
    if inputBox.Text == "" then
        showToast("input is empty", Color3.fromRGB(255,90,90))
        return
    end

    local flags, err, warnings = parseInput(inputBox.Text, safeMode)
    if not flags then
        showToast(err or "parse error", Color3.fromRGB(255,90,90))
        return
    end

    local count = 0
    for _ in pairs(flags) do count = count + 1 end

    local ok, inactive, unknown, failedSet = applyFlags(flags)

    -- Kiểm tra kết quả thực tế
    if failedSet and next(failedSet) ~= nil then
        local first
        for k in pairs(failedSet) do first = k; break end
        showToast("UNSUPPORTED FFLAG: " .. tostring(first), Color3.fromRGB(255,90,90))
    elseif inactive and inactive > 0 then
        showToast("INACTIVE: " .. inactive .. "/" .. count .. " not applied (executor blocked)", Color3.fromRGB(255,150,60))
    elseif unknown and unknown > 0 and ok == 0 then
        showToast("UNVERIFIED (" .. count .. " set, no getfflag to check)", Color3.fromRGB(255,210,80))
    else
        showToast("fflags applied ✓ " .. ok .. "/" .. count, Color3.fromRGB(120,220,140))
    end

    -- Nếu có warning, log nhẹ sau toast (chỉ dòng đầu)
    if warnings and #warnings > 0 and not (inactive and inactive > 0) then
        task.delay(2.4, function()
            showToast(warnings[1], Color3.fromRGB(255,180,100))
        end)
    end
end)

applySetBtn.MouseButton1Click:Connect(function()
    pulseButton(applySetBtn)
    shimmerButton(applySetBtn)

    if not hasSetFFlag then
        showToast("setfflag not supported", Color3.fromRGB(255,90,90))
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
        showToast("UNSUPPORTED setting", Color3.fromRGB(255,90,90))
    elseif inactive and inactive > 0 then
        showToast("settings INACTIVE: " .. inactive .. " not applied", Color3.fromRGB(255,150,60))
    else
        showToast("settings applied ✓", Color3.fromRGB(120,220,140))
    end
end)

-- ============================================
-- DRAG WINDOW (FIXED)
-- ============================================
-- Drag bằng titleText và credit — không bị buttons nuốt event
local draggingWin = false
local dragWinStart = Vector2.new(0, 0)
local winStartPos = UDim2.new(0, 0, 0, 0)

local function startDrag(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingWin = true
        dragWinStart = input.Position
        winStartPos = window.Position
    end
end

titleText.InputBegan:Connect(startDrag)
credit.InputBegan:Connect(startDrag)
betaBadge.InputBegan:Connect(startDrag)
divider1.InputBegan:Connect(startDrag)

UserInputService.InputChanged:Connect(function(i)
    if draggingWin and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragWinStart
        window.Position = UDim2.new(
            winStartPos.X.Scale, winStartPos.X.Offset + d.X,
            winStartPos.Y.Scale, winStartPos.Y.Offset + d.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        draggingWin = false
    end
end)

-- ============================================
-- MINIMIZE (Redz style)
-- ============================================
local miniIcon = Instance.new("TextButton")
miniIcon.Size = UDim2.new(0, 44, 0, 44)
miniIcon.Position = UDim2.new(1, -60, 1, -60)
miniIcon.BackgroundColor3 = Color3.fromRGB(0,0,0)
miniIcon.BackgroundTransparency = 0.1
miniIcon.BorderSizePixel = 0
miniIcon.Text = ""
miniIcon.AutoButtonColor = false
miniIcon.Visible = false
miniIcon.Parent = mainGui
makeCorner(miniIcon, 22)

local miniIconStroke = Instance.new("UIStroke")
miniIconStroke.Thickness = 1
miniIconStroke.Color = Color3.fromRGB(255,255,255)
miniIconStroke.Transparency = 0.5
miniIconStroke.Parent = miniIcon

local miniIconLabel = Instance.new("TextLabel")
miniIconLabel.Size = UDim2.new(1, 0, 1, 0)
miniIconLabel.BackgroundTransparency = 1
miniIconLabel.Text = "⚡"
miniIconLabel.Font = Enum.Font.Gotham
miniIconLabel.TextSize = 20
miniIconLabel.TextColor3 = Color3.fromRGB(255,255,255)
miniIconLabel.Parent = miniIcon

local miniMoved = false
local dragMiniStart, miniStartPos
miniIcon.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        miniMoved = false
        dragMiniStart = i.Position
        miniStartPos = miniIcon.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if dragMiniStart and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragMiniStart
        if math.abs(d.X) > 3 or math.abs(d.Y) > 3 then
            miniMoved = true
            miniIcon.Position = UDim2.new(
                miniStartPos.X.Scale, miniStartPos.X.Offset + d.X,
                miniStartPos.Y.Scale, miniStartPos.Y.Offset + d.Y
            )
        end
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragMiniStart = nil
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
-- COUNTER FPS/PING
-- ============================================
local counterGui = Instance.new("ScreenGui")
counterGui.Name = "FFlagCounter_" .. tostring(math.random(100000,999999))
counterGui.ResetOnSpawn = false
counterGui.IgnoreGuiInset = true
counterGui.DisplayOrder = 2147483647
counterGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() counterGui.Parent = uiParent end)

local counter = Instance.new("Frame")
counter.Size = UDim2.new(0, 130, 0, 46)
counter.Position = UDim2.new(1, -150, 0, 16)
counter.BackgroundColor3 = Color3.fromRGB(0,0,0)
counter.BackgroundTransparency = 0.08
counter.BorderSizePixel = 0
counter.Active = true
counter.Parent = counterGui
makeCorner(counter, 10)

local counterScale = Instance.new("UIScale")
counterScale.Scale = scaleFactor
counterScale.Parent = counter

local counterStroke = Instance.new("UIStroke")
counterStroke.Thickness = 1
counterStroke.Color = Color3.fromRGB(255,255,255)
counterStroke.Transparency = 0.6
counterStroke.Parent = counter

local cSwitchBg = Instance.new("Frame")
cSwitchBg.Size = UDim2.new(0, 24, 0, 12)
cSwitchBg.Position = UDim2.new(1, -30, 0, 5)
cSwitchBg.BackgroundColor3 = Color3.fromRGB(255,255,255)
cSwitchBg.BorderSizePixel = 0
cSwitchBg.Parent = counter
makeCorner(cSwitchBg, 999)

local cSwitchKnob = Instance.new("Frame")
cSwitchKnob.Size = UDim2.new(0, 8, 0, 8)
cSwitchKnob.Position = UDim2.new(1, -10, 0.5, -4)
cSwitchKnob.BackgroundColor3 = Color3.fromRGB(0,0,0)
cSwitchKnob.BorderSizePixel = 0
cSwitchKnob.Parent = cSwitchBg
makeCorner(cSwitchKnob, 999)

local cSwitchBtn = Instance.new("TextButton")
cSwitchBtn.Size = UDim2.new(1,0,1,0)
cSwitchBtn.BackgroundTransparency = 1
cSwitchBtn.Text = ""
cSwitchBtn.Parent = cSwitchBg

local fpsRow = Instance.new("Frame")
fpsRow.Size = UDim2.new(1, -12, 0, 16)
fpsRow.Position = UDim2.new(0, 6, 0, 22)
fpsRow.BackgroundTransparency = 1
fpsRow.Parent = counter

local fpsIcon = Instance.new("TextLabel")
fpsIcon.Size = UDim2.new(0, 12, 1, 0)
fpsIcon.BackgroundTransparency = 1
fpsIcon.Text = "⚡"
fpsIcon.Font = Enum.Font.Gotham
fpsIcon.TextSize = 10
fpsIcon.TextColor3 = Color3.fromRGB(255,255,255)
fpsIcon.TextXAlignment = Enum.TextXAlignment.Left
fpsIcon.Parent = fpsRow

local fpsV = Instance.new("TextLabel")
fpsV.Size = UDim2.new(0, 60, 1, 0)
fpsV.Position = UDim2.new(1, -60, 0, 0)
fpsV.BackgroundTransparency = 1
fpsV.Text = "--"
fpsV.Font = Enum.Font.GothamBold
fpsV.TextSize = 11
fpsV.TextColor3 = Color3.fromRGB(255,255,255)
fpsV.TextXAlignment = Enum.TextXAlignment.Right
fpsV.Parent = fpsRow

local pingRow = Instance.new("Frame")
pingRow.Size = UDim2.new(1, -12, 0, 16)
pingRow.Position = UDim2.new(0, 6, 0, 4)
pingRow.BackgroundTransparency = 1
pingRow.Parent = counter

local pingIcon = Instance.new("TextLabel")
pingIcon.Size = UDim2.new(0, 12, 1, 0)
pingIcon.BackgroundTransparency = 1
pingIcon.Text = "📶"
pingIcon.Font = Enum.Font.Gotham
pingIcon.TextSize = 9
pingIcon.TextColor3 = Color3.fromRGB(255,255,255)
pingIcon.TextXAlignment = Enum.TextXAlignment.Left
pingIcon.Parent = pingRow

local pingV = Instance.new("TextLabel")
pingV.Size = UDim2.new(0, 60, 1, 0)
pingV.Position = UDim2.new(1, -60, 0, 0)
pingV.BackgroundTransparency = 1
pingV.Text = "--"
pingV.Font = Enum.Font.GothamBold
pingV.TextSize = 11
pingV.TextColor3 = Color3.fromRGB(255,255,255)
pingV.TextXAlignment = Enum.TextXAlignment.Right
pingV.Parent = pingRow

local counterOn = true
local function setCounterSwitch(on)
    counterOn = on
    if on then
        TweenService:Create(cSwitchBg, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(255,255,255)}):Play()
        TweenService:Create(cSwitchKnob, TweenInfo.new(0.2), {
            Position = UDim2.new(1, -10, 0.5, -4),
            BackgroundColor3 = Color3.fromRGB(0,0,0)
        }):Play()
    else
        TweenService:Create(cSwitchBg, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(45,45,45)}):Play()
        TweenService:Create(cSwitchKnob, TweenInfo.new(0.2), {
            Position = UDim2.new(0, 2, 0.5, -4),
            BackgroundColor3 = Color3.fromRGB(180,180,180)
        }):Play()
        fpsV.Text = "--"
        pingV.Text = "--"
    end
end
cSwitchBtn.MouseButton1Click:Connect(function() setCounterSwitch(not counterOn) end)

local draggingC, dragCStart, cStartPos
counter.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        draggingC = true
        dragCStart = i.Position
        cStartPos = counter.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if draggingC and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragCStart
        counter.Position = UDim2.new(
            cStartPos.X.Scale, cStartPos.X.Offset + d.X,
            cStartPos.Y.Scale, cStartPos.Y.Offset + d.Y
        )
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        draggingC = false
    end
end)

local frames = 0
RunService.RenderStepped:Connect(function() frames = frames + 1 end)

task.spawn(function()
    while counterGui.Parent do
        task.wait(1)
        if counterOn then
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

print("[FFlag Injector v3] Loaded — by @realz29001")