-- ============================================
-- FFlag Injector — by @realz29001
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
-- HELPERS
-- ============================================
local function makeCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function makeIconBtn(parent, glyph, sizePx, posUDim2, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, sizePx, 0, sizePx)
    btn.Position = posUDim2
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = parent
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = glyph
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = math.floor(sizePx * 0.7)
    lbl.TextColor3 = color or Color3.fromRGB(255,255,255)
    lbl.TextXAlignment = Enum.TextXAlignment.Center
    lbl.TextYAlignment = Enum.TextYAlignment.Center
    lbl.Parent = btn
    return btn, lbl
end

-- ============================================
-- PARSER — hỗ trợ JSON và key = value
-- ============================================
local function parseInput(input)
    if not input or input == "" then return nil, "Empty input" end

    -- Thử parse JSON trước
    local ok, decoded = pcall(function()
        return HttpService:JSONDecode(input)
    end)
    if ok and type(decoded) == "table" then
        local result = {}
        for k, v in pairs(decoded) do
            result[tostring(k)] = tostring(v)
        end
        return result, nil
    end

    -- Fallback: parse key = value hoặc key=value
    local result = {}
    local count = 0
    for line in input:gmatch("[^\r\n]+") do
        line = line:gsub("^%s+", ""):gsub("%s+$", "")
        if line ~= "" and not line:match("^%-%-") then
            -- Bỏ dấu phẩy/ngoặc nếu user paste từ JSON không chuẩn
            line = line:gsub(",", ""):gsub("^{", ""):gsub("}$", "")
            line = line:gsub('^"', ""):gsub('"$', "")
            line = line:gsub("^%s+", ""):gsub("%s+$", "")

            local k, v = line:match('^"?(.-)"?%s*[:=]%s*"?(.-)"?$')
            if k and v then
                k = k:gsub('^"', ""):gsub('"$', "")
                v = v:gsub('^"', ""):gsub('"$', "")
                if k ~= "" and v ~= "" then
                    result[k] = v
                    count = count + 1
                end
            end
        end
    end
    if count == 0 then return nil, "No valid flags found" end
    return result, nil
end

-- ============================================
-- APPLY FLAGS
-- ============================================
local function applyFlags(flagsTable)
    if not hasSetFFlag then
        return 0, { ["__executor__"] = "setfflag not supported by this executor" }
    end

    local ok, failed = 0, {}

    for k, v in pairs(flagsTable) do
        local success = pcall(function()
            setfflag(k, tostring(v))
        end)

        if success then
            -- Verify bằng getfflag nếu có
            if hasGetFFlag then
                local check = pcall(function() return getfflag(k) end)
                if not check then
                    failed[k] = "setfflag returned but getfflag failed"
                else
                    ok = ok + 1
                end
            else
                ok = ok + 1
            end
        else
            failed[k] = "setfflag raised error"
        end
    end

    return ok, failed
end

-- ============================================
-- MAIN UI
-- ============================================
local mainGui = Instance.new("ScreenGui")
mainGui.Name = "FFlagInjector_" .. tostring(math.random(100000, 999999))
mainGui.ResetOnSpawn = false
mainGui.IgnoreGuiInset = true
mainGui.DisplayOrder = 2147483647
mainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() mainGui.Parent = uiParent end)

-- Window chính
local window = Instance.new("Frame")
window.Name = "Window"
window.Size = UDim2.new(0, 460, 0, 420)
window.Position = UDim2.new(0.5, -230, 0.5, -210)
window.BackgroundColor3 = Color3.fromRGB(0,0,0)
window.BackgroundTransparency = 0.05
window.BorderSizePixel = 0
window.Active = true
window.Parent = mainGui
makeCorner(window, 10)

local windowStroke = Instance.new("UIStroke")
windowStroke.Thickness = 1
windowStroke.Color = Color3.fromRGB(255,255,255)
windowStroke.Transparency = 0.75
windowStroke.Parent = window

local windowScale = Instance.new("UIScale")
windowScale.Scale = 1
windowScale.Parent = window

-- ====== TITLE BAR ======
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 36)
titleBar.Position = UDim2.new(0, 0, 0, 0)
titleBar.BackgroundColor3 = Color3.fromRGB(0,0,0)
titleBar.BackgroundTransparency = 1
titleBar.BorderSizePixel = 0
titleBar.Parent = window

-- Title text
local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(0, 140, 1, 0)
titleText.Position = UDim2.new(0, 12, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "FFlag Injector"
titleText.Font = Enum.Font.GothamBold
titleText.TextSize = 14
titleText.TextColor3 = Color3.fromRGB(255,255,255)
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

-- BETA badge
local betaBadge = Instance.new("Frame")
betaBadge.Size = UDim2.new(0, 36, 0, 15)
betaBadge.Position = UDim2.new(0, 152, 0.5, -7.5)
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

-- Credit
local credit = Instance.new("TextLabel")
credit.Size = UDim2.new(0, 160, 1, 0)
credit.Position = UDim2.new(0, 196, 0, 0)
credit.BackgroundTransparency = 1
credit.Text = "by @realz29001"
credit.Font = Enum.Font.Gotham
credit.TextSize = 10
credit.TextColor3 = Color3.fromRGB(140,140,140)
credit.TextXAlignment = Enum.TextXAlignment.Left
credit.Parent = titleBar

-- Window controls (minimize / close) — giống Redz Hub
local minimizeBtn, minLbl = makeIconBtn(
    titleBar, "−", 22, UDim2.new(1, -56, 0.5, -11),
    Color3.fromRGB(200,200,200)
)
local closeBtn, closeLbl = makeIconBtn(
    titleBar, "×", 22, UDim2.new(1, -30, 0.5, -11),
    Color3.fromRGB(255,255,255)
)

-- Divider
local divider1 = Instance.new("Frame")
divider1.Size = UDim2.new(1, 0, 0, 1)
divider1.Position = UDim2.new(0, 0, 0, 36)
divider1.BackgroundColor3 = Color3.fromRGB(255,255,255)
divider1.BackgroundTransparency = 0.85
divider1.BorderSizePixel = 0
divider1.Parent = window

-- ====== INPUT AREA ======
local inputLabel = Instance.new("TextLabel")
inputLabel.Size = UDim2.new(1, -24, 0, 16)
inputLabel.Position = UDim2.new(0, 12, 0, 44)
inputLabel.BackgroundTransparency = 1
inputLabel.Text = "FFLAGS (JSON or key = value, one per line)"
inputLabel.Font = Enum.Font.GothamBold
inputLabel.TextSize = 10
inputLabel.TextColor3 = Color3.fromRGB(160,160,160)
inputLabel.TextXAlignment = Enum.TextXAlignment.Left
inputLabel.Parent = window

-- Scroll + TextBox
local inputScroll = Instance.new("ScrollingFrame")
inputScroll.Size = UDim2.new(1, -24, 0, 220)
inputScroll.Position = UDim2.new(0, 12, 0, 62)
inputScroll.BackgroundColor3 = Color3.fromRGB(10,10,10)
inputScroll.BackgroundTransparency = 0
inputScroll.BorderSizePixel = 0
inputScroll.ScrollBarThickness = 4
inputScroll.ScrollBarImageColor3 = Color3.fromRGB(255,255,255)
inputScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
inputScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
inputScroll.Parent = window
makeCorner(inputScroll, 6)

local inputBox = Instance.new("TextBox")
inputBox.Size = UDim2.new(1, -12, 0, 0)
inputBox.Position = UDim2.new(0, 6, 0, 6)
inputBox.BackgroundTransparency = 1
inputBox.Text = ""
inputBox.PlaceholderText = '{\n  "DFIntTaskSchedulerTargetFps": "999999",\n  "FFlagDebugSkyGray": "True"\n}'
inputBox.PlaceholderColor3 = Color3.fromRGB(80,80,80)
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

-- ====== STATUS / LOG ======
local statusFrame = Instance.new("Frame")
statusFrame.Size = UDim2.new(1, -24, 0, 52)
statusFrame.Position = UDim2.new(0, 12, 0, 288)
statusFrame.BackgroundColor3 = Color3.fromRGB(10,10,10)
statusFrame.BorderSizePixel = 0
statusFrame.Parent = window
makeCorner(statusFrame, 6)

local statusScroll = Instance.new("ScrollingFrame")
statusScroll.Size = UDim2.new(1, -12, 1, -12)
statusScroll.Position = UDim2.new(0, 6, 0, 6)
statusScroll.BackgroundTransparency = 1
statusScroll.BorderSizePixel = 0
statusScroll.ScrollBarThickness = 3
statusScroll.ScrollBarImageColor3 = Color3.fromRGB(180,180,180)
statusScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
statusScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
statusScroll.Parent = statusFrame

local statusList = Instance.new("UIListLayout")
statusList.Padding = UDim.new(0, 2)
statusList.SortOrder = Enum.SortOrder.LayoutOrder
statusList.Parent = statusScroll

local function logMessage(text, color)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -4, 0, 12)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 10
    lbl.TextColor3 = color or Color3.fromRGB(200,200,200)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = statusScroll
    -- Auto scroll xuống
    task.defer(function()
        statusScroll.CanvasPosition = Vector2.new(0, statusScroll.AbsoluteCanvasSize.Y)
    end)
end

logMessage("Ready. Paste FFLAGS and press Apply.", Color3.fromRGB(160,160,160))

-- ====== BUTTONS ======
local btnFrame = Instance.new("Frame")
btnFrame.Size = UDim2.new(1, -24, 0, 32)
btnFrame.Position = UDim2.new(0, 12, 1, -46)
btnFrame.BackgroundTransparency = 1
btnFrame.Parent = window

local function makeButton(text, xPos, xSize, color, textColor)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(xSize, -6, 1, 0)
    btn.Position = UDim2.new(xPos, 3, 0, 0)
    btn.BackgroundColor3 = color
    btn.BackgroundTransparency = 0.05
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = btnFrame
    makeCorner(btn, 6)

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(255,255,255)
    stroke.Transparency = 0.75
    stroke.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextColor3 = textColor or Color3.fromRGB(255,255,255)
    lbl.Parent = btn
    return btn, lbl, stroke
end

local clearBtn, clearLbl, clearStroke = makeButton(
    "CLEAR", 0, 0.32,
    Color3.fromRGB(30,30,30),
    Color3.fromRGB(255,255,255)
)

local applyBtn, applyLbl, applyStroke = makeButton(
    "APPLY FFLAGS", 0.32, 0.68,
    Color3.fromRGB(255,255,255),
    Color3.fromRGB(0,0,0)
)

-- Button logic
clearBtn.MouseButton1Click:Connect(function()
    inputBox.Text = ""
    logMessage("Cleared input.", Color3.fromRGB(160,160,160))
end)

applyBtn.MouseButton1Click:Connect(function()
    if not hasSetFFlag then
        logMessage("ERROR: executor has no setfflag.", Color3.fromRGB(255,90,90))
        return
    end

    local input = inputBox.Text
    if input == "" then
        logMessage("ERROR: input is empty.", Color3.fromRGB(255,90,90))
        return
    end

    local flags, parseErr = parseInput(input)
    if not flags then
        logMessage("ERROR: " .. parseErr, Color3.fromRGB(255,90,90))
        return
    end

    local count = 0
    for _ in pairs(flags) do count = count + 1 end
    logMessage("Applying " .. count .. " flags...", Color3.fromRGB(180,180,180))

    local ok, failed = applyFlags(flags)

    if ok and ok > 0 then
        logMessage("Applied " .. ok .. " / " .. count .. " flags OK.", Color3.fromRGB(120,220,140))
    end
    if failed then
        for k, reason in pairs(failed) do
            if k == "__executor__" then
                logMessage("UNSUPPORTED: executor does not support setfflag.", Color3.fromRGB(255,90,90))
            else
                logMessage("UNSUPPORTED FFLAG: " .. k, Color3.fromRGB(255,90,90))
            end
        end
    end
    if not failed or next(failed) == nil then
        logMessage("All flags applied successfully.", Color3.fromRGB(120,220,140))
    end
end)

-- ====== DRAG WINDOW ======
local draggingWin, dragWinStart, winStartPos
titleBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        draggingWin = true
        dragWinStart = i.Position
        winStartPos = window.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if draggingWin then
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

-- ====== MINIMIZE / CLOSE (giống Redz Hub) ======
local minimized = false

-- Icon nhỏ khi minimize (giống Redz Hub)
local miniIcon = Instance.new("TextButton")
miniIcon.Size = UDim2.new(0, 40, 0, 40)
miniIcon.Position = UDim2.new(1, -56, 1, -56)
miniIcon.BackgroundColor3 = Color3.fromRGB(0,0,0)
miniIcon.BackgroundTransparency = 0.1
miniIcon.BorderSizePixel = 0
miniIcon.Text = ""
miniIcon.AutoButtonColor = false
miniIcon.Visible = false
miniIcon.Parent = mainGui
makeCorner(miniIcon, 20)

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
miniIconLabel.TextSize = 18
miniIconLabel.TextColor3 = Color3.fromRGB(255,255,255)
miniIconLabel.Parent = miniIcon

-- Drag mini icon
local draggingMini, dragMiniStart, miniStartPos
miniIcon.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragMiniStart = i.Position
        miniStartPos = miniIcon.Position
        draggingMini = false
        -- Detect drag vs click
        task.delay(0.15, function()
            if dragMiniStart and not draggingMini then
                -- vẫn giữ để click
            end
        end)
    end
end)

local miniMoved = false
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

local function minimize()
    minimized = true
    window.Visible = false
    miniIcon.Visible = true
end

local function restore()
    minimized = false
    window.Visible = true
    miniIcon.Visible = false
end

miniIcon.MouseButton1Click:Connect(function()
    if not miniMoved then
        restore()
    end
end)

minimizeBtn.MouseButton1Click:Connect(minimize)
closeBtn.MouseButton1Click:Connect(function()
    mainGui:Destroy()
end)

-- ============================================
-- COUNTER FPS/PING (nhỏ gọn, có switch)
-- ============================================
local counterGui = Instance.new("ScreenGui")
counterGui.Name = "FFlagCounter_" .. tostring(math.random(100000, 999999))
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

local counterStroke = Instance.new("UIStroke")
counterStroke.Thickness = 1
counterStroke.Color = Color3.fromRGB(255,255,255)
counterStroke.Transparency = 0.6
counterStroke.Parent = counter

-- Switch nhỏ góc phải trên
local cSwitchBg = Instance.new("Frame")
cSwitchBg.Size = UDim2.new(0, 24, 0, 12)
cSwitchBg.Position = UDim2.new(1, -30, 0, 5)
cSwitchBg.BackgroundColor3 = Color3.fromRGB(45,45,45)
cSwitchBg.BorderSizePixel = 0
cSwitchBg.Parent = counter
makeCorner(cSwitchBg, 999)

local cSwitchKnob = Instance.new("Frame")
cSwitchKnob.Size = UDim2.new(0, 8, 0, 8)
cSwitchKnob.Position = UDim2.new(0, 2, 0.5, -4)
cSwitchKnob.BackgroundColor3 = Color3.fromRGB(180,180,180)
cSwitchKnob.BorderSizePixel = 0
cSwitchKnob.Parent = cSwitchBg
makeCorner(cSwitchKnob, 999)

local cSwitchBtn = Instance.new("TextButton")
cSwitchBtn.Size = UDim2.new(1,0,1,0)
cSwitchBtn.BackgroundTransparency = 1
cSwitchBtn.Text = ""
cSwitchBtn.Parent = cSwitchBg

-- FPS row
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

-- PING row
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

-- Counter switch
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
setCounterSwitch(true)

-- Drag counter
local draggingC, dragCStart, cStartPos
counter.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        draggingC = true
        dragCStart = i.Position
        cStartPos = counter.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if draggingC then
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

-- FPS/Ping loop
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

print("[FFlag Injector] Loaded — by @realz29001")