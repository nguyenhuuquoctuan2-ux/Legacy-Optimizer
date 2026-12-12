-- ============================================
-- LEGACY OPTIMIZER v1.2
-- by @markx29001 on tiktok
-- ============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Terrain = Workspace:FindFirstChildOfClass("Terrain")
local Camera = Workspace.CurrentCamera
local VirtualUser = game:GetService("VirtualUser")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local uiParent = PlayerGui
pcall(function()
    if gethui then uiParent = gethui() end
end)

local SCALE = math.clamp(workspace.CurrentCamera.ViewportSize.Y / 900, 0.7, 1.1)

-- ============================================
-- 1. DỌN DẸP UI CŨ
-- ============================================
local function destroyOldUI()
    for _, v in pairs(PlayerGui:GetChildren()) do
        if v:IsA("ScreenGui") then
            local n = v.Name:lower()
            if n:find("legacy") or n:find("fixlag") or n:find("markx") then
                pcall(function() v:Destroy() end)
            end
        end
    end
    pcall(function()
        for _, v in pairs(CoreGui:GetChildren()) do
            if v:IsA("ScreenGui") then
                local n = v.Name:lower()
                if n:find("legacy") or n:find("fixlag") or n:find("markx") then
                    pcall(function() v:Destroy() end)
                end
            end
        end
    end)
end
destroyOldUI()
task.wait(0.1)
destroyOldUI()

-- ============================================
-- 2. FFLAGS DATABASE (Overhaul + Custom)
-- ============================================
local flagtables = {
    -- Overhaul Engine FFlags
    ["DFIntTaskSchedulerTargetFps"] = "9999", ["FIntTaskSchedulerAutoThreadLimit"] = "6",
    ["FIntTaskSchedulerAsyncTasksMinimumThreadCount"] = "2", ["FIntTaskSchedulerMaxNumOfJobs"] = "86",
    ["FIntTaskSchedulerThreadMin"] = "1", ["DFFlagBrowserTrackerIdTelemetryEnabled"] = "False",
    ["DFFlagPreloadAsyncSupportTexturePack"] = "True", ["DFFlagTextureQualityOverrideEnabled"] = "True",
    ["DFFlagVideoCaptureServiceEnabled"] = "False", ["DFFlagSampleAndRefreshRakPing"] = "True",
    ["DFFlagRakNetUseSlidingWindow4"] = "True", ["DFFlagCoreScriptTelemetry2"] = "False",
    ["DFFlagEnableSoundPreloading"] = "True", ["DFFlagOptimizePartsInPart"] = "True",
    ["DFFlagDisableDPIScale"] = "True", ["DFFlagDebugPerfMode"] = "True",
    ["DFIntRaknetBandwidthInfluxHundredthsPercentageV2"] = "10000", ["DFIntRakNetClockDriftAdjustmentPerPingMillisecond"] = "100",
    ["DFIntRaknetBandwidthPingSendEveryXSeconds"] = "1", ["DFIntRakNetNakResendDelayRttPercent"] = "50",
    ["DFIntRakNetNakResendDelayMsMax"] = "100", ["DFIntRakNetNakResendDelayMs"] = "10",
    ["DFIntRakNetResendRttMultiple"] = "1", ["DFIntRakNetSelectTimeoutMs"] = "1",
    ["DFIntRakNetLoopMs"] = "1", ["DFIntRakNetMinAckGrowthPercent"] = "0",
    ["DFIntRakNetMtuValue1InBytes"] = "1280", ["DFIntRakNetMtuValue2InBytes"] = "1240",
    ["DFIntRakNetMtuValue3InBytes"] = "1200", ["DFIntConnectionMTUSize"] = "1260",
    ["DFIntMaxReceiveToDeserializeLatencyMilliseconds"] = "15", ["DFIntNetworkInDeserializeLimitGameplayMsClient"] = "6",
    ["DFIntNetworkInProcessLimitGameplayMsClient"] = "6", ["DFIntClientPacketHealthyAllocationPercent"] = "20",
    ["DFIntClientPacketMaxFrameMicroseconds"] = "200", ["DFIntClientPacketExcessMicroseconds"] = "1000",
    ["DFIntClientPacketMinMicroseconds"] = "1", ["DFIntClientPacketMaxDelayMs"] = "11",
    ["DFIntMaxWaitTimeBeforeForcePacketProcessMS"] = "1", ["DFIntMaxProcessPacketsStepsPerCyclic"] = "5000",
    ["DFIntMaxProcessPacketsStepsAccumulated"] = "0", ["DFIntMaxProcessPacketsJobScaling"] = "10000",
    ["DFIntLargePacketQueueSizeCutoffMB"] = "1000", ["DFIntDataSenderRate"] = "1000",
    ["DFIntDataSenderMaxBandwidthBps"] = "2147483647", ["DFIntDataSenderMaxJoinBandwidthBps"] = "2147483647",
    ["DFIntS2PhysicsSenderRate"] = "1000", ["DFIntS2NumPhysicsPacketsPerStep"] = "100",
    ["DFIntPhysicsSenderMaxBandwidthBps"] = "2147483647", ["DFIntPhysicsSenderMaxBandwidthBpsScaling"] = "1000",
    ["FIntPGSAngularDampingPermilPersecond"] = "0", ["DFFlagPhysicsSkipNonRealTimeHumanoidForceCalc2"] = "True",
    ["FFlagDebugDisplayFPS"] = "True", ["DFIntSignalRHubConnectionHeartbeatTimerRateMs"] = "1000",
    ["DFIntSignalRHubConnectionBaseRetryTimeMs"] = "100", ["DFIntSignalRCoreKeepAlivePingPeriodMs"] = "250",
    ["DFIntSignalRCoreServerTimeoutMs"] = "11100", ["DFIntSignalRCoreTimerMs"] = "750",
    ["DFIntSignalRCoreRpcQueueSize"] = "256", ["DFIntAnimationLodFacsVisibilityDenominator"] = "0",
    ["DFIntAnimationLodFacsDistanceMin"] = "0", ["DFIntAnimationLodFacsDistanceMax"] = "0",
    ["DFIntDebugFRMQualityLevelOverride"] = "1", ["DFIntDebugDynamicRenderKiloPixels"] = "1100",
    ["DFIntDebugRestrictGCDistance"] = "1", ["DFIntWaitOnUpdateNetworkLoopEndedMS"] = "100",
    ["DFIntWaitOnRecvFromLoopEndedMS"] = "100", ["FIntRenderMaxShadowAtlasUsageBeforeDownscale"] = "80",
    ["FIntRenderShadowMapDepthCacheMemLimit"] = "192", ["FIntUITextureMaxRenderTextureSize"] = "1024",
    ["FIntRakNetResendBufferArrayLength"] = "128", ["FIntTerrainOTAMaxTextureSize"] = "1024",
    ["FIntOcclusionWorkerThreadCount"] = "5", ["FIntDefaultMeshCacheSizeMB"] = "256",
    ["FIntRobloxGuiBlurIntensity"] = "0", ["FIntTerrainArraySliceSize"] = "0",
    ["FIntDebugForceMSAASamples"] = "1", ["FIntRenderShadowmapBias"] = "0",
    ["FIntFRMMaxGrassDistance"] = "0", ["FIntFRMMinGrassDistance"] = "0",
    ["FIntGrassMovementReducedMotionFactor"] = "0", ["FIntDebugTextureManagerSkipMips"] = "7",
    ["FIntPerformanceTelemetryQueueProcessLimit"] = "0", ["FIntTelemetryProfilerFrequency"] = "0",
    ["FIntRenderLocalLightFadeInMs"] = "0", ["FIntReportDeviceInfoRollout"] = "0",
    ["FFlagRenderAllocateShadowMapResourcesOnDemand"] = "True", ["FFlagSpecifyNetworkReplicatorScopeForItems"] = "True",
    ["FFlagTaskSchedulerLimitTargetFpsTo2402"] = "False", ["FFlagHandleAltEnterFullscreenManually"] = "False",
    ["FFlagGameBasicSettingsFramerateCap5"] = "False", ["FFlagSpecifyNetworkReplicatorScope"] = "True",
    ["FFlagSendRenderFidelityTelemetry2"] = "False", ["FFlagRenderGpuTextureCompressor"] = "True",
    ["FFlagBaseThreadPoolUseRuntime2"] = "True", ["FFlagCacheTextBoundsInGuiText"] = "True",
    ["FFlagEnableTelemetryService1"] = "False", ["FFlagDebugGraphicsPreferD3D11"] = "True",
    ["FFlagPerfDataOnTelemetryV2"] = "False", ["FFlagOpenTelemetryEnabled2"] = "False",
    ["FFlagRbxStorageUseMemCache"] = "True", ["FFlagDebugForceGenerateHSR"] = "True",
    ["FFlagRenderInitShadowmaps"] = "True", ["FFlagFastGPULightCulling3"] = "True",
    ["FFlagDebugSkyGray"] = "True", ["FFlagDebugRenderingSetDeterministic"] = "True",
    ["FLogNetwork"] = "7",
    -- Custom Extra Flags
    ["DFIntFrameRateCap"] = "9999", ["DFIntMaxFrameRate"] = "9999",
    ["FFlagDisableVSync"] = "True", ["FFlagDisableTextures"] = "True",
    ["FFlagDisableSurfaceAppearance"] = "True", ["DFFlagDisableSSAO"] = "True",
    ["FFlagDisableSSAO"] = "True", ["FFlagDisablePostFx"] = "True",
    ["FFlagDisableBloom"] = "True", ["FFlagDisableDepthOfField"] = "True",
    ["FFlagDisableSunRays"] = "True", ["FFlagDisableAntiAliasing"] = "True",
    ["FFlagDisableMotionBlur"] = "True", ["FFlagRenderShadowIntensity"] = "0",
    ["FFlagRenderShadowIntensityOverride"] = "True", ["FFlagDisableShadows"] = "True",
    ["FFlagDisableAtmosphere"] = "True", ["FFlagDisableSky"] = "True",
    ["FFlagDisableFog"] = "True", ["FFlagDisableTerrainDecoration"] = "True",
    ["FFlagDisableLODTransitions"] = "True", ["FFlagForceLOD0"] = "True",
    ["DFIntLODBias"] = "8", ["DFFlagDebugRenderForceTechnologyVoxel"] = "True",
    ["FFlagDebugPauseVoxelizer"] = "True", ["DFIntSolverSpringDamping"] = "0",
    ["DFIntMaxSimultaneousPhysicsJobs"] = "1", ["DFIntPhysicsStepPerFrame"] = "1",
    ["DFIntMaximumCollisionIterations"] = "1", ["DFIntSolverConvergenceIterations"] = "1",
    ["DFIntFrameBufferPoolSize"] = "1", ["DFIntDebugEngineOptimizationLevel"] = "3",
    ["DFFlagDisableGPUOcclusion"] = "True", ["FFlagDisableMultiSample"] = "True",
    ["FFlagDisableHDR"] = "True", ["FFlagDisableToneMapping"] = "True",
    ["FFlagRenderDisableForwardLights"] = "True", ["DFIntNumberOfRenderPasses"] = "1",
    ["DFIntMaxConcurrentRenderPasses"] = "1",
}

-- ============================================
-- 3. UI HELPERS
-- ============================================
local function mkCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = parent
    return c
end

local function mkStroke(parent, color, transparency, thickness)
    local s = Instance.new("UIStroke")
    s.Thickness = thickness or 0.6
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
        local delta = UserInputService:GetMouseLocation() - startPos
        frame.Position = UDim2.new(startFrame.X.Scale, startFrame.X.Offset + delta.X, startFrame.Y.Scale, startFrame.Y.Offset + delta.Y)
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag = false
        end
    end)
end

-- ============================================
-- 4. BADGE NOTIFICATION SYSTEM (MỚI)
-- ============================================
local notifGui = Instance.new("ScreenGui")
notifGui.Name = "LegacyNotif"
notifGui.ResetOnSpawn = false
notifGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
notifGui.DisplayOrder = 2147483647
pcall(function() notifGui.Parent = uiParent end)

local activeNotifs = {}
local NOTIF_CONST = { WIDTH = 280, HEIGHT = 65, PADDING = 8, BG = Color3.fromRGB(15, 15, 15), TEXT = Color3.fromRGB(255, 255, 255), SUB = Color3.fromRGB(170, 170, 170), SPEED = 0.3 }

local function updateNotifs()
    for i, data in ipairs(activeNotifs) do
        local targetY = -NOTIF_CONST.PADDING - ((i - 1) * (NOTIF_CONST.HEIGHT + NOTIF_CONST.PADDING))
        TweenService:Create(data.Container, TweenInfo.new(NOTIF_CONST.SPEED, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = UDim2.new(1, -NOTIF_CONST.PADDING, 1, targetY)
        }):Play()
    end
end

local function showBadge(title, msg, isError)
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
    mkCorner(frame, 6)
    
    local accentColor = isError and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(255, 255, 255)
    mkStroke(frame, accentColor, 0.4, 0.8)

    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(0, 3, 1, -10)
    accent.Position = UDim2.new(0, 5, 0, 5)
    accent.BackgroundColor3 = accentColor
    accent.BorderSizePixel = 0
    accent.Parent = frame
    mkCorner(accent, 2)

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -40, 0, 18)
    titleLabel.Position = UDim2.new(0, 14, 0, 8)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.TextColor3 = accentColor
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 12
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = frame

    local msgLabel = Instance.new("TextLabel")
    msgLabel.Size = UDim2.new(1, -30, 0, 28)
    msgLabel.Position = UDim2.new(0, 14, 0, 28)
    msgLabel.BackgroundTransparency = 1
    msgLabel.Text = msg
    msgLabel.TextColor3 = NOTIF_CONST.SUB
    msgLabel.Font = Enum.Font.Gotham
    msgLabel.TextSize = 10
    msgLabel.TextWrapped = true
    msgLabel.TextXAlignment = Enum.TextXAlignment.Left
    msgLabel.TextYAlignment = Enum.TextYAlignment.Top
    msgLabel.Parent = frame

    local notifData = { Container = container }
    table.insert(activeNotifs, 1, notifData)
    updateNotifs()

    task.delay(isError and 4 or 3, function()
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
    end)
end

-- ============================================
-- 5. EXECUTOR CHECK
-- ============================================
if not setfflag then
    showBadge("ERROR", "UNSUPPORTED EXECUTOR", true)
    return
end

-- ============================================
-- 6. ENGINE OPTIMIZATION
-- ============================================
local optimizeActive = false
local function startEngineOptimizations()
    if optimizeActive then return end
    optimizeActive = true

    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
        settings().Rendering.AnimationWeightedBlendFix = Enum.AnimationWeightedBlendFix.Disabled
        settings().Rendering.EagerBulkExecution = true
    end)

    pcall(function()
        Workspace.StreamingEnabled = true
        Workspace.StreamingTargetRadius = 80
        Workspace.StreamingMinRadius = 40
    end)

    pcall(function()
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") or v:IsA("Sky") or v:IsA("Atmosphere") or v:IsA("Clouds") then
                v:Destroy()
            end
        end
        Lighting.GlobalShadows = false
    end)

    pcall(function()
        if Terrain then
            Terrain.WaterWaveSize = 0
            Terrain.WaterWaveSpeed = 0
            Terrain.WaterReflectance = 0
            Terrain.WaterTransparency = 0
            Terrain.Decoration = false
        end
    end)

    local charModels = {}
    local function watchChar(plr)
        if plr.Character then charModels[plr.Character] = true end
        plr.CharacterAdded:Connect(function(c) charModels[c] = true end)
    end
    for _, plr in ipairs(Players:GetPlayers()) do watchChar(plr) end
    Players.PlayerAdded:Connect(watchChar)

    local function isChar(v)
        local cur = v
        while cur do
            if charModels[cur] then return true end
            if cur:IsA("Accessory") or cur:IsA("Tool") then return true end
            cur = cur.Parent
        end
        return false
    end

    local killTypes = {
        ParticleEmitter = true, Trail = true, Smoke = true, Fire = true,
        Sparkles = true, Beam = true, Highlight = true, SelectionBox = true,
        BoxHandleAdornment = true, PointLight = true, SpotLight = true,
        SurfaceLight = true, ForceField = true, Explosion = true,
        Animation = true, SurfaceAppearance = true, Decal = true, Texture = true, SpecialMesh = true,
    }

    local function handleObject(v)
        if v:IsA("BillboardGui") or v:IsA("TextLabel") or v:IsA("TextButton") or v:IsA("Humanoid") then return end
        if isChar(v) then return end
        local cn = v.ClassName
        if killTypes[cn] then
            pcall(function() v:Destroy() end)
        elseif cn == "Part" or cn == "MeshPart" or cn == "UnionOperation" or cn == "WedgePart" then
            pcall(function()
                v.Material = Enum.Material.SmoothPlastic
                v.Reflectance = 0
                v.CastShadow = false
            end)
        end
    end

    task.spawn(function()
        local descendants = Workspace:GetDescendants()
        for i = 1, #descendants do
            handleObject(descendants[i])
            if i % 1000 == 0 then task.wait() end
        end
    end)

    Workspace.DescendantAdded:Connect(function(v)
        task.defer(function() pcall(function() handleObject(v) end) end)
    end)

    local CULL_DIST_SQ = 70 * 70
    local culled = {}
    task.spawn(function()
        while true do
            task.wait(0.8)
            pcall(function()
                if not Camera then return end
                local camPos = Camera.CFrame.Position
                for _, v in ipairs(Workspace:GetChildren()) do
                    if v:IsA("BasePart") and not isChar(v) then
                        local pos = v.Position
                        if pos.Y >= camPos.Y - 3 then
                            local dx, dy, dz = pos.X - camPos.X, pos.Y - camPos.Y, pos.Z - camPos.Z
                            local shouldHide = (dx*dx + dy*dy + dz*dz) > CULL_DIST_SQ
                            if shouldHide and not culled[v] then
                                culled[v] = true
                                pcall(function() v.LocalTransparencyModifier = 1 end)
                            elseif not shouldHide and culled[v] then
                                culled[v] = false
                                pcall(function() v.LocalTransparencyModifier = 0 end)
                            end
                        end
                    end
                end
            end)
        end
    end)

    task.spawn(function()
        while true do
            task.wait(8)
            pcall(function()
                if not Camera then return end
                local camPos = Camera.CFrame.Position
                for _, v in ipairs(Workspace:GetDescendants()) do
                    if v:IsA("Sound") and v.Playing then
                        local parent = v.Parent
                        if parent and parent:IsA("BasePart") then
                            local d = parent.Position - camPos
                            if d.X*d.X + d.Y*d.Y + d.Z*d.Z > 4900 then v.Volume = 0 end
                        end
                    end
                end
            end)
        end
    end)

    pcall(function()
        local count = 0
        for _, v in ipairs(Lighting:GetDescendants()) do
            if v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") then
                count = count + 1
                if count > 8 then v.Enabled = false end
            end
        end
    end)

    pcall(function()
        LocalPlayer.Idled:Connect(function()
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end)
    end)
    task.spawn(function()
        while true do
            task.wait(100)
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end)

    task.spawn(function()
        while true do
            task.wait(60)
            pcall(function() collectgarbage("collect") end)
        end
    end)
end

-- ============================================
-- 7. LOADER UI (MỚI)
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
loader.BackgroundTransparency = 0.5
loader.BorderSizePixel = 0
loader.Parent = mainGui

local loadCard = Instance.new("Frame")
loadCard.Size = UDim2.new(0, 300, 0, 80)
loadCard.Position = UDim2.new(0.5, -150, 0.5, -40)
loadCard.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
loadCard.BorderSizePixel = 0
loadCard.Parent = loader
mkCorner(loadCard, 8)
mkStroke(loadCard, Color3.fromRGB(255, 255, 255), 0.4, 1)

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
loadSub.Text = "Initializing assets..."
loadSub.TextColor3 = Color3.fromRGB(140, 140, 140)
loadSub.Font = Enum.Font.Gotham
loadSub.TextSize = 10
loadSub.Parent = loadCard

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(1, -20, 0, 3)
barBg.Position = UDim2.new(0, 10, 0, 58)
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

task.spawn(function()
    local states = {
        "Initializing assets...",
        "Bypassing security...",
        "Injecting FFlags...",
        "Optimizing engine...",
        "Finalizing..."
    }
    for _, text in ipairs(states) do
        loadSub.Text = text
        task.wait(0.4)
    end
end)

-- ============================================
-- 8. MAIN MENU (2 Tab: FFlag, Misc)
-- ============================================
local menu = Instance.new("Frame")
menu.Size = UDim2.new(0, 300, 0, 250) -- Tăng chiều cao
menu.Position = UDim2.new(0.5, -150, 0.5, -125)
menu.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
menu.BorderSizePixel = 0
menu.Visible = false
menu.Parent = mainGui
mkCorner(menu, 8)
mkStroke(menu, Color3.fromRGB(255, 255, 255), 0.4, 1)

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
betaLabel.Text = "v1.2"
betaLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
betaLabel.Font = Enum.Font.GothamBold
betaLabel.TextSize = 9
betaLabel.Parent = betaBadge

local menuSub = Instance.new("TextLabel")
menuSub.Size = UDim2.new(1, -60, 0, 12)
menuSub.Position = UDim2.new(0, 12, 0, 30)
menuSub.BackgroundTransparency = 1
menuSub.Text = "by @markx29001 on tiktok"
menuSub.TextColor3 = Color3.fromRGB(140, 140, 140)
menuSub.Font = Enum.Font.Gotham
menuSub.TextSize = 10
menuSub.TextXAlignment = Enum.TextXAlignment.Left
menuSub.Parent = menu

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

-- Thanh Tab
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -24, 0, 28)
tabBar.Position = UDim2.new(0, 12, 0, 48)
tabBar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
tabBar.BorderSizePixel = 0
tabBar.Parent = menu
mkCorner(tabBar, 6)

local function createTabBtn(text, xPos, xSize)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(xSize, -4, 1, -4)
    b.Position = UDim2.new(xPos, 2, 0, 2)
    b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    b.BackgroundTransparency = 1
    b.BorderSizePixel = 0
    b.Text = ""
    b.AutoButtonColor = false
    b.Parent = tabBar
    mkCorner(b, 4)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 1, 0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(150, 150, 150)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 11
    l.Parent = b
    return b, l
end

local fflagTab, fflagTabLbl = createTabBtn("FFLAG", 0, 0.5)
local miscTab, miscTabLbl = createTabBtn("MISC", 0.5, 0.5)

-- Content Area
local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -24, 1, -100)
contentArea.Position = UDim2.new(0, 12, 0, 82)
contentArea.BackgroundTransparency = 1
contentArea.Parent = menu

-- Trang FFlag
local fflagPage = Instance.new("Frame")
fflagPage.Size = UDim2.new(1, 0, 1, 0)
fflagPage.BackgroundTransparency = 1
fflagPage.Visible = true
fflagPage.Parent = contentArea

-- Trang Misc
local miscPage = Instance.new("Frame")
miscPage.Size = UDim2.new(1, 0, 1, 0)
miscPage.BackgroundTransparency = 1
miscPage.Visible = false
miscPage.Parent = contentArea

-- ============================================
-- 9. TẠO TOGGLE FUNCTION
-- ============================================
local function createToggle(parent, yPos, labelText, defaultState, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 32)
    holder.Position = UDim2.new(0, 0, 0, yPos)
    holder.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    holder.BorderSizePixel = 0
    holder.Parent = parent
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
-- 10. CHỨC NĂNG TAB FFLAG
-- ============================================
local flagsApplied = false
local currentSkyColor = "Default" -- Default hoặc Gray

createToggle(fflagPage, 0, "Apply FFlags (Overhaul + Custom)", false, function(state)
    if state then
        if flagsApplied then
            showBadge("FFlags Already Applied", "These fflags have already been applied.", false)
        else
            -- 1. Apply Overhaul
            local totalFlags = 0
            for _ in pairs(flagtables) do totalFlags = totalFlags + 1 end
            pcall(function()
                for k, v in pairs(flagtables) do setfflag(k, tostring(v)) end
            end)
            
            -- 2. Apply Custom Sky Color
            if currentSkyColor == "Gray" then
                pcall(function() setfflag("FFlagDebugSkyGray", "True") end)
            else
                pcall(function() setfflag("FFlagDebugSkyGray", "False") end)
            end
            
            flagsApplied = true
            showBadge("FFlags Applied", "Applied " .. totalFlags .. " fflags successfully.", false)
            startEngineOptimizations()
        end
    else
        flagsApplied = false
    end
end)

-- Sky Color Selector
local skyFrame = Instance.new("Frame")
skyFrame.Size = UDim2.new(1, 0, 0, 32)
skyFrame.Position = UDim2.new(0, 0, 0, 40)
skyFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
skyFrame.BorderSizePixel = 0
skyFrame.Parent = fflagPage
mkCorner(skyFrame, 6)

local skyLbl = Instance.new("TextLabel")
skyLbl.Size = UDim2.new(0.5, 0, 1, 0)
skyLbl.Position = UDim2.new(0, 10, 0, 0)
skyLbl.BackgroundTransparency = 1
skyLbl.Text = "Sky Color"
skyLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
skyLbl.Font = Enum.Font.Gotham
skyLbl.TextSize = 12
skyLbl.TextXAlignment = Enum.TextXAlignment.Left
skyLbl.Parent = skyFrame

local function createSkyBtn(text, xPos)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 60, 0, 22)
    b.Position = UDim2.new(1, xPos, 0.5, -11)
    b.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = Color3.fromRGB(200, 200, 200)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.AutoButtonColor = false
    b.Parent = skyFrame
    mkCorner(b, 4)
    return b
end

local grayBtn = createSkyBtn("Gray", -130)
local defaultBtn = createSkyBtn("Default", -65)

local function updateSkyBtns()
    if currentSkyColor == "Gray" then
        grayBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        grayBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
        defaultBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        defaultBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    else
        defaultBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        defaultBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
        grayBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        grayBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    end
end
updateSkyBtns()

grayBtn.MouseButton1Click:Connect(function()
    currentSkyColor = "Gray"
    updateSkyBtns()
    if flagsApplied then
        pcall(function() setfflag("FFlagDebugSkyGray", "True") end)
        showBadge("Sky Color", "Sky set to Gray.", false)
    end
end)

defaultBtn.MouseButton1Click:Connect(function()
    currentSkyColor = "Default"
    updateSkyBtns()
    if flagsApplied then
        pcall(function() setfflag("FFlagDebugSkyGray", "False") end)
        showBadge("Sky Color", "Sky reverted to default.", false)
    end
end)

-- ============================================
-- 11. CHỨC NĂNG TAB MISC
-- ============================================
-- 11.1 FPS Counter
local fpsVisible = true
createToggle(miscPage, 0, "FPS Counter", true, function(state)
    fpsVisible = state
    fpsGui.Visible = state
end)

-- 11.2 Infinite Yield
local iyBtn = Instance.new("TextButton")
iyBtn.Size = UDim2.new(1, 0, 0, 32)
iyBtn.Position = UDim2.new(0, 0, 0, 40)
iyBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
iyBtn.BorderSizePixel = 0
iyBtn.Text = ""
iyBtn.AutoButtonColor = false
iyBtn.Parent = miscPage
mkCorner(iyBtn, 6)

local iyLbl = Instance.new("TextLabel")
iyLbl.Size = UDim2.new(1, -60, 1, 0)
iyLbl.Position = UDim2.new(0, 10, 0, 0)
iyLbl.BackgroundTransparency = 1
iyLbl.Text = "Infinite Yield"
iyLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
iyLbl.Font = Enum.Font.Gotham
iyLbl.TextSize = 12
iyLbl.TextXAlignment = Enum.TextXAlignment.Left
iyLbl.Parent = iyBtn

local openIyBtn = Instance.new("TextButton")
openIyBtn.Size = UDim2.new(0, 60, 0, 22)
openIyBtn.Position = UDim2.new(1, -70, 0.5, -11)
openIyBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
openIyBtn.BorderSizePixel = 0
openIyBtn.Text = "OPEN"
openIyBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
openIyBtn.Font = Enum.Font.GothamBold
openIyBtn.TextSize = 10
openIyBtn.AutoButtonColor = false
openIyBtn.Parent = iyBtn
mkCorner(openIyBtn, 4)

openIyBtn.MouseButton1Click:Connect(function()
    showBadge("Infinite Yield", "Loading script...", false)
    task.spawn(function()
        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
        end)
    end)
end)

-- ============================================
-- 12. CHUYỂN TAB
-- ============================================
local currentTab = "fflag"
local function switchTab(tabName)
    if currentTab == tabName then return end
    currentTab = tabName
    if tabName == "fflag" then
        fflagPage.Visible = true
        miscPage.Visible = false
        TweenService:Create(fflagTab, TweenInfo.new(0.2), {BackgroundTransparency = 0}):Play()
        TweenService:Create(miscTab, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
        fflagTabLbl.TextColor3 = Color3.fromRGB(0, 0, 0)
        miscTabLbl.TextColor3 = Color3.fromRGB(150, 150, 150)
    else
        fflagPage.Visible = false
        miscPage.Visible = true
        TweenService:Create(fflagTab, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
        TweenService:Create(miscTab, TweenInfo.new(0.2), {BackgroundTransparency = 0}):Play()
        fflagTabLbl.TextColor3 = Color3.fromRGB(150, 150, 150)
        miscTabLbl.TextColor3 = Color3.fromRGB(0, 0, 0)
    end
end

fflagTab.MouseButton1Click:Connect(function() switchTab("fflag") end)
miscTab.MouseButton1Click:Connect(function() switchTab("misc") end)

-- ============================================
-- 13. FPS COUNTER (MỚI)
-- ============================================
local fpsGui = Instance.new("ScreenGui")
fpsGui.Name = "LegacyFPS"
fpsGui.ResetOnSpawn = false
fpsGui.IgnoreGuiInset = true
fpsGui.DisplayOrder = 2147483647
fpsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
fpsGui.Parent = uiParent

local fpsCounter = Instance.new("Frame")
fpsCounter.Size = UDim2.new(0, 140, 0, 32) -- Kích thước mới
fpsCounter.Position = UDim2.new(0.5, -70, 0, 15)
fpsCounter.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
fpsCounter.BackgroundTransparency = 0.05
fpsCounter.BorderSizePixel = 0
fpsCounter.Parent = fpsGui
mkCorner(fpsCounter, 6)
mkStroke(fpsCounter, Color3.fromRGB(255, 255, 255), 0.6, 0.8)

local fpsText = Instance.new("TextLabel")
fpsText.Size = UDim2.new(0.5, 0, 1, 0)
fpsText.BackgroundTransparency = 1
fpsText.Text = "60"
fpsText.TextColor3 = Color3.fromRGB(255, 255, 255)
fpsText.Font = Enum.Font.GothamBlack
fpsText.TextSize = 14
fpsText.TextXAlignment = Enum.TextXAlignment.Center
fpsText.Parent = fpsCounter

local pingText = Instance.new("TextLabel")
pingText.Size = UDim2.new(0.5, 0, 1, 0)
pingText.Position = UDim2.new(0.5, 0, 0, 0)
pingText.BackgroundTransparency = 1
pingText.Text = "50"
pingText.TextColor3 = Color3.fromRGB(255, 255, 255)
pingText.Font = Enum.Font.GothamBlack
pingText.TextSize = 14
pingText.TextXAlignment = Enum.TextXAlignment.Center
pingText.Parent = fpsCounter

mkDraggable(fpsCounter, fpsCounter)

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
-- 14. MINIMIZE BUTTON
-- ============================================
local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 36, 0, 36)
miniBtn.Position = UDim2.new(0.5, -18, 0.5, -18)
miniBtn.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
miniBtn.Text = "F"
miniBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
miniBtn.Font = Enum.Font.GothamBlack
miniBtn.TextSize = 18
miniBtn.AutoButtonColor = false
miniBtn.Visible = false
miniBtn.Parent = mainGui
mkCorner(miniBtn, 6)
mkStroke(miniBtn, Color3.fromRGB(255, 255, 255), 0.4, 0.8)

mkDraggable(miniBtn, miniBtn)

miniBtn.MouseButton1Click:Connect(function()
    menu.Visible = true
    miniBtn.Visible = false
end)

-- ============================================
-- 15. MENU LOGIC & BOOT SEQUENCE
-- ============================================
mkDraggable(menu, menuTitle)

minBtn.MouseButton1Click:Connect(function()
    menu.Visible = false
    miniBtn.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
    mainGui:Destroy()
    fpsGui:Destroy()
    notifGui:Destroy()
end)

task.spawn(function()
    local startTime = tick()
    local duration = 2.2
    while true do
        local progress = math.min((tick() - startTime) / duration, 1)
        barFill.Size = UDim2.new(progress, 0, 1, 0)
        if progress >= 1 then break end
        task.wait(0.02)
    end
    
    task.wait(0.2)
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
    switchTab("fflag") -- Mặc định mở FFlag tab để tránh bug
end)

print("[Legacy Optimizer v1.2] Loaded — by @markx29001 on tiktok")