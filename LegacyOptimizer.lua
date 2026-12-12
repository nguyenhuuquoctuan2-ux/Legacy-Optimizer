-- ============================================
-- LEGACY OPTIMIZER v1.0 (Beta)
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
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local uiParent = PlayerGui
pcall(function()
    if gethui then uiParent = gethui() end
end)

-- ============================================
-- 1. DỌN DẸP UI CŨ
-- ============================================
local function destroyOldUI()
    for _, v in pairs(PlayerGui:GetChildren()) do
        if v:IsA("ScreenGui") then
            local n = v.Name:lower()
            if n:find("legacy") or n:find("markx") then
                pcall(function() v:Destroy() end)
            end
        end
    end
    pcall(function()
        for _, v in pairs(CoreGui:GetChildren()) do
            if v:IsA("ScreenGui") then
                local n = v.Name:lower()
                if n:find("legacy") or n:find("markx") then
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
-- 2. FFLAGS DATABASE
-- ============================================
local flagtables = {
    -- Custom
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
    -- Overhaul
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
}

-- ============================================
-- 3. UI HELPERS
-- ============================================
local function mkCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 12)
    c.Parent = parent
    return c
end

local function mkStroke(parent, color, transparency, thickness)
    local s = Instance.new("UIStroke")
    s.Thickness = thickness or 0.5
    s.Color = color or Color3.fromRGB(255, 255, 255)
    s.Transparency = transparency or 0.8
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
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
-- 4. BADGE NOTIFICATION SYSTEM
-- ============================================
local notifGui = Instance.new("ScreenGui")
notifGui.Name = "LegacyNotif"
notifGui.ResetOnSpawn = false
notifGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
notifGui.DisplayOrder = 2147483647
pcall(function() notifGui.Parent = uiParent end)

local activeNotifs = {}
local NOTIF_CONST = { WIDTH = 280, HEIGHT = 65, PADDING = 8, BG = Color3.fromRGB(20, 20, 25), TEXT = Color3.fromRGB(255, 255, 255), SUB = Color3.fromRGB(170, 170, 180), SPEED = 0.35 }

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
    mkCorner(frame, 12)
    
    local accentColor = isError and Color3.fromRGB(255, 69, 58) or Color3.fromRGB(48, 209, 88)
    mkStroke(frame, accentColor, 0.7, 0.8)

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
-- 6. ENGINE OPTIMIZATION & MISC LOGIC
-- ============================================
local optimizeActive = false
local originalFOV = Camera.FieldOfView
local shakeReductionActive = false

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
-- 7. LOADER UI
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
loader.BackgroundTransparency = 0.4
loader.BorderSizePixel = 0
loader.Parent = mainGui

local loadCard = Instance.new("Frame")
loadCard.Size = UDim2.new(0, 280, 0, 70)
loadCard.Position = UDim2.new(0.5, -140, 0.5, -35)
loadCard.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
loadCard.BorderSizePixel = 0
loadCard.Parent = loader
mkCorner(loadCard, 16)
mkStroke(loadCard, Color3.fromRGB(255, 255, 255), 0.6, 0.8)

local loadTitle = Instance.new("TextLabel")
loadTitle.Size = UDim2.new(1, -20, 0, 22)
loadTitle.Position = UDim2.new(0, 14, 0, 12)
loadTitle.BackgroundTransparency = 1
loadTitle.Text = "Legacy Optimizer"
loadTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
loadTitle.Font = Enum.Font.GothamBold
loadTitle.TextSize = 15
loadTitle.TextXAlignment = Enum.TextXAlignment.Left
loadTitle.Parent = loadCard

local loadSub = Instance.new("TextLabel")
loadSub.Size = UDim2.new(1, -20, 0, 14)
loadSub.Position = UDim2.new(0, 14, 0, 34)
loadSub.BackgroundTransparency = 1
loadSub.Text = "Loading assets..."
loadSub.TextColor3 = Color3.fromRGB(160, 160, 170)
loadSub.Font = Enum.Font.Gotham
loadSub.TextSize = 10
loadSub.TextXAlignment = Enum.TextXAlignment.Left
loadSub.Parent = loadCard

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(1, -28, 0, 4)
barBg.Position = UDim2.new(0, 14, 0, 56)
barBg.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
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
    local states = { "Loading assets...", "Injecting Flags...", "Optimizing Engine...", "Finalizing..." }
    for _, txt in ipairs(states) do
        loadSub.Text = txt
        task.wait(0.5)
    end
end)

-- ============================================
-- 8. MAIN MENU
-- ============================================
local menu = Instance.new("Frame")
menu.Size = UDim2.new(0, 300, 0, 340)
menu.Position = UDim2.new(0.5, -150, 0.5, -170)
menu.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
menu.BorderSizePixel = 0
menu.Visible = false
menu.Parent = mainGui
mkCorner(menu, 16)
local menuStroke = mkStroke(menu, Color3.fromRGB(255, 255, 255), 0.85, 0.5)

task.spawn(function()
    while menu.Parent do
        local glow = (math.sin(tick() * 2) + 1) / 2
        menuStroke.Transparency = 0.75 + (glow * 0.15)
        task.wait(0.05)
    end
end)

-- Title Bar
local menuTitle = Instance.new("TextLabel")
menuTitle.Size = UDim2.new(1, -60, 0, 26)
menuTitle.Position = UDim2.new(0, 16, 0, 12)
menuTitle.BackgroundTransparency = 1
menuTitle.Text = "Legacy Optimizer"
menuTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
menuTitle.Font = Enum.Font.GothamBold
menuTitle.TextSize = 16
menuTitle.TextXAlignment = Enum.TextXAlignment.Left
menuTitle.Parent = menu

-- User Name (bổ sung)
local userLabel = Instance.new("TextLabel")
userLabel.Size = UDim2.new(1, -60, 0, 14)
userLabel.Position = UDim2.new(0, 16, 0, 36)
userLabel.BackgroundTransparency = 1
userLabel.Text = "by @markx29001 on tiktok | @" .. LocalPlayer.Name
userLabel.TextColor3 = Color3.fromRGB(160, 160, 170)
userLabel.Font = Enum.Font.Gotham
userLabel.TextSize = 10
userLabel.TextXAlignment = Enum.TextXAlignment.Left
userLabel.Parent = menu

-- Beta Badge
local betaBadge = Instance.new("Frame")
betaBadge.Size = UDim2.new(0, 55, 0, 18)
betaBadge.Position = UDim2.new(0, 152, 0, 16)
betaBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
betaBadge.BorderSizePixel = 0
betaBadge.Parent = menu
mkCorner(betaBadge, 999)

local betaLabel = Instance.new("TextLabel")
betaLabel.Size = UDim2.new(1, 0, 1, 0)
betaLabel.BackgroundTransparency = 1
betaLabel.Text = "v1.0 (beta)"
betaLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
betaLabel.Font = Enum.Font.GothamBold
betaLabel.TextSize = 9
betaLabel.Parent = betaBadge

-- Window Buttons
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 28, 0, 28)
minBtn.Position = UDim2.new(1, -60, 0, 14)
minBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 18
minBtn.AutoButtonColor = false
minBtn.Parent = menu
mkCorner(minBtn, 14)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -30, 0, 14)
closeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.AutoButtonColor = false
closeBtn.Parent = menu
mkCorner(closeBtn, 14)

-- Tab Bar
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -32, 0, 36)
tabBar.Position = UDim2.new(0, 16, 0, 60)
tabBar.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
tabBar.BorderSizePixel = 0
tabBar.Parent = menu
mkCorner(tabBar, 12)

local function createTabBtn(text, xPos, xSize)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(xSize, -4, 1, -6)
    b.Position = UDim2.new(xPos, 2, 0, 3)
    b.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    b.BackgroundTransparency = 1
    b.BorderSizePixel = 0
    b.Text = ""
    b.AutoButtonColor = false
    b.Parent = tabBar
    mkCorner(b, 10)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 1, 0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(160, 160, 170)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 11
    l.Parent = b
    return b, l
end

local fflagTab, fflagTabLbl = createTabBtn("FFlag", 0, 0.33)
local playerTab, playerTabLbl = createTabBtn("Local Player", 0.33, 0.34)
local miscTab, miscTabLbl = createTabBtn("Misc", 0.67, 0.33)

-- Content Area
local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -32, 1, -108)
contentArea.Position = UDim2.new(0, 16, 0, 102)
contentArea.BackgroundTransparency = 1
contentArea.Parent = menu

-- Trang FFlag
local fflagPage = Instance.new("Frame")
fflagPage.Size = UDim2.new(1, 0, 1, 0)
fflagPage.BackgroundTransparency = 1
fflagPage.Visible = true
fflagPage.Parent = contentArea

-- Trang Local Player
local playerPage = Instance.new("Frame")
playerPage.Size = UDim2.new(1, 0, 1, 0)
playerPage.BackgroundTransparency = 1
playerPage.Visible = false
playerPage.Parent = contentArea

-- Trang Misc
local miscPage = Instance.new("Frame")
miscPage.Size = UDim2.new(1, 0, 1, 0)
miscPage.BackgroundTransparency = 1
miscPage.Visible = false
miscPage.Parent = contentArea

-- ============================================
-- 9. TẠO TOGGLE FUNCTION (iOS 18 Animation)
-- ============================================
local function createToggle(parent, yPos, labelText, defaultState, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 38)
    holder.Position = UDim2.new(0, 0, 0, yPos)
    holder.BackgroundColor3 = Color3.fromRGB(28, 28, 33)
    holder.BorderSizePixel = 0
    holder.Parent = parent
    mkCorner(holder, 12)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = holder

    local tgBg = Instance.new("Frame")
    tgBg.Size = UDim2.new(0, 44, 0, 26)
    tgBg.Position = UDim2.new(1, -56, 0.5, -13)
    tgBg.BackgroundColor3 = defaultState and Color3.fromRGB(48, 209, 88) or Color3.fromRGB(60, 60, 65)
    tgBg.BorderSizePixel = 0
    tgBg.Parent = holder
    mkCorner(tgBg, 999)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 22, 0, 22)
    knob.Position = defaultState and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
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
        TweenService:Create(tgBg, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            BackgroundColor3 = state and Color3.fromRGB(48, 209, 88) or Color3.fromRGB(60, 60, 65)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = state and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
        }):Play()
        if callback then callback(state) end
    end)
end

-- ============================================
-- 10. CHỨC NĂNG TAB FFLAG
-- ============================================
local flagsApplied = false
local currentSkyColor = "Default"

createToggle(fflagPage, 0, "Apply FFlags", false, function(state)
    if state then
        if flagsApplied then
            showBadge("FFlags Already Applied", "These fflags have already been applied.", false)
        else
            local totalFlags = 0
            for _ in pairs(flagtables) do totalFlags = totalFlags + 1 end
            
            pcall(function()
                for k, v in pairs(flagtables) do setfflag(k, tostring(v)) end
            end)
            
            if currentSkyColor == "Gray" then
                pcall(function() setfflag("FFlagDebugSkyGray", "True") end)
            elseif currentSkyColor == "Black" then
                pcall(function() setfflag("FFlagDebugSkyGray", "False") end)
                pcall(function() Lighting.Brightness = 0; Lighting.Ambient = Color3.new(0,0,0); Lighting.OutdoorAmbient = Color3.new(0,0,0) end)
            else
                pcall(function() setfflag("FFlagDebugSkyGray", "False") end)
                pcall(function() Lighting.Brightness = 2; Lighting.Ambient = Color3.fromRGB(128,128,128); Lighting.OutdoorAmbient = Color3.fromRGB(128,128,128) end)
            end
            
            flagsApplied = true
            showBadge("FFlags Applied", "Applied " .. totalFlags .. " fflags successfully.", false)
            startEngineOptimizations()
        end
    else
        flagsApplied = false
    end
end)

-- Sky Selector (3 Màu)
local skyFrame = Instance.new("Frame")
skyFrame.Size = UDim2.new(1, 0, 0, 38)
skyFrame.Position = UDim2.new(0, 0, 0, 46)
skyFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 33)
skyFrame.BorderSizePixel = 0
skyFrame.Parent = fflagPage
mkCorner(skyFrame, 12)

local skyLbl = Instance.new("TextLabel")
skyLbl.Size = UDim2.new(0.4, 0, 1, 0)
skyLbl.Position = UDim2.new(0, 14, 0, 0)
skyLbl.BackgroundTransparency = 1
skyLbl.Text = "Sky Color"
skyLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
skyLbl.Font = Enum.Font.GothamMedium
skyLbl.TextSize = 12
skyLbl.TextXAlignment = Enum.TextXAlignment.Left
skyLbl.Parent = skyFrame

local function createSkyBtn(text, xPos)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 50, 0, 26)
    b.Position = UDim2.new(1, xPos, 0.5, -13)
    b.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = Color3.fromRGB(200, 200, 210)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.AutoButtonColor = false
    b.Parent = skyFrame
    mkCorner(b, 8)
    return b
end

local defBtn = createSkyBtn("Default", -180)
local grayBtn = createSkyBtn("Gray", -125)
local blackBtn = createSkyBtn("Black", -70)

local function updateSkyBtns()
    defBtn.BackgroundColor3 = currentSkyColor == "Default" and Color3.fromRGB(255,255,255) or Color3.fromRGB(45,45,50)
    defBtn.TextColor3 = currentSkyColor == "Default" and Color3.fromRGB(0,0,0) or Color3.fromRGB(200,200,210)
    grayBtn.BackgroundColor3 = currentSkyColor == "Gray" and Color3.fromRGB(255,255,255) or Color3.fromRGB(45,45,50)
    grayBtn.TextColor3 = currentSkyColor == "Gray" and Color3.fromRGB(0,0,0) or Color3.fromRGB(200,200,210)
    blackBtn.BackgroundColor3 = currentSkyColor == "Black" and Color3.fromRGB(255,255,255) or Color3.fromRGB(45,45,50)
    blackBtn.TextColor3 = currentSkyColor == "Black" and Color3.fromRGB(0,0,0) or Color3.fromRGB(200,200,210)
end
updateSkyBtns()

local function applySkyColor()
    if not flagsApplied then return end
    if currentSkyColor == "Gray" then
        pcall(function() setfflag("FFlagDebugSkyGray", "True") end)
        pcall(function() Lighting.Brightness = 2; Lighting.Ambient = Color3.fromRGB(128,128,128); Lighting.OutdoorAmbient = Color3.fromRGB(128,128,128) end)
    elseif currentSkyColor == "Black" then
        pcall(function() setfflag("FFlagDebugSkyGray", "False") end)
        pcall(function() Lighting.Brightness = 0; Lighting.Ambient = Color3.new(0,0,0); Lighting.OutdoorAmbient = Color3.new(0,0,0) end)
    else
        pcall(function() setfflag("FFlagDebugSkyGray", "False") end)
        pcall(function() Lighting.Brightness = 2; Lighting.Ambient = Color3.fromRGB(128,128,128); Lighting.OutdoorAmbient = Color3.fromRGB(128,128,128) end)
    end
end

defBtn.MouseButton1Click:Connect(function() currentSkyColor = "Default"; updateSkyBtns(); applySkyColor() end)
grayBtn.MouseButton1Click:Connect(function() currentSkyColor = "Gray"; updateSkyBtns(); applySkyColor() end)
blackBtn.MouseButton1Click:Connect(function() currentSkyColor = "Black"; updateSkyBtns(); applySkyColor() end)

-- ============================================
-- 11. CHỨC NĂNG TAB LOCAL PLAYER (Có FOV)
-- ============================================
-- WalkSpeed
local wsFrame = Instance.new("Frame")
wsFrame.Size = UDim2.new(1, 0, 0, 38)
wsFrame.Position = UDim2.new(0, 0, 0, 0)
wsFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 33)
wsFrame.BorderSizePixel = 0
wsFrame.Parent = playerPage
mkCorner(wsFrame, 12)

local wsLbl = Instance.new("TextLabel")
wsLbl.Size = UDim2.new(0.6, 0, 1, 0)
wsLbl.Position = UDim2.new(0, 14, 0, 0)
wsLbl.BackgroundTransparency = 1
wsLbl.Text = "WalkSpeed"
wsLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
wsLbl.Font = Enum.Font.GothamMedium
wsLbl.TextSize = 12
wsLbl.TextXAlignment = Enum.TextXAlignment.Left
wsLbl.Parent = wsFrame

local wsInput = Instance.new("TextBox")
wsInput.Size = UDim2.new(0, 60, 0, 26)
wsInput.Position = UDim2.new(1, -75, 0.5, -13)
wsInput.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
wsInput.BorderSizePixel = 0
wsInput.Text = "16"
wsInput.TextColor3 = Color3.fromRGB(255, 255, 255)
wsInput.Font = Enum.Font.GothamBold
wsInput.TextSize = 11
wsInput.ClearTextOnFocus = false
wsInput.Parent = wsFrame
mkCorner(wsInput, 8)

wsInput.FocusLost:Connect(function()
    local val = tonumber(wsInput.Text) or 16
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = val
    end
end)

-- JumpPower
local jpFrame = Instance.new("Frame")
jpFrame.Size = UDim2.new(1, 0, 0, 38)
jpFrame.Position = UDim2.new(0, 0, 0, 46)
jpFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 33)
jpFrame.BorderSizePixel = 0
jpFrame.Parent = playerPage
mkCorner(jpFrame, 12)

local jpLbl = Instance.new("TextLabel")
jpLbl.Size = UDim2.new(0.6, 0, 1, 0)
jpLbl.Position = UDim2.new(0, 14, 0, 0)
jpLbl.BackgroundTransparency = 1
jpLbl.Text = "JumpPower"
jpLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
jpLbl.Font = Enum.Font.GothamMedium
jpLbl.TextSize = 12
jpLbl.TextXAlignment = Enum.TextXAlignment.Left
jpLbl.Parent = jpFrame

local jpInput = Instance.new("TextBox")
jpInput.Size = UDim2.new(0, 60, 0, 26)
jpInput.Position = UDim2.new(1, -75, 0.5, -13)
jpInput.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
jpInput.BorderSizePixel = 0
jpInput.Text = "50"
jpInput.TextColor3 = Color3.fromRGB(255, 255, 255)
jpInput.Font = Enum.Font.GothamBold
jpInput.TextSize = 11
jpInput.ClearTextOnFocus = false
jpInput.Parent = jpFrame
mkCorner(jpInput, 8)

jpInput.FocusLost:Connect(function()
    local val = tonumber(jpInput.Text) or 50
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.JumpPower = val
    end
end)

-- FOV (Chuyển từ Misc sang đây)
local fovFrame = Instance.new("Frame")
fovFrame.Size = UDim2.new(1, 0, 0, 38)
fovFrame.Position = UDim2.new(0, 0, 0, 92)
fovFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 33)
fovFrame.BorderSizePixel = 0
fovFrame.Parent = playerPage
mkCorner(fovFrame, 12)

local fovLbl = Instance.new("TextLabel")
fovLbl.Size = UDim2.new(0.6, 0, 1, 0)
fovLbl.Position = UDim2.new(0, 14, 0, 0)
fovLbl.BackgroundTransparency = 1
fovLbl.Text = "Set FOV"
fovLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
fovLbl.Font = Enum.Font.GothamMedium
fovLbl.TextSize = 12
fovLbl.TextXAlignment = Enum.TextXAlignment.Left
fovLbl.Parent = fovFrame

local fovInput = Instance.new("TextBox")
fovInput.Size = UDim2.new(0, 60, 0, 26)
fovInput.Position = UDim2.new(1, -75, 0.5, -13)
fovInput.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
fovInput.BorderSizePixel = 0
fovInput.Text = tostring(originalFOV)
fovInput.TextColor3 = Color3.fromRGB(255, 255, 255)
fovInput.Font = Enum.Font.GothamBold
fovInput.TextSize = 11
fovInput.ClearTextOnFocus = false
fovInput.Parent = fovFrame
mkCorner(fovInput, 8)

fovInput.FocusLost:Connect(function()
    local val = tonumber(fovInput.Text)
    if val and val >= 30 and val <= 120 then
        Camera.FieldOfView = val
        showBadge("FOV Updated", "FOV set to " .. val, false)
    else
        fovInput.Text = tostring(originalFOV)
        showBadge("Error", "FOV must be between 30 and 120", true)
    end
end)

-- Unlimited Jump
local unlimitedJump = false
createToggle(playerPage, 138, "Unlimited Jump", false, function(state)
    unlimitedJump = state
    if state and LocalPlayer.Character then
        local hum = LocalPlayer.Character:WaitForChild("Humanoid")
        hum.StateChanged:Connect(function()
            if unlimitedJump then
                if hum:GetState() == Enum.HumanoidStateType.Freefall or hum:GetState() == Enum.HumanoidStateType.Jumping then
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
        end)
    end
end)

-- Fly (Roblox Default)
local flyActive = false
local flyBodyVel, flyBodyGyro
createToggle(playerPage, 184, "Fly", false, function(state)
    flyActive = state
    if state then
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = LocalPlayer.Character.HumanoidRootPart
            flyBodyVel = Instance.new("BodyVelocity", hrp)
            flyBodyVel.MaxForce = Vector3.new(4000, 4000, 4000)
            flyBodyVel.Velocity = Vector3.new(0, 0, 0)
            flyBodyGyro = Instance.new("BodyGyro", hrp)
            flyBodyGyro.MaxTorque = Vector3.new(4000, 4000, 4000)
            flyBodyGyro.P = 2000
            flyBodyGyro.CFrame = hrp.CFrame
            hrp.Anchored = true
            task.spawn(function()
                while flyActive do
                    RunService.RenderStepped:Wait()
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                        hrp.CFrame = hrp.CFrame + Camera.CFrame.LookVector * 2
                    elseif UserInputService:IsKeyDown(Enum.KeyCode.S) then
                        hrp.CFrame = hrp.CFrame - Camera.CFrame.LookVector * 2
                    elseif UserInputService:IsKeyDown(Enum.KeyCode.A) then
                        hrp.CFrame = hrp.CFrame - Camera.CFrame.RightVector * 2
                    elseif UserInputService:IsKeyDown(Enum.KeyCode.D) then
                        hrp.CFrame = hrp.CFrame + Camera.CFrame.RightVector * 2
                    elseif UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                        hrp.CFrame = hrp.CFrame + Vector3.new(0, 2, 0)
                    elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                        hrp.CFrame = hrp.CFrame - Vector3.new(0, 2, 0)
                    end
                end
            end)
        end
    else
        if flyBodyVel then flyBodyVel:Destroy() end
        if flyBodyGyro then flyBodyGyro:Destroy() end
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.Anchored = false
        end
    end
end)

-- Cam Lock
local camLockActive = false
local camLockTarget = nil
createToggle(playerPage, 230, "Cam Lock (Target Player)", false, function(state)
    camLockActive = state
    if state then
        local nearestPlayer = nil
        local shortestDist = math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") then
                local dist = (plr.Character.Head.Position - LocalPlayer.Character.Head.Position).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    nearestPlayer = plr
                end
            end
        end
        camLockTarget = nearestPlayer
        showBadge("Cam Lock", "Locked onto " .. (camLockTarget and camLockTarget.Name or "None"), false)
    else
        camLockTarget = nil
    end
end)

RunService.RenderStepped:Connect(function()
    if camLockActive and camLockTarget and camLockTarget.Character and camLockTarget.Character:FindFirstChild("Head") then
        local targetHead = camLockTarget.Character.Head
        local currentPos = Camera.CFrame.Position
        Camera.CFrame = CFrame.new(currentPos, targetHead.Position)
    end
end)

-- ============================================
-- 12. CHỨC NĂNG TAB MISC
-- ============================================
local fpsVisible = true
createToggle(miscPage, 0, "FPS Counter", true, function(state)
    fpsVisible = state
    fpsGui.Visible = state
end)

-- Reduce Camera Shakes
createToggle(miscPage, 46, "Reduce Camera Shakes", false, function(state)
    shakeReductionActive = state
    if state then
        showBadge("Camera", "Camera shake effects removed.", false)
    else
        showBadge("Camera", "Camera shake restored.", false)
    end
end)

-- Infinite Yield
local iyBtn = Instance.new("TextButton")
iyBtn.Size = UDim2.new(1, 0, 0, 38)
iyBtn.Position = UDim2.new(0, 0, 0, 92)
iyBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 33)
iyBtn.BorderSizePixel = 0
iyBtn.Text = ""
iyBtn.AutoButtonColor = false
iyBtn.Parent = miscPage
mkCorner(iyBtn, 12)

local iyLbl = Instance.new("TextLabel")
iyLbl.Size = UDim2.new(1, -70, 1, 0)
iyLbl.Position = UDim2.new(0, 14, 0, 0)
iyLbl.BackgroundTransparency = 1
iyLbl.Text = "Infinite Yield"
iyLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
iyLbl.Font = Enum.Font.GothamMedium
iyLbl.TextSize = 12
iyLbl.TextXAlignment = Enum.TextXAlignment.Left
iyLbl.Parent = iyBtn

local openIyBtn = Instance.new("TextButton")
openIyBtn.Size = UDim2.new(0, 65, 0, 26)
openIyBtn.Position = UDim2.new(1, -75, 0.5, -13)
openIyBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
openIyBtn.BorderSizePixel = 0
openIyBtn.Text = "OPEN"
openIyBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
openIyBtn.Font = Enum.Font.GothamBold
openIyBtn.TextSize = 10
openIyBtn.AutoButtonColor = false
openIyBtn.Parent = iyBtn
mkCorner(openIyBtn, 8)

openIyBtn.MouseButton1Click:Connect(function()
    showBadge("Infinite Yield", "Loading script...", false)
    task.spawn(function()
        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
        end)
    end)
end)

-- Follow TikTok
local tiktokRow = Instance.new("Frame")
tiktokRow.Size = UDim2.new(1, 0, 0, 38)
tiktokRow.Position = UDim2.new(0, 0, 0, 138)
tiktokRow.BackgroundColor3 = Color3.fromRGB(28, 28, 33)
tiktokRow.BorderSizePixel = 0
tiktokRow.Parent = miscPage
mkCorner(tiktokRow, 12)

local tiktokLbl = Instance.new("TextLabel")
tiktokLbl.Size = UDim2.new(1, -100, 1, 0)
tiktokLbl.Position = UDim2.new(0, 14, 0, 0)
tiktokLbl.BackgroundTransparency = 1
tiktokLbl.Text = "Follow @markx29001"
tiktokLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
tiktokLbl.Font = Enum.Font.GothamMedium
tiktokLbl.TextSize = 12
tiktokLbl.TextXAlignment = Enum.TextXAlignment.Left
tiktokLbl.Parent = tiktokRow

local copyBtn = Instance.new("TextButton")
copyBtn.Size = UDim2.new(0, 65, 0, 26)
copyBtn.Position = UDim2.new(1, -75, 0.5, -13)
copyBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
copyBtn.BorderSizePixel = 0
copyBtn.Text = "COPY"
copyBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
copyBtn.Font = Enum.Font.GothamBold
copyBtn.TextSize = 10
copyBtn.AutoButtonColor = false
copyBtn.Parent = tiktokRow
mkCorner(copyBtn, 8)

copyBtn.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard("https://www.tiktok.com/@markx29001")
        showBadge("Link Copied", "TikTok link copied to clipboard.", false)
    else
        showBadge("Error", "Clipboard not supported.", true)
    end
end)

-- Rejoin
local rejoinBtn = Instance.new("TextButton")
rejoinBtn.Size = UDim2.new(1, 0, 0, 38)
rejoinBtn.Position = UDim2.new(0, 0, 0, 184)
rejoinBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 33)
rejoinBtn.BorderSizePixel = 0
rejoinBtn.Text = "Rejoin Server"
rejoinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
rejoinBtn.Font = Enum.Font.GothamMedium
rejoinBtn.TextSize = 12
rejoinBtn.AutoButtonColor = false
rejoinBtn.Parent = miscPage
mkCorner(rejoinBtn, 12)

rejoinBtn.MouseButton1Click:Connect(function()
    showBadge("Server", "Rejoining same server...", false)
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end)

-- Logic Camera Shake
RunService.RenderStepped:Connect(function()
    if shakeReductionActive and Camera then
        local pos = Camera.CFrame.Position
        Camera.CFrame = CFrame.new(pos) * (Camera.CFrame - pos)
    end
end)

-- ============================================
-- 13. CHUYỂN TAB
-- ============================================
local currentTab = "fflag"
local function switchTab(tabName)
    if currentTab == tabName then return end
    currentTab = tabName
    fflagPage.Visible = tabName == "fflag"
    playerPage.Visible = tabName == "player"
    miscPage.Visible = tabName == "misc"
    
    TweenService:Create(fflagTab, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {BackgroundTransparency = tabName == "fflag" and 0 or 1}):Play()
    TweenService:Create(playerTab, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {BackgroundTransparency = tabName == "player" and 0 or 1}):Play()
    TweenService:Create(miscTab, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {BackgroundTransparency = tabName == "misc" and 0 or 1}):Play()
    
    fflagTabLbl.TextColor3 = tabName == "fflag" and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 160, 170)
    playerTabLbl.TextColor3 = tabName == "player" and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 160, 170)
    miscTabLbl.TextColor3 = tabName == "misc" and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 160, 170)
end

fflagTab.MouseButton1Click:Connect(function() switchTab("fflag") end)
playerTab.MouseButton1Click:Connect(function() switchTab("player") end)
miscTab.MouseButton1Click:Connect(function() switchTab("misc") end)

-- ============================================
-- 14. FPS COUNTER
-- ============================================
local fpsGui = Instance.new("ScreenGui")
fpsGui.Name = "LegacyFPS"
fpsGui.ResetOnSpawn = false
fpsGui.IgnoreGuiInset = true
fpsGui.DisplayOrder = 2147483647
fpsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
fpsGui.Parent = uiParent

local fpsCounter = Instance.new("Frame")
fpsCounter.Size = UDim2.new(0, 140, 0, 34)
fpsCounter.Position = UDim2.new(0.5, -70, 0, 15)
fpsCounter.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
fpsCounter.BackgroundTransparency = 0.1
fpsCounter.BorderSizePixel = 0
fpsCounter.Parent = fpsGui
mkCorner(fpsCounter, 10)
mkStroke(fpsCounter, Color3.fromRGB(255, 255, 255), 0.8, 0.6)

-- Logo FPS
local fpsIcon = Instance.new("Frame")
fpsIcon.Size = UDim2.new(0, 16, 0, 16)
fpsIcon.Position = UDim2.new(0, 10, 0.5, -8)
fpsIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
fpsIcon.BorderSizePixel = 0
fpsIcon.Parent = fpsCounter
mkCorner(fpsIcon, 999)
local innerFpsIcon = Instance.new("Frame")
innerFpsIcon.Size = UDim2.new(0, 10, 0, 10)
innerFpsIcon.Position = UDim2.new(0.5, -5, 0.5, -5)
innerFpsIcon.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
innerFpsIcon.BorderSizePixel = 0
innerFpsIcon.Parent = fpsIcon
mkCorner(innerFpsIcon, 999)

local fpsText = Instance.new("TextLabel")
fpsText.Size = UDim2.new(0, 35, 1, 0)
fpsText.Position = UDim2.new(0, 32, 0, 0)
fpsText.BackgroundTransparency = 1
fpsText.Text = "60"
fpsText.TextColor3 = Color3.fromRGB(255, 255, 255)
fpsText.Font = Enum.Font.GothamBold
fpsText.TextSize = 12
fpsText.TextXAlignment = Enum.TextXAlignment.Left
fpsText.Parent = fpsCounter

-- Logo Ping
local pingIcon = Instance.new("TextLabel")
pingIcon.Size = UDim2.new(0, 16, 1, 0)
pingIcon.Position = UDim2.new(0.5, 5, 0, 0)
pingIcon.BackgroundTransparency = 1
pingIcon.Text = "📶"
pingIcon.TextColor3 = Color3.fromRGB(255, 255, 255)
pingIcon.Font = Enum.Font.GothamBold
pingIcon.TextSize = 12
pingIcon.Parent = fpsCounter

local pingText = Instance.new("TextLabel")
pingText.Size = UDim2.new(0, 35, 1, 0)
pingText.Position = UDim2.new(0.5, 25, 0, 0)
pingText.BackgroundTransparency = 1
pingText.Text = "50"
pingText.TextColor3 = Color3.fromRGB(255, 255, 255)
pingText.Font = Enum.Font.GothamBold
pingText.TextSize = 12
pingText.TextXAlignment = Enum.TextXAlignment.Left
pingText.Parent = fpsCounter

mkDraggable(fpsCounter, fpsCounter)

local frameCount = 0
RunService.RenderStepped:Connect(function() frameCount = frameCount + 1 end)

task.spawn(function()
    while fpsGui.Parent do
        task.wait(1)
        if fpsCounter.Visible then
            fpsText.Text = tostring(frameCount) -- FPS thật
            frameCount = 0
            local ping = 0
            pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            pingText.Text = tostring(ping)
        end
    end
end)

-- ============================================
-- 15. MINIMIZE BUTTON
-- ============================================
local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 44, 0, 44)
miniBtn.Position = UDim2.new(0.5, -22, 0.5, -22)
miniBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
miniBtn.Text = "F"
miniBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
miniBtn.Font = Enum.Font.GothamBold
miniBtn.TextSize = 20
miniBtn.AutoButtonColor = false
miniBtn.Visible = false
miniBtn.Parent = mainGui
mkCorner(miniBtn, 22)
mkStroke(miniBtn, Color3.fromRGB(255, 255, 255), 0.8, 0.6)

mkDraggable(miniBtn, miniBtn)

miniBtn.MouseButton1Click:Connect(function()
    menu.Visible = true
    miniBtn.Visible = false
end)

-- ============================================
-- 16. MENU LOGIC & BOOT SEQUENCE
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
    TweenService:Create(menu, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 300, 0, 340),
        Position = UDim2.new(0.5, -150, 0.5, -170)
    }):Play()
    switchTab("fflag")
end)

print("[Legacy Optimizer v1.0 (Beta)] Loaded — by @markx29001 on tiktok")