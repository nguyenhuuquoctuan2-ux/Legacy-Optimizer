-- ============================================
-- LEGACY OPTIMIZER v1.0
-- by @realz29001 on tiktok
-- ============================================

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local HttpService       = game:GetService("HttpService")
local CoreGui           = game:GetService("CoreGui")
local Stats             = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

local uiParent = PlayerGui
pcall(function()
    if gethui then uiParent = gethui()
    elseif cloneref then uiParent = cloneref(CoreGui) end
end)

local hasSetFFlag = pcall(function() return setfflag ~= nil end) and setfflag ~= nil
local hasGetFFlag = pcall(function() return getfflag ~= nil end) and getfflag ~= nil

local viewport = workspace.CurrentCamera.ViewportSize
local SCALE = math.clamp(viewport.Y / 900, 0.7, 1.1)

-- ============================================
-- FFLAGS DATABASE (Kết hợp Overhaul + Allowlist)
-- ============================================
-- Các flag trong allowlist sẽ có hiệu lực thực sự. Các flag ngoài allowlist
-- (như TaskSchedulerTargetFps) sẽ bị Roblox bỏ qua nhưng vẫn được set để
-- tương thích với các executor cũ chưa cập nhật allowlist.
local OPTIMIZE_FLAGS = {
    -- === ALLOWLISTED (Có hiệu lực) ===
    ["FFlagDebugSkyGray"] = "True",
    ["FFlagDebugGraphicsPreferD3D11"] = "True",
    ["DFFlagTextureQualityOverrideEnabled"] = "True",
    ["DFIntTextureQualityOverride"] = "1",
    ["DFIntCSGLevelOfDetailSwitchingDistance"] = "0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL12"] = "0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL23"] = "0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL34"] = "0",
    ["FIntFRMMaxGrassDistance"] = "0",
    ["FIntFRMMinGrassDistance"] = "0",
    ["DFFlagDebugPauseVoxelizer"] = "True",
    ["DFIntDebugFRMQualityLevelOverride"] = "1",
    ["FIntDebugForceMSAASamples"] = "1",
    ["DFFlagDisableDPIScale"] = "True",
    ["FFlagHandleAltEnterFullscreenManually"] = "False",
    
    -- === TỪ OVERHAUL (Có thể bị allowlist chặn) ===
    ["DFIntTaskSchedulerTargetFps"] = "9999",
    ["FIntTaskSchedulerAutoThreadLimit"] = "6",
    ["FIntTaskSchedulerAsyncTasksMinimumThreadCount"] = "2",
    ["FIntTaskSchedulerMaxNumOfJobs"] = "86",
    ["DFFlagPreloadAsyncSupportTexturePack"] = "True",
    ["DFFlagVideoCaptureServiceEnabled"] = "False",
    ["DFFlagSampleAndRefreshRakPing"] = "True",
    ["DFFlagRakNetUseSlidingWindow4"] = "True",
    ["DFFlagEnableSoundPreloading"] = "True",
    ["DFFlagOptimizePartsInPart"] = "True",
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
    ["DFIntDebugDynamicRenderKiloPixels"] = "1100",
    ["DFIntDebugRestrictGCDistance"] = "1",
    ["FIntRenderMaxShadowAtlasUsageBeforeDownscale"] = "80",
    ["FIntRenderShadowMapDepthCacheMemLimit"] = "192",
    ["FIntUITextureMaxRenderTextureSize"] = "1024",
    ["FIntTerrainOTAMaxTextureSize"] = "1024",
    ["FIntOcclusionWorkerThreadCount"] = "5",
    ["FIntDefaultMeshCacheSizeMB"] = "256",
    ["FIntRobloxGuiBlurIntensity"] = "0",
    ["FIntTerrainArraySliceSize"] = "0",
    ["FIntRenderShadowmapBias"] = "0",
    ["FIntGrassMovementReducedMotionFactor"] = "0",
    ["FIntRenderLocalLightFadeInMs"] = "0",
    ["FFlagRenderAllocateShadowMapResourcesOnDemand"] = "True",
    ["FFlagTaskSchedulerLimitTargetFpsTo2402"] = "False",
    ["FFlagGameBasicSettingsFramerateCap5"] = "False",
    ["FFlagRenderGpuTextureCompressor"] = "True",
    ["FFlagBaseThreadPoolUseRuntime2"] = "True",
    ["FFlagCacheTextBoundsInGuiText"] = "True",
    ["FFlagRbxStorageUseMemCache"] = "True",
    ["FFlagDebugForceGenerateHSR"] = "True",
    ["FFlagRenderInitShadowmaps"] = "True",
    ["FFlagFastGPULightCulling3"] = "True",
}

-- ============================================
-- UI HELPERS
-- ============================================
local function mkCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

local function mkStroke(parent, color, transparency, thickness)
    local s = Instance.new("UIStroke")
    s.Thickness = thickness or 1
    s.Color = color or Color3.fromRGB(255, 255, 255)
    s.Transparency = transparency or 0.5
    s.Parent = parent
    return s
end

local function mkDraggable(frame, handle)
    local drag, startPos, startFrame
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag = true
            startPos = UserInputService:GetMouseLocation()
            startFrame = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not drag then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local cur = UserInputService:GetMouseLocation()
        local delta = cur - startPos
        frame.Position = UDim2.new(startFrame.X.Scale, startFrame.X.Offset + delta.X, startFrame.Y.Scale, startFrame.Y.Offset + delta.Y)
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag = false
        end
    end)
end

-- ============================================
-- NOTIFICATION SYSTEM (Mono + Glow)
-- ============================================
local notifGui = Instance.new("ScreenGui")
notifGui.Name = "LegacyNotif_" .. HttpService:GenerateGUID(false):sub(1, 8)
notifGui.ResetOnSpawn = false
notifGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
notifGui.DisplayOrder = 2147483647
pcall(function() notifGui.Parent = uiParent end)

local activeNotifs = {}
local NOTIF_CONST = {
    WIDTH = 300, HEIGHT = 80, PADDING = 12,
    BG = Color3.fromRGB(10, 10, 10),
    TEXT = Color3.fromRGB(255, 255, 255),
    SUB = Color3.fromRGB(160, 160, 160),
    SPEED = 0.35
}

local function updateNotifs()
    for i, data in ipairs(activeNotifs) do
        local targetY = -NOTIF_CONST.PADDING - ((i - 1) * (NOTIF_CONST.HEIGHT + NOTIF_CONST.PADDING))
        TweenService:Create(data.Container, TweenInfo.new(NOTIF_CONST.SPEED, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = UDim2.new(1, -NOTIF_CONST.PADDING, 1, targetY)
        }):Play()
    end
end

local function showNotif(title, msg, duration)
    duration = duration or 4
    local container = Instance.new("Frame")
    container.Size = UDim2.new(0, NOTIF_CONST.WIDTH, 0, NOTIF_CONST.HEIGHT)
    container.Position = UDim2.new(1, 320, 1, -NOTIF_CONST.PADDING)
    container.AnchorPoint = Vector2.new(1, 1)
    container.BackgroundTransparency = 1
    container.Parent = notifGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = NOTIF_CONST.BG
    frame.BorderSizePixel = 0
    frame.Parent = container
    mkCorner(frame, 8)

    -- Glow stroke trắng
    local stroke = mkStroke(frame, Color3.fromRGB(255, 255, 255), 0.3, 1.5)

    -- Accent line trắng mảnh
    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(1, 0, 0, 2)
    accent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    accent.BorderSizePixel = 0
    accent.Parent = frame

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -50, 0, 22)
    titleLabel.Position = UDim2.new(0, 14, 0, 10)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = NOTIF_CONST.TEXT
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 14
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = frame

    local msgLabel = Instance.new("TextLabel")
    msgLabel.Size = UDim2.new(1, -28, 0, 40)
    msgLabel.Position = UDim2.new(0, 14, 0, 34)
    msgLabel.BackgroundTransparency = 1
    msgLabel.Text = msg
    msgLabel.TextColor3 = NOTIF_CONST.SUB
    msgLabel.Font = Enum.Font.Gotham
    msgLabel.TextSize = 12
    msgLabel.TextWrapped = true
    msgLabel.TextXAlignment = Enum.TextXAlignment.Left
    msgLabel.TextYAlignment = Enum.TextYAlignment.Top
    msgLabel.Parent = frame

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 22, 0, 22)
    closeBtn.Position = UDim2.new(1, -8, 0, 8)
    closeBtn.AnchorPoint = Vector2.new(1, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 11
    closeBtn.AutoButtonColor = false
    closeBtn.Parent = frame
    mkCorner(closeBtn, 5)

    local notifData = { Container = container }
    table.insert(activeNotifs, 1, notifData)
    updateNotifs()

    local closed = false
    local function closeNotif()
        if closed then return end
        closed = true
        local idx = table.find(activeNotifs, notifData)
        if idx then
            table.remove(activeNotifs, idx)
            updateNotifs()
        end
        local tweenOut = TweenService:Create(container, TweenInfo.new(NOTIF_CONST.SPEED, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
            Position = UDim2.new(1, 320, container.Position.Y.Scale, container.Position.Y.Offset)
        })
        tweenOut:Play()
        tweenOut.Completed:Wait()
        container:Destroy()
    end

    closeBtn.MouseButton1Click:Connect(closeNotif)
    task.delay(duration, closeNotif)
end

-- ============================================
-- APPLY FFLAGS
-- ============================================
local function applyAllFlags()
    if not hasSetFFlag then return 0 end
    local count = 0
    for k, v in pairs(OPTIMIZE_FLAGS) do
        pcall(function()
            setfflag(k, tostring(v))
            count = count + 1
        end)
    end
    return count
end

-- ============================================
-- LOADER UI (Simple, Modern, Gaming)
-- ============================================
local mainGui = Instance.new("ScreenGui")
mainGui.Name = "LegacyOptimizerUI"
mainGui.ResetOnSpawn = false
mainGui.IgnoreGuiInset = true
mainGui.DisplayOrder = 2147483646
mainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
mainGui.Parent = uiParent

local loader = Instance.new("Frame")
loader.Size = UDim2.new(1, 0, 1, 0)
loader.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
loader.BackgroundTransparency = 0.3
loader.BorderSizePixel = 0
loader.Parent = mainGui

local loadCard = Instance.new("Frame")
loadCard.Size = UDim2.new(0, 280, 0, 70)
loadCard.Position = UDim2.new(0.5, -140, 0.5, -35)
loadCard.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
loadCard.BackgroundTransparency = 0.1
loadCard.BorderSizePixel = 0
loadCard.Parent = loader
mkCorner(loadCard, 10)
mkStroke(loadCard, Color3.fromRGB(255, 255, 255), 0.4, 1.5)

local loadTitle = Instance.new("TextLabel")
loadTitle.Size = UDim2.new(1, -20, 0, 22)
loadTitle.Position = UDim2.new(0, 10, 0, 12)
loadTitle.BackgroundTransparency = 1
loadTitle.Text = "Legacy Optimizer"
loadTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
loadTitle.Font = Enum.Font.GothamBold
loadTitle.TextSize = 16
loadTitle.Parent = loadCard

local loadSub = Instance.new("TextLabel")
loadSub.Size = UDim2.new(1, -20, 0, 14)
loadSub.Position = UDim2.new(0, 10, 0, 34)
loadSub.BackgroundTransparency = 1
loadSub.Text = "by @realz29001 on tiktok"
loadSub.TextColor3 = Color3.fromRGB(140, 140, 140)
loadSub.Font = Enum.Font.Gotham
loadSub.TextSize = 10
loadSub.Parent = loadCard

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(1, -20, 0, 3)
barBg.Position = UDim2.new(0, 10, 0, 54)
barBg.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
barBg.BorderSizePixel = 0
barBg.ClipsDescendants = true
barBg.Parent = loadCard
mkCorner(barBg, 2)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
barFill.BorderSizePixel = 0
barFill.Parent = barBg
mkCorner(barFill, 2)

-- ============================================
-- MAIN MENU
-- ============================================
local menu = Instance.new("Frame")
menu.Size = UDim2.new(0, 280, 0, 150)
menu.Position = UDim2.new(0.5, -140, 0.5, -75)
menu.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
menu.BackgroundTransparency = 0.05
menu.BorderSizePixel = 0
menu.Visible = false
menu.Parent = mainGui
mkCorner(menu, 10)
mkStroke(menu, Color3.fromRGB(255, 255, 255), 0.3, 1.5)

-- Title row
local menuTitle = Instance.new("TextLabel")
menuTitle.Size = UDim2.new(1, -60, 0, 22)
menuTitle.Position = UDim2.new(0, 12, 0, 10)
menuTitle.BackgroundTransparency = 1
menuTitle.Text = "Legacy Optimizer"
menuTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
menuTitle.Font = Enum.Font.GothamBold
menuTitle.TextSize = 15
menuTitle.TextXAlignment = Enum.TextXAlignment.Left
menuTitle.Parent = menu

-- Beta badge
local betaBadge = Instance.new("Frame")
betaBadge.Size = UDim2.new(0, 40, 0, 16)
betaBadge.Position = UDim2.new(0, 148, 0, 13)
betaBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
betaBadge.BorderSizePixel = 0
betaBadge.Parent = menu
mkCorner(betaBadge, 999)

local betaLabel = Instance.new("TextLabel")
betaLabel.Size = UDim2.new(1, 0, 1, 0)
betaLabel.BackgroundTransparency = 1
betaLabel.Text = "v1.0"
betaLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
betaLabel.Font = Enum.Font.GothamBold
betaLabel.TextSize = 9
betaLabel.Parent = betaBadge

-- Subtitle
local menuSub = Instance.new("TextLabel")
menuSub.Size = UDim2.new(1, -60, 0, 12)
menuSub.Position = UDim2.new(0, 12, 0, 30)
menuSub.BackgroundTransparency = 1
menuSub.Text = "by @realz29001 on tiktok"
menuSub.TextColor3 = Color3.fromRGB(140, 140, 140)
menuSub.Font = Enum.Font.Gotham
menuSub.TextSize = 10
menuSub.TextXAlignment = Enum.TextXAlignment.Left
menuSub.Parent = menu

-- Minimize & Close buttons
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 24, 0, 24)
minBtn.Position = UDim2.new(1, -54, 0, 10)
minBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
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
closeBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.AutoButtonColor = false
closeBtn.Parent = menu
mkCorner(closeBtn, 6)

-- Hàm tạo Toggle iPhone (Mono)
local function createToggle(yPos, labelText, defaultState, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -24, 0, 32)
    holder.Position = UDim2.new(0, 12, 0, yPos)
    holder.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    holder.BorderSizePixel = 0
    holder.Parent = menu
    mkCorner(holder, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(220, 220, 220)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = holder

    local tgBg = Instance.new("Frame")
    tgBg.Size = UDim2.new(0, 36, 0, 20)
    tgBg.Position = UDim2.new(1, -46, 0.5, -10)
    tgBg.BackgroundColor3 = defaultState and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(60, 60, 60)
    tgBg.BorderSizePixel = 0
    tgBg.Parent = holder
    mkCorner(tgBg, 999)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = defaultState and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    knob.BackgroundColor3 = defaultState and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(180, 180, 180)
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
            BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(60, 60, 60)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.2), {
            Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
            BackgroundColor3 = state and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(180, 180, 180)
        }):Play()
        if callback then callback(state) end
    end)
end

-- ============================================
-- FPS COUNTER (Theo ảnh, Mono/Trắng)
-- ============================================
local fpsGui = Instance.new("ScreenGui")
fpsGui.Name = "LegacyFPS"
fpsGui.ResetOnSpawn = false
fpsGui.IgnoreGuiInset = true
fpsGui.DisplayOrder = 2147483647
fpsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
fpsGui.Parent = uiParent

local fpsCounter = Instance.new("Frame")
fpsCounter.Size = UDim2.new(0, 180, 0, 40)
fpsCounter.Position = UDim2.new(0.5, -90, 0, 20)
fpsCounter.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
fpsCounter.BackgroundTransparency = 0.05
fpsCounter.BorderSizePixel = 0
fpsCounter.Parent = fpsGui
mkCorner(fpsCounter, 20)
mkStroke(fpsCounter, Color3.fromRGB(255, 255, 255), 0.5, 1)

-- Icon Đồng hồ (Trắng)
local clockIcon = Instance.new("Frame")
clockIcon.Size = UDim2.new(0, 16, 0, 16)
clockIcon.Position = UDim2.new(0, 12, 0.5, -8)
clockIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
clockIcon.BorderSizePixel = 0
clockIcon.Parent = fpsCounter
mkCorner(clockIcon, 999)
local clockInner = Instance.new("Frame")
clockInner.Size = UDim2.new(0, 10, 0, 10)
clockInner.Position = UDim2.new(0.5, -5, 0.5, -5)
clockInner.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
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

local sep = Instance.new("Frame")
sep.Size = UDim2.new(0, 1, 0, 16)
sep.Position = UDim2.new(0, 110, 0.5, -8)
sep.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
sep.BorderSizePixel = 0
sep.Parent = fpsCounter

-- Icon Wifi (Trắng)
local wifiIcon = Instance.new("TextLabel")
wifiIcon.Size = UDim2.new(0, 16, 1, 0)
wifiIcon.Position = UDim2.new(0, 118, 0, 0)
wifiIcon.BackgroundTransparency = 1
wifiIcon.Text = "📶"
wifiIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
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

-- FPS/Ping update loop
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
-- MINIMIZE BUTTON (Chữ F)
-- ============================================
local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 40, 0, 40)
miniBtn.Position = UDim2.new(0.5, -20, 0.5, -20)
miniBtn.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
miniBtn.Text = "F"
miniBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
miniBtn.Font = Enum.Font.GothamBlack
miniBtn.TextSize = 20
miniBtn.AutoButtonColor = false
miniBtn.Visible = false
miniBtn.Parent = mainGui
mkCorner(miniBtn, 20)
mkStroke(miniBtn, Color3.fromRGB(255, 255, 255), 0.3, 1.5)

mkDraggable(miniBtn, miniBtn)

miniBtn.MouseButton1Click:Connect(function()
    menu.Visible = true
    miniBtn.Visible = false
end)

-- ============================================
-- MENU LOGIC & TOGGLES
-- ============================================
mkDraggable(menu, menuTitle)

local fflagsEnabled = false
local fpsVisible = true

createToggle(48, "Apply FFlags", false, function(state)
    fflagsEnabled = state
    if state then
        local count = applyAllFlags()
        showNotif("FFlags Applied", "Applied " .. count .. " fflags successfully.", 3.5)
    else
        showNotif("FFlags Disabled", "FFlag changes will apply next session.", 3.5)
    end
end)

createToggle(88, "FPS Counter", true, function(state)
    fpsVisible = state
    fpsCounter.Visible = state
end)

minBtn.MouseButton1Click:Connect(function()
    menu.Visible = false
    miniBtn.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
    mainGui:Destroy()
    fpsGui:Destroy()
    notifGui:Destroy()
end)

-- ============================================
-- BOOT SEQUENCE
-- ============================================
task.spawn(function()
    local startTime = tick()
    local duration = 1.8
    while true do
        local progress = math.min((tick() - startTime) / duration, 1)
        barFill.Size = UDim2.new(progress, 0, 1, 0)
        if progress >= 1 then break end
        task.wait(0.02)
    end
    
    task.wait(0.3)
    TweenService:Create(loader, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
    TweenService:Create(loadCard, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
    for _, v in ipairs(loadCard:GetDescendants()) do
        if v:IsA("TextLabel") then
            TweenService:Create(v, TweenInfo.new(0.4), { TextTransparency = 1 }):Play()
        elseif v:IsA("Frame") then
            pcall(function() TweenService:Create(v, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play() end)
        end
    end
    
    task.wait(0.4)
    loader:Destroy()
    menu.Visible = true
    
    showNotif("System Ready", "Legacy Optimizer v1.0 loaded.", 4)
end)

print("[Legacy Optimizer v1.0] Loaded — by @realz29001 on tiktok")