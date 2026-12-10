-- ============================================
-- LEGACY OPTIMIZER v2.1 - MONO + RGB GLOW
-- ============================================

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local Stats             = game:GetService("Stats")
local Lighting          = game:GetService("Lighting")
local Workspace         = game:GetService("Workspace")
local Terrain           = Workspace:FindFirstChildOfClass("Terrain")
local Camera            = Workspace.CurrentCamera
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
-- FFLAGS (pingpongpotato, đã lọc)
-- ============================================
local FFLAGS = {
    ["FFlagDebugGraphicsPreferD3D11"]="True",["FFlagDebugGraphicsDisableMetal"]="True",
    ["FFlagDebugSkyGray"]="True",["FFlagRenderAllocateShadowMapResourcesOnDemand"]="True",
    ["FFlagRenderGpuTextureCompressor"]="True",["FFlagRenderInitShadowmaps"]="True",
    ["FFlagFastGPULightCulling3"]="True",["FFlagDebugForceFSMCPULightCulling"]="True",
    ["FIntRenderShadowmapBias"]="0",["FIntRenderShadowIntensity"]="0",
    ["FIntRenderMaxShadowAtlasUsageBeforeDownscale"]="80",
    ["FIntRenderShadowMapDepthCacheMemLimit"]="192",["FIntRenderLocalLightFadeInMs"]="0",
    ["FIntRenderLocalLightUpdatesMax"]="1",["FIntRenderLocalLightUpdatesMin"]="0",
    ["FIntRenderMeshOptimizeVertexBuffer"]="1",["FIntRenderGrassDetailStrands"]="0",
    ["FIntRenderGrassHeightScaler"]="0",["FIntDebugTextureManagerSkipMips"]="2147483647",
    ["FIntDebugForceMSAASamples"]="0",["FIntDebugFRMOptionalMSAALevelOverride"]="1",
    ["FIntUITextureMaxRenderTextureSize"]="1024",["FIntTerrainOTAMaxTextureSize"]="1024",
    ["FIntDefaultMeshCacheSizeMB"]="256",["FIntMeshContentProviderForceCacheSize"]="268435456",
    ["FIntOcclusionWorkerThreadCount"]="5",["FIntTerrainArraySliceSize"]="0",
    ["FIntCameraFarZPlane"]="2000",["FIntRobloxGuiBlurIntensity"]="0",
    ["FIntFRMMaxGrassDistance"]="0",["FIntFRMMinGrassDistance"]="0",
    ["FIntGrassMovementReducedMotionFactor"]="0",["FIntSSAOMipLevels"]="0",
    ["FIntSSAO"]="0",["FIntBloomFrmCutoff"]="-1",
    ["DFIntTextureQualityOverride"]="1",["DFFlagTextureQualityOverrideEnabled"]="True",
    ["DFIntDebugLimitMinTextureResolutionWhenSkipMips"]="2147483647",
    ["DFIntDebugAdditionalNumberOfMipsToSkipForNonAlbedoTextures"]="0",
    ["DFIntTextureCompositorActiveJobs"]="0",["FIntTextureCompositorLowResFactor"]="4",
    ["DFIntDebugFRMQualityLevelOverride"]="1",["DFIntCSGLevelOfDetailSwitchingDistance"]="0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL12"]="0",["DFIntCSGLevelOfDetailSwitchingDistanceL23"]="0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL34"]="0",["DFIntLCCageDeformLimit"]="-1",
    ["DFIntPerformanceControlTextureQualityBestUtility"]="-1",["DFIntDebugRestrictGCDistance"]="1",
    ["DFIntAnimationLodFacsVisibilityDenominator"]="0",["DFIntAnimationLodFacsDistanceMax"]="0",
    ["DFIntAnimationLodFacsDistanceMin"]="0",["DFIntRenderClampRoughnessMax"]="225",
    ["FFlagDisablePostFx"]="True",["DisablePostFx"]="True",["FFlagDebugSSAOForce"]="True",
    ["DFFlagDebugPauseVoxelizer"]="True",["DFFlagDebugSkipMeshVoxelizer"]="True",
    ["DFFlagDebugRenderForceTechnologyVoxel"]="True",["DFFlagOptimizePartsInPart"]="True",
    ["DFFlagOptimizeNoCollisionPrimitiveInMidphaseCrash"]="True",
    ["FFlagPreOptimizeNoCollisionPrimitive"]="True",
    ["FFlagNewOptimizeNoCollisionPrimitiveInMidphase637"]="True",
    ["DFFlagOptimizeIsA"]="True",["DFFlagOptimizeInstanceQueries"]="True",
    ["DFFlagOptimizeClusterCacheAlloc"]="True",["DFFlagSimOptimizeSetSize"]="True",
    ["DFFlagReduceCPUWhenBG"]="True",["DFFlagJointIrregularityOptimization"]="True",
    ["DFFlagUnifyLegacyJointGeometry"]="True",["DFFlagSimSkipVoxelCDECMerge"]="True",
    ["DFFlagSimRefactorCollisionGeometry2"]="True",["DFFlagSimDcdRecompUseClosedVoxel4"]="True",
    ["DFFlagSimSolverOptimizeGeometricStiffness4"]="True",["FFlagSimEnableDCD16"]="True",
    ["FFlagOptimizeCFrameUpdatesIC4"]="True",["FFlagOptimizeCFrameUpdates4"]="True",
    ["FFlagQuaternionPoseCorrection"]="True",
    ["DFIntTaskSchedulerTargetFps"]="1000000",["FIntTaskSchedulerAutoThreadLimit"]="3",
    ["FIntTaskSchedulerMaxNumOfJobs"]="86",["FIntTaskSchedulerAsyncTasksMinimumThreadCount"]="2",
    ["FIntTaskSchedulerThreadMin"]="1",["DFFlagTaskSchedulerAvoidSleep"]="True",
    ["FFlagTaskSchedulerLimitTargetFpsTo2402"]="False",["FIntRuntimeMaxNumOfThreads"]="2400",
    ["DFIntRuntimeConcurrency"]="4",["FIntTaskSchedulerMaxTempArenaSizeBytes"]="2147483647",
    ["FIntTargetRefreshRate"]="144",["FIntRefreshRateLowerBound"]="120",
    ["DFFlagRakNetUseSlidingWindow4"]="True",["DFIntSignalRHubConnectionHeartbeatTimerRateMs"]="1000",
    ["DFIntSignalRHubConnectionBaseRetryTimeMs"]="100",["DFIntSignalRCoreKeepAlivePingPeriodMs"]="250",
    ["DFIntSignalRCoreHandshakeTimeoutMs"]="3000",["DFIntSignalRCoreRpcQueueSize"]="2147483647",
    ["DFIntSignalRCoreHubBaseRetryMs"]="10",["DFIntSignalRCoreTimerMs"]="50",
    ["DFIntNetworkStreamMinGrowSize"]="0",["DFIntSchemaNetworkStreamSize"]="0",
    ["DFIntNetworkStreamInitSize"]="0",["FLogNetwork"]="7",["DFIntApiRateLimit"]="2147483647",
    ["DFFlagEnableMeshPreloading"]="True",["DFFlagEnableMeshPreloading2"]="True",
    ["DFFlagEnableTexturePreloading"]="True",["DFFlagEnableSoundPreloading"]="True",
    ["FFlagPreloadTextureItemsOption4"]="True",["FFlagPreloadMinimalFonts"]="True",
    ["FFlagRemoveRedundantFontPreloading"]="True",
    ["DFIntLuauGcStepSizeKb"]="7",["DFIntLuauGcStepMul"]="100",["DFIntLuaGcMaxKb"]="185",
    ["DFIntLuaGcBoost"]="3",["FIntLuauGcGoalCore"]="100",["FIntLuauGcGoal"]="83",
    ["FFlagLuauCodegen"]="True",["FFlagDebugCodegenOptSize"]="True",
    ["FFlagCacheTextBoundsInGuiText"]="True",["FFlagGuiHidingApiSupport2"]="True",
    ["FFlagGraphicsFixMsaaInGuiScene"]="True",["FFlagSortKeyOptimization"]="True",
    ["FFlagUISUseLastFrameTimeInUpdateInputSignal"]="True",["FIntFontSizePadding"]="2",
    ["FIntUITextureMaxUpdateDepth"]="1",
    ["DFFlagSkipSomeProperties"]="True",["DFFlagSkipSomePropertiesSkip"]="True",
    ["DFFlagDebugOverrideDPIScale"]="True",["DFFlagDisableDPIScale"]="True",
    ["DFFlagAlwaysSkipDiskCache"]="False",["FFlagDebugForceGenerateHSR"]="True",
    ["FFlagRenderCBRefactor2"]="True",["FFlagGraphicsTextureCopy"]="True",
    ["FFlagShaderLightingRefactor"]="True",["FFlagNewLightAttenuation"]="True",
    ["FFlagRenderTestEnableDistanceCulling"]="True",["FFlagRenderShadowSkipHugeCulling"]="True",
    ["FFlagDontRerenderForBadTexture"]="True",["FFlagRenderOptimizeDecalTransparencyInvalidation"]="True",
    ["FFlagClearCachedChannelOnLaunch"]="True",["FFlagLuaMenuPerfImprovements"]="True",
    ["FFlagRealTimeAnimationEnableRefactor"]="True",["FFlagAnimationClipMemCacheEnabled"]="True",
    ["DFFlagMadeByPingInFFM"]="True",
    ["FIntReportDeviceInfoRollout"]="0",["DFIntTelemetryProfilerHundredthsPercentage"]="0",
    ["DFIntPercentileTelemetryHundredPercent"]="0",["DFIntRbxStorageTelemetryIntervalMS"]="2147483647",
    ["FIntStudioWebView2TelemetryHundredthsPercent"]="0",
    ["DFIntWindowsWebViewTelemetryThrottleHundredthsPercent"]="0",
    ["DFIntMacWebViewTelemetryThrottleHundredthsPercent"]="0",
    ["DFIntVoiceChatTaskStatsTelemetryThrottleHundrethsPercent"]="0",
    ["FFlagPropertiesEnableTelemetry"]="False",["FFlagRobloxTelemetryAddDeviceRAM"]="False",
    ["FFlagRobloxTelemetryAddOsVersionAsTag"]="False",["FFlagRobloxTelemetryAddOTAVersionAsTag"]="False",
}

local function applyFlags()
    if not hasSetFFlag then return 0 end
    local n = 0
    for k, v in pairs(FFLAGS) do
        pcall(function() setfflag(k, tostring(v)); n = n + 1 end)
    end
    return n
end

-- ============================================
-- LIGHTING (1 lần)
-- ============================================
local function setupLighting()
    pcall(function() if Camera then Camera.FieldOfView = 100 end end)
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

-- Anti-AFK
pcall(function()
    LocalPlayer.Idled:Connect(function()
        pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
    end)
end)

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

local function cleanupWorkspace()
    local list = Workspace:GetDescendants()
    local BATCH = 4000
    for i = 1, #list, BATCH do
        local b = {}
        for j = i, math.min(i + BATCH - 1, #list) do b[#b+1] = list[j] end
        task.spawn(function()
            for _,v in ipairs(b) do pcall(handleObject, v) end
        end)
        RunService.Heartbeat:Wait()
    end
end

Workspace.DescendantAdded:Connect(function(v)
    task.defer(function() pcall(handleObject, v) end)
end)

-- ============================================
-- RGB GLOW UTILS
-- ============================================
local rgbConnections = {}
local function startRGB(callback)
    local t = 0
    local conn = RunService.RenderStepped:Connect(function(dt)
        t = t + dt
        callback(t)
    end)
    table.insert(rgbConnections, conn)
    return conn
end

local function rgbColor(t, offset)
    offset = offset or 0
    return Color3.new(
        (math.sin((t * 1.1 + offset) * math.pi * 2) + 1) / 2,
        (math.sin((t * 1.1 + offset + 0.33) * math.pi * 2) + 1) / 2,
        (math.sin((t * 1.1 + offset + 0.66) * math.pi * 2) + 1) / 2
    )
end

-- ============================================
-- LOADER UI (mono + RGB glow)
-- ============================================
local sg = Instance.new("ScreenGui")
sg.Name = "LegacyLoaderV21"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 2147483647
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() sg.Parent = uiParent end)

local backdrop = Instance.new("Frame")
backdrop.Size = UDim2.new(1,0,1,0)
backdrop.BackgroundColor3 = Color3.fromRGB(0,0,0)
backdrop.BackgroundTransparency = 0.45
backdrop.BorderSizePixel = 0
backdrop.Parent = sg

local card = Instance.new("Frame")
card.Size = UDim2.new(0, 340, 0, 120)
card.Position = UDim2.new(0.5, -170, 0.5, -60)
card.BackgroundColor3 = Color3.fromRGB(12,12,14)
card.BackgroundTransparency = 0.05
card.BorderSizePixel = 0
card.ClipsDescendants = false
card.Parent = sg
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

local cardScale = Instance.new("UIScale")
cardScale.Scale = 0.85
cardScale.Parent = card
TweenService:Create(cardScale, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Scale = 1}):Play()

-- Viền RGB glow
local glowStroke = Instance.new("UIStroke")
glowStroke.Thickness = 1.5
glowStroke.Transparency = 0.15
glowStroke.Color = Color3.fromRGB(255,255,255)
glowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
glowStroke.Parent = card

-- Glow ngoài (dùng 1 frame mờ phía sau)
local outerGlow = Instance.new("Frame")
outerGlow.Size = UDim2.new(1, 8, 1, 8)
outerGlow.Position = UDim2.new(0, -4, 0, -4)
outerGlow.BackgroundColor3 = Color3.fromRGB(255,255,255)
outerGlow.BackgroundTransparency = 0.85
outerGlow.BorderSizePixel = 0
outerGlow.ZIndex = -1
outerGlow.Parent = card
Instance.new("UICorner", outerGlow).CornerRadius = UDim.new(0, 12)

-- Accent line trên (RGB)
local accent = Instance.new("Frame")
accent.Size = UDim2.new(1, 0, 0, 1.5)
accent.BackgroundColor3 = Color3.fromRGB(255,255,255)
accent.BorderSizePixel = 0
accent.Parent = card

startRGB(function(t)
    local c1 = rgbColor(t, 0)
    local c2 = rgbColor(t, 0.33)
    local c3 = rgbColor(t, 0.66)
    glowStroke.Color = c1
    outerGlow.BackgroundColor3 = c1
    accent.BackgroundColor3 = c2
    -- glow nhẹ cho accent
    accent.BackgroundTransparency = 0.15 + math.abs(math.sin(t * 3)) * 0.15
end)

-- Title trắng đen
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -32, 0, 22)
title.Position = UDim2.new(0, 18, 0, 16)
title.BackgroundTransparency = 1
title.Text = "Legacy Optimizer"
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextColor3 = Color3.fromRGB(245,245,248)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = card

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -32, 0, 14)
subtitle.Position = UDim2.new(0, 18, 0, 40)
subtitle.BackgroundTransparency = 1
subtitle.Text = "v2.1 · Mono · RGB Glow"
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 11
subtitle.TextColor3 = Color3.fromRGB(140,140,150)
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = card

-- Progress bar (nền đen, fill trắng glow RGB)
local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(1, -36, 0, 5)
barBg.Position = UDim2.new(0, 18, 0, 72)
barBg.BackgroundColor3 = Color3.fromRGB(28,28,32)
barBg.BorderSizePixel = 0
barBg.ClipsDescendants = true
barBg.Parent = card
Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(255,255,255)
barFill.BorderSizePixel = 0
barFill.Parent = barBg
Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

-- glow cho bar fill
local barGlow = Instance.new("Frame")
barGlow.Size = UDim2.new(1, 0, 1, 6)
barGlow.Position = UDim2.new(0, 0, 0, -3)
barGlow.BackgroundColor3 = Color3.fromRGB(255,255,255)
barGlow.BackgroundTransparency = 0.6
barGlow.BorderSizePixel = 0
barGlow.ZIndex = 0
barGlow.Parent = barFill
Instance.new("UICorner", barGlow).CornerRadius = UDim.new(1, 0)

startRGB(function(t)
    local c = rgbColor(t, 0.5)
    barFill.BackgroundColor3 = c
    barGlow.BackgroundColor3 = c
    barGlow.BackgroundTransparency = 0.55 + math.abs(math.sin(t * 2)) * 0.2
end)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -80, 0, 14)
status.Position = UDim2.new(0, 18, 0, 88)
status.BackgroundTransparency = 1
status.Text = "initializing..."
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextColor3 = Color3.fromRGB(160,160,170)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = card

local percent = Instance.new("TextLabel")
percent.Size = UDim2.new(0, 60, 0, 14)
percent.Position = UDim2.new(1, -78, 0, 88)
percent.BackgroundTransparency = 1
percent.Text = "0%"
percent.Font = Enum.Font.GothamBold
percent.TextSize = 11
percent.TextColor3 = Color3.fromRGB(220,220,228)
percent.TextXAlignment = Enum.TextXAlignment.Right
percent.Parent = card

local loaderSteps = {
    {t=0.15,label="applying flags..."},
    {t=0.35,label="optimizing lighting..."},
    {t=0.55,label="cleaning workspace..."},
    {t=0.8, label="building ui..."},
    {t=1.0, label="done"},
}

task.spawn(function()
    local start = tick()
    local duration = 3.6
    local done = false
    while not done do
        local p = math.min((tick() - start) / duration, 1)
        barFill.Size = UDim2.new(p, 0, 1, 0)
        percent.Text = math.floor(p * 100) .. "%"
        for i = #loaderSteps, 1, -1 do
            if p >= loaderSteps[i].t then status.Text = loaderSteps[i].label; break end
        end
        if p >= 1 then done = true end
        task.wait(0.03)
    end
    barFill.Size = UDim2.new(1, 0, 1, 0)
    percent.Text = "100%"
    status.Text = "ready"
    task.wait(0.5)

    for _, c in ipairs(rgbConnections) do
        if c.Connected then c:Disconnect() end
    end

    TweenService:Create(card, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
    TweenService:Create(cardScale, TweenInfo.new(0.5), {Scale = 0.9}):Play()
    TweenService:Create(backdrop, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
    TweenService:Create(glowStroke, TweenInfo.new(0.5), {Transparency = 1}):Play()
    TweenService:Create(outerGlow, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
    for _, c in ipairs(card:GetDescendants()) do
        if c:IsA("TextLabel") then
            TweenService:Create(c, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
        elseif c:IsA("Frame") and c ~= card and c ~= outerGlow then
            pcall(function() TweenService:Create(c, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play() end)
        end
    end
    task.wait(0.6)
    sg:Destroy()
end)

-- ============================================
-- COUNTER UI (mono + RGB glow, switch iPhone, icon wifi/fps)
-- ============================================
local statsGui = Instance.new("ScreenGui")
statsGui.Name = "LegacyStatsV21"
statsGui.ResetOnSpawn = false
statsGui.IgnoreGuiInset = true
statsGui.DisplayOrder = 2147483647
statsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() statsGui.Parent = uiParent end)

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 186, 0, 44)
panel.Position = UDim2.new(1, -206, 0, 18)
panel.BackgroundColor3 = Color3.fromRGB(12,12,14)
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Active = true
panel.Parent = statsGui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

-- Viền RGB glow
local panelStroke = Instance.new("UIStroke")
panelStroke.Thickness = 1.3
panelStroke.Transparency = 0.2
panelStroke.Color = Color3.fromRGB(255,255,255)
panelStroke.Parent = panel

-- Outer glow
local panelGlow = Instance.new("Frame")
panelGlow.Size = UDim2.new(1, 6, 1, 6)
panelGlow.Position = UDim2.new(0, -3, 0, -3)
panelGlow.BackgroundColor3 = Color3.fromRGB(255,255,255)
panelGlow.BackgroundTransparency = 0.88
panelGlow.BorderSizePixel = 0
panelGlow.ZIndex = -1
panelGlow.Parent = panel
Instance.new("UICorner", panelGlow).CornerRadius = UDim.new(0, 12)

-- Accent line trên panel
local accentLine = Instance.new("Frame")
accentLine.Size = UDim2.new(1, 0, 0, 1)
accentLine.BackgroundColor3 = Color3.fromRGB(255,255,255)
accentLine.BorderSizePixel = 0
accentLine.Parent = panel

startRGB(function(t)
    local c1 = rgbColor(t, 0.15)
    local c2 = rgbColor(t, 0.45)
    panelStroke.Color = c1
    panelGlow.BackgroundColor3 = c1
    accentLine.BackgroundColor3 = c2
    panelGlow.BackgroundTransparency = 0.82 + math.abs(math.sin(t * 2.5)) * 0.1
end)

-- FPS (icon + value)
local fpsIcon = Instance.new("TextLabel")
fpsIcon.Size = UDim2.new(0, 16, 0, 16)
fpsIcon.Position = UDim2.new(0, 10, 0, 8)
fpsIcon.BackgroundTransparency = 1
fpsIcon.Text = "⚡"
fpsIcon.Font = Enum.Font.GothamBold
fpsIcon.TextSize = 12
fpsIcon.TextColor3 = Color3.fromRGB(235,235,240)
fpsIcon.Parent = panel

local fpsV = Instance.new("TextLabel")
fpsV.Size = UDim2.new(0, 44, 0, 16)
fpsV.Position = UDim2.new(0, 26, 0, 8)
fpsV.BackgroundTransparency = 1
fpsV.Text = "--"
fpsV.Font = Enum.Font.GothamBold
fpsV.TextSize = 12
fpsV.TextColor3 = Color3.fromRGB(240,240,245)
fpsV.TextXAlignment = Enum.TextXAlignment.Left
fpsV.Parent = panel

-- PING (icon wifi + value)
local pingIcon = Instance.new("TextLabel")
pingIcon.Size = UDim2.new(0, 16, 0, 16)
pingIcon.Position = UDim2.new(0, 10, 0, 24)
pingIcon.BackgroundTransparency = 1
pingIcon.Text = "📶"
pingIcon.Font = Enum.Font.GothamBold
pingIcon.TextSize = 11
pingIcon.TextColor3 = Color3.fromRGB(235,235,240)
pingIcon.Parent = panel

local pingV = Instance.new("TextLabel")
pingV.Size = UDim2.new(0, 44, 0, 16)
pingV.Position = UDim2.new(0, 26, 0, 24)
pingV.BackgroundTransparency = 1
pingV.Text = "--"
pingV.Font = Enum.Font.GothamBold
pingV.TextSize = 12
pingV.TextColor3 = Color3.fromRGB(240,240,245)
pingV.TextXAlignment = Enum.TextXAlignment.Left
pingV.Parent = panel

-- Switch iPhone style (mono + glow khi on)
local switchBg = Instance.new("Frame")
switchBg.Size = UDim2.new(0, 34, 0, 19)
switchBg.Position = UDim2.new(1, -44, 0, 7)
switchBg.BackgroundColor3 = Color3.fromRGB(60,60,70)
switchBg.BorderSizePixel = 0
switchBg.Parent = panel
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
switchKnob.Size = UDim2.new(0, 15, 0, 15)
switchKnob.Position = UDim2.new(1, -17, 0.5, -7.5)
switchKnob.BackgroundColor3 = Color3.fromRGB(255,255,255)
switchKnob.BorderSizePixel = 0
switchKnob.Parent = switchBg
Instance.new("UICorner", switchKnob).CornerRadius = UDim.new(1, 0)

local switchBtn = Instance.new("TextButton")
switchBtn.Size = UDim2.new(1, 0, 1, 0)
switchBtn.BackgroundTransparency = 1
switchBtn.Text = ""
switchBtn.Parent = switchBg

-- Pin + close
local pinBtn = Instance.new("TextButton")
pinBtn.Size = UDim2.new(0, 18, 0, 18)
pinBtn.Position = UDim2.new(1, -68, 0, 25)
pinBtn.BackgroundTransparency = 1
pinBtn.Text = "📌"
pinBtn.Font = Enum.Font.GothamBold
pinBtn.TextSize = 11
pinBtn.TextColor3 = Color3.fromRGB(150,150,160)
pinBtn.Parent = panel

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 18, 0, 18)
closeBtn.Position = UDim2.new(1, -20, 0, 25)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "✕"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 11
closeBtn.TextColor3 = Color3.fromRGB(255,110,110)
closeBtn.Parent = panel

-- Switch logic (on: trắng + glow RGB; off: xám)
local statsEnabled = true
local switchRGBConn
local function setSwitchState(on)
    statsEnabled = on
    if switchRGBConn then switchRGBConn:Disconnect(); switchRGBConn = nil end
    if on then
        TweenService:Create(switchKnob, TweenInfo.new(0.2), {
            Position = UDim2.new(1, -17, 0.5, -7.5)
        }):Play()
        switchRGBConn = startRGB(function(t)
            local c = rgbColor(t, 0.7)
            switchBg.BackgroundColor3 = c
            switchGlow.BackgroundColor3 = c
            switchGlow.BackgroundTransparency = 0.7 + math.abs(math.sin(t*2)) * 0.15
        end)
    else
        TweenService:Create(switchBg, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(60,60,70)}):Play()
        TweenService:Create(switchGlow, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
        TweenService:Create(switchKnob, TweenInfo.new(0.2), {
            Position = UDim2.new(0, 2, 0.5, -7.5)
        }):Play()
    end
end
switchBtn.MouseButton1Click:Connect(function() setSwitchState(not statsEnabled) end)
setSwitchState(true)

-- Pin
local pinned = false
pinBtn.MouseButton1Click:Connect(function()
    pinned = not pinned
    pinBtn.TextColor3 = pinned and Color3.fromRGB(255,255,255) or Color3.fromRGB(150,150,160)
end)

-- Drag
local dragging, dragStart, startPos
panel.InputBegan:Connect(function(i)
    if pinned then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = i.Position; startPos = panel.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and not pinned then
        local d = i.Position - dragStart
        panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

closeBtn.MouseButton1Click:Connect(function() statsGui:Destroy() end)

-- FPS count
local frames = 0
RunService.RenderStepped:Connect(function() frames = frames + 1 end)

task.spawn(function()
    while statsGui.Parent do
        task.wait(1)
        if statsEnabled then
            fpsV.Text = tostring(frames)
            if frames < 40 then fpsV.TextColor3 = Color3.fromRGB(255,110,110)
            elseif frames < 55 then fpsV.TextColor3 = Color3.fromRGB(255,210,110)
            else fpsV.TextColor3 = Color3.fromRGB(140,255,180) end
            frames = 0
            local p = 0
            pcall(function() p = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            pingV.Text = p .. "ms"
            if p <= 80 then pingV.TextColor3 = Color3.fromRGB(140,255,180)
            elseif p <= 150 then pingV.TextColor3 = Color3.fromRGB(255,210,110)
            else pingV.TextColor3 = Color3.fromRGB(255,110,110) end
        end
    end
end)

-- ============================================
-- APPLY
-- ============================================
task.spawn(setupLighting)
task.spawn(function()
    local n = applyFlags()
    if n > 0 then print("[Legacy v2.1] Applied " .. n .. " flags") end
end)
task.spawn(cleanupWorkspace)

print("Legacy Optimizer v2.1 MONO+RGB GLOW loaded")