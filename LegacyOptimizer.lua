-- ============================================
-- OVERHAUL UI INJECTOR - FFlag Edition
-- Re-designed by @realz29001 (AI Assisted)
-- ============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer
local guiParent = player:WaitForChild("PlayerGui")
pcall(function()
    if gethui then guiParent = gethui()
    elseif cloneref then guiParent = cloneref(CoreGui) end
end)

local hasSetFFlag = pcall(function() return setfflag ~= nil end) and setfflag ~= nil
local hasGetFFlag = pcall(function() return getfflag ~= nil end) and getfflag ~= nil

local viewport = workspace.CurrentCamera.ViewportSize
local SCALE = math.clamp(viewport.Y / 900, 0.7, 1.1)

-- ============================================
-- BỘ FFLAG TỪ OVERHAUL (Đã tinh lọc)
-- ============================================
local flagtables = {
    ["DFIntTaskSchedulerTargetFps"] = "9999",
    ["FIntTaskSchedulerAutoThreadLimit"] = "6",
    ["FIntTaskSchedulerAsyncTasksMinimumThreadCount"] = "2",
    ["FIntTaskSchedulerMaxNumOfJobs"] = "86",
    ["FIntTaskSchedulerThreadMin"] = "1",
    ["DFFlagPreloadAsyncSupportTexturePack"] = "True",
    ["DFFlagTextureQualityOverrideEnabled"] = "True",
    ["DFFlagVideoCaptureServiceEnabled"] = "False",
    ["DFFlagSampleAndRefreshRakPing"] = "True",
    ["DFFlagRakNetUseSlidingWindow4"] = "True",
    ["DFFlagEnableSoundPreloading"] = "True",
    ["DFFlagOptimizePartsInPart"] = "True",
    ["DFFlagDisableDPIScale"] = "True",
    ["DFFlagDebugPerfMode"] = "True",
    ["DFIntMaxReceiveToDeserializeLatencyMilliseconds"] = "15",
    ["DFIntNetworkInDeserializeLimitGameplayMsClient"] = "6",
    ["DFIntNetworkInProcessLimitGameplayMsClient"] = "6",
    ["DFIntClientPacketHealthyAllocationPercent"] = "20",
    ["DFIntClientPacketMaxFrameMicroseconds"] = "200",
    ["DFIntClientPacketExcessMicroseconds"] = "1000",
    ["DFIntClientPacketMinMicroseconds"] = "1",
    ["DFIntClientPacketMaxDelayMs"] = "11",
    ["DFIntMaxWaitTimeBeforeForcePacketProcessMS"] = "1",
    ["DFIntMaxProcessPacketsStepsPerCyclic"] = "5000",
    ["DFIntDataSenderRate"] = "1000",
    ["DFIntDataSenderMaxBandwidthBps"] = "2147483647",
    ["DFIntDataSenderMaxJoinBandwidthBps"] = "2147483647",
    ["DFIntS2PhysicsSenderRate"] = "1000",
    ["DFIntS2NumPhysicsPacketsPerStep"] = "100",
    ["DFIntPhysicsSenderMaxBandwidthBps"] = "2147483647",
    ["DFIntPhysicsSenderMaxBandwidthBpsScaling"] = "1000",
    ["FIntPGSAngularDampingPermilPersecond"] = "0",
    ["DFFlagPhysicsSkipNonRealTimeHumanoidForceCalc2"] = "True",
    ["DFIntSignalRHubConnectionHeartbeatTimerRateMs"] = "1000",
    ["DFIntSignalRHubConnectionBaseRetryTimeMs"] = "100",
    ["DFIntSignalRCoreKeepAlivePingPeriodMs"] = "250",
    ["DFIntSignalRCoreServerTimeoutMs"] = "11100",
    ["DFIntSignalRCoreTimerMs"] = "750",
    ["DFIntSignalRCoreRpcQueueSize"] = "256",
    ["DFIntAnimationLodFacsVisibilityDenominator"] = "0",
    ["DFIntAnimationLodFacsDistanceMin"] = "0",
    ["DFIntAnimationLodFacsDistanceMax"] = "0",
    ["DFIntDebugFRMQualityLevelOverride"] = "1",
    ["DFIntDebugDynamicRenderKiloPixels"] = "1100",
    ["DFIntDebugRestrictGCDistance"] = "1",
    ["DFIntWaitOnUpdateNetworkLoopEndedMS"] = "100",
    ["DFIntWaitOnRecvFromLoopEndedMS"] = "100",
    ["FIntRenderMaxShadowAtlasUsageBeforeDownscale"] = "80",
    ["FIntRenderShadowMapDepthCacheMemLimit"] = "192",
    ["FIntUITextureMaxRenderTextureSize"] = "1024",
    ["FIntRakNetResendBufferArrayLength"] = "128",
    ["FIntTerrainOTAMaxTextureSize"] = "1024",
    ["FIntOcclusionWorkerThreadCount"] = "5",
    ["FIntDefaultMeshCacheSizeMB"] = "256",
    ["FIntRobloxGuiBlurIntensity"] = "0",
    ["FIntTerrainArraySliceSize"] = "0",
    ["FIntDebugForceMSAASamples"] = "1",
    ["FIntRenderShadowmapBias"] = "0",
    ["FIntFRMMaxGrassDistance"] = "0",
    ["FIntFRMMinGrassDistance"] = "0",
    ["FIntGrassMovementReducedMotionFactor"] = "0",
    ["FIntDebugTextureManagerSkipMips"] = "7",
    ["FIntPerformanceTelemetryQueueProcessLimit"] = "0",
    ["FIntTelemetryProfilerFrequency"] = "0",
    ["FIntRenderLocalLightFadeInMs"] = "0",
    ["FFlagRenderAllocateShadowMapResourcesOnDemand"] = "True",
    ["FFlagSpecifyNetworkReplicatorScopeForItems"] = "True",
    ["FFlagTaskSchedulerLimitTargetFpsTo2402"] = "False",
    ["FFlagHandleAltEnterFullscreenManually"] = "False",
    ["FFlagGameBasicSettingsFramerateCap5"] = "False",
    ["FFlagSpecifyNetworkReplicatorScope"] = "True",
    ["FFlagRenderGpuTextureCompressor"] = "True",
    ["FFlagBaseThreadPoolUseRuntime2"] = "True",
    ["FFlagCacheTextBoundsInGuiText"] = "True",
    ["FFlagDebugGraphicsPreferD3D11"] = "True",
    ["FFlagRbxStorageUseMemCache"] = "True",
    ["FFlagDebugForceGenerateHSR"] = "True",
    ["FFlagRenderInitShadowmaps"] = "True",
    ["FFlagFastGPULightCulling3"] = "True",
    ["FFlagDebugSkyGray"] = "True",
    ["FFlagDebugRenderingSetDeterministic"] = "True"
}

local function formatFlag(z)
    z = z:gsub("^DFInt", "")
    z = z:gsub("^DFFlag", "")
    z = z:gsub("^FFlag", "")
    z = z:gsub("^FInt", "")
    z = z:gsub("FString", "")
    z = z:gsub("FLog", "")
    return z
end

-- ============================================
-- HÀM APPLY FFLAG (CHẠY NGẦM)
-- ============================================
local function applyFFlags()
    if not hasSetFFlag then return 0 end
    local count = 0
    for k, v in pairs(flagtables) do
        pcall(function()
            local formatted = formatFlag(k)
            if hasGetFFlag and getfflag(formatted) then
                setfflag(formatted, tostring(v))
                count = count + 1
            elseif hasGetFFlag and getfflag(k) then
                setfflag(k, tostring(v))
                count = count + 1
            elseif not hasGetFFlag then
                setfflag(k, tostring(v))
                count = count + 1
            end
        end)
    end
    return count
end

-- ============================================
-- NOTIFICATION SYSTEM (Giống Overhaul)
-- ============================================
local notifGui = Instance.new("ScreenGui")
notifGui.Name = "OverhaulNotif_" .. HttpService:GenerateGUID(false):sub(1, 8)
notifGui.ResetOnSpawn = false
notifGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
notifGui.DisplayOrder = 2147483647
pcall(function() notifGui.Parent = guiParent end)

local activeNotifs = {}
local NOTIF_CONST = {
    WIDTH = 280, HEIGHT = 90, PADDING = 15,
    THEME = Color3.fromRGB(0, 255, 200),
    BG = Color3.fromRGB(20, 20, 25),
    TEXT = Color3.fromRGB(255, 255, 255),
    SUB = Color3.fromRGB(180, 180, 180),
    SPEED = 0.4
}

local function updateNotifs()
    for i, d in ipairs(activeNotifs) do
        local targetY = -NOTIF_CONST.PADDING - ((i - 1) * (NOTIF_CONST.HEIGHT + NOTIF_CONST.PADDING))
        TweenService:Create(d.Container, TweenInfo.new(NOTIF_CONST.SPEED, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = UDim2.new(1, -NOTIF_CONST.PADDING, 1, targetY)
        }):Play()
    end
end

local function showNotif(title, msg, dur)
    dur = dur or 6
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, NOTIF_CONST.WIDTH, 0, NOTIF_CONST.HEIGHT)
    c.Position = UDim2.new(1, 350, 1, -NOTIF_CONST.PADDING)
    c.AnchorPoint = Vector2.new(1, 1)
    c.BackgroundTransparency = 1
    c.Parent = notifGui

    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 1, 0)
    f.Position = UDim2.new(0.5, 0, 0.5, 0)
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.BackgroundColor3 = NOTIF_CONST.BG
    f.BorderSizePixel = 0
    f.Parent = c
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)

    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(40, 40, 45)
    s.Thickness = 1
    s.Parent = f

    local acc = Instance.new("Frame")
    acc.Size = UDim2.new(1, 0, 0, 2)
    acc.BackgroundColor3 = NOTIF_CONST.THEME
    acc.BorderSizePixel = 0
    acc.Parent = f

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -50, 0, 25)
    t.Position = UDim2.new(0, 15, 0, 10)
    t.BackgroundTransparency = 1
    t.Text = title
    t.TextColor3 = NOTIF_CONST.TEXT
    t.Font = Enum.Font.GothamBold
    t.TextSize = 15
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = f

    local m = Instance.new("TextLabel")
    m.Size = UDim2.new(1, -30, 0, 40)
    m.Position = UDim2.new(0, 15, 0, 35)
    m.BackgroundTransparency = 1
    m.Text = msg
    m.TextColor3 = NOTIF_CONST.SUB
    m.Font = Enum.Font.GothamMedium
    m.TextSize = 12
    m.TextWrapped = true
    m.TextXAlignment = Enum.TextXAlignment.Left
    m.TextYAlignment = Enum.TextYAlignment.Top
    m.Parent = f

    local closeB = Instance.new("TextButton")
    closeB.Size = UDim2.new(0, 24, 0, 24)
    closeB.Position = UDim2.new(1, -10, 0, 10)
    closeB.AnchorPoint = Vector2.new(1, 0)
    closeB.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    closeB.Text = "X"
    closeB.TextColor3 = Color3.fromRGB(150, 150, 150)
    closeB.Font = Enum.Font.GothamBold
    closeB.TextSize = 12
    closeB.AutoButtonColor = false
    closeB.Parent = f
    Instance.new("UICorner", closeB).CornerRadius = UDim.new(0, 6)

    local dData = {Container = c}
    table.insert(activeNotifs, 1, dData)
    updateNotifs()

    local closed = false
    local function close()
        if closed then return end
        closed = true
        local idx = table.find(activeNotifs, dData)
        if idx then
            table.remove(activeNotifs, idx)
            updateNotifs()
        end
        local tw = TweenService:Create(c, TweenInfo.new(NOTIF_CONST.SPEED, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
            Position = UDim2.new(1, 350, c.Position.Y.Scale, c.Position.Y.Offset)
        })
        tw:Play()
        tw.Completed:Wait()
        c:Destroy()
    end

    closeB.MouseButton1Click:Connect(close)
    task.delay(dur, close)
end

-- ============================================
-- UI HELPERS & DRAG
-- ============================================
local function mkCorner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = p
    return c
end

local function mkDraggable(frame, handle)
    local drag, sPos, sFrame
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = true
            sPos = UserInputService:GetMouseLocation()
            sFrame = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if not drag then return end
        if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local cur = UserInputService:GetMouseLocation()
        local d = cur - sPos
        frame.Position = UDim2.new(sFrame.X.Scale, sFrame.X.Offset + d.X, sFrame.Y.Scale, sFrame.Y.Offset + d.Y)
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = false
        end
    end)
end

-- ============================================
-- 1. LOADER UI
-- ============================================
local mainGui = Instance.new("ScreenGui")
mainGui.Name = "OverhaulUI"
mainGui.ResetOnSpawn = false
mainGui.IgnoreGuiInset = true
mainGui.DisplayOrder = 2147483646
mainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
mainGui.Parent = guiParent

local loader = Instance.new("Frame")
loader.Size = UDim2.new(1, 0, 1, 0)
loader.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
loader.BackgroundTransparency = 0.3
loader.BorderSizePixel = 0
loader.Parent = mainGui

local loadCard = Instance.new("Frame")
loadCard.Size = UDim2.new(0, 260, 0, 60)
loadCard.Position = UDim2.new(0.5, -130, 0.5, -30)
loadCard.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
loadCard.BorderSizePixel = 0
loadCard.Parent = loader
mkCorner(loadCard, 8)

local loadTitle = Instance.new("TextLabel")
loadTitle.Size = UDim2.new(1, -20, 0, 20)
loadTitle.Position = UDim2.new(0, 10, 0, 10)
loadTitle.BackgroundTransparency = 1
loadTitle.Text = "Loading Overhaul..."
loadTitle.TextColor3 = Color3.fromRGB(0, 255, 200)
loadTitle.Font = Enum.Font.GothamBold
loadTitle.TextSize = 14
loadTitle.Parent = loadCard

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(1, -20, 0, 4)
barBg.Position = UDim2.new(0, 10, 0, 40)
barBg.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
barBg.BorderSizePixel = 0
barBg.Parent = loadCard
mkCorner(barBg, 2)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(0, 255, 200)
barFill.BorderSizePixel = 0
barFill.Parent = barBg
mkCorner(barFill, 2)

-- ============================================
-- 2. MAIN MENU (Sau khi load)
-- ============================================
local menu = Instance.new("Frame")
menu.Size = UDim2.new(0, 280, 0, 130)
menu.Position = UDim2.new(0.5, -140, 0.5, -65)
menu.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
menu.BorderSizePixel = 0
menu.Visible = false
menu.Parent = mainGui
mkCorner(menu, 10)

local menuStroke = Instance.new("UIStroke")
menuStroke.Color = Color3.fromRGB(0, 255, 200)
menuStroke.Thickness = 1
menuStroke.Transparency = 0.5
menuStroke.Parent = menu

local menuTitle = Instance.new("TextLabel")
menuTitle.Size = UDim2.new(1, -60, 0, 24)
menuTitle.Position = UDim2.new(0, 15, 0, 10)
menuTitle.BackgroundTransparency = 1
menuTitle.Text = "Overhaul Settings"
menuTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
menuTitle.Font = Enum.Font.GothamBold
menuTitle.TextSize = 14
menuTitle.TextXAlignment = Enum.TextXAlignment.Left
menuTitle.Parent = menu

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 24, 0, 24)
minBtn.Position = UDim2.new(1, -52, 0, 10)
minBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 16
minBtn.AutoButtonColor = false
minBtn.Parent = menu
mkCorner(minBtn, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -26, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.AutoButtonColor = false
closeBtn.Parent = menu
mkCorner(closeBtn, 6)

-- Hàm tạo Toggle iPhone
local function createToggle(yPos, labelText, defaultState, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -30, 0, 30)
    holder.Position = UDim2.new(0, 15, 0, yPos)
    holder.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    holder.BorderSizePixel = 0
    holder.Parent = menu
    mkCorner(holder, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -50, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(220, 220, 220)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = holder

    local tgBg = Instance.new("Frame")
    tgBg.Size = UDim2.new(0, 36, 0, 20)
    tgBg.Position = UDim2.new(1, -46, 0.5, -10)
    tgBg.BackgroundColor3 = defaultState and Color3.fromRGB(0, 255, 200) or Color3.fromRGB(60, 60, 65)
    tgBg.BorderSizePixel = 0
    tgBg.Parent = holder
    mkCorner(tgBg, 999)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = defaultState and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = tgBg
    mkCorner(knob, 999)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = tgBg

    local state = defaultState
    btn.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(tgBg, TweenInfo.new(0.2), {
            BackgroundColor3 = state and Color3.fromRGB(0, 255, 200) or Color3.fromRGB(60, 60, 65)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.2), {
            Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        }):Play()
        if callback then callback(state) end
    end)
end

-- ============================================
-- 3. FPS COUNTER (Giống ảnh)
-- ============================================
local fpsGui = Instance.new("ScreenGui")
fpsGui.Name = "OverhaulFPS"
fpsGui.ResetOnSpawn = false
fpsGui.IgnoreGuiInset = true
fpsGui.DisplayOrder = 2147483647
fpsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
fpsGui.Parent = guiParent

local fpsCounter = Instance.new("Frame")
fpsCounter.Size = UDim2.new(0, 180, 0, 40)
fpsCounter.Position = UDim2.new(0.5, -90, 0, 20)
fpsCounter.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
fpsCounter.BackgroundTransparency = 0.1
fpsCounter.BorderSizePixel = 0
fpsCounter.Parent = fpsGui
mkCorner(fpsCounter, 20)

local fpsStroke = Instance.new("UIStroke")
fpsStroke.Color = Color3.fromRGB(255, 255, 255)
fpsStroke.Thickness = 1
fpsStroke.Transparency = 0.9
fpsStroke.Parent = fpsCounter

-- Icon Đồng hồ (vẽ bằng frame)
local clockIcon = Instance.new("Frame")
clockIcon.Size = UDim2.new(0, 16, 0, 16)
clockIcon.Position = UDim2.new(0, 12, 0.5, -8)
clockIcon.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
clockIcon.BorderSizePixel = 0
clockIcon.Parent = fpsCounter
mkCorner(clockIcon, 999)
local clockInner = Instance.new("Frame")
clockInner.Size = UDim2.new(0, 10, 0, 10)
clockInner.Position = UDim2.new(0.5, -5, 0.5, -5)
clockInner.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
clockInner.BorderSizePixel = 0
clockInner.Parent = clockIcon
mkCorner(clockInner, 999)

local fpsText = Instance.new("TextLabel")
fpsText.Size = UDim2.new(0, 45, 1, 0)
fpsText.Position = UDim2.new(0, 32, 0, 0)
fpsText.BackgroundTransparency = 1
fpsText.Text = "60"
fpsText.TextColor3 = Color3.fromRGB(255, 255, 255)
fpsText.Font = Enum.Font.GothamBlack
fpsText.TextSize = 18
fpsText.TextXAlignment = Enum.TextXAlignment.Left
fpsText.Parent = fpsCounter

local fpsLbl = Instance.new("TextLabel")
fpsLbl.Size = UDim2.new(0, 30, 1, 0)
fpsLbl.Position = UDim2.new(0, 78, 0, 0)
fpsLbl.BackgroundTransparency = 1
fpsLbl.Text = "FPS"
fpsLbl.TextColor3 = Color3.fromRGB(150, 150, 150)
fpsLbl.Font = Enum.Font.GothamBold
fpsLbl.TextSize = 10
fpsLbl.TextXAlignment = Enum.TextXAlignment.Left
fpsLbl.Parent = fpsCounter

-- Dấu gạch dọc
local sep = Instance.new("Frame")
sep.Size = UDim2.new(0, 1, 0, 16)
sep.Position = UDim2.new(0, 110, 0.5, -8)
sep.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
sep.BorderSizePixel = 0
sep.Parent = fpsCounter

-- Icon Wifi (vẽ bằng text)
local wifiIcon = Instance.new("TextLabel")
wifiIcon.Size = UDim2.new(0, 16, 1, 0)
wifiIcon.Position = UDim2.new(0, 118, 0, 0)
wifiIcon.BackgroundTransparency = 1
wifiIcon.Text = "📶"
wifiIcon.TextColor3 = Color3.fromRGB(50, 255, 100)
wifiIcon.Font = Enum.Font.GothamBold
wifiIcon.TextSize = 14
wifiIcon.Parent = fpsCounter

local pingText = Instance.new("TextLabel")
pingText.Size = UDim2.new(0, 40, 1, 0)
pingText.Position = UDim2.new(0, 138, 0, 0)
pingText.BackgroundTransparency = 1
pingText.Text = "50"
pingText.TextColor3 = Color3.fromRGB(255, 255, 255)
pingText.Font = Enum.Font.GothamBlack
pingText.TextSize = 18
pingText.TextXAlignment = Enum.TextXAlignment.Left
pingText.Parent = fpsCounter

local pingLbl = Instance.new("TextLabel")
pingLbl.Size = UDim2.new(0, 20, 1, 0)
pingLbl.Position = UDim2.new(0, 172, 0, 0)
pingLbl.BackgroundTransparency = 1
pingLbl.Text = "MS"
pingLbl.TextColor3 = Color3.fromRGB(150, 150, 150)
pingLbl.Font = Enum.Font.GothamBold
pingLbl.TextSize = 10
pingLbl.TextXAlignment = Enum.TextXAlignment.Left
pingLbl.Parent = fpsCounter

mkDraggable(fpsCounter, fpsCounter)

-- Cập nhật FPS/Ping
local frameCount = 0
RunService.RenderStepped:Connect(function() frameCount = frameCount + 1 end)

task.spawn(function()
    while fpsGui.Parent do
        task.wait(1)
        if fpsCounter.Visible then
            fpsText.Text = tostring(frameCount)
            frameCount = 0
            local ping = 0
            pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            pingText.Text = tostring(ping)
        end
    end
end)

-- ============================================
-- 4. MINIMIZE BUTTON (Chữ F)
-- ============================================
local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 40, 0, 40)
miniBtn.Position = UDim2.new(1, -60, 0.5, -20)
miniBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
miniBtn.Text = "F"
miniBtn.TextColor3 = Color3.fromRGB(0, 255, 200)
miniBtn.Font = Enum.Font.GothamBlack
miniBtn.TextSize = 20
miniBtn.AutoButtonColor = false
miniBtn.Visible = false
miniBtn.Parent = mainGui
mkCorner(miniBtn, 20)
local miniStroke = Instance.new("UIStroke")
miniStroke.Color = Color3.fromRGB(0, 255, 200)
miniStroke.Thickness = 1.5
miniStroke.Transparency = 0.3
miniStroke.Parent = miniBtn

mkDraggable(miniBtn, miniBtn)

-- Logic Bấm nút F
local isDragged = false
miniBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        isDragged = false
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            -- Cần check khoảng cách drag để tránh click nhầm khi kéo, nhưng ở đây dùng đơn giản
        end
    end
end)
miniBtn.MouseButton1Click:Connect(function()
    menu.Visible = true
    miniBtn.Visible = false
end)

-- ============================================
-- 5. MENU LOGIC & TOGGLES
-- ============================================
mkDraggable(menu, menuTitle)

local fflagsApplied = false
local fpsVisible = true

createToggle(45, "Apply FFlags", false, function(state)
    fflagsApplied = state
    if state then
        local count = applyFFlags()
        showNotif("FFlag Applied", count .. " flags injected successfully.", 4)
    else
        showNotif("FFlag Disabled", "FFlag changes will apply next session.", 4)
    end
end)

createToggle(85, "FPS Counter", true, function(state)
    fpsVisible = state
    fpsCounter.Visible = state
end)

minBtn.MouseButton1Click:Connect(function()
    menu.Visible = false
    miniBtn.Visible = true
    miniBtn.Position = UDim2.new(0.5, -20, 0.5, -20) -- Đặt ở giữa màn hình khi ẩn
end)

closeBtn.MouseButton1Click:Connect(function()
    mainGui:Destroy()
    fpsGui:Destroy()
    notifGui:Destroy()
end)

-- ============================================
-- 6. BOOT SEQUENCE
-- ============================================
task.spawn(function()
    local t0 = tick()
    while true do
        local p = math.min((tick() - t0) / 1.5, 1)
        barFill.Size = UDim2.new(p, 0, 1, 0)
        if p >= 1 then break end
        task.wait(0.02)
    end
    
    task.wait(0.3)
    TweenService:Create(loader, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
    TweenService:Create(loadCard, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
    for _, v in ipairs(loadCard:GetDescendants()) do
        if v:IsA("TextLabel") then TweenService:Create(v, TweenInfo.new(0.4), {TextTransparency = 1}):Play() end
        if v:IsA("Frame") then pcall(function() TweenService:Create(v, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play() end) end
    end
    
    task.wait(0.4)
    loader:Destroy()
    menu.Visible = true
    
    -- Tự động chạy FFlag lần đầu nếu muốn (hiện tại đang để OFF theo yêu cầu)
    showNotif("System Ready", "Overhaul UI loaded. Toggle FFlags to apply.", 5)
end)

print("[Overhaul UI] Loaded successfully.")