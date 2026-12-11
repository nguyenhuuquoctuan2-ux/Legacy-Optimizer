--==============================================================
--  FFlag Injector V1.0                            [ beta ]
--  by@realz29001 on tiktok
--  theme: black / white + glow  |  setfflag engine
--==============================================================

local cloneref       = cloneref or function(o) return o end
local Players        = cloneref(game:GetService("Players"))
local TweenService   = cloneref(game:GetService("TweenService"))
local RunService     = cloneref(game:GetService("RunService"))
local UIS            = cloneref(game:GetService("UserInputService"))
local HttpService    = cloneref(game:GetService("HttpService"))
local Lighting       = cloneref(game:GetService("Lighting"))

local function ENV()
    return (getgenv and getgenv()) or _G
end

pcall(function()
    local old = ENV().FFlagInjectorV1
    if old and typeof(old) == "Instance" then old:Destroy() end
end)

local C = {
    bg     = Color3.fromRGB(9, 9, 9),
    panel  = Color3.fromRGB(16, 16, 16),
    panel2 = Color3.fromRGB(24, 24, 24),
    white  = Color3.fromRGB(255, 255, 255),
    sub    = Color3.fromRGB(150, 150, 150),
    dim    = Color3.fromRGB(92, 92, 92),
}

local function new(class, props)
    local inst = Instance.new(class)
    for k, v in next, (props or {}) do
        inst[k] = v
    end
    return inst
end

local parent
do
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then
        parent = hui
    else
        local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
        parent = (ok2 and cg) or Players.LocalPlayer:WaitForChild("PlayerGui")
    end
end

local gui = new("ScreenGui", {
    Name = "FFlagInjectorV1",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 99999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    Parent = parent,
})
ENV().FFlagInjectorV1 = gui

--==================== NOTIFICATIONS ====================--

local notifHolder = new("Frame", {
    Name = "Notify",
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -16),
    Size = UDim2.fromOffset(320, 1),
    BackgroundTransparency = 1,
    ZIndex = 80,
    Parent = gui,
})

new("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    Padding = UDim.new(0, 6),
    Parent = notifHolder,
})

local function notify(text, kind)
    local err = (kind == "err")
    local bg  = err and C.white or C.bg
    local fg  = err and C.bg or C.white

    local toast = new("CanvasGroup", {
        Size = UDim2.fromOffset(300, 34),
        BackgroundColor3 = bg,
        BorderSizePixel = 0,
        GroupTransparency = 1,
        ZIndex = 81,
        Parent = notifHolder,
    })
    new("UICorner", { CornerRadius = UDim.new(0, 9), Parent = toast })
    new("UIStroke", {
        Color = C.white,
        Thickness = 1,
        Transparency = err and 1 or 0.55,
        Parent = toast,
    })
    new("TextLabel", {
        Size = UDim2.new(1, -24, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Text = tostring(text),
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = fg,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 82,
        Parent = toast,
    })

    TweenService:Create(toast, TweenInfo.new(0.18), { GroupTransparency = 0 }):Play()

    task.delay(2.6, function()
        if not toast.Parent then return end
        local out = TweenService:Create(toast, TweenInfo.new(0.25), { GroupTransparency = 1 })
        out:Play()
        out.Completed:Connect(function()
            if toast then toast:Destroy() end
        end)
    end)
end

--==================== FFLAG ENGINE ====================--

local function findFn(names)
    local tables = { ENV() }
    if _G ~= ENV() then
        table.insert(tables, _G)
    end
    for _, tbl in ipairs(tables) do
        for _, n in ipairs(names) do
            local fn = rawget(tbl, n)
            if type(fn) == "function" then
                return fn
            end
        end
    end
    return nil
end

local setfflag = findFn({ "setfflag", "SetFFlag", "setFFlag" })
local getfflag = findFn({ "getfflag", "GetFFlag", "getFFLag" })

local original = {}

local function normalize(v)
    local t = typeof(v)
    if t == "boolean" then
        return v and "True" or "False"
    elseif t == "number" then
        if v % 1 == 0 then
            return tostring(math.floor(v))
        end
        return tostring(v)
    elseif t == "string" then
        return v
    elseif t == "nil" then
        return "True"
    end
    return tostring(v)
end

local function applyFlag(name, value)
    if type(name) ~= "string" then
        return false
    end
    name = name:match("^%s*(.-)%s*$")
    if name == "" then
        return false
    end
    if not setfflag then
        return false
    end

    if original[name] == nil and getfflag then
        local ok, old = pcall(getfflag, name)
        if ok and old ~= nil then
            original[name] = old
        end
    end

    return pcall(setfflag, name, normalize(value))
end

local function parseFlags(text)
    text = tostring(text or "")
    if text:match("^%s*$") then
        return nil, "empty"
    end

    local ok, data = pcall(function()
        return HttpService:JSONDecode(text)
    end)
    if not ok or type(data) ~= "table" then
        return nil, "json"
    end

    local out = {}

    if #data > 0 then
        for _, item in ipairs(data) do
            if type(item) == "table" then
                local n = item.name or item.flag or item.Name or item.FFlag or item.key
                if type(n) ~= "string" then
                    return nil, "format"
                end
                local v = item.value
                if v == nil then
                    v = item.Value
                end
                out[#out + 1] = { n, v }
            elseif type(item) == "string" then
                out[#out + 1] = { item, "True" }
            end
        end
    else
        local keys = {}
        for k, _ in pairs(data) do
            if type(k) == "string" then
                keys[#keys + 1] = k
            end
        end
        table.sort(keys)
        for _, k in ipairs(keys) do
            out[#out + 1] = { k, data[k] }
        end
    end

    if #out == 0 then
        return nil, "empty"
    end
    return out
end

local function runFlags(text)
    local flags, err = parseFlags(text)
    if not flags then
        if err == "json" then
            notify("JSON sai cú pháp - kiểm tra ngoặc / dấu phẩy", "err")
        elseif err == "format" then
            notify('Thiếu "name" hoặc "value" trong file .json', "err")
        else
            notify("Chưa có fflag nào để chạy", "err")
        end
        return false
    end

    if not setfflag then
        notify("Executor không hỗ trợ setfflag", "err")
        return false
    end

    local okc, failc = 0, 0
    for _, p in ipairs(flags) do
        if applyFlag(p[1], p[2]) then
            okc = okc + 1
        else
            failc = failc + 1
        end
    end

    if okc > 0 then
        notify("Đã chạy " .. okc .. " fflag" .. (failc > 0 and (" | lỗi " .. failc) or ""), "ok")
    else
        notify("Ghi fflag thất bại - tên sai hoặc bị chặn", "err")
    end

    return okc > 0
end

local function setFpsCap(n)
    local g = ENV()
    local done = false
    for _, key in ipairs({ "setfpscap", "SetFpsCap", "setFPScap" }) do
        local fn = rawget(g, key)
        if type(fn) == "function" then
            if pcall(fn, n) then
                done = true
                break
            end
        end
    end
    if not done and setfflag then
        done = pcall(setfflag, "DFIntTaskSchedulerTargetFps", tostring(n))
    end
    return done
end

--==================== FPS COUNTER ====================--

local fpsHolder = new("Frame", {
    Name = "FpsCounter",
    Size = UDim2.fromOffset(126, 44),
    Position = UDim2.new(0, 14, 0, 66),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 0.42,
    Visible = false,
    ZIndex = 70,
    Parent = gui,
})
new("UICorner", { CornerRadius = UDim.new(0, 10), Parent = fpsHolder })
new("UIStroke", { Color = C.white, Thickness = 1, Transparency = 0.62, Parent = fpsHolder })

local fpsValue = new("TextLabel", {
    Size = UDim2.fromOffset(56, 18),
    Position = UDim2.fromOffset(10, 5),
    BackgroundTransparency = 1,
    Text = "0",
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextColor3 = C.white,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 71,
    Parent = fpsHolder,
})
new("TextLabel", {
    Size = UDim2.fromOffset(56, 12),
    Position = UDim2.fromOffset(10, 24),
    BackgroundTransparency = 1,
    Text = "FPS",
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextColor3 = C.sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 71,
    Parent = fpsHolder,
})
new("Frame", {
    Size = UDim2.new(0, 1, 0, 20),
    Position = UDim2.new(0, 64, 0, 12),
    BackgroundColor3 = C.white,
    BackgroundTransparency = 0.78,
    BorderSizePixel = 0,
    ZIndex = 71,
    Parent = fpsHolder,
})
local pingValue = new("TextLabel", {
    Size = UDim2.fromOffset(48, 18),
    Position = UDim2.fromOffset(72, 5),
    BackgroundTransparency = 1,
    Text = "0",
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextColor3 = C.white,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 71,
    Parent = fpsHolder,
})
new("TextLabel", {
    Size = UDim2.fromOffset(48, 12),
    Position = UDim2.fromOffset(72, 24),
    BackgroundTransparency = 1,
    Text = "PING",
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextColor3 = C.sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 71,
    Parent = fpsHolder,
})

local statsSvc
pcall(function() statsSvc = game:GetService("Stats") end)

local acc, count = 0, 0
local renderConn
renderConn = RunService.RenderStepped:Connect(function(dt)
    acc = acc + dt
    count = count + 1
    if acc >= 0.25 then
        local fps = math.floor(count / acc + 0.5)
        acc, count = 0, 0
        if fpsHolder.Visible then
            fpsValue.Text = tostring(fps)
            local ping = 0
            if statsSvc then
                pcall(function()
                    ping = math.floor(statsSvc.Network.ServerStatsItem["Data Ping"]:GetValue())
                end)
            end
            pingValue.Text = tostring(ping)
        end
    end
end)

--==================== HELPERS ====================--

local function makeDraggable(frame, area, getScale)
    local dragging, dragStart, startPos

    area.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging  = true
            dragStart = input.Position
            startPos  = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            local s = getScale and getScale() or 1
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X / s,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y / s
            )
        end
    end)
end

local function makeButton(par, text, pos, size, primary, onClick)
    local btn = new("TextButton", {
        Size = size,
        Position = pos,
        BackgroundColor3 = primary and C.white or C.panel2,
        BorderSizePixel = 0,
        Text = text,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = primary and C.bg or C.white,
        AutoButtonColor = false,
        ZIndex = 15,
        Parent = par,
    })
    new("UICorner", { CornerRadius = UDim.new(0, 8), Parent = btn })
    local st = new("UIStroke", {
        Color = C.white,
        Thickness = 1,
        Transparency = primary and 1 or 0.7,
        Parent = btn,
    })

    btn.MouseEnter:Connect(function()
        if primary then
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(226, 226, 226) }):Play()
        else
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = C.panel }):Play()
            st.Transparency = 0.4
        end
    end)
    btn.MouseLeave:Connect(function()
        if primary then
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = C.white }):Play()
        else
            TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundColor3 = C.panel2 }):Play()
            st.Transparency = 0.7
        end
    end)

    btn.MouseButton1Click:Connect(function()
        if onClick then
            task.spawn(onClick)
        end
    end)
    return btn
end

local function makeSwitch(par, pos, default, callback)
    local track = new("Frame", {
        Size = UDim2.fromOffset(42, 24),
        Position = pos,
        BackgroundColor3 = C.panel2,
        ZIndex = 15,
        Parent = par,
    })
    new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = track })
    local stroke = new("UIStroke", { Color = C.white, Thickness = 1, Transparency = 0.6, Parent = track })
    local knob = new("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = C.white,
        ZIndex = 16,
        Parent = track,
    })
    new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = knob })

    local btn = new("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        Parent = track,
    })

    local state = default and true or false

    local function render()
        local ti = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        if state then
            TweenService:Create(track, ti, { BackgroundColor3 = C.white }):Play()
            TweenService:Create(knob, ti, {
                Position = UDim2.fromOffset(21, 3),
                BackgroundColor3 = C.bg,
            }):Play()
            stroke.Transparency = 0.15
        else
            TweenService:Create(track, ti, { BackgroundColor3 = C.panel2 }):Play()
            TweenService:Create(knob, ti, {
                Position = UDim2.fromOffset(3, 3),
                BackgroundColor3 = C.white,
            }):Play()
            stroke.Transparency = 0.6
        end
    end

    render()

    btn.MouseButton1Click:Connect(function()
        state = not state
        render()
        if callback then
            task.spawn(function()
                pcall(callback, state)
            end)
        end
    end)

    return {
        get = function() return state end,
        set = function(v) state = v and true or false render() end,
    }
end

local function makeRow(par, y, title, desc)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        Position = UDim2.fromOffset(0, y),
        BackgroundTransparency = 1,
        ZIndex = 14,
        Parent = par,
    })
    new("TextLabel", {
        Size = UDim2.new(1, -250, 0, 16),
        Position = UDim2.fromOffset(0, 5),
        BackgroundTransparency = 1,
        Text = title,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = C.white,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 15,
        Parent = row,
    })
    new("TextLabel", {
        Size = UDim2.new(1, -250, 0, 14),
        Position = UDim2.fromOffset(0, 23),
        BackgroundTransparency = 1,
        Text = desc,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextColor3 = C.sub,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 15,
        Parent = row,
    })
    new("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = C.white,
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        ZIndex = 14,
        Parent = row,
    })
    return row
end

--==================== WINDOW ====================--

local root = new("Frame", {
    Name = "Root",
    Size = UDim2.fromOffset(480, 300),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    Visible = false,
    Parent = gui,
})

local uiScale = new("UIScale", { Scale = 1, Parent = root })

local function computeScale()
    local vp = Vector2.new(1280, 720)
    pcall(function()
        vp = workspace.CurrentCamera.ViewportSize
    end)
    local s = math.min(vp.X / 560, vp.Y / 380)
    uiScale.Scale = math.clamp(s, 0.6, 1)
end
computeScale()
pcall(function()
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(computeScale)
end)

for i = 1, 3 do
    local glow = new("Frame", {
        Size = UDim2.new(1, 10 * i, 1, 10 * i),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = C.white,
        BackgroundTransparency = 0.94 + i * 0.015,
        BorderSizePixel = 0,
        ZIndex = 4 - i,
        Parent = root,
    })
    new("UICorner", { CornerRadius = UDim.new(0, 16 + 4 * i), Parent = glow })
end

local win = new("Frame", {
    Name = "Window",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 10,
    Parent = root,
})
new("UICorner", { CornerRadius = UDim.new(0, 14), Parent = win })
new("UIStroke", { Color = C.white, Thickness = 1, Transparency = 0.55, Parent = win })

local sheen = new("Frame", {
    Size = UDim2.new(1, 0, 0, 96),
    BackgroundColor3 = C.white,
    BackgroundTransparency = 0.965,
    BorderSizePixel = 0,
    ZIndex = 11,
    Parent = win,
})
new("UICorner", { CornerRadius = UDim.new(0, 14), Parent = sheen })

-- top bar
local topBar = new("Frame", {
    Size = UDim2.new(1, 0, 0, 56),
    BackgroundTransparency = 1,
    ZIndex = 12,
    Parent = win,
})

local badge = new("Frame", {
    Size = UDim2.fromOffset(50, 20),
    Position = UDim2.fromOffset(16, 15),
    BackgroundColor3 = C.white,
    ZIndex = 13,
    Parent = topBar,
})
new("UICorner", { CornerRadius = UDim.new(0, 7), Parent = badge })
new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "beta",
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = C.bg,
    ZIndex = 14,
    Parent = badge,
})

new("TextLabel", {
    Size = UDim2.new(0, 230, 0, 18),
    Position = UDim2.fromOffset(74, 8),
    BackgroundTransparency = 1,
    Text = "FFlag Injector V1.0",
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextColor3 = C.white,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 13,
    Parent = topBar,
})

new("TextLabel", {
    Size = UDim2.new(0, 230, 0, 14),
    Position = UDim2.fromOffset(74, 27),
    BackgroundTransparency = 1,
    Text = "by@realz29001 on tiktok",
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = C.sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 13,
    Parent = topBar,
})

local function topBtn(text, xOffset)
    local b = new("TextButton", {
        Size = UDim2.fromOffset(22, 22),
        Position = UDim2.new(1, xOffset, 0, 17),
        BackgroundColor3 = C.white,
        BackgroundTransparency = 1,
        Text = text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = C.sub,
        AutoButtonColor = false,
        ZIndex = 15,
        Parent = topBar,
    })
    new("UICorner", { CornerRadius = UDim.new(0, 6), Parent = b })
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.15), { BackgroundTransparency = 0.85, TextColor3 = C.white }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.15), { BackgroundTransparency = 1, TextColor3 = C.sub }):Play()
    end)
    return b
end

local minBtn   = topBtn("-", -70)
local closeBtn = topBtn("X", -40)

makeDraggable(root, topBar, function() return uiScale.Scale end)

-- tabs
local tabDefs = {
    { name = "EDITOR",   x = 16,  w = 78 },
    { name = "SETTINGS", x = 100, w = 88 },
}
local tabBtns = {}

for _, def in ipairs(tabDefs) do
    local b = new("TextButton", {
        Size = UDim2.fromOffset(def.w, 30),
        Position = UDim2.fromOffset(def.x, 56),
        BackgroundTransparency = 1,
        Text = def.name,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = C.dim,
        AutoButtonColor = false,
        ZIndex = 13,
        Parent = win,
    })
    tabBtns[def.name] = b
end

local indicator = new("Frame", {
    Size = UDim2.new(0, 78, 0, 2),
    Position = UDim2.fromOffset(16, 84),
    BackgroundColor3 = C.white,
    BorderSizePixel = 0,
    ZIndex = 14,
    Parent = win,
})
new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = indicator })

local content = new("Frame", {
    Size = UDim2.new(1, -32, 0, 192),
    Position = UDim2.fromOffset(16, 94),
    BackgroundTransparency = 1,
    ZIndex = 13,
    Parent = win,
})

--==================== EDITOR PAGE ====================--

local editorPage = new("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Visible = true,
    ZIndex = 13,
    Parent = content,
})

local boxWrap = new("Frame", {
    Size = UDim2.new(1, 0, 0, 116),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
    ZIndex = 14,
    Parent = editorPage,
})
new("UICorner", { CornerRadius = UDim.new(0, 10), Parent = boxWrap })
new("UIStroke", { Color = C.white, Thickness = 1, Transparency = 0.78, Parent = boxWrap })

local editorBox = new("TextBox", {
    Size = UDim2.new(1, -20, 1, -16),
    Position = UDim2.fromOffset(10, 8),
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = '[\n  { "name": "FFlagExample", "value": "True" }\n]',
    PlaceholderColor3 = C.dim,
    TextColor3 = C.white,
    Font = Enum.Font.Code,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true,
    MultiLine = true,
    ClearTextOnFocus = false,
    ClipsDescendants = true,
    ZIndex = 15,
    Parent = boxWrap,
})

new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 12),
    Position = UDim2.fromOffset(0, 120),
    BackgroundTransparency = 1,
    Text = "chỉ hỗ trợ .json - dán nội dung file .json vào ô trên",
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextColor3 = C.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 14,
    Parent = editorPage,
})

local function clearFlags(silent)
    local n = 0
    if setfflag then
        for name, old in pairs(original) do
            if pcall(setfflag, name, normalize(old)) then
                n = n + 1
            end
        end
    end
    table.clear(original)
    if editorBox then
        editorBox.Text = ""
    end
    if not silent then
        notify(n > 0 and ("Đã dọn " .. n .. " fflag") or "Đã xóa nội dung", "ok")
    end
end

makeButton(editorPage, "RUN", UDim2.fromOffset(0, 140), UDim2.fromOffset(100, 32), true, function()
    runFlags(editorBox.Text)
end)

makeButton(editorPage, "CLEAR", UDim2.fromOffset(108, 140), UDim2.fromOffset(88, 32), false, function()
    clearFlags(false)
end)

makeButton(editorPage, "MẪU", UDim2.fromOffset(204, 140), UDim2.fromOffset(64, 32), false, function()
    editorBox.Text = '[\n  { "name": "FFlagDebugSkyGray", "value": "True" },\n'
        .. '  { "name": "DFIntTaskSchedulerTargetFps", "value": 240 },\n'
        .. '  { "name": "FFlagDisablePostFx", "value": true }\n]'
    notify("Đã điền file .json mẫu", "ok")
end)

--==================== SETTINGS PAGE ====================--

local autoClear = false

local settingsPage = new("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 13,
    Parent = content,
})

local scroll = new("ScrollingFrame", {
    Size = UDim2.new(1, -6, 1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = C.white,
    ScrollBarImageTransparency = 0.4,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ZIndex = 13,
    Parent = settingsPage,
})

-- row 1: fps cap
local r1 = makeRow(scroll, 0, "FPS Cap", "giới hạn khung hình | MAX = mở khoá")
local capWrap = new("Frame", {
    Size = UDim2.fromOffset(216, 24),
    Position = UDim2.new(1, -2, 0, 12),
    AnchorPoint = Vector2.new(1, 0),
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = r1,
})

local capsList = { { "60", 60 }, { "120", 120 }, { "144", 144 }, { "240", 240 }, { "MAX", 9999 } }
local capBtns = {}

for i, def in ipairs(capsList) do
    local b = new("TextButton", {
        Size = UDim2.fromOffset(40, 24),
        Position = UDim2.fromOffset((i - 1) * 44, 0),
        BackgroundColor3 = C.panel2,
        BorderSizePixel = 0,
        Text = def[1],
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = C.white,
        AutoButtonColor = false,
        ZIndex = 15,
        Parent = capWrap,
    })
    new("UICorner", { CornerRadius = UDim.new(0, 7), Parent = b })
    local st = new("UIStroke", { Color = C.white, Thickness = 1, Transparency = 0.7, Parent = b })
    capBtns[#capBtns + 1] = b

    b.MouseButton1Click:Connect(function()
        for _, other in ipairs(capBtns) do
            TweenService:Create(other, TweenInfo.new(0.12), {
                BackgroundColor3 = C.panel2,
                TextColor3 = C.white,
            }):Play()
            local os2 = other:FindFirstChildOfClass("UIStroke")
            if os2 then os2.Transparency = 0.7 end
        end
        TweenService:Create(b, TweenInfo.new(0.12), {
            BackgroundColor3 = C.white,
            TextColor3 = C.bg,
        }):Play()
        st.Transparency = 1

        local ok = setFpsCap(def[2])
        notify(ok and ("FPS cap: " .. def[1]) or "Không đổi được FPS cap", ok and "ok" or "err")
    end)
end

-- row 2: graphics
local r2 = makeRow(scroll, 48, "Đồ hoạ", "hạ / nâng chất lượng render")
local gfxWrap = new("Frame", {
    Size = UDim2.fromOffset(146, 24),
    Position = UDim2.new(1, -2, 0, 12),
    AnchorPoint = Vector2.new(1, 0),
    BackgroundTransparency = 1,
    ZIndex = 14,
    Parent = r2,
})

local presets = {
    { "LOW",  { { "DFIntDebugFRMQualityLevelOverride", 1 }, { "FFlagDebugSkyGray", "True" },   { "FIntRenderShadowIntensity", 0 },   { "FFlagDisablePostFx", "True" } } },
    { "MED",  { { "DFIntDebugFRMQualityLevelOverride", 5 }, { "FFlagDebugSkyGray", "False" },  { "FIntRenderShadowIntensity", 0.5 }, { "FFlagDisablePostFx", "False" } } },
    { "HIGH", { { "DFIntDebugFRMQualityLevelOverride", 10 }, { "FFlagDebugSkyGray", "False" }, { "FIntRenderShadowIntensity", 1 },   { "FFlagDisablePostFx", "False" } } },
}
local gfxBtns = {}

for i, def in ipairs(presets) do
    local b = new("TextButton", {
        Size = UDim2.fromOffset(46, 24),
        Position = UDim2.fromOffset((i - 1) * 50, 0),
        BackgroundColor3 = C.panel2,
        BorderSizePixel = 0,
        Text = def[1],
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = C.white,
        AutoButtonColor = false,
        ZIndex = 15,
        Parent = gfxWrap,
    })
    new("UICorner", { CornerRadius = UDim.new(0, 7), Parent = b })
    local st = new("UIStroke", { Color = C.white, Thickness = 1, Transparency = 0.7, Parent = b })
    gfxBtns[#gfxBtns + 1] = b

    b.MouseButton1Click:Connect(function()
        for _, other in ipairs(gfxBtns) do
            TweenService:Create(other, TweenInfo.new(0.12), {
                BackgroundColor3 = C.panel2,
                TextColor3 = C.white,
            }):Play()
            local os2 = other:FindFirstChildOfClass("UIStroke")
            if os2 then os2.Transparency = 0.7 end
        end
        TweenService:Create(b, TweenInfo.new(0.12), {
            BackgroundColor3 = C.white,
            TextColor3 = C.bg,
        }):Play()
        st.Transparency = 1

        local done = 0
        for _, p in ipairs(def[2]) do
            if applyFlag(p[1], p[2]) then done = done + 1 end
        end
        notify("Đồ hoạ: " .. def[1] .. " (" .. done .. " fflag)", done > 0 and "ok" or "err")
    end)
end

-- row 3: fps counter
local r3 = makeRow(scroll, 96, "FPS Counter", "hiện FPS + ping, kéo được")
makeSwitch(r3, UDim2.new(1, -46, 0, 12), false, function(state)
    fpsHolder.Visible = state
    notify(state and "Đã bật FPS counter" or "Đã tắt FPS counter", "ok")
end)

-- row 4: performance boost
local PERF_FLAGS = {
    { "FFlagDebugSkyGray", "True" },
    { "DFIntDebugFRMQualityLevelOverride", 1 },
    { "FIntRenderShadowIntensity", 0 },
    { "FFlagDisablePostFx", "True" },
    { "DFFlagTextureQualityOverrideEnabled", "True" },
    { "DFIntTextureQualityOverride", 2 },
}

local r4 = makeRow(scroll, 144, "Tối ưu hiệu năng", "tắt shadow / post fx -> fps cao hơn")
makeSwitch(r4, UDim2.new(1, -46, 0, 12), false, function(state)
    if state then
        local done = 0
        for _, p in ipairs(PERF_FLAGS) do
            if applyFlag(p[1], p[2]) then done = done + 1 end
        end
        pcall(function()
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 1e6
        end)
        notify("Đã tối ưu (" .. done .. " fflag)", "ok")
    else
        pcall(function()
            Lighting.GlobalShadows = true
        end)
        notify("Đã tắt tối ưu", "ok")
    end
end)

-- row 5: auto clear
local r5 = makeRow(scroll, 192, "Tự dọn khi tắt", "xoá fflag đã ghi khi đóng tool")
makeSwitch(r5, UDim2.new(1, -46, 0, 12), false, function(state)
    autoClear = state
    notify(state and "Sẽ tự dọn fflag khi tắt" or "Đã tắt tự dọn", "ok")
end)

new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    Position = UDim2.fromOffset(0, 242),
    BackgroundTransparency = 1,
    Text = "FFlag Injector V1.0  |  beta  |  by@realz29001",
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextColor3 = C.dim,
    ZIndex = 14,
    Parent = scroll,
})

--==================== TAB LOGIC ====================--

local pages = {
    EDITOR   = editorPage,
    SETTINGS = settingsPage,
}

local function switchTab(name)
    for key, page in pairs(pages) do
        page.Visible = (key == name)
    end
    for key, btn in pairs(tabBtns) do
        TweenService:Create(btn, TweenInfo.new(0.15), {
            TextColor3 = (key == name) and C.white or C.dim,
        }):Play()
    end
    local btn = tabBtns[name]
    for _, def in ipairs(tabDefs) do
        if def.name == name then
            TweenService:Create(indicator, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
                Position = UDim2.fromOffset(def.x, 84),
                Size = UDim2.new(0, def.w, 0, 2),
            }):Play()
        end
    end
    if btn then
        TweenService:Create(btn, TweenInfo.new(0.15), { TextColor3 = C.white }):Play()
    end
end

for name, btn in pairs(tabBtns) do
    btn.MouseButton1Click:Connect(function()
        switchTab(name)
    end)
end
switchTab("EDITOR")

--==================== MINIMIZE ====================--

local mini = new("TextButton", {
    Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(1, -70, 0, 82),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    Text = "fflag",
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = C.white,
    AutoButtonColor = false,
    Visible = false,
    ZIndex = 40,
    Parent = gui,
})
new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = mini })
new("UIStroke", { Color = C.white, Thickness = 1, Transparency = 0.35, Parent = mini })

local miniGlow = new("Frame", {
    Size = UDim2.new(1, 10, 1, 10),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = C.white,
    BackgroundTransparency = 0.93,
    BorderSizePixel = 0,
    ZIndex = 39,
    Visible = false,
    Parent = mini,
})
new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = miniGlow })

makeDraggable(mini, mini, nil)

minBtn.MouseButton1Click:Connect(function()
    root.Visible = false
    mini.Visible = true
    miniGlow.Visible = true
end)

mini.MouseButton1Click:Connect(function()
    mini.Visible = false
    miniGlow.Visible = false
    root.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
    if autoClear then
        clearFlags(true)
    end
    pcall(function()
        if renderConn then renderConn:Disconnect() end
    end)
    if ENV().FFlagInjectorV1 == gui then
        ENV().FFlagInjectorV1 = nil
    end
    gui:Destroy()
end)

--==================== LOADER ====================--

local loader = new("Frame", {
    Name = "Loader",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    ZIndex = 90,
    Parent = gui,
})

local loaderGroup = new("CanvasGroup", {
    Size = UDim2.fromOffset(300, 140),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 91,
    Parent = loader,
})

local lBadge = new("Frame", {
    Size = UDim2.fromOffset(58, 22),
    Position = UDim2.fromOffset(121, 0),
    BackgroundColor3 = C.white,
    ZIndex = 92,
    Parent = loaderGroup,
})
new("UICorner", { CornerRadius = UDim.new(0, 7), Parent = lBadge })
new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "beta",
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = C.bg,
    ZIndex = 93,
    Parent = lBadge,
})

new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    Position = UDim2.fromOffset(0, 34),
    BackgroundTransparency = 1,
    Text = "FFlag Injector V1.0",
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextColor3 = C.white,
    ZIndex = 92,
    Parent = loaderGroup,
})

new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 14),
    Position = UDim2.fromOffset(0, 58),
    BackgroundTransparency = 1,
    Text = "by@realz29001 on tiktok",
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = C.sub,
    ZIndex = 92,
    Parent = loaderGroup,
})

local progressBg = new("Frame", {
    Size = UDim2.fromOffset(300, 4),
    Position = UDim2.fromOffset(0, 92),
    BackgroundColor3 = C.panel2,
    BorderSizePixel = 0,
    ZIndex = 92,
    Parent = loaderGroup,
})
new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = progressBg })

local progressFill = new("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = C.white,
    BorderSizePixel = 0,
    ZIndex = 93,
    Parent = progressBg,
})
new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = progressFill })

local loadStatus = new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 12),
    Position = UDim2.fromOffset(0, 106),
    BackgroundTransparency = 1,
    Text = "đang khởi tạo module...",
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextColor3 = C.dim,
    ZIndex = 92,
    Parent = loaderGroup,
})

local started = false
local function startLoader()
    if started then return end
    started = true

    TweenService:Create(progressFill, TweenInfo.new(1.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.fromScale(1, 1),
    }):Play()

    task.delay(0.7, function()
        pcall(function()
            loadStatus.Text = "đang nạp engine setfflag..."
        end)
    end)

    task.delay(1.35, function()
        local t1 = TweenService:Create(loaderGroup, TweenInfo.new(0.28), { GroupTransparency = 1 })
        local t2 = TweenService:Create(loader, TweenInfo.new(0.28), { BackgroundTransparency = 1 })
        t1:Play()
        t2:Play()

        t2.Completed:Connect(function()
            if loader then loader:Destroy() end
            root.Visible = true
            local target = uiScale.Scale
            uiScale.Scale = target * 0.92
            TweenService:Create(uiScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Scale = target,
            }):Play()
            notify("FFlag Injector V1.0 đã sẵn sàng", "ok")
        end)
    end)
end

startLoader()