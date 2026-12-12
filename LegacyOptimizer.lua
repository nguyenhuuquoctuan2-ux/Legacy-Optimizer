-- ============================================
-- LEGACY OPTIMIZER v1.0 (ULTIMATE FINAL)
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
-- 2. BIẾN TOÀN CỤC
-- ============================================
local IS_FPS_ENABLED = true
local IS_HEADLESS = false
local ORIGINAL_FOV = Camera.FieldOfView
local FLAGS_APPLIED = false
local FPS_GUI = nil
local AUTO_RUN_ENABLED = false
local FPS_MODE = "Default"

-- ============================================
-- 3. FFLAGS DATABASE
-- ============================================
local overhaul_flags = {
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

local custom_flags = {
    ["DFIntCSGLevelOfDetailSwitchingDistance"] = "0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL12"] = "0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL23"] = "0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL34"] = "0",
    ["DFIntTextureQualityOverride"] = "1",
    ["FFlagDisableVSync"] = "True",
    ["FFlagDisableTextures"] = "True",
    ["FFlagDisableSurfaceAppearance"] = "True",
    ["DFFlagDisableSSAO"] = "True",
    ["FFlagDisablePostFx"] = "True",
    ["FFlagDisableBloom"] = "True",
    ["FFlagDisableDepthOfField"] = "True",
    ["FFlagDisableSunRays"] = "True",
    ["FFlagDisableAntiAliasing"] = "True",
    ["FFlagDisableMotionBlur"] = "True",
    ["FFlagRenderShadowIntensity"] = "0",
    ["FFlagRenderShadowIntensityOverride"] = "True",
    ["FFlagDisableShadows"] = "True",
    ["FFlagDisableAtmosphere"] = "True",
    ["FFlagDisableSky"] = "True",
    ["FFlagDisableFog"] = "True",
    ["FFlagDisableTerrainDecoration"] = "True",
    ["FFlagDisableLODTransitions"] = "True",
    ["FFlagForceLOD0"] = "True",
    ["DFIntLODBias"] = "8",
    ["DFFlagDisableGPUOcclusion"] = "True",
    ["DFIntNumberOfRenderPasses"] = "1",
    ["DFIntMaxConcurrentRenderPasses"] = "1",
}

-- ============================================
-- 4. UI HELPERS
-- ============================================
local function mkCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 16)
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
-- 5. NOTIFICATION SYSTEM
-- ============================================
local notifGui = Instance.new("ScreenGui")
notifGui.Name = "LegacyNotif"
notifGui.ResetOnSpawn = false
notifGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
notifGui.DisplayOrder = 2147483647
pcall(function() notifGui.Parent = uiParent end)

local notifSound = Instance.new("Sound")
notifSound.SoundId = "rbxassetid://6895079853"
notifSound.Volume = 0.5
notifSound.Parent = notifGui

local activeNotifs = {}
local NOTIF_W = 280
local NOTIF_H = 70
local NOTIF_PAD = 10

local function updateNotifs()
    for i, data in ipairs(activeNotifs) do
        local targetY = -NOTIF_PAD - ((i - 1) * (NOTIF_H + NOTIF_PAD))
        TweenService:Create(data.Container, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = UDim2.new(1, -NOTIF_PAD, 1, targetY)
        }):Play()
    end
end

local function showNotif(title, msg, isError)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(0, NOTIF_W, 0, NOTIF_H)
    container.Position = UDim2.new(1, 350, 1, -NOTIF_PAD)
    container.AnchorPoint = Vector2.new(1, 1)
    container.BackgroundTransparency = 1
    container.Parent = notifGui
    container.ZIndex = 1000

    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    bg.BackgroundTransparency = 0.05
    bg.BorderSizePixel = 0
    bg.Parent = container
    mkCorner(bg, 999)

    local strokeColor = isError and Color3.fromRGB(255, 69, 58) or Color3.fromRGB(255, 255, 255)
    mkStroke(bg, strokeColor, 0.5, 1)

    local icon = Instance.new("Frame")
    icon.Size = UDim2.new(0, 34, 0, 34)
    icon.Position = UDim2.new(0, 16, 0.5, -17)
    icon.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    icon.BackgroundTransparency = 0.5
    icon.BorderSizePixel = 0
    icon.Parent = bg
    mkCorner(icon, 10)

    local iconLbl = Instance.new("TextLabel")
    iconLbl.Size = UDim2.new(1, 0, 1, 0)
    iconLbl.BackgroundTransparency = 1
    iconLbl.Text = isError and "!" or "✓"
    iconLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    iconLbl.Font = Enum.Font.GothamBold
    iconLbl.TextSize = 18
    iconLbl.Parent = icon

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -70, 0, 18)
    titleLbl.Position = UDim2.new(0, 60, 0, 12)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = title
    titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 12
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Parent = bg

    local msgLbl = Instance.new("TextLabel")
    msgLbl.Size = UDim2.new(1, -70, 0, 28)
    msgLbl.Position = UDim2.new(0, 60, 0, 30)
    msgLbl.BackgroundTransparency = 1
    msgLbl.Text = msg
    msgLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    msgLbl.Font = Enum.Font.Gotham
    msgLbl.TextSize = 10
    msgLbl.TextWrapped = true
    msgLbl.TextXAlignment = Enum.TextXAlignment.Left
    msgLbl.TextYAlignment = Enum.TextYAlignment.Top
    msgLbl.Parent = bg

    local data = { Container = container }
    table.insert(activeNotifs, 1, data)
    updateNotifs()

    pcall(function() notifSound:Play() end)

    task.delay(3.5, function()
        local idx = table.find(activeNotifs, data)
        if idx then
            table.remove(activeNotifs, idx)
            updateNotifs()
        end
        local tw = TweenService:Create(container, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            Position = UDim2.new(1, 350, 1, container.Position.Y.Offset)
        })
        tw:Play()
        tw.Completed:Connect(function() container:Destroy() end)
    end)
end

-- ============================================
-- 6. EXECUTOR CHECK
-- ============================================
if not setfflag then
    showNotif("Error", "UNSUPPORTED EXECUTOR", true)
    return
end

-- ============================================
-- 7. ENGINE OPTIMIZATION (MAXIMUM LAG REDUCTION)
-- ============================================
local optimizeActive = false

local function startEngineOptimizations()
    if optimizeActive then return end
    optimizeActive = true

    -- Chuyển Lighting sang Voxel (Giảm lag cực mạnh)
    pcall(function()
        Lighting.Technology = Enum.Technology.Voxel
        Lighting.GlobalShadows = false
    end)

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
        Workspace.StreamOutBehavior = Enum.StreamOutBehavior.Opportunistic
    end)

    pcall(function()
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") or v:IsA("Sky") or v:IsA("Atmosphere") or v:IsA("Clouds") then
                v:Destroy()
            end
        end
    end)

    pcall(function()
        if Terrain then
            Terrain.WaterWaveSize = 0
            Terrain.WaterWaveSpeed = 0
            Terrain.WaterReflectance = 0
            Terrain.WaterTransparency = 0.3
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
                v.Material = Enum.Material.Plastic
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
-- 8. LOADER UI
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
loadCard.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
loadCard.BorderSizePixel = 0
loadCard.Parent = loader
mkCorner(loadCard, 20)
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
loadSub.Text = "Initializing..."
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
    local states = { "Initializing...", "Injecting Custom Flags...", "Optimizing Engine...", "Ready." }
    for _, txt in ipairs(states) do
        loadSub.Text = txt
        task.wait(0.45)
    end
end)

-- ============================================
-- 9. MAIN MENU
-- ============================================
local menu = Instance.new("Frame")
menu.Size = UDim2.new(0, 300, 0, 380)
menu.Position = UDim2.new(0.5, -150, 0.5, -190)
menu.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
menu.BorderSizePixel = 0
menu.Visible = false
menu.Parent = mainGui
mkCorner(menu, 24)
local menuStroke = mkStroke(menu, Color3.fromRGB(255, 255, 255), 0.85, 0.5)

task.spawn(function()
    while menu.Parent do
        local glow = (math.sin(tick() * 2) + 1) / 2
        menuStroke.Transparency = 0.75 + (glow * 0.15)
        task.wait(0.05)
    end
end)

-- Kéo thả bằng toàn bộ nền UI (trừ các nút bên trên)
local menuDragArea = Instance.new("TextButton")
menuDragArea.Size = UDim2.new(1, 0, 1, 0)
menuDragArea.BackgroundTransparency = 1
menuDragArea.Text = ""
menuDragArea.ZIndex = 1
menuDragArea.Parent = menu
mkDraggable(menu, menuDragArea)

-- Title Bar (Đè lên drag area)
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 40)
titleBar.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
titleBar.BackgroundTransparency = 1
titleBar.BorderSizePixel = 0
titleBar.Active = true
titleBar.ZIndex = 10
titleBar.Parent = menu

local menuTitle = Instance.new("TextLabel")
menuTitle.Size = UDim2.new(1, -60, 0, 26)
menuTitle.Position = UDim2.new(0, 16, 0, 12)
menuTitle.BackgroundTransparency = 1
menuTitle.Text = "Legacy Optimizer"
menuTitle.TextColor3 = Color3.fromRGB(180, 180, 180)
menuTitle.Font = Enum.Font.GothamBold
menuTitle.TextSize = 16
menuTitle.TextXAlignment = Enum.TextXAlignment.Left
menuTitle.Active = false
menuTitle.ZIndex = 11
menuTitle.Parent = titleBar

local betaBadge = Instance.new("Frame")
betaBadge.Size = UDim2.new(0, 55, 0, 18)
betaBadge.Position = UDim2.new(0, 152, 0, 16)
betaBadge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
betaBadge.BorderSizePixel = 0
betaBadge.Active = false
betaBadge.ZIndex = 11
betaBadge.Parent = titleBar
mkCorner(betaBadge, 999)

local betaLabel = Instance.new("TextLabel")
betaLabel.Size = UDim2.new(1, 0, 1, 0)
betaLabel.BackgroundTransparency = 1
betaLabel.Text = "v1.0"
betaLabel.TextColor3 = Color3.fromRGB(0, 0, 0)
betaLabel.Font = Enum.Font.GothamBold
betaLabel.TextSize = 9
betaLabel.Active = false
betaLabel.ZIndex = 12
betaLabel.Parent = betaBadge

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 28, 0, 28)
minBtn.Position = UDim2.new(1, -60, 0, 14)
minBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 18
minBtn.AutoButtonColor = false
minBtn.ZIndex = 100
minBtn.Parent = titleBar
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
closeBtn.ZIndex = 100
closeBtn.Parent = titleBar
mkCorner(closeBtn, 14)

-- Đường kẻ trắng phân cách
local separator = Instance.new("Frame")
separator.Size = UDim2.new(1, -32, 0, 1)
separator.Position = UDim2.new(0, 16, 0, 40)
separator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
separator.BackgroundTransparency = 0.8
separator.BorderSizePixel = 0
separator.ZIndex = 10
separator.Parent = menu

-- Tab Bar
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -32, 0, 36)
tabBar.Position = UDim2.new(0, 16, 0, 50)
tabBar.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
tabBar.BorderSizePixel = 0
tabBar.ZIndex = 10
tabBar.Parent = menu
mkCorner(tabBar, 12)

local function createTabBtn(text, xPos, xSize)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(xSize, -4, 1, -6)
    b.Position = UDim2.new(xPos, 2, 0, 3)
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
    b.BackgroundTransparency = 1
    b.BorderSizePixel = 0
    b.Text = ""
    b.AutoButtonColor = false
    b.ZIndex = 11
    b.Parent = tabBar
    mkCorner(b, 10)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 1, 0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(160, 160, 170)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 11
    l.Active = false
    l.ZIndex = 12
    l.Parent = b
    return b, l
end

local fflagTab, fflagTabLbl = createTabBtn("FFlag", 0, 0.33)
local miscTab, miscTabLbl = createTabBtn("Misc", 0.33, 0.34)
local extraTab, extraTabLbl = createTabBtn("Extra", 0.67, 0.33)

-- Content Area
local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -32, 1, -130)
contentArea.Position = UDim2.new(0, 16, 0, 90)
contentArea.BackgroundTransparency = 1
contentArea.ZIndex = 10
contentArea.Parent = menu

-- Trang FFlag
local fflagPage = Instance.new("Frame")
fflagPage.Size = UDim2.new(1, 0, 1, 0)
fflagPage.BackgroundTransparency = 1
fflagPage.Visible = true
fflagPage.ZIndex = 11
fflagPage.Parent = contentArea

-- Trang Misc
local miscPage = Instance.new("ScrollingFrame")
miscPage.Size = UDim2.new(1, 0, 1, 0)
miscPage.BackgroundTransparency = 1
miscPage.BorderSizePixel = 0
miscPage.ScrollBarThickness = 4
miscPage.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
miscPage.CanvasSize = UDim2.new(0, 0, 0, 350)
miscPage.Visible = false
miscPage.ZIndex = 11
miscPage.Parent = contentArea

-- Trang Extra
local extraPage = Instance.new("Frame")
extraPage.Size = UDim2.new(1, 0, 1, 0)
extraPage.BackgroundTransparency = 1
extraPage.Visible = false
extraPage.ZIndex = 11
extraPage.Parent = contentArea

-- Credit dưới cùng
local creditLabel = Instance.new("TextLabel")
creditLabel.Size = UDim2.new(1, -32, 0, 20)
creditLabel.Position = UDim2.new(0, 16, 1, -28)
creditLabel.BackgroundTransparency = 1
creditLabel.Text = "by @markx29001"
creditLabel.TextColor3 = Color3.fromRGB(120, 120, 120)
creditLabel.Font = Enum.Font.GothamMedium
creditLabel.TextSize = 10
creditLabel.ZIndex = 10
creditLabel.Parent = menu

-- ============================================
-- 10. TOGGLE FUNCTION (Có Animation co giãn)
-- ============================================
local function createToggle(parent, yPos, labelText, defaultState, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, -4, 0, 40)
    holder.Position = UDim2.new(0, 0, 0, yPos)
    holder.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
    holder.BorderSizePixel = 0
    holder.ZIndex = 12
    holder.Parent = parent
    mkCorner(holder, 12)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -80, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Active = false
    lbl.ZIndex = 13
    lbl.Parent = holder

    local tgBg = Instance.new("Frame")
    tgBg.Size = UDim2.new(0, 44, 0, 26)
    tgBg.Position = UDim2.new(1, -56, 0.5, -13)
    tgBg.BackgroundColor3 = defaultState and Color3.fromRGB(48, 209, 88) or Color3.fromRGB(60, 60, 65)
    tgBg.BorderSizePixel = 0
    tgBg.ZIndex = 13
    tgBg.Parent = holder
    mkCorner(tgBg, 999)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 22, 0, 22)
    knob.Position = defaultState and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 14
    knob.Parent = tgBg
    mkCorner(knob, 999)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.ZIndex = 15
    btn.Parent = tgBg

    local state = defaultState
    btn.MouseButton1Click:Connect(function()
        state = not state
        
        -- Animation khi bấm
        local scale = Instance.new("UIScale", knob)
        scale.Scale = 1
        TweenService:Create(scale, TweenInfo.new(0.1), { Scale = 1.2 }):Play()
        task.delay(0.1, function()
            TweenService:Create(scale, TweenInfo.new(0.1), { Scale = 1 }):Play()
            task.delay(0.1, function() scale:Destroy() end)
        end)

        TweenService:Create(tgBg, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            BackgroundColor3 = state and Color3.fromRGB(48, 209, 88) or Color3.fromRGB(60, 60, 65)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Position = state and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
        }):Play()
        if callback then callback(state) end
    end)
end

-- ============================================
-- 11. CHỨC NĂNG TAB FFLAG
-- ============================================
createToggle(fflagPage, 0, "Apply FFlags", false, function(state)
    if state then
        if FLAGS_APPLIED then
            showNotif("Already Applied", "These fflags have already been applied.", false)
        else
            local totalFlags = 0
            pcall(function()
                for k, v in pairs(overhaul_flags) do setfflag(k, tostring(v)) end
                totalFlags = totalFlags + #overhaul_flags
            end)
            task.wait(0.2)
            pcall(function()
                for k, v in pairs(custom_flags) do setfflag(k, tostring(v)) end
                totalFlags = totalFlags + #custom_flags
            end)
            pcall(function()
                Lighting.Ambient = Color3.fromRGB(128, 128, 128)
                Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
            end)
            FLAGS_APPLIED = true
            showNotif("FFlags Applied", "Applied " .. totalFlags .. " fflags successfully.", false)
            startEngineOptimizations()
        end
    else
        FLAGS_APPLIED = false
    end
end)

-- ============================================
-- 12. CHỨC NĂNG TAB MISC
-- ============================================
createToggle(miscPage, 0, "FPS Counter", true, function(state)
    IS_FPS_ENABLED = state
    if FPS_GUI then
        FPS_GUI.Enabled = state
    end
end)

local fovFrame = Instance.new("Frame")
fovFrame.Size = UDim2.new(1, -4, 0, 40)
fovFrame.Position = UDim2.new(0, 0, 0, 46)
fovFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
fovFrame.BorderSizePixel = 0
fovFrame.ZIndex = 12
fovFrame.Parent = miscPage
mkCorner(fovFrame, 12)

local fovLbl = Instance.new("TextLabel")
fovLbl.Size = UDim2.new(1, -80, 1, 0)
fovLbl.Position = UDim2.new(0, 14, 0, 0)
fovLbl.BackgroundTransparency = 1
fovLbl.Text = "Set FOV"
fovLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
fovLbl.Font = Enum.Font.GothamMedium
fovLbl.TextSize = 11
fovLbl.TextXAlignment = Enum.TextXAlignment.Left
fovLbl.Active = false
fovLbl.ZIndex = 13
fovLbl.Parent = fovFrame

local fovInput = Instance.new("TextBox")
fovInput.Size = UDim2.new(0, 60, 0, 26)
fovInput.Position = UDim2.new(1, -75, 0.5, -13)
fovInput.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
fovInput.BorderSizePixel = 0
fovInput.Text = tostring(ORIGINAL_FOV)
fovInput.TextColor3 = Color3.fromRGB(255, 255, 255)
fovInput.Font = Enum.Font.GothamBold
fovInput.TextSize = 11
fovInput.ClearTextOnFocus = false
fovInput.ZIndex = 13
fovInput.Parent = fovFrame
mkCorner(fovInput, 8)

fovInput.FocusLost:Connect(function()
    local val = tonumber(fovInput.Text)
    if val and val >= 30 and val <= 120 then
        Camera.FieldOfView = val
        showNotif("FOV Updated", "FOV set to " .. val, false)
    else
        fovInput.Text = tostring(ORIGINAL_FOV)
        showNotif("Error", "FOV must be between 30 and 120", true)
    end
end)

local iyBtn = Instance.new("TextButton")
iyBtn.Size = UDim2.new(1, -4, 0, 40)
iyBtn.Position = UDim2.new(0, 0, 0, 92)
iyBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
iyBtn.BorderSizePixel = 0
iyBtn.Text = ""
iyBtn.AutoButtonColor = false
iyBtn.ZIndex = 12
iyBtn.Parent = miscPage
mkCorner(iyBtn, 12)

local iyLbl = Instance.new("TextLabel")
iyLbl.Size = UDim2.new(1, -70, 1, 0)
iyLbl.Position = UDim2.new(0, 14, 0, 0)
iyLbl.BackgroundTransparency = 1
iyLbl.Text = "Infinite Yield"
iyLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
iyLbl.Font = Enum.Font.GothamMedium
iyLbl.TextSize = 11
iyLbl.TextXAlignment = Enum.TextXAlignment.Left
iyLbl.Active = false
iyLbl.ZIndex = 13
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
openIyBtn.ZIndex = 13
openIyBtn.Parent = iyBtn
mkCorner(openIyBtn, 8)

openIyBtn.MouseButton1Click:Connect(function()
    showNotif("Infinite Yield", "Loading script...", false)
    task.spawn(function()
        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
        end)
    end)
end)

local tiktokRow = Instance.new("Frame")
tiktokRow.Size = UDim2.new(1, -4, 0, 40)
tiktokRow.Position = UDim2.new(0, 0, 0, 138)
tiktokRow.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
tiktokRow.BorderSizePixel = 0
tiktokRow.ZIndex = 12
tiktokRow.Parent = miscPage
mkCorner(tiktokRow, 12)

local tiktokLbl = Instance.new("TextLabel")
tiktokLbl.Size = UDim2.new(1, -100, 1, 0)
tiktokLbl.Position = UDim2.new(0, 14, 0, 0)
tiktokLbl.BackgroundTransparency = 1
tiktokLbl.Text = "Follow @markx29001"
tiktokLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
tiktokLbl.Font = Enum.Font.GothamMedium
tiktokLbl.TextSize = 11
tiktokLbl.TextXAlignment = Enum.TextXAlignment.Left
tiktokLbl.Active = false
tiktokLbl.ZIndex = 13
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
copyBtn.ZIndex = 13
copyBtn.Parent = tiktokRow
mkCorner(copyBtn, 8)

copyBtn.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard("https://www.tiktok.com/@markx29001")
        showNotif("Link Copied", "TikTok link copied to clipboard.", false)
    else
        showNotif("Error", "Clipboard not supported.", true)
    end
end)

local rejoinBtn = Instance.new("TextButton")
rejoinBtn.Size = UDim2.new(1, -4, 0, 40)
rejoinBtn.Position = UDim2.new(0, 0, 0, 184)
rejoinBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
rejoinBtn.BorderSizePixel = 0
rejoinBtn.Text = "Rejoin Server"
rejoinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
rejoinBtn.Font = Enum.Font.GothamMedium
rejoinBtn.TextSize = 11
rejoinBtn.AutoButtonColor = false
rejoinBtn.ZIndex = 12
rejoinBtn.Parent = miscPage
mkCorner(rejoinBtn, 12)

rejoinBtn.MouseButton1Click:Connect(function()
    showNotif("Server", "Rejoining same server...", false)
    pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end)
end)

createToggle(miscPage, 230, "Auto Run on Rejoin", false, function(state)
    AUTO_RUN_ENABLED = state
    if state then
        pcall(function()
            if queue_on_teleport then
                queue_on_teleport('loadstring(game:HttpGet("https://raw.githubusercontent.com/nguyenhuuquoctuan2-ux/Legacy-Optimizer/main/LegacyOptimizer.lua"))()')
            end
        end)
        showNotif("Auto Run", "Will run script on next teleport.", false)
    else
        showNotif("Auto Run", "Disabled.", false)
    end
end)

-- ============================================
-- 13. CHỨC NĂNG TAB EXTRA
-- ============================================
local function applyHeadless()
    if not LocalPlayer.Character then return end
    local head = LocalPlayer.Character:FindFirstChild("Head")
    if head then
        head.Transparency = IS_HEADLESS and 1 or 0
        local face = head:FindFirstChild("face")
        if face then face.Transparency = IS_HEADLESS and 1 or 0 end
        local mesh = head:FindFirstChildOfClass("SpecialMesh")
        if mesh then mesh.Transparency = IS_HEADLESS and 1 or 0 end
    end
    local neck = LocalPlayer.Character:FindFirstChild("Neck")
    if neck and neck:IsA("Motor6D") then
        neck.Transparency = IS_HEADLESS and 1 or 0
    end
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    applyHeadless()
end)

createToggle(extraPage, 0, "Headless", false, function(state)
    IS_HEADLESS = state
    applyHeadless()
    if state then
        showNotif("Extra", "Headless enabled.", false)
    else
        showNotif("Extra", "Headless disabled.", false)
    end
end)

-- ============================================
-- 14. CHUYỂN TAB (Có Animation)
-- ============================================
local currentTab = "fflag"
local function switchTab(tabName)
    if currentTab == tabName then return end
    currentTab = tabName
    
    -- Ẩn/hiện page với animation
    local pages = { fflag = fflagPage, misc = miscPage, extra = extraPage }
    for name, page in pairs(pages) do
        if name == tabName then
            page.Visible = true
            page.Position = UDim2.new(0, 10, 0, 0)
            TweenService:Create(page, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 0, 0, 0)
            }):Play()
        else
            page.Visible = false
        end
    end

    local tabs = { fflag = fflagTab, misc = miscTab, extra = extraTab }
    local labels = { fflag = fflagTabLbl, misc = miscTabLbl, extra = extraTabLbl }
    
    for name, tab in pairs(tabs) do
        local active = (name == tabName)
        TweenService:Create(tab, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            BackgroundTransparency = active and 0 or 1
        }):Play()
        labels[name].TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(160, 160, 170)
    end
end

fflagTab.MouseButton1Click:Connect(function() switchTab("fflag") end)
miscTab.MouseButton1Click:Connect(function() switchTab("misc") end)
extraTab.MouseButton1Click:Connect(function() switchTab("extra") end)

-- ============================================
-- 15. FPS COUNTER (Default & Dynamic Island)
-- ============================================
local fpsGui = Instance.new("ScreenGui")
fpsGui.Name = "LegacyFPS"
fpsGui.ResetOnSpawn = false
fpsGui.IgnoreGuiInset = true
fpsGui.DisplayOrder = 2147483645
fpsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
fpsGui.Parent = uiParent
FPS_GUI = fpsGui

local fpsContainer = Instance.new("Frame")
fpsContainer.Size = UDim2.new(0, 140, 0, 34)
fpsContainer.Position = UDim2.new(0.5, -70, 0, 15)
fpsContainer.BackgroundTransparency = 1
fpsContainer.Parent = fpsGui
mkDraggable(fpsContainer, fpsContainer)

-- Default Mode
local defaultFrame = Instance.new("Frame")
defaultFrame.Size = UDim2.new(1, 0, 1, 0)
defaultFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
defaultFrame.BackgroundTransparency = 0.1
defaultFrame.BorderSizePixel = 0
defaultFrame.Parent = fpsContainer
mkCorner(defaultFrame, 10)
mkStroke(defaultFrame, Color3.fromRGB(255, 255, 255), 0.8, 0.6)

local fpsLbl = Instance.new("TextLabel")
fpsLbl.Size = UDim2.new(0, 30, 1, 0)
fpsLbl.Position = UDim2.new(0, 10, 0, 0)
fpsLbl.BackgroundTransparency = 1
fpsLbl.Text = "FPS"
fpsLbl.TextColor3 = Color3.fromRGB(160, 160, 170)
fpsLbl.Font = Enum.Font.GothamBold
fpsLbl.TextSize = 10
fpsLbl.TextXAlignment = Enum.TextXAlignment.Left
fpsLbl.Active = false
fpsLbl.Parent = defaultFrame

local fpsText = Instance.new("TextLabel")
fpsText.Size = UDim2.new(0, 30, 1, 0)
fpsText.Position = UDim2.new(0, 32, 0, 0)
fpsText.BackgroundTransparency = 1
fpsText.Text = "60"
fpsText.TextColor3 = Color3.fromRGB(255, 255, 255)
fpsText.Font = Enum.Font.GothamBold
fpsText.TextSize = 12
fpsText.TextXAlignment = Enum.TextXAlignment.Left
fpsText.Active = false
fpsText.Parent = defaultFrame

local pingLbl = Instance.new("TextLabel")
pingLbl.Size = UDim2.new(0, 20, 1, 0)
pingLbl.Position = UDim2.new(0.5, 5, 0, 0)
pingLbl.BackgroundTransparency = 1
pingLbl.Text = "MS"
pingLbl.TextColor3 = Color3.fromRGB(160, 160, 170)
pingLbl.Font = Enum.Font.GothamBold
pingLbl.TextSize = 10
pingLbl.TextXAlignment = Enum.TextXAlignment.Left
pingLbl.Active = false
pingLbl.Parent = defaultFrame

local pingText = Instance.new("TextLabel")
pingText.Size = UDim2.new(0, 30, 1, 0)
pingText.Position = UDim2.new(0.5, 22, 0, 0)
pingText.BackgroundTransparency = 1
pingText.Text = "50"
pingText.TextColor3 = Color3.fromRGB(255, 255, 255)
pingText.Font = Enum.Font.GothamBold
pingText.TextSize = 12
pingText.TextXAlignment = Enum.TextXAlignment.Left
pingText.Active = false
pingText.Parent = defaultFrame

-- Dynamic Island Mode
local islandFrame = Instance.new("Frame")
islandFrame.Size = UDim2.new(1, 0, 1, 0)
islandFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
islandFrame.BackgroundTransparency = 0.1
islandFrame.BorderSizePixel = 0
islandFrame.Visible = false
islandFrame.Parent = fpsContainer
mkCorner(islandFrame, 999)

local islandDot = Instance.new("Frame")
islandDot.Size = UDim2.new(0, 6, 0, 6)
islandDot.Position = UDim2.new(0, 12, 0.5, -3)
islandDot.BackgroundColor3 = Color3.fromRGB(48, 209, 88)
islandDot.BorderSizePixel = 0
islandDot.Parent = islandFrame
mkCorner(islandDot, 999)

local islandText = Instance.new("TextLabel")
islandText.Size = UDim2.new(1, -30, 1, 0)
islandText.Position = UDim2.new(0, 24, 0, 0)
islandText.BackgroundTransparency = 1
islandText.Text = "60 FPS | 50 MS"
islandText.TextColor3 = Color3.fromRGB(255, 255, 255)
islandText.Font = Enum.Font.GothamBold
islandText.TextSize = 11
islandText.TextXAlignment = Enum.TextXAlignment.Center
islandText.Active = false
islandText.Parent = islandFrame

-- Nút chuyển đổi (Vẽ bằng Frame, tránh lỗi font)
local toggleModeBtn = Instance.new("TextButton")
toggleModeBtn.Size = UDim2.new(0, 22, 0, 22)
toggleModeBtn.Position = UDim2.new(1, -24, 0.5, -11)
toggleModeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
toggleModeBtn.BackgroundTransparency = 0.5
toggleModeBtn.Text = ""
toggleModeBtn.AutoButtonColor = false
toggleModeBtn.ZIndex = 10
toggleModeBtn.Parent = fpsContainer
mkCorner(toggleModeBtn, 6)

-- Mũi tên lên (Tam giác)
local arrowUp1 = Instance.new("Frame")
arrowUp1.Size = UDim2.new(0, 4, 0, 4)
arrowUp1.Position = UDim2.new(0.5, -4, 0.5, -5)
arrowUp1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
arrowUp1.BorderSizePixel = 0
arrowUp1.Rotation = 45
arrowUp1.ZIndex = 11
arrowUp1.Parent = toggleModeBtn

local arrowUp2 = Instance.new("Frame")
arrowUp2.Size = UDim2.new(0, 4, 0, 4)
arrowUp2.Position = UDim2.new(0.5, 0, 0.5, -5)
arrowUp2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
arrowUp2.BorderSizePixel = 0
arrowUp2.Rotation = 45
arrowUp2.ZIndex = 11
arrowUp2.Parent = toggleModeBtn

-- Mũi tên xuống (Tam giác)
local arrowDown1 = Instance.new("Frame")
arrowDown1.Size = UDim2.new(0, 4, 0, 4)
arrowDown1.Position = UDim2.new(0.5, -4, 0.5, 1)
arrowDown1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
arrowDown1.BorderSizePixel = 0
arrowDown1.Rotation = 45
arrowDown1.ZIndex = 11
arrowDown1.Parent = toggleModeBtn

local arrowDown2 = Instance.new("Frame")
arrowDown2.Size = UDim2.new(0, 4, 0, 4)
arrowDown2.Position = UDim2.new(0.5, 0, 0.5, 1)
arrowDown2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
arrowDown2.BorderSizePixel = 0
arrowDown2.Rotation = 45
arrowDown2.ZIndex = 11
arrowDown2.Parent = toggleModeBtn

toggleModeBtn.MouseButton1Click:Connect(function()
    if FPS_MODE == "Default" then
        FPS_MODE = "Island"
        defaultFrame.Visible = false
        islandFrame.Visible = true
        TweenService:Create(fpsContainer, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 120, 0, 30),
            Position = UDim2.new(0.5, -60, 0, 15)
        }):Play()
    else
        FPS_MODE = "Default"
        islandFrame.Visible = false
        defaultFrame.Visible = true
        TweenService:Create(fpsContainer, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 140, 0, 34),
            Position = UDim2.new(0.5, -70, 0, 15)
        }):Play()
    end
end)

local frameCount = 0
RunService.RenderStepped:Connect(function() frameCount = frameCount + 1 end)

task.spawn(function()
    while fpsGui.Parent do
        task.wait(1)
        if IS_FPS_ENABLED then
            local ping = 0
            pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            
            fpsText.Text = tostring(frameCount)
            pingText.Text = tostring(ping)
            islandText.Text = tostring(frameCount) .. " FPS | " .. tostring(ping) .. " MS"
            
            frameCount = 0
        end
    end
end)

-- ============================================
-- 16. MINIMIZE BUTTON
-- ============================================
local miniBtn = Instance.new("TextButton")
miniBtn.Size = UDim2.new(0, 44, 0, 44)
miniBtn.Position = UDim2.new(0.5, -22, 0.5, -22)
miniBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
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
-- 17. MENU LOGIC & BOOT SEQUENCE
-- ============================================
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
    TweenService:Create(loader, TweenInfo.new(0.4, Enum.EasingStyle.Quint), { BackgroundTransparency = 1 }):Play()
    TweenService:Create(loadCard, TweenInfo.new(0.4, Enum.EasingStyle.Quint), { BackgroundTransparency = 1 }):Play()
    for _, v in ipairs(loadCard:GetDescendants()) do
        if v:IsA("TextLabel") then
            TweenService:Create(v, TweenInfo.new(0.4, Enum.EasingStyle.Quint), { TextTransparency = 1 }):Play()
        elseif v:IsA("Frame") then
            pcall(function() TweenService:Create(v, TweenInfo.new(0.4, Enum.EasingStyle.Quint), { BackgroundTransparency = 1 }):Play() end)
        end
    end
    
    task.wait(0.45)
    loader:Destroy()
    menu.Visible = true
    TweenService:Create(menu, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 300, 0, 380),
        Position = UDim2.new(0.5, -150, 0.5, -190)
    }):Play()
    switchTab("fflag")
end)

print("[Legacy Optimizer v1.0] Loaded — by @markx29001 on tiktok")