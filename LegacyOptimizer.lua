-- ============================================
-- LEGACY OPTIMIZER v4.1
-- by @realz29001 on tiktok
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
local hasGetFFlag = pcall(function() return getfflag ~= nil end) and getfflag ~= nil

-- ============================================
-- FFLAGS (giữ nguyên toàn bộ từ pingpongpotato)
-- ============================================
local FFLAGS = {
    ["FFlagRenderEnableGlobalInstancingD3D11"]="False",["FFlagDebugGraphicsDisableDirect3D11"]="False",
    ["FFlagDebugGraphicsPreferD3D11"]="True",["FStringGetPlayerImageDefaultTimeout"]="0",
    ["FIntDebugTextureManagerSkipMips"]="2147483647",["FIntRenderTextureTotalBudgetCount"]="0",
    ["FFlagDebugSkyGray"]="true",["FIntCLI20390_2"]="0",["DFFlagDoNotSkipMipsBasedOnSystemMemoryPS"]="true",
    ["DFIntDebugLimitMinTextureResolutionWhenSkipMips"]="2147483647",["FFlagTM2SkipMipsForUnstreamable2"]="true",
    ["DFIntTextureCompositorActiveJobs"]="0",["FIntRenderShadowmapBias"]="0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL34"]="0",["DFIntCSGLevelOfDetailSwitchingDistanceL23"]="0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL12"]="0",["DFIntCSGLevelOfDetailSwitchingDistance"]="0",
    ["FIntTerrainArraySliceSize"]="0",["DFIntLCCageDeformLimit"]="-1",
    ["DFIntPerformanceControlTextureQualityBestUtility"]="-1",["FFlagRenderUseTextureManager224"]="false",
    ["DFIntDebugRestrictGCDistance"]="1",["FIntTaskSchedulerAsyncTasksMinimumThreadCount"]="2",
    ["FIntRenderMaxShadowAtlasUsageBeforeDownscale"]="80",["FIntRenderShadowMapDepthCacheMemLimit"]="192",
    ["FIntUITextureMaxRenderTextureSize"]="1024",["FIntTerrainOTAMaxTextureSize"]="1024",
    ["FIntOcclusionWorkerThreadCount"]="5",["FIntTaskSchedulerMaxNumOfJobs"]="86",
    ["FIntRenderLocalLightFadeInMs"]="0",["FIntDefaultMeshCacheSizeMB"]="256",
    ["FIntReportDeviceInfoRollout"]="0",["FIntTaskSchedulerThreadMin"]="1",
    ["FIntRobloxGuiBlurIntensity"]="0",["FIntDebugForceMSAASamples"]="0",
    ["FIntFRMMaxGrassDistance"]="0",["FIntFRMMinGrassDistance"]="0",
    ["FIntGrassMovementReducedMotionFactor"]="0",["FFlagRenderAllocateShadowMapResourcesOnDemand"]="True",
    ["FFlagSpecifyNetworkReplicatorScopeForItems"]="True",["FFlagHandleAltEnterFullscreenManually"]="False",
    ["FFlagGameBasicSettingsFramerateCap5"]="False",["FFlagSpecifyNetworkReplicatorScope"]="True",
    ["FFlagRenderGpuTextureCompressor"]="True",["FFlagBaseThreadPoolUseRuntime2"]="True",
    ["FFlagCacheTextBoundsInGuiText"]="True",["FFlagDebugForceGenerateHSR"]="True",
    ["FFlagRenderInitShadowmaps"]="True",["FFlagFastGPULightCulling3"]="True",
    ["DFIntAnimationLodFacsVisibilityDenominator"]="0",["FFlagDebugGraphicsDisableMetal"]="true",
    ["FIntSSAOMipLevels"]="0",["FIntSSAO"]="0",["FFlagUseDynamicSun"]="False",
    ["DFFlagSkipSomeProperties"]="true",["DFFlagSkipSomePropertiesSkip"]="true",
    ["FFlagRenderFixFog"]="True",["DFIntCanHideGuiGroupId"]="32380007",
    ["FIntFontSizePadding"]="2",["DFIntTextureQualityOverride"]="1",
    ["FIntRenderShadowIntensity"]="0",["DFFlagDebugRenderForceTechnologyVoxel"]="True",
    ["DFFlagTextureQualityOverrideEnabled"]="True",["DFIntTaskSchedulerTargetFps"]="1000000",
    ["FIntCameraFarZPlane"]="2000",["DFIntRenderClampRoughnessMax"]="225",
    ["FIntDebugFRMOptionalMSAALevelOverride"]="1",["FFlagEnableFPSAndFrameTime"]="True",
    ["FFlagDebugForceFutureIsBrightPhase2"]="False",["FFlagCloudsReflectOnWater"]="False",
    ["FFlagGlobalWindActivated"]="False",["FIntBloomFrmCutoff"]="-1",
    ["FFlagRenderNoLowFrmBloom"]="False",["DFIntDebugAdditionalNumberOfMipsToSkipForNonAlbedoTextures"]="0",
    ["FFlagFixIGMBottomBarVisibility"]="True",["FIntUITextureMaxUpdateDepth"]="1",
    ["FFlagEnablePowerTraceModule"]="True",["FFlagIncludePowerSaverMode"]="True",
    ["DisablePostFx"]="True",["DFFlagDebugPauseVoxelizer"]="True",
    ["DFFlagPolicyServiceReportDetailIsNotSubjectToChinaPolicies"]="True",
    ["DFFlagPolicyServiceReportIsNotSubjectToChinaPolicies"]="True",
    ["DFFlagOptimizeNoCollisionPrimitiveInMidphaseCrash"]="True",
    ["DFFlagPerformanceControlEnableMemoryProbing3"]="True",
    ["DFFlagEnableCollectiblesJsonStringWriter1"]="True",
    ["DFFlagAddKtxTranscodedWidthHeight"]="True",["DFFlagTaskSchedulerAvoidSleep"]="True",
    ["DFFlagDebugSkipMeshVoxelizer"]="True",["DFFlagDebugForceAnisoOff"]="True",
    ["DFFlagSimOptimizeSetSize"]="True",["DFFlagReduceCPUWhenBG"]="True",
    ["DFFlagDebugPerfMode"]="True",["DFFlagVoiceChatPossibleDuplicateSubscriptionsTelemetry"]="False",
    ["DFFlagCLI_151369_CheckMatchmakingAttributesJsonLength"]="False",
    ["DFFlagSimSolverImprovedPartialSleepDefaultEnabled"]="False",
    ["DFFlagEmitSafetyTelemetryInCallbackEnable"]="False",
    ["DFFlagSimSolverUpdateImprovedSleepEnabled"]="False",
    ["DFFlagRccLoadSoundLengthTelemetryEnabled"]="False",
    ["DFFlagRenderShaderLoadReportInformation"]="False",
    ["DFFlagSimAdaptiveUseNewVelocityCriteria"]="False",
    ["DFFlagWindowsWebViewTelemetryEnabled"]="False",
    ["DFFlagJsonParserUsesDepthLimit"]="False",["DFFlagAlwaysSkipDiskCache"]="False",
    ["FFlagPerformanceControlEnablePortTextureManagerTrimMemory"]="True",
    ["FFlagEnableHarmonyOnFrameRateManager4"]="True",
    ["FFlagDebugApplyHSRForTransparentMesh"]="True",
    ["FFlagRealTimeAnimationEnableRefactor"]="True",
    ["FFlagAvoidUnnecessaryQuadtreeLock"]="True",
    ["FFlagDebugForceFSMCPULightCulling"]="True",
    ["FFlagSHUseNewComputeLevelUsesOBB"]="True",
    ["FFlagClearCachedChannelOnLaunch"]="True",
    ["FFlagDebugCheckRenderThreading"]="True",
    ["FFlagOptimizeCFrameUpdatesIC4"]="True",
    ["FFlagQuaternionPoseCorrection"]="True",
    ["FFlagVideoFixSoundVolumeRange"]="True",
    ["FFlagLuaMenuPerfImprovements"]="True",
    ["FFlagUserShowGuiHideToggles2"]="True",
    ["FFlagOptimizeCFrameUpdates4"]="True",["FFlagUserShowGuiHideToggles"]="True",
    ["FFlagHSRClusterImprovement"]="True",["FFlagSHUseNewComputeLevel"]="True",
    ["FFlagNewLightAttenuation"]="True",["FFlagPreloadMinimalFonts"]="True",
    ["FFlagRenderCBRefactor2"]="True",["FFlagDebugSSAOForce"]="True",
    ["FFlagDisablePostFx"]="True",["FFlagSlimService9"]="True",
    ["DFIntPolicyServiceReportDetailIsNotSubjectToChinaPoliciesHundredthsPercentage"]="10000",
    ["DFIntNetworkStreamingGCUrgentMaxMicroSecondLimitPartsModels"]="0",
    ["DFIntVoiceChatTaskStatsTelemetryThrottleHundrethsPercent"]="0",
    ["DFIntNetworkStreamingGCMaxMicroSecondLimitPartsModels"]="0",
    ["DFIntWindowsWebViewTelemetryThrottleHundredthsPercent"]="0",
    ["DFIntJoinInstanceTypeBreakdownJsonSizeLimit"]="104857600",
    ["DFIntGraphicsOptimizationModeMaxFrameTimeTargetMs"]="18",
    ["DFIntGraphicsOptimizationModeMinFrameTimeTargetMs"]="17",
    ["DFIntMacWebViewTelemetryThrottleHundredthsPercent"]="0",
    ["DFIntNetworkStreamingGCUrgentMaxMicroSecondLimit"]="0",
    ["DFIntSignalRHubConnectionHeartbeatTimerRateMs"]="1000",
    ["DFIntMatchmakingAttributesJsonLengthLimit"]="1000000",
    ["DFIntTrackCountryRegionAPIHundredthsPercent"]="10000",
    ["DFIntRbxStorageTelemetryIntervalMS"]="2147483647",
    ["DFIntNetworkStreamingGCMaxMicroSecondLimit"]="0",
    ["DFIntSignalRHubConnectionBaseRetryTimeMs"]="100",
    ["DFIntTelemetryProfilerHundredthsPercentage"]="0",
    ["DFIntSignalRCoreKeepAlivePingPeriodMs"]="250",
    ["DFIntPercentileTelemetryHundredPercent"]="0",
    ["DFIntSignalRCoreHandshakeTimeoutMs"]="3000",
    ["DFIntSignalRCoreRpcQueueSize"]="2147483647",
    ["DFIntVideoMaxNumberOfVideosPlaying"]="0",
    ["DFFlagMadeByPingInFFM"]="True",
    ["DFIntDebugFRMQualityLevelOverrideISTHEFFLAGTHATSETYOURQUALITYBARTO1"]="True",
    ["DFIntDebugFRMQualityLevelOverride"]="1",
    ["DFIntAnimationLodFacsDistanceMax"]="0",["DFIntAnimationLodFacsDistanceMin"]="0",
    ["DFIntJsonParserMaxDepth"]="2147483647",["DFIntSignalRCoreHubBaseRetryMs"]="10",
    ["DFIntNetworkStreamMinGrowSize"]="0",["DFIntSchemaNetworkStreamSize"]="0",
    ["DFIntApiRateLimit"]="2147483647",["DFIntCLI61964inKB"]="2147483647",
    ["DFIntNetworkStreamInitSize"]="0",["DFIntSignalRCoreTimerMs"]="50",
    ["DFIntMaxFrameBufferSize"]="4",["DFIntLuauGcStepSizeKb"]="7",
    ["DFIntLuauGcStepMul"]="100",["DFIntLuaGcMaxKb"]="185",
    ["DFIntLuaGcBoost"]="3",["FIntTaskSchedulerMaxTempArenaSizeBytes"]="2147483647",
    ["FIntFullscreenTitleBarTriggerDelayMillis"]="3600000",
    ["FIntStudioWebView2TelemetryHundredthsPercent"]="0",
    ["FIntCameraMaxZoomDistance"]="2147483647",["FIntRenderMeshOptimizeVertexBuffer"]="1",
    ["FIntTaskSchedulerAutoThreadLimit"]="3",["FIntLDLStasisCachePurgeRate"]="1200",
    ["FIntRenderLocalLightUpdatesMax"]="1",["FIntRenderLocalLightUpdatesMin"]="0",
    ["FIntMininumRequiredMemoryInGB"]="0",["FIntMininumRequiredMemoryInMB"]="0",
    ["FIntRenderGrassDetailStrands"]="0",["FIntLDLMaxBundleDimension"]="128",
    ["FIntLDLStasisCacheMaxAge"]="2400",["FIntLuauGcGoalCore"]="100",
    ["FIntLuauGcGoal"]="83",["FIntRenderLocalLightFadeInMs_enabled"]="99999",
    ["FIntStartupInfluxHundredthsPercentage"]="0",["FIntRenderGrassHeightScaler"]="0",
    ["DFIntCullFactorPixelThresholdShadowMapLowQuality"]="2147483647",
    ["FFlagUISUseLastFrameTimeInUpdateInputSignal"]="True",
    ["FFlagEnableRuntimeThreadVisQueries4"]="True",
    ["FFlagVignetteEffectEnabled4"]="False",["FFlagShoeSkipRenderMesh"]="False",
    ["FFlagEnableVisBugChecks28"]="True",["FStringDebugLuaLogPattern"]="ExpChat/mountClientApp",
    ["FFlagRemoveRedundantFontPreloading"]="True",
    ["DFIntEnableVisBugChecksHundredthPercent"]="1000",
    ["FFlagLuauCodegen"]="True",["FFlagCSGDecalOptimizeVB"]="True",
    ["DFIntRuntimeConcurrency"]="4",["FFlagOcclusionCullingBetaFeature"]="True",
    ["FIntEnableCullableScene2HundredthPercent3"]="100",
    ["FFlagRenderLegacyShadowsQualityRefactor"]="True",
    ["DFIntPerformanceControlFrameTimeMax"]="1",["DFFlagOrder66"]="True",
    ["FFlagRenderDynamicResolutionScale8"]="true",["FIntActivatedCountTimerMSMouse"]="0",
    ["DFIntMaximumFreefallMoveTimeInTenths"]="1000",
    ["FIntMeshContentProviderForceCacheSize"]="268435456",
    ["FIntEmotesAnimationsPerPlayerCacheSize"]="16777216",
    ["FIntLmsClientRollout2"]="0",["DFIntUserIdPlayerNameCacheSize"]="33554432",
    ["DFFlagDebugOverrideDPIScale"]="True",["FFlagReconnectDisabled"]="True",
    ["FFlagGraphicsFixMsaaInGuiScene"]="True",["FIntCSGVoxelizerFadeRadius"]="0",
    ["DFFlagRakNetUseSlidingWindow4"]="True",["FLogNetwork"]="7",
    ["DFFlagDisableDPIScale"]="True",["FFlagDebugLightGridShowChunks"]="False",
    ["DFIntDebugSimPrimalStiffness"]="0",["FFlagAnimationClipMemCacheEnabled"]="True",
    ["DFFlagDualWriteRakNetBandwidthParquetPoint"]="True",
    ["FFlagHighlightOutlinesOnMobile"]="False",
    ["FFlagEngineAPICloudProcessingUseNotificationClient"]="False",
    ["DFFlagOptimizeIsA"]="True",["FFlagVideoTextureSupportHardwareRender2"]="True",
    ["FFlagEnablePreferredTextSizeStyleFixesInPlayerList"]="True",
    ["FFlagUseNotificationServiceIsConnected"]="False",
    ["FIntOcclusionCullingBetaFeatureRolloutPercent"]="100",
    ["FFlagUserHideCharacterParticlesInFirstPerson"]="True",
    ["DFFlagOpenCloudV1CreateUserNotificationAsync"]="False",
    ["FFlagDebugEnableVRFTUXExperienceInStudio"]="True",
    ["FFlagPreOptimizeNoCollisionPrimitive"]="True",
    ["FFlagBetaBadgeLearnMoreLinkFormview"]="False",
    ["FIntFriendRequestNotificationThrottle"]="0",
    ["FFlagSelfViewAvoidErrorOnWrongFaceControlsParenting"]="False",
    ["FFlagShaderLightingRefactor"]="True",
    ["FFlagDebugDeterministicParticles"]="False",
    ["FFlagEnablePreferredTextSizeStyleFixesGameTile"]="True",
    ["FFlagEnablePreferredTextSizeStyleFixesAddFriends"]="True",
    ["FIntVRTouchControllerTransparency"]="0",["DFIntMicroProfilerDpiScaleOverride"]="100",
    ["FIntEnableVisBugChecksHundredthPercent27"]="100",
    ["FFlagLuaAppGamesPagePreloadingDisabled"]="False",
    ["FIntRomarkStartWithGraphicQualityLevel"]="1",
    ["FFlagFixOutdatedTimeScaleParticles"]="False",["FFlagGuiHidingApiSupport2"]="True",
    ["FFlagEnablePreferredTextSizeConnection"]="True",
    ["FIntStudioExternalNotificationImplMessageWriteTimeOut"]="0",
    ["FFlagSelfViewFixes"]="False",["FFlagEnableBetterHapticsResultHandling"]="True",
    ["FFlagEnableChildrenLockFromLua"]="False",["FFlagSelfieViewEnabled"]="True",
    ["FFlagEnableChildrenLockFromLua2"]="False",
    ["FFlagFixSettingsHubVRBackgroundError"]="True",
    ["FIntVertexSmoothingGroupTolerance"]="1",
    ["FIntCAP1544DataSharingUserRolloutPercentage"]="0",
    ["FFlagAXPortraitSplitAdaptiveScrollingFix2"]="True",
    ["FIntFixForBulkPresenceNotifications"]="0",["DFFlagUseVisBugChecks"]="True",
    ["FFlagEnablePreferredTextSizeStyleFixesInAvatarExp"]="True",
    ["FFlagFixCountOfUnreadNotificationError"]="False",
    ["DFFlagSimSolverOptimizeGeometricStiffness4"]="True",
    ["FIntRefreshRateLowerBound"]="120",["FFlagDontRerenderForBadTexture"]="True",
    ["DFIntHACDPointSampleDistApartTenths"]="2147483647",
    ["DFStringAltTelegrafAddress"]="127.0.0.1",
    ["FFlagRenderShadowSkipHugeCulling"]="True",
    ["FFlagAXAdaptiveScrollingAvatarEditor2"]="True",
    ["FFlagCoreGuiSelfViewVisibilityFixed"]="False",
    ["FFlagUserFixLoadAnimationError"]="True",
    ["FFlagSelfViewHumanoidNilCheck"]="False",
    ["FFlagEnablePreferredTextSizeScalePerLayerCollector"]="True",
    ["FFlagSelfViewMoreNilChecks"]="False",["FFlagSelfViewRemoveVPFWhenClosed"]="False",
    ["FFlagSelfViewUpdatedCamFraming"]="False",
    ["FFlagWindowsReportAbuseNotification"]="False",
    ["FFlagAXAdaptiveScrollingImprovementIXPEnabled"]="True",
    ["FFlagSelfViewLookUpHumanoidByType"]="False",
    ["FFlagNewOptimizeNoCollisionPrimitiveInMidphase637"]="True",
    ["DFIntDefaultTimeoutTimeMs"]="10000",["FFlagVRMouseMoveOptimization"]="True",
    ["DFFlagNotificationServiceIsConnectedProperty"]="False",
    ["FFlagGraphicsGLEnableSuperHQShadersExclusion"]="False",
    ["DFFlagJointIrregularityOptimization"]="True",
    ["FFlagInExperienceUpsellSelfViewFix"]="False",
    ["DFIntCullFactorPixelThresholdShadowMapHighQuality"]="2147483647",
    ["FFlagFixReducedMotionStuckIGM2"]="True",
    ["FIntTextureCompositorLowResFactor"]="4",
    ["FFlagDebugSelfViewPerfBenchmark"]="False",
    ["DFFlagUnifyLegacyJointGeometry"]="True",
    ["FFlagAXAdaptiveScrollingItemResetFix2"]="True",
    ["FIntDirectionalAttenuationMaxPoints"]="1",
    ["FIntCAP1209DataSharingTOSVersion"]="0",["FFlagEnableVisBugChecks27"]="True",
    ["DFFlagEnableExperienceNotificationOptInPrompt"]="False",
    ["FFlagAXSearchLandingPageIXPEnabled4"]="False",
    ["FFlagFixChunkLightingUpdate2"]="True",["FFlagLoginPageOptimizedPngs"]="True",
    ["FFlagViewCollisionFadeToBlackInVR"]="False",
    ["FFlagGraphicsGLEnableHQShadersExclusion"]="False",
    ["FFlagPreferredTextSizeSettingBetaFeature"]="True",
    ["DFFlagTeleportPreloadingMetrics5"]="True",
    ["FFlagLuaAppEnableToastNotificationsCoreScripts4"]="False",
    ["FFlagEnableCullableScene2OptimizeStep"]="True",
    ["FFlagFixSelfViewPopin"]="False",
    ["DFFlagVoiceChatTurnOnMuteUnmuteNotificationHack"]="False",
    ["FFlagMockOpenSelfViewForCameraUser"]="False",
    ["FFlagFRMRefactor"]="False",["FFlagDebugCodegenOptSize"]="True",
    ["FFlagEnableRemoveIsFromToastNotification"]="False",
    ["FFlagEnableIOSWebViewCookieSyncFix"]="False",["FFlagEnableChromeFTUX"]="True",
    ["FFlagSimEnableDCD16"]="True",["FStringVoiceBetaBadgeLearnMoreLink"]="null",
    ["FIntSelfViewTooltipLifetime"]="0",
    ["FFlagNotificationsNoLongerRequireControllerState"]="False",
    ["FFlagVisBugChecksThreadYield"]="True",
    ["FFlagEnablePreferredTextSizeStyleFixesInAppShell3"]="True",
    ["FIntRuntimeMaxNumOfThreads"]="2400",["FFlagGraphicsTextureCopy"]="True",
    ["FFlagEnablePreferredTextSizeStyleFixesInPurchasePrompt"]="True",
    ["DFFlagSimDcdRecompUseClosedVoxel4"]="True",
    ["FFlagDisableChromeV3StaticSelfView"]="False",
    ["FFlagSettingsHubIndependentBackgroundVisibility"]="True",
    ["FFlagVRFixCursorJitterLua"]="True",
    ["FIntAXAdaptiveScrollingJustSelectedMillis"]="2000",
    ["FFlagEnablePreferredTextSizeScale"]="True",
    ["FFlagEnablePreferredTextSizeStyleFixesInReportMenu"]="True",
    ["FFlagRenderDebugCheckThreading2"]="True",
    ["FIntPreferredTextSizeSettingBetaFeatureRolloutPercent"]="100",
    ["FFlagNotificationButtonTypeVariantMappingEmphasis"]="False",
    ["DFStringTelegrafAddress"]="127.0.0.1",
    ["FFlagFixExitDialogBlockVRView"]="True",
    ["DFFlagSimRefactorCollisionGeometry2"]="True",
    ["FFlagEnablePreferredTextSizeStyleFixesInExperienceMenu"]="True",
    ["FFlagDebugStudioForceSystemDeprecationNotification"]="False",
    ["DFFlagSimSkipVoxelCDECMerge"]="True",
    ["FFlagEnablePreferredTextSizeStyleFixesInAppShell4"]="True",
    ["FFlagDebugEnableDirectAudioOcclusion2"]="True",
    ["FFlagRenderOptimizeDecalTransparencyInvalidation"]="True",
    ["DFFlagEnableMeshPreloading2"]="True",
    ["FFlagSelfViewCameraDefaultButtonInViewPort"]="False",
    ["FFlagEnableVRFTUXExperienceV2"]="True",["FFlagSelfViewTweaksPass"]="False",
    ["DFStringWebviewUrlAllowlist"]="",["FFlagDisableFeedbackSoothsayerCheck"]="False",
    ["FFlagRenderLightGridEfficientTextureAtlasUpdate"]="True",
    ["FIntTargetRefreshRate"]="144",["FFlagFixIGMTabTransitions"]="True",
    ["FFlagPreferredTextSizeStyleFixEventDescriptionExperienceTile"]="True",
    ["FFlagToastNotificationsReceivedAndDismissedSignals"]="False",
    ["FFlagAXFixAdaptiveScrollingSnapAndroid"]="True",
    ["FFlagFixParticleAttachmentCulling"]="False",["FIntUnifiedLightingBlendZone"]="1",
    ["FFlagSelfViewGetRidOfFalselyRenderedFaceDecal"]="False",
    ["FFlagSortKeyOptimization"]="True",
    ["FFlagTaskSchedulerLimitTargetFpsTo2402"]="False",
    ["FFlagLuaAppGenreUnderConstruction"]="False",
    ["FFlagAXAdaptiveScrollingSnapItemEditor"]="True",
    ["DFFlagOptimizePartsInPart"]="True",
    ["FFlagAdaptiveScrollingFrameOnServer"]="True",
    ["FFlagEnablePreferredTextSizeStyleFixesInCaptureMenu"]="True",
    ["FStringInExperienceNotificationsLayer"]="",
    ["FFlagFixParticleEmissionBias2"]="False",
    ["FStringGraphicsDisableUnalignedDxtGPUNameBlacklist"]="null",
    ["FFlagEnablePreferredTextSizeSettingInMenus2"]="True",
    ["FFlagRenderTestEnableDistanceCulling"]="True",
    ["DFFlagOptimizeClusterCacheAlloc"]="True",
    ["DFFlagOptimizeInstanceQueries"]="True",
    ["FFlagEnablePreferredTextSizeGuiService"]="True",
    ["FFlagRemovedRbxRenderingPreProcessor"]="False",
    ["FFlagRbxStorageUseMemCache"]="True",
    ["DFFlagEnableTexturePreloading"]="True",
    ["DFFlagEnableMeshPreloading"]="True",
    ["DFFlagEnableSoundPreloading"]="True",
    ["FFlagPreloadTextureItemsOption4"]="True",
    ["FFlagMigrateTextureManagerIsLocalAsset"]="True",
}

-- ============================================
-- FPS UNLOCK — cả F lẫn DF tương đương, phòng executor block D-flag
-- ============================================
local FPS_FLAGS = {
    -- FrameRateManager
    ["FFlagFRMRefactor"] = "False",
    ["FFlagEnableHarmonyOnFrameRateManager4"] = "False",
    ["FIntRenderFRMTargetFps"] = "9999",
    ["FIntRenderFRMTargetFPS"] = "9999",
    ["FIntFRMMinimumFps"] = "9999",
    ["FIntFRMMaximumFps"] = "9999",
    ["DFIntRenderFRMTargetFPS"] = "9999",

    -- Game basic settings
    ["FFlagGameBasicSettingsFramerateCap5"] = "False",
    ["FFlagGameBasicSettingsFramerateCap6"] = "False",
    ["FFlagGameBasicSettingsFramerateCap7"] = "False",
    ["FFlagGameBasicSettingsFramerateCap8"] = "False",
    ["FFlagGameBasicSettingsFramerateCap9"] = "False",
    ["FIntGameBasicSettingsFramerateCap"] = "0",

    -- Direct cap
    ["FIntFramerateCap"] = "0",
    ["DFIntFrameRateCap"] = "0",
    ["FIntRenderFramerateCap"] = "0",
    ["FFlagUseFramerateCap"] = "False",
    ["FFlagUseFrameRateCap"] = "False",
    ["FFlagFrameRateCapEnabled"] = "False",
    ["FFlagEnableFrameRateCap"] = "False",
    ["FFlagDisableFrameRateCap"] = "True",

    -- GUI
    ["FIntRobloxGuiFpsCap"] = "9999",

    -- Scheduler
    ["FFlagTaskSchedulerLimitTargetFpsTo2402"] = "False",
    ["DFFlagTaskSchedulerAvoidSleep"] = "True",
    ["DFIntTaskSchedulerTargetFps"] = "999999",
    ["FIntTaskSchedulerTargetFps"] = "999999",

    -- Refresh rate
    ["FIntTargetRefreshRate"] = "240",
    ["FIntRefreshRateLowerBound"] = "240",
    ["FIntRefreshRateUpperBound"] = "240",

    -- Max
    ["FIntMaxFramerate"] = "9999",
    ["DFIntMaxFramerate"] = "9999",
}

local function applyFPSFlags()
    if not hasSetFFlag then return 0 end
    local n = 0
    for k, v in pairs(FPS_FLAGS) do
        local ok = pcall(function() setfflag(k, tostring(v)) end)
        if ok then n = n + 1 end
    end
    return n
end

local function applyAllFlags()
    if not hasSetFFlag then return 0 end
    local n = 0
    for k, v in pairs(FFLAGS) do
        pcall(function() setfflag(k, tostring(v)); n = n + 1 end)
    end
    n = n + applyFPSFlags()
    return n
end

-- Fallback UserGameSettings
local function forceUserSettings()
    pcall(function()
        local ugs = UserSettings():GetService("UserGameSettings")
        pcall(function() ugs.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevelMax end)
        pcall(function() ugs.GraphicsQualityLevel = 10 end)
    end)
    pcall(function()
        local s = settings()
        if s and s.Rendering then
            pcall(function() s.Rendering.QualityLevel = Enum.QualityLevel.Level10 end)
            pcall(function() s.Rendering.FramerateCap = 9999 end)
        end
    end)
end

-- Verify D-flag có set được không
local function verifyFPS()
    if not hasGetFFlag then return "no getfflag" end
    local cur
    pcall(function() cur = getfflag("DFIntTaskSchedulerTargetFps") end)
    return tostring(cur)
end

-- ============================================
-- LIGHTING (giữ, an toàn)
-- ============================================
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
        -- GIỮ shadow=true, không tắt GlobalShadows để map giữ chiều sâu
        -- Chỉ giảm intensity, không phá ánh sáng hoàn toàn
        Lighting.Brightness=2
        Lighting.ClockTime=14
        Lighting.Ambient=Color3.fromRGB(140,140,140)
        Lighting.OutdoorAmbient=Color3.fromRGB(140,140,140)
        Lighting.EnvironmentDiffuseScale=0.2
        Lighting.EnvironmentSpecularScale=0.2
        Lighting.ExposureCompensation=0
        Lighting.ShadowSoftness=0.5
    end)
    pcall(function()
        if Terrain then
            Terrain.WaterWaveSize=0;Terrain.WaterWaveSpeed=0
            Terrain.WaterReflectance=0;Terrain.WaterTransparency=0
            Terrain.Decoration=false
        end
    end)
end

-- ============================================
-- CHARACTER / OBJECT CLEANUP — CHỈ XÓA HIỆU ỨNG, GIỮ TEXTURE/MATERIAL
-- ============================================
local charModels = {}
local function watchChar(plr)
    local function reg(c)
        charModels[c] = true
        for _,d in ipairs(c:GetDescendants()) do charModels[d] = true end
        task.spawn(function()
            for i = 1, 3 do
                applyFPSFlags()
                task.wait(0.5)
            end
        end)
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
    Shirt=true,Pants=true,ShirtGraphic=true,BodyColors=true,CharacterMesh=true,
    -- Decal, Texture, MaterialVariant: KHÔNG protect, nhưng cũng KHÔNG xóa
}

-- CHỈ xóa hiệu ứng nặng — KHÔNG đụng tới texture/material/decal/castshadow
local KILL = {
    ParticleEmitter=true, Trail=true, Smoke=true, Fire=true, Sparkles=true, Beam=true,
    PointLight=true, SpotLight=true, SurfaceLight=true,
    DepthOfFieldEffect=true, BloomEffect=true, BlurEffect=true,
    ColorCorrectionEffect=true, SunRaysEffect=true,
    Atmosphere=true, Clouds=true,
}

local function handleObject(v)
    if PROTECTED[v.ClassName] or isInChar(v) then return end
    if KILL[v.ClassName] then
        pcall(function() v:Destroy() end)
        return
    end
    -- CHỈ giảm RenderFidelity cho MeshPart — an toàn, không làm mất hình
    if v:IsA("MeshPart") then
        pcall(function()
            v.RenderFidelity = Enum.RenderFidelity.Performance
        end)
    elseif v:IsA("Model") then
        pcall(function()
            v.LevelOfDetail = Enum.ModelLevelOfDetail.StreamingMesh
        end)
    end
    -- KHÔNG đổi Material, KHÔNG tắt CastShadow, KHÔNG xóa Decal/Texture
end

local descAddedConn
local function startDescAdded()
    if descAddedConn then return end
    descAddedConn = Workspace.DescendantAdded:Connect(function(v)
        task.defer(function() pcall(handleObject, v) end)
    end)
end

local function cleanupWorkspace()
    local list = Workspace:GetDescendants()
    local BATCH = 3000
    for i = 1, #list, BATCH do
        local b = {}
        for j = i, math.min(i + BATCH - 1, #list) do b[#b+1] = list[j] end
        task.spawn(function()
            for _,v in ipairs(b) do pcall(handleObject, v) end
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

-- ============================================
-- OPTIMIZE STATE
-- ============================================
local optimizeActive = false

local function runOptimize()
    if optimizeActive then return end
    optimizeActive = true

    task.spawn(setupLighting)

    task.spawn(function()
        local n = applyAllFlags()
        forceUserSettings()
        print("[Legacy v4.1] Applied " .. n .. " flags")
        print("[Legacy v4.1] getfflag check: DFIntTaskSchedulerTargetFps = " .. verifyFPS())
        print("[Legacy v4.1] If value != 999999, executor blocks D-flags. Change executor or turn off Vsync.")
    end)

    task.spawn(function()
        for i = 1, 6 do
            if not optimizeActive then break end
            applyFPSFlags()
            task.wait(0.5)
        end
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
-- HELPERS
-- ============================================
local function makeCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = parent
    return c
end

-- Nút nhỏ với glyph rõ ràng — dùng TextLabel + TextButton transparent
local function makeIconButton(parent, text, sizePx, posUDim2, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, sizePx, 0, sizePx)
    btn.Position = posUDim2
    btn.BackgroundTransparency = 1
    btn.Text = ""   -- TextButton rỗng để không bị rectangle
    btn.AutoButtonColor = false
    btn.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.Font = Enum.Font.Gotham  -- KHÔNG Bold để glyph render đúng
    lbl.TextSize = math.floor(sizePx * 0.7)
    lbl.TextColor3 = color or Color3.fromRGB(255,255,255)
    lbl.TextXAlignment = Enum.TextXAlignment.Center
    lbl.TextYAlignment = Enum.TextYAlignment.Center
    lbl.Parent = btn
    return btn, lbl
end

-- ============================================
-- COUNTER UI
-- ============================================
local statsGui = Instance.new("ScreenGui")
statsGui.Name = "LegacyStatsV41"
statsGui.ResetOnSpawn = false
statsGui.IgnoreGuiInset = true
statsGui.DisplayOrder = 2147483647
statsGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() statsGui.Parent = uiParent end)

local root = Instance.new("Frame")
root.Size = UDim2.new(0, 190, 0, 68)
root.Position = UDim2.new(1, -210, 0, 16)
root.BackgroundColor3 = Color3.fromRGB(0,0,0)
root.BackgroundTransparency = 0.08
root.BorderSizePixel = 0
root.Active = true
root.Parent = statsGui
makeCorner(root, 12)

local stroke = Instance.new("UIStroke")
stroke.Thickness = 1
stroke.Color = Color3.fromRGB(255,255,255)
stroke.Transparency = 0.65
stroke.Parent = root

local glowFrame = Instance.new("Frame")
glowFrame.Size = UDim2.new(1, 4, 1, 4)
glowFrame.Position = UDim2.new(0, -2, 0, -2)
glowFrame.BackgroundColor3 = Color3.fromRGB(255,255,255)
glowFrame.BackgroundTransparency = 0.94
glowFrame.BorderSizePixel = 0
glowFrame.ZIndex = -1
glowFrame.Parent = root
makeCorner(glowFrame, 14)

RunService.RenderStepped:Connect(function()
    local p = (math.sin(tick() * 1.5) + 1) / 2
    stroke.Transparency = 0.65 + p * 0.1
    glowFrame.BackgroundTransparency = 0.92 + p * 0.04
end)

local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, 0, 0, 1)
headerLine.Position = UDim2.new(0, 0, 0, 20)
headerLine.BackgroundColor3 = Color3.fromRGB(255,255,255)
headerLine.BackgroundTransparency = 0.8
headerLine.BorderSizePixel = 0
headerLine.Parent = root

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 100, 0, 16)
title.Position = UDim2.new(0, 10, 0, 3)
title.BackgroundTransparency = 1
title.Text = "STATS"
title.Font = Enum.Font.GothamBold
title.TextSize = 10
title.TextColor3 = Color3.fromRGB(255,255,255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = root

-- Switch
local switchBg = Instance.new("Frame")
switchBg.Size = UDim2.new(0, 26, 0, 13)
switchBg.Position = UDim2.new(1, -68, 0, 3.5)
switchBg.BackgroundColor3 = Color3.fromRGB(45,45,45)
switchBg.BorderSizePixel = 0
switchBg.Parent = root
makeCorner(switchBg, 999)

local switchKnob = Instance.new("Frame")
switchKnob.Size = UDim2.new(0, 9, 0, 9)
switchKnob.Position = UDim2.new(0, 2, 0.5, -4.5)
switchKnob.BackgroundColor3 = Color3.fromRGB(180,180,180)
switchKnob.BorderSizePixel = 0
switchKnob.Parent = switchBg
makeCorner(switchKnob, 999)

local switchBtn = Instance.new("TextButton")
switchBtn.Size = UDim2.new(1,0,1,0)
switchBtn.BackgroundTransparency = 1
switchBtn.Text = ""
switchBtn.Parent = switchBg

-- Pin / Close: dùng TextLabel thay TextButton text
local pinBtn, pinLbl = makeIconButton(
    root, "⊙", 16, UDim2.new(1, -44, 0, 3),
    Color3.fromRGB(110,110,110)
)
local closeBtn, closeLbl = makeIconButton(
    root, "×", 16, UDim2.new(1, -24, 0, 3),
    Color3.fromRGB(255,255,255)
)

-- FPS Row
local fpsRow = Instance.new("Frame")
fpsRow.Size = UDim2.new(1, -20, 0, 20)
fpsRow.Position = UDim2.new(0, 10, 0, 25)
fpsRow.BackgroundTransparency = 1
fpsRow.Parent = root

local fpsIcon = Instance.new("TextLabel")
fpsIcon.Size = UDim2.new(0, 12, 1, 0)
fpsIcon.BackgroundTransparency = 1
fpsIcon.Text = "⚡"
fpsIcon.Font = Enum.Font.Gotham
fpsIcon.TextSize = 10
fpsIcon.TextColor3 = Color3.fromRGB(255,255,255)
fpsIcon.TextXAlignment = Enum.TextXAlignment.Left
fpsIcon.Parent = fpsRow

local fpsLabel = Instance.new("TextLabel")
fpsLabel.Size = UDim2.new(0, 28, 1, 0)
fpsLabel.Position = UDim2.new(0, 16, 0, 0)
fpsLabel.BackgroundTransparency = 1
fpsLabel.Text = "FPS"
fpsLabel.Font = Enum.Font.Gotham
fpsLabel.TextSize = 9
fpsLabel.TextColor3 = Color3.fromRGB(130,130,130)
fpsLabel.TextXAlignment = Enum.TextXAlignment.Left
fpsLabel.Parent = fpsRow

local fpsV = Instance.new("TextLabel")
fpsV.Size = UDim2.new(0, 80, 1, 0)
fpsV.Position = UDim2.new(1, -80, 0, 0)
fpsV.BackgroundTransparency = 1
fpsV.Text = "--"
fpsV.Font = Enum.Font.GothamBold
fpsV.TextSize = 12
fpsV.TextColor3 = Color3.fromRGB(255,255,255)
fpsV.TextXAlignment = Enum.TextXAlignment.Right
fpsV.Parent = fpsRow

-- PING Row
local pingRow = Instance.new("Frame")
pingRow.Size = UDim2.new(1, -20, 0, 20)
pingRow.Position = UDim2.new(0, 10, 0, 44)
pingRow.BackgroundTransparency = 1
pingRow.Parent = root

local pingIcon = Instance.new("TextLabel")
pingIcon.Size = UDim2.new(0, 12, 1, 0)
pingIcon.BackgroundTransparency = 1
pingIcon.Text = "📶"
pingIcon.Font = Enum.Font.Gotham
pingIcon.TextSize = 9
pingIcon.TextColor3 = Color3.fromRGB(255,255,255)
pingIcon.TextXAlignment = Enum.TextXAlignment.Left
pingIcon.Parent = pingRow

local pingLabel = Instance.new("TextLabel")
pingLabel.Size = UDim2.new(0, 28, 1, 0)
pingLabel.Position = UDim2.new(0, 16, 0, 0)
pingLabel.BackgroundTransparency = 1
pingLabel.Text = "PING"
pingLabel.Font = Enum.Font.Gotham
pingLabel.TextSize = 9
pingLabel.TextColor3 = Color3.fromRGB(130,130,130)
pingLabel.TextXAlignment = Enum.TextXAlignment.Left
pingLabel.Parent = pingRow

local pingV = Instance.new("TextLabel")
pingV.Size = UDim2.new(0, 80, 1, 0)
pingV.Position = UDim2.new(1, -80, 0, 0)
pingV.BackgroundTransparency = 1
pingV.Text = "--"
pingV.Font = Enum.Font.GothamBold
pingV.TextSize = 12
pingV.TextColor3 = Color3.fromRGB(255,255,255)
pingV.TextXAlignment = Enum.TextXAlignment.Right
pingV.Parent = pingRow

-- Switch logic
local switchOn = false
local function setSwitch(on)
    switchOn = on
    if on then
        TweenService:Create(switchBg, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(255,255,255)}):Play()
        TweenService:Create(switchKnob, TweenInfo.new(0.2), {
            Position = UDim2.new(1, -11, 0.5, -4.5),
            BackgroundColor3 = Color3.fromRGB(0,0,0)
        }):Play()
        runOptimize()
    else
        TweenService:Create(switchBg, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(45,45,45)}):Play()
        TweenService:Create(switchKnob, TweenInfo.new(0.2), {
            Position = UDim2.new(0, 2, 0.5, -4.5),
            BackgroundColor3 = Color3.fromRGB(180,180,180)
        }):Play()
        stopOptimize()
    end
end
switchBtn.MouseButton1Click:Connect(function() setSwitch(not switchOn) end)

-- Pin / drag
local pinned = false
pinBtn.MouseButton1Click:Connect(function()
    pinned = not pinned
    pinLbl.TextColor3 = pinned and Color3.fromRGB(255,255,255) or Color3.fromRGB(110,110,110)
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

-- ============================================
-- LOADER (có credit @realz29001)
-- ============================================
local sg = Instance.new("ScreenGui")
sg.Name = "LegacyLoaderV41"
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
card.Size = UDim2.new(0, 280, 0, 100)   -- cao hơn để chứa credit
card.Position = UDim2.new(0.5, -140, 0.5, -50)
card.BackgroundColor3 = Color3.fromRGB(0,0,0)
card.BackgroundTransparency = 0.08
card.BorderSizePixel = 0
card.Parent = sg
makeCorner(card, 12)

local cardScale = Instance.new("UIScale")
cardScale.Scale = 0.9
cardScale.Parent = card
TweenService:Create(cardScale, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Scale = 1}):Play()

local cStroke = Instance.new("UIStroke")
cStroke.Thickness = 1
cStroke.Color = Color3.fromRGB(255,255,255)
cStroke.Transparency = 0.55
cStroke.Parent = card

local cGlow = Instance.new("Frame")
cGlow.Size = UDim2.new(1, 4, 1, 4)
cGlow.Position = UDim2.new(0, -2, 0, -2)
cGlow.BackgroundColor3 = Color3.fromRGB(255,255,255)
cGlow.BackgroundTransparency = 0.94
cGlow.BorderSizePixel = 0
cGlow.ZIndex = -1
cGlow.Parent = card
makeCorner(cGlow, 14)

RunService.RenderStepped:Connect(function()
    local p = (math.sin(tick() * 1.6) + 1) / 2
    cStroke.Transparency = 0.55 + p * 0.12
    cGlow.BackgroundTransparency = 0.92 + p * 0.04
end)

local cTitle = Instance.new("TextLabel")
cTitle.Size = UDim2.new(1, -28, 0, 18)
cTitle.Position = UDim2.new(0, 14, 0, 14)
cTitle.BackgroundTransparency = 1
cTitle.Text = "LEGACY OPTIMIZER"
cTitle.Font = Enum.Font.GothamBold
cTitle.TextSize = 12
cTitle.TextColor3 = Color3.fromRGB(255,255,255)
cTitle.TextXAlignment = Enum.TextXAlignment.Left
cTitle.TextTransparency = 1
cTitle.Parent = card
TweenService:Create(cTitle, TweenInfo.new(0.4), {TextTransparency = 0}):Play()

-- Credit
local cCredit = Instance.new("TextLabel")
cCredit.Size = UDim2.new(1, -28, 0, 12)
cCredit.Position = UDim2.new(0, 14, 0, 32)
cCredit.BackgroundTransparency = 1
cCredit.Text = "by @realz29001 on tiktok"
cCredit.Font = Enum.Font.Gotham
cCredit.TextSize = 9
cCredit.TextColor3 = Color3.fromRGB(140,140,140)
cCredit.TextXAlignment = Enum.TextXAlignment.Left
cCredit.TextTransparency = 1
cCredit.Parent = card
TweenService:Create(cCredit, TweenInfo.new(0.4), {TextTransparency = 0}):Play()

-- Progress
local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(1, -28, 0, 3)
barBg.Position = UDim2.new(0, 14, 0, 56)
barBg.BackgroundColor3 = Color3.fromRGB(40,40,40)
barBg.BorderSizePixel = 0
barBg.ClipsDescendants = true
barBg.Parent = card
makeCorner(barBg, 999)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(255,255,255)
barFill.BorderSizePixel = 0
barFill.Parent = barBg
makeCorner(barFill, 999)

local shimmer = Instance.new("Frame")
shimmer.Size = UDim2.new(0, 24, 1, 0)
shimmer.Position = UDim2.new(-0.3, 0, 0, 0)
shimmer.BackgroundColor3 = Color3.fromRGB(255,255,255)
shimmer.BackgroundTransparency = 0.6
shimmer.BorderSizePixel = 0
shimmer.Parent = barFill
makeCorner(shimmer, 999)

task.spawn(function()
    local t = 0
    while shimmer.Parent do
        t = t + 0.033
        shimmer.Position = UDim2.new(-0.3 + (t % 1.5) / 1.5 * 1.3, 0, 0, 0)
        RunService.RenderStepped:Wait()
    end
end)

local cPercent = Instance.new("TextLabel")
cPercent.Size = UDim2.new(1, -28, 0, 12)
cPercent.Position = UDim2.new(0, 14, 0, 68)
cPercent.BackgroundTransparency = 1
cPercent.Text = "0%"
cPercent.Font = Enum.Font.Gotham
cPercent.TextSize = 9
cPercent.TextColor3 = Color3.fromRGB(150,150,150)
cPercent.TextXAlignment = Enum.TextXAlignment.Right
cPercent.TextTransparency = 1
cPercent.Parent = card
TweenService:Create(cPercent, TweenInfo.new(0.4), {TextTransparency = 0}):Play()

task.spawn(function()
    local start = tick()
    local duration = 2.4
    while true do
        local p = math.min((tick() - start) / duration, 1)
        barFill.Size = UDim2.new(p, 0, 1, 0)
        cPercent.Text = math.floor(p * 100) .. "%"
        if p >= 1 then break end
        task.wait(0.03)
    end
    task.wait(0.4)
    TweenService:Create(card, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
    TweenService:Create(cardScale, TweenInfo.new(0.4), {Scale = 0.9}):Play()
    TweenService:Create(backdrop, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
    TweenService:Create(cStroke, TweenInfo.new(0.4), {Transparency = 1}):Play()
    TweenService:Create(cGlow, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
    for _, c in ipairs(card:GetDescendants()) do
        if c:IsA("TextLabel") then
            TweenService:Create(c, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
        elseif c:IsA("Frame") and c ~= card and c ~= cGlow then
            pcall(function() TweenService:Create(c, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play() end)
        end
    end
    task.wait(0.5)
    sg:Destroy()
end)

print("Legacy Optimizer v4.1 loaded — by @realz29001 on tiktok")