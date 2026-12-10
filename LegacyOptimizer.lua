-- ============================================
-- LEGACY OPTIMIZER v3.1 - TOGGLE BASED
-- ============================================

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local Stats             = game:GetService("Stats")
local Lighting          = game:GetService("Lighting")
local Workspace         = game:GetService("Workspace")
local Terrain           = Workspace:FindFirstChildOfClass("Terrain")
local VirtualUser       = game:GetService("VirtualUser")
local CoreGui           = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

local uiParent = PlayerGui
pcall(function()
    if gethui then uiParent = gethui()
    elseif cloneref then uiParent = cloneref(CoreGui) end
end)

local hasSetFFlag = pcall(function() return setfflag ~= nil end) and setfflag ~= nil

-- ============================================
-- FFLAGS (potato + unlimited FPS)
-- ============================================
local FFLAGS = {
    -- ===== UNLIMITED FPS =====
    ["DFIntTaskSchedulerTargetFps"] = "999999",
    ["FFlagTaskSchedulerLimitTargetFpsTo2402"] = "False",
    ["FFlagGameBasicSettingsFramerateCap5"] = "False",
    ["FFlagGameBasicSettingsFramerateCap6"] = "False",
    ["FFlagGameBasicSettingsFramerateCap7"] = "False",
    ["DFFlagTaskSchedulerAvoidSleep"] = "True",
    ["FIntTaskSchedulerAutoThreadLimit"] = "4",
    ["FIntTaskSchedulerMaxNumOfJobs"] = "96",
    ["FIntTaskSchedulerAsyncTasksMinimumThreadCount"] = "3",
    ["FIntTaskSchedulerThreadMin"] = "1",
    ["FIntTaskSchedulerMaxTempArenaSizeBytes"] = "2147483647",
    ["FIntRuntimeMaxNumOfThreads"] = "2400",
    ["DFIntRuntimeConcurrency"] = "4",
    ["FIntTargetRefreshRate"] = "240",
    ["FIntRefreshRateLowerBound"] = "240",
    ["FFlagEnableFPSAndFrameTime"] = "True",
    ["DFIntGraphicsOptimizationModeMinFrameTimeTargetMs"] = "1",
    ["DFIntGraphicsOptimizationModeMaxFrameTimeTargetMs"] = "1",

    -- ===== GRAPHICS =====
    ["FFlagDebugGraphicsPreferD3D11"] = "True",
    ["FFlagDebugGraphicsDisableMetal"] = "True",
    ["FFlagDebugSkyGray"] = "True",
    ["FFlagRenderAllocateShadowMapResourcesOnDemand"] = "True",
    ["FFlagRenderGpuTextureCompressor"] = "True",
    ["FFlagRenderInitShadowmaps"] = "True",
    ["FFlagFastGPULightCulling3"] = "True",
    ["FFlagDebugForceFSMCPULightCulling"] = "True",
    ["FFlagDebugForceFutureIsBrightPhase2"] = "False",
    ["FFlagRenderDynamicResolutionScale8"] = "True",
    ["FFlagRenderUseTextureManager224"] = "False",
    ["FFlagRenderEnableGlobalInstancingD3D11"] = "False",
    ["FFlagDebugGraphicsDisableDirect3D11"] = "False",
    ["FIntRenderShadowmapBias"] = "0",
    ["FIntRenderShadowIntensity"] = "0",
    ["FIntRenderMaxShadowAtlasUsageBeforeDownscale"] = "80",
    ["FIntRenderShadowMapDepthCacheMemLimit"] = "192",
    ["FIntRenderLocalLightFadeInMs"] = "0",
    ["FIntRenderLocalLightUpdatesMax"] = "1",
    ["FIntRenderLocalLightUpdatesMin"] = "0",
    ["FIntRenderMeshOptimizeVertexBuffer"] = "1",
    ["FIntRenderGrassDetailStrands"] = "0",
    ["FIntRenderGrassHeightScaler"] = "0",
    ["FIntDebugTextureManagerSkipMips"] = "2147483647",
    ["FIntDebugForceMSAASamples"] = "0",
    ["FIntDebugFRMOptionalMSAALevelOverride"] = "1",
    ["FIntUITextureMaxRenderTextureSize"] = "512",
    ["FIntTerrainOTAMaxTextureSize"] = "512",
    ["FIntDefaultMeshCacheSizeMB"] = "256",
    ["FIntMeshContentProviderForceCacheSize"] = "268435456",
    ["FIntOcclusionWorkerThreadCount"] = "6",
    ["FIntTerrainArraySliceSize"] = "0",
    ["FIntCameraFarZPlane"] = "2000",
    ["FIntCameraMaxZoomDistance"] = "2147483647",
    ["FIntRobloxGuiBlurIntensity"] = "0",
    ["FIntFRMMaxGrassDistance"] = "0",
    ["FIntFRMMinGrassDistance"] = "0",
    ["FIntGrassMovementReducedMotionFactor"] = "0",
    ["FIntSSAOMipLevels"] = "0",
    ["FIntSSAO"] = "0",
    ["FIntBloomFrmCutoff"] = "-1",
    ["FIntFullscreenTitleBarTriggerDelayMillis"] = "3600000",
    ["FIntMininumRequiredMemoryInGB"] = "0",
    ["FIntMininumRequiredMemoryInMB"] = "0",

    -- ===== TEXTURE =====
    ["DFIntTextureQualityOverride"] = "1",
    ["DFFlagTextureQualityOverrideEnabled"] = "True",
    ["DFIntDebugLimitMinTextureResolutionWhenSkipMips"] = "2147483647",
    ["DFIntDebugAdditionalNumberOfMipsToSkipForNonAlbedoTextures"] = "0",
    ["DFIntTextureCompositorActiveJobs"] = "0",
    ["FIntTextureCompositorLowResFactor"] = "4",
    ["FIntRenderTextureTotalBudgetCount"] = "0",
    ["FFlagTM2SkipMipsForUnstreamable2"] = "True",
    ["DFFlagDoNotSkipMipsBasedOnSystemMemoryPS"] = "True",
    ["FFlagMigrateTextureManagerIsLocalAsset"] = "True",
    ["FFlagGraphicsTextureCopy"] = "True",
    ["FFlagDontRerenderForBadTexture"] = "True",
    ["FFlagRenderOptimizeDecalTransparencyInvalidation"] = "True",

    -- ===== LOD =====
    ["DFIntDebugFRMQualityLevelOverride"] = "1",
    ["DFIntDebugFRMQualityLevelOverrideISTHEFFLAGTHATSETYOURQUALITYBARTO1"] = "True",
    ["DFIntCSGLevelOfDetailSwitchingDistance"] = "0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL12"] = "0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL23"] = "0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL34"] = "0",
    ["DFIntLCCageDeformLimit"] = "-1",
    ["DFIntPerformanceControlTextureQualityBestUtility"] = "-1",
    ["DFIntDebugRestrictGCDistance"] = "1",
    ["DFIntAnimationLodFacsVisibilityDenominator"] = "0",
    ["DFIntAnimationLodFacsDistanceMax"] = "0",
    ["DFIntAnimationLodFacsDistanceMin"] = "0",
    ["DFIntRenderClampRoughnessMax"] = "225",
    ["FIntCSGVoxelizerFadeRadius"] = "0",
    ["FIntRomarkStartWithGraphicQualityLevel"] = "1",
    ["FIntVertexSmoothingGroupTolerance"] = "1",

    -- ===== POSTFX =====
    ["FFlagDisablePostFx"] = "True",
    ["DisablePostFx"] = "True",
    ["FFlagDebugSSAOForce"] = "True",
    ["FFlagVignetteEffectEnabled4"] = "False",
    ["FFlagFixOutdatedTimeScaleParticles"] = "False",
    ["FFlagDebugDeterministicParticles"] = "False",

    -- ===== PHYSICS =====
    ["DFFlagDebugPauseVoxelizer"] = "True",
    ["DFFlagDebugSkipMeshVoxelizer"] = "True",
    ["DFFlagDebugRenderForceTechnologyVoxel"] = "True",
    ["DFFlagOptimizePartsInPart"] = "True",
    ["DFFlagOptimizeNoCollisionPrimitiveInMidphaseCrash"] = "True",
    ["FFlagPreOptimizeNoCollisionPrimitive"] = "True",
    ["FFlagNewOptimizeNoCollisionPrimitiveInMidphase637"] = "True",
    ["DFFlagOptimizeIsA"] = "True",
    ["DFFlagOptimizeInstanceQueries"] = "True",
    ["DFFlagOptimizeClusterCacheAlloc"] = "True",
    ["DFFlagSimOptimizeSetSize"] = "True",
    ["DFFlagReduceCPUWhenBG"] = "True",
    ["DFFlagJointIrregularityOptimization"] = "True",
    ["DFFlagUnifyLegacyJointGeometry"] = "True",
    ["DFFlagSimSkipVoxelCDECMerge"] = "True",
    ["DFFlagSimRefactorCollisionGeometry2"] = "True",
    ["DFFlagSimDcdRecompUseClosedVoxel4"] = "True",
    ["DFFlagSimSolverOptimizeGeometricStiffness4"] = "True",
    ["DFFlagSimSolverImprovedPartialSleepDefaultEnabled"] = "False",
    ["DFFlagSimSolverUpdateImprovedSleepEnabled"] = "False",
    ["DFFlagSimAdaptiveUseNewVelocityCriteria"] = "False",
    ["DFIntDebugSimPrimalStiffness"] = "0",
    ["FFlagSimEnableDCD16"] = "True",
    ["FFlagOptimizeCFrameUpdatesIC4"] = "True",
    ["FFlagOptimizeCFrameUpdates4"] = "True",
    ["FFlagQuaternionPoseCorrection"] = "True",

    -- ===== NETWORK =====
    ["DFFlagRakNetUseSlidingWindow4"] = "True",
    ["DFIntSignalRHubConnectionHeartbeatTimerRateMs"] = "1000",
    ["DFIntSignalRHubConnectionBaseRetryTimeMs"] = "100",
    ["DFIntSignalRCoreKeepAlivePingPeriodMs"] = "250",
    ["DFIntSignalRCoreHandshakeTimeoutMs"] = "3000",
    ["DFIntSignalRCoreRpcQueueSize"] = "2147483647",
    ["DFIntSignalRCoreHubBaseRetryMs"] = "10",
    ["DFIntSignalRCoreTimerMs"] = "50",
    ["DFIntNetworkStreamMinGrowSize"] = "0",
    ["DFIntSchemaNetworkStreamSize"] = "0",
    ["DFIntNetworkStreamInitSize"] = "0",
    ["DFIntNetworkStreamingGCUrgentMaxMicroSecondLimitPartsModels"] = "0",
    ["DFIntNetworkStreamingGCMaxMicroSecondLimitPartsModels"] = "0",
    ["DFIntNetworkStreamingGCUrgentMaxMicroSecondLimit"] = "0",
    ["DFIntNetworkStreamingGCMaxMicroSecondLimit"] = "0",
    ["FLogNetwork"] = "7",
    ["DFIntApiRateLimit"] = "2147483647",
    ["FStringGetPlayerImageDefaultTimeout"] = "0",

    -- ===== PRELOAD =====
    ["DFFlagEnableMeshPreloading"] = "True",
    ["DFFlagEnableMeshPreloading2"] = "True",
    ["DFFlagEnableTexturePreloading"] = "True",
    ["DFFlagEnableSoundPreloading"] = "True",
    ["FFlagPreloadTextureItemsOption4"] = "True",
    ["FFlagPreloadMinimalFonts"] = "True",
    ["FFlagRemoveRedundantFontPreloading"] = "True",

    -- ===== LUA/GC =====
    ["DFIntLuauGcStepSizeKb"] = "7",
    ["DFIntLuauGcStepMul"] = "100",
    ["DFIntLuaGcMaxKb"] = "185",
    ["DFIntLuaGcBoost"] = "3",
    ["FIntLuauGcGoalCore"] = "100",
    ["FIntLuauGcGoal"] = "83",
    ["FFlagLuauCodegen"] = "True",
    ["FFlagDebugCodegenOptSize"] = "True",

    -- ===== UI =====
    ["FFlagCacheTextBoundsInGuiText"] = "True",
    ["FFlagGuiHidingApiSupport2"] = "True",
    ["FFlagGraphicsFixMsaaInGuiScene"] = "True",
    ["FFlagSortKeyOptimization"] = "True",
    ["FFlagUISUseLastFrameTimeInUpdateInputSignal"] = "True",
    ["FIntFontSizePadding"] = "2",
    ["FIntUITextureMaxUpdateDepth"] = "1",

    -- ===== MISC =====
    ["DFFlagSkipSomeProperties"] = "True",
    ["DFFlagSkipSomePropertiesSkip"] = "True",
    ["DFFlagDebugOverrideDPIScale"] = "True",
    ["DFFlagDisableDPIScale"] = "True",
    ["DFFlagAlwaysSkipDiskCache"] = "False",
    ["FFlagDebugForceGenerateHSR"] = "True",
    ["FFlagRenderCBRefactor2"] = "True",
    ["FFlagShaderLightingRefactor"] = "True",
    ["FFlagNewLightAttenuation"] = "True",
    ["FFlagRenderTestEnableDistanceCulling"] = "True",
    ["FFlagRenderShadowSkipHugeCulling"] = "True",
    ["FFlagClearCachedChannelOnLaunch"] = "True",
    ["FFlagLuaMenuPerfImprovements"] = "True",
    ["FFlagRealTimeAnimationEnableRefactor"] = "True",
    ["FFlagAnimationClipMemCacheEnabled"] = "True",
    ["FFlagOcclusionCullingBetaFeature"] = "True",
    ["FIntOcclusionCullingBetaFeatureRolloutPercent"] = "100",
    ["FIntEnableCullableScene2HundredthPercent3"] = "100",
    ["FFlagEnableCullableScene2OptimizeStep"] = "True",
    ["DFFlagMadeByPingInFFM"] = "True",

    -- ===== TELEMETRY OFF =====
    ["FIntReportDeviceInfoRollout"] = "0",
    ["DFIntTelemetryProfilerHundredthsPercentage"] = "0",
    ["DFIntPercentileTelemetryHundredPercent"] = "0",
    ["DFIntRbxStorageTelemetryIntervalMS"] = "2147483647",
    ["FIntStudioWebView2TelemetryHundredthsPercent"] = "0",
    ["DFIntWindowsWebViewTelemetryThrottleHundredthsPercent"] = "0",
    ["DFIntMacWebViewTelemetryThrottleHundredthsPercent"] = "0",
    ["DFIntVoiceChatTaskStatsTelemetryThrottleHundrethsPercent"] = "0",
    ["FFlagPropertiesEnableTelemetry"] = "False",
    ["FFlagRobloxTelemetryAddDeviceRAM"] = "False",
    ["FFlagRobloxTelemetryAddOsVersionAsTag"] = "False",
    ["FFlagRobloxTelemetryAddOTAVersionAsTag"] = "False",
}

-- ============================================
-- OPTIMIZE FUNCTIONS (chỉ chạy khi bật switch)
-- ============================================
local optimizeActive = false

local function applyFlags()
    if not hasSetFFlag then return 0 end
    local n = 0
    for k, v in pairs(FFLAGS) do
        pcall(function() setfflag(k, tostring(v)); n = n + 1 end)
    end
    return n
end

local function setupLighting()
    pcall(function()
        local sky = Lighting:FindFirstChildOfClass("Sky")
        if sky then
            sky.SkyboxBk="";sky.SkyboxDn="";sky.SkyboxFt="";sky.SkyboxLf=""
            sky.SkyboxRt="";sky.SkyboxUp="";sky.SunTextureId="";sky.MoonTextureId=""
            sky.StarCount=0;sky.CelestialBodiesShown=false
        end
        for _,v in ipairs(Lighting:GetChildren()) do
            if v:IsA("Atmosphere") or v:IsA("Clouds") or v:IsA("PostEffect") then
                pcall(function() v:Destroy() end)
            end
        end
        local g = Color3.fromRGB(128,128,128)
        Lighting.GlobalShadows=false;Lighting.Brightness=1.6;Lighting.ClockTime=14
        Lighting.Ambient=g;Lighting.OutdoorAmbient=g
        Lighting.EnvironmentDiffuseScale=0;Lighting.EnvironmentSpecularScale=0
        Lighting.ExposureCompensation=0;Lighting.ShadowSoftness=0
        Lighting.FogColor=g;Lighting.FogStart=0;Lighting.FogEnd=5000
        Lighting.ColorShift_Top=g;Lighting.ColorShift_Bottom=g
    end)
    pcall(function()
        if Terrain then
            Terrain.WaterWaveSize=0;Terrain.WaterWaveSpeed=0;Terrain.WaterReflectance=0
            Terrain.WaterTransparency=0;Terrain.WaterColor=Color3.fromRGB(0,100,200)
            Terrain.Decoration=false
        end
    end)
end

-- ============================================
-- CHARACTER CACHE
-- ============================================
local charModels = {}
local function watchChar(plr)
    local function reg(c)
        charModels[c] = true
        for _,d in ipairs(c:GetDescendants()) do charModels[d] = true end
    end
    if plr.Character then reg(plr.Character) end
    plr.CharacterAdded:Connect(reg)
end
for _,p in ipairs(Players:GetPlayers()) do watchChar(p) end
Players.PlayerAdded:Connect(watchChar)

local function isInChar(v)
    local cur, d = v, 0
    while cur and d < 6 do
        if charModels[cur] then return true end
        if cur:IsA("Model") and (cur:FindFirstChildOfClass("Humanoid") or cur:FindFirstChildOfClass("Animator")) then
            return true
        end
        cur = cur.Parent; d = d + 1
    end
    return false
end

local PROTECTED = {
    BillboardGui=true,TextLabel=true,TextButton=true,TextBox=true,ImageLabel=true,
    ImageButton=true,Humanoid=true,HumanoidDescription=true,Animator=true,
    AnimationController=true,Animation=true,ProximityPrompt=true,ClickDetector=true,
    SurfaceGui=true,ScreenGui=true,GuiObject=true,Folder=true,Configuration=true,
    Script=true,LocalScript=true,ModuleScript=true,RemoteEvent=true,RemoteFunction=true,
    BindableEvent=true,BindableFunction=true,SurfaceAppearance=true,Accessory=true,
    Motor6D=true,Weld=true,Attachment=true,Bone=true,WrapLayer=true,WrapTarget=true,
    Shirt=true,Pants=true,ShirtGraphic=true,BodyColors=true,CharacterMesh=true,Decal=true,
}

local KILL = {
    ParticleEmitter=true,Trail=true,Smoke=true,Fire=true,Sparkles=true,Beam=true,
    PointLight=true,SpotLight=true,SurfaceLight=true,ForceField=true,Explosion=true,
    Atmosphere=true,Clouds=true,DepthOfFieldEffect=true,BloomEffect=true,BlurEffect=true,
    ColorCorrectionEffect=true,SunRaysEffect=true,SpecialMesh=true,
}

local function handleObject(v)
    if PROTECTED[v.ClassName] or isInChar(v) then return end
    if KILL[v.ClassName] then pcall(function() v:Destroy() end); return end
    if v:IsA("BasePart") then
        pcall(function()
            v.Material=Enum.Material.SmoothPlastic; v.Reflectance=0; v.CastShadow=false
            if v:IsA("MeshPart") then v.RenderFidelity=Enum.RenderFidelity.Performance end
        end)
    elseif v:IsA("Model") then
        pcall(function() v.LevelOfDetail=Enum.ModelLevelOfDetail.StreamingMesh end)
    end
end

local descAddedConn
local function startDescAdded()
    if descAddedConn then return end
    descAddedConn = Workspace.DescendantAdded:Connect(function(v)
        if not optimizeActive then return end
        task.defer(function() pcall(handleObject, v) end)
    end)
end

local function cleanupWorkspace()
    local list = Workspace:GetDescendants()
    local BATCH = 3000
    for i = 1, #list, BATCH do
        if not optimizeActive then return end
        local b = {}
        for j = i, math.min(i + BATCH - 1, #list) do b[#b+1] = list[j] end
        task.spawn(function()
            for _,v in ipairs(b) do
                if not optimizeActive then return end
                pcall(handleObject, v)
            end
        end)
        RunService.Heartbeat:Wait()
    end
end

local antiAfkConn
local function startAntiAfk()
    if antiAfkConn then return end
    antiAfkConn = LocalPlayer.Idled:Connect(function()
        pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
    end)
end

local function runOptimize()
    if optimizeActive then return end
    optimizeActive = true
    task.spawn(setupLighting)
    task.spawn(function()
        local n = applyFlags()
        if n > 0 then print("[Legacy v3.1] Applied " .. n .. " flags") end
    end)
    task.spawn(cleanupWorkspace)
    startDescAdded()
    startAntiAfk()
end

local function stopOptimize()
    optimizeActive = false
    if descAddedConn then descAddedConn:Disconnect(); descAddedConn = nil end
    if antiAfkConn then antiAfkConn:Disconnect(); antiAfkConn = nil end
end

-- ============================================
-- RGB UTILS
-- ============================================
local rgbConns = {}
local function startRGB(fn)
    local t = 0
    local c = RunService.RenderStepped:Connect(function(dt)
        t = t + dt
        fn(t)
    end)
    table.insert(rgbConns, c)
    return c
end
local function stopRGB(conn)
    if conn and conn.Connected then conn:Disconnect() end
    for i = #rgbConns, 1, -1 do
        if rgbConns[i] == conn then table.remove(rgbConns, i) end
    end
end
local function rgb(t, off)
    off = off or 0
    return Color3.new(
        (math.sin((t * 1.1 + off) * math.pi * 2) + 1) / 2,
        (math.sin((t * 1.1 + off + 0.33) * math.pi * 2) + 1) / 2,
        (math.sin((t * 1.1 + off + 0.66) * math.pi * 2) + 1) / 2
    )
end

-- ============================================
-- COUNTER UI (hiện đầy đủ ngay, switch OFF mặc định)
-- ============================================
local statsGui = Instance.new("ScreenGui")
statsGui.Name = "LegacyStatsV31"
statsGui.ResetOnSpawn = false
statsGui.IgnoreGuiInset = true
statsGui.DisplayOrder = 2147483647
statsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() statsGui.Parent = uiParent end)

local root = Instance.new("Frame")
root.Size = UDim2.new(0, 200, 0, 62)
root.Position = UDim2.new(1, -220, 0, 18)
root.BackgroundColor3 = Color3.fromRGB(0,0,0)
root.BackgroundTransparency = 0.08
root.BorderSizePixel = 0
root.Active = true
root.Parent = statsGui
Instance.new("UICorner", root).CornerRadius = UDim.new(0, 12)

local rootStroke = Instance.new("UIStroke")
rootStroke.Thickness = 1.4
rootStroke.Transparency = 0.15
rootStroke.Color = Color3.fromRGB(255,255,255)
rootStroke.Parent = root

local rootGlow = Instance.new("Frame")
rootGlow.Size = UDim2.new(1, 8, 1, 8)
rootGlow.Position = UDim2.new(0, -4, 0, -4)
rootGlow.BackgroundColor3 = Color3.fromRGB(255,255,255)
rootGlow.BackgroundTransparency = 0.85
rootGlow.BorderSizePixel = 0
rootGlow.ZIndex = -1
rootGlow.Parent = root
Instance.new("UICorner", rootGlow).CornerRadius = UDim.new(0, 14)

startRGB(function(t)
    local c = rgb(t, 0)
    rootStroke.Color = c
    rootGlow.BackgroundColor3 = c
    rootGlow.BackgroundTransparency = 0.8 + math.abs(math.sin(t * 2.2)) * 0.12
end)

-- Accent dọc trái
local sideAccent = Instance.new("Frame")
sideAccent.Size = UDim2.new(0, 2, 1, -16)
sideAccent.Position = UDim2.new(0, 0, 0, 8)
sideAccent.BackgroundColor3 = Color3.fromRGB(255,255,255)
sideAccent.BorderSizePixel = 0
sideAccent.Parent = root
Instance.new("UICorner", sideAccent).CornerRadius = UDim.new(1, 0)
startRGB(function(t)
    sideAccent.BackgroundColor3 = rgb(t, 0.2)
end)

-- ===== FPS =====
local fpsBlock = Instance.new("Frame")
fpsBlock.Size = UDim2.new(0, 118, 0, 26)
fpsBlock.Position = UDim2.new(0, 12, 0, 6)
fpsBlock.BackgroundTransparency = 1
fpsBlock.Parent = root

local fpsIcon = Instance.new("TextLabel")
fpsIcon.Size = UDim2.new(0, 16, 1, 0)
fpsIcon.BackgroundTransparency = 1
fpsIcon.Text = "⚡"
fpsIcon.Font = Enum.Font.GothamBold
fpsIcon.TextSize = 12
fpsIcon.TextColor3 = Color3.fromRGB(255,255,255)
fpsIcon.TextXAlignment = Enum.TextXAlignment.Left
fpsIcon.Parent = fpsBlock

local fpsV = Instance.new("TextLabel")
fpsV.Size = UDim2.new(0, 50, 1, 0)
fpsV.Position = UDim2.new(0, 20, 0, 0)
fpsV.BackgroundTransparency = 1
fpsV.Text = "--"
fpsV.Font = Enum.Font.GothamBold
fpsV.TextSize = 14
fpsV.TextColor3 = Color3.fromRGB(245,245,245)
fpsV.TextXAlignment = Enum.TextXAlignment.Left
fpsV.Parent = fpsBlock

local fpsTag = Instance.new("TextLabel")
fpsTag.Size = UDim2.new(0, 40, 1, 0)
fpsTag.Position = UDim2.new(1, -40, 0, 0)
fpsTag.BackgroundTransparency = 1
fpsTag.Text = "FPS"
fpsTag.Font = Enum.Font.Gotham
fpsTag.TextSize = 9
fpsTag.TextColor3 = Color3.fromRGB(150,150,150)
fpsTag.TextXAlignment = Enum.TextXAlignment.Right
fpsTag.Parent = fpsBlock

-- ===== PING =====
local pingBlock = Instance.new("Frame")
pingBlock.Size = UDim2.new(0, 118, 0, 26)
pingBlock.Position = UDim2.new(0, 12, 0, 30)
pingBlock.BackgroundTransparency = 1
pingBlock.Parent = root

local pingIcon = Instance.new("TextLabel")
pingIcon.Size = UDim2.new(0, 16, 1, 0)
pingIcon.BackgroundTransparency = 1
pingIcon.Text = "📶"
pingIcon.Font = Enum.Font.GothamBold
pingIcon.TextSize = 11
pingIcon.TextColor3 = Color3.fromRGB(255,255,255)
pingIcon.TextXAlignment = Enum.TextXAlignment.Left
pingIcon.Parent = pingBlock

local pingV = Instance.new("TextLabel")
pingV.Size = UDim2.new(0, 50, 1, 0)
pingV.Position = UDim2.new(0, 20, 0, 0)
pingV.BackgroundTransparency = 1
pingV.Text = "--"
pingV.Font = Enum.Font.GothamBold
pingV.TextSize = 14
pingV.TextColor3 = Color3.fromRGB(245,245,245)
pingV.TextXAlignment = Enum.TextXAlignment.Left
pingV.Parent = pingBlock

local pingTag = Instance.new("TextLabel")
pingTag.Size = UDim2.new(0, 40, 1, 0)
pingTag.Position = UDim2.new(1, -40, 0, 0)
pingTag.BackgroundTransparency = 1
pingTag.Text = "PING"
pingTag.Font = Enum.Font.Gotham
pingTag.TextSize = 9
pingTag.TextColor3 = Color3.fromRGB(150,150,150)
pingTag.TextXAlignment = Enum.TextXAlignment.Right
pingTag.Parent = pingBlock

-- ===== SWITCH (mặc định OFF) =====
local switchBg = Instance.new("Frame")
switchBg.Size = UDim2.new(0, 32, 0, 18)
switchBg.Position = UDim2.new(1, -46, 0, 10)
switchBg.BackgroundColor3 = Color3.fromRGB(60,60,60)
switchBg.BorderSizePixel = 0
switchBg.Parent = root
Instance.new("UICorner", switchBg).CornerRadius = UDim.new(1, 0)

local switchGlow = Instance.new("Frame")
switchGlow.Size = UDim2.new(1, 4, 1, 4)
switchGlow.Position = UDim2.new(0, -2, 0, -2)
switchGlow.BackgroundColor3 = Color3.fromRGB(255,255,255)
switchGlow.BackgroundTransparency = 1
switchGlow.BorderSizePixel = 0
switchGlow.ZIndex = -1
switchGlow.Parent = switchBg
Instance.new("UICorner", switchGlow).CornerRadius = UDim.new(1, 0)

local switchKnob = Instance.new("Frame")
switchKnob.Size = UDim2.new(0, 14, 0, 14)
switchKnob.Position = UDim2.new(0, 2, 0.5, -7)  -- mặc định OFF = trái
switchKnob.BackgroundColor3 = Color3.fromRGB(255,255,255)
switchKnob.BorderSizePixel = 0
switchKnob.Parent = switchBg
Instance.new("UICorner", switchKnob).CornerRadius = UDim.new(1, 0)

local switchBtn = Instance.new("TextButton")
switchBtn.Size = UDim2.new(1,0,1,0)
switchBtn.BackgroundTransparency = 1
switchBtn.Text = ""
switchBtn.Parent = switchBg

-- Pin + Close góc dưới phải
local pinBtn = Instance.new("TextButton")
pinBtn.Size = UDim2.new(0, 24, 0, 24)
pinBtn.Position = UDim2.new(1, -68, 1, -30)
pinBtn.BackgroundTransparency = 1
pinBtn.Text = "📌"
pinBtn.Font = Enum.Font.GothamBold
pinBtn.TextSize = 11
pinBtn.TextColor3 = Color3.fromRGB(150,150,150)
pinBtn.Parent = root

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -30, 1, -30)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "✕"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
closeBtn.Parent = root

-- ===== SWITCH LOGIC =====
local switchRGBConn
local switchOn = false  -- mặc định OFF

local function setSwitch(on)
    switchOn = on
    if switchRGBConn then stopRGB(switchRGBConn); switchRGBConn = nil end
    if on then
        TweenService:Create(switchKnob, TweenInfo.new(0.2), {
            Position = UDim2.new(1, -16, 0.5, -7)
        }):Play()
        switchRGBConn = startRGB(function(t)
            local c = rgb(t, 0.7)
            switchBg.BackgroundColor3 = c
            switchGlow.BackgroundColor3 = c
            switchGlow.BackgroundTransparency = 0.7 + math.abs(math.sin(t*2)) * 0.15
        end)
        runOptimize()
    else
        TweenService:Create(switchBg, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(60,60,60)}):Play()
        TweenService:Create(switchGlow, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
        TweenService:Create(switchKnob, TweenInfo.new(0.2), {
            Position = UDim2.new(0, 2, 0.5, -7)
        }):Play()
        stopOptimize()
    end
end

switchBtn.MouseButton1Click:Connect(function() setSwitch(not switchOn) end)

-- Pin / drag
local pinned = false
pinBtn.MouseButton1Click:Connect(function()
    pinned = not pinned
    pinBtn.TextColor3 = pinned and Color3.fromRGB(255,255,255) or Color3.fromRGB(150,150,150)
end)

local dragging, dragStart, startPos
root.InputBegan:Connect(function(i)
    if pinned then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = i.Position; startPos = root.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and not pinned then
        local d = i.Position - dragStart
        root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

closeBtn.MouseButton1Click:Connect(function() statsGui:Destroy() end)

-- ===== FPS / PING UPDATE =====
local frames = 0
RunService.RenderStepped:Connect(function() frames = frames + 1 end)

task.spawn(function()
    while statsGui.Parent do
        task.wait(1)
        fpsV.Text = tostring(frames)
        frames = 0
        local p = 0
        pcall(function() p = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
        pingV.Text = p .. "ms"
    end
end)

print("Legacy Optimizer v3.1 loaded — toggle ON to optimize")