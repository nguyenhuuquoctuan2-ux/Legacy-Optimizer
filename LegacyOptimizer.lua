-- ============================================
-- LEGACY OPTIMIZER v3.2 - FULL POTATO + FPS UNLOCK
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
-- FFLAGS — TOÀN BỘ TỪ pingpongpotato.json
-- (bỏ key rác DELETE..., IDKWHY..., JSON string khổng lồ)
-- ============================================
local FFLAGS = {
    -- ==== GRAPHICS / D3D ====
    ["FFlagRenderEnableGlobalInstancingD3D11"] = "False",
    ["FFlagDebugGraphicsDisableDirect3D11"] = "False",
    ["FFlagDebugGraphicsPreferD3D11"] = "True",
    ["FStringGetPlayerImageDefaultTimeout"] = "0",
    ["FIntDebugTextureManagerSkipMips"] = "2147483647",
    ["FIntRenderTextureTotalBudgetCount"] = "0",
    ["FFlagDebugSkyGray"] = "true",
    ["FIntCLI20390_2"] = "0",
    ["DFFlagDoNotSkipMipsBasedOnSystemMemoryPS"] = "true",
    ["DFIntDebugLimitMinTextureResolutionWhenSkipMips"] = "2147483647",
    ["FFLagTM2SkipMipsForUnstreamable2"] = "true",
    ["DFIntTextureCompositorActiveJobs"] = "0",
    ["FIntRenderShadowmapBias"] = "0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL34"] = "0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL23"] = "0",
    ["DFIntCSGLevelOfDetailSwitchingDistanceL12"] = "0",
    ["DFIntCSGLevelOfDetailSwitchingDistance"] = "0",
    ["FIntTerrainArraySliceSize"] = "0",
    ["DFIntLCCageDeformLimit"] = "-1",
    ["DFIntPerformanceControlTextureQualityBestUtility"] = "-1",
    ["FFlagRenderUseTextureManager224"] = "false",
    ["DFIntDebugRestrictGCDistance"] = "1",
    ["FIntTaskSchedulerAsyncTasksMinimumThreadCount"] = "2",
    ["FIntRenderMaxShadowAtlasUsageBeforeDownscale"] = "80",
    ["FIntRenderShadowMapDepthCacheMemLimit"] = "192",
    ["FIntUITextureMaxRenderTextureSize"] = "1024",
    ["FIntTerrainOTAMaxTextureSize"] = "1024",
    ["FIntOcclusionWorkerThreadCount"] = "5",
    ["FIntTaskSchedulerMaxNumOfJobs"] = "86",
    ["FIntRenderLocalLightFadeInMs"] = "0",
    ["FIntDefaultMeshCacheSizeMB"] = "256",
    ["FIntReportDeviceInfoRollout"] = "0",
    ["FIntTaskSchedulerThreadMin"] = "1",
    ["FIntRobloxGuiBlurIntensity"] = "0",
    ["FIntDebugForceMSAASamples"] = "0",
    ["FIntFRMMaxGrassDistance"] = "0",
    ["FIntFRMMinGrassDistance"] = "0",
    ["FIntGrassMovementReducedMotionFactor"] = "0",
    ["FFlagRenderAllocateShadowMapResourcesOnDemand"] = "True",
    ["FFlagSpecifyNetworkReplicatorScopeForItems"] = "True",
    ["FFlagHandleAltEnterFullscreenManually"] = "False",
    ["FFlagGameBasicSettingsFramerateCap5"] = "False",
    ["FFlagSpecifyNetworkReplicatorScope"] = "True",
    ["FFlagRenderGpuTextureCompressor"] = "True",
    ["FFlagBaseThreadPoolUseRuntime2"] = "True",
    ["FFlagCacheTextBoundsInGuiText"] = "True",
    ["FFlagDebugForceGenerateHSR"] = "True",
    ["FFlagRenderInitShadowmaps"] = "True",
    ["FFlagFastGPULightCulling3"] = "True",
    ["DFIntAnimationLodFacsVisibilityDenominator"] = "0",
    ["FFlagDebugGraphicsDisableMetal"] = "true",
    ["FIntSSAOMipLevels"] = "0",
    ["FIntSSAO"] = "0",
    ["FFlagUseDynamicSun"] = "False",
    ["DFFlagSkipSomeProperties"] = "true",
    ["DFFlagSkipSomePropertiesSkip"] = "true",
    ["FFlagRenderFixFog"] = "True",
    ["DFIntCanHideGuiGroupId"] = "32380007",
    ["FIntFontSizePadding"] = "2",
    ["DFIntTextureQualityOverride"] = "1",
    ["FIntRenderShadowIntensity"] = "0",
    ["DFFlagDebugRenderForceTechnologyVoxel"] = "True",
    ["DFFlagTextureQualityOverrideEnabled"] = "True",
    ["DFIntTaskSchedulerTargetFps"] = "1000000",
    ["FIntCameraFarZPlane"] = "2000",
    ["DFIntRenderClampRoughnessMax"] = "225",
    ["FIntDebugFRMOptionalMSAALevelOverride"] = "1",
    ["FFlagEnableFPSAndFrameTime"] = "True",
    ["FFlagDebugForceFutureIsBrightPhase2"] = "False",
    ["FFlagCloudsReflectOnWater"] = "False",
    ["FFlagGlobalWindActivated"] = "False",
    ["FIntBloomFrmCutoff"] = "-1",
    ["FFlagRenderNoLowFrmBloom"] = "False",
    ["DFIntDebugAdditionalNumberOfMipsToSkipForNonAlbedoTextures"] = "0",
    ["FFlagFixIGMBottomBarVisibility"] = "True",
    ["FIntUITextureMaxUpdateDepth"] = "1",
    ["FFlagEnablePowerTraceModule"] = "True",
    ["FFlagIncludePowerSaverMode"] = "True",
    ["IDKWHYBUTIncludePowerSaverModeSKIPMIPS"] = "False",
    ["DisablePostFx"] = "True",
    ["DFFlagDebugPauseVoxelizer"] = "True",
    ["DFFlagPolicyServiceReportDetailIsNotSubjectToChinaPolicies"] = "True",
    ["DFFlagPolicyServiceReportIsNotSubjectToChinaPolicies"] = "True",
    ["DFFlagOptimizeNoCollisionPrimitiveInMidphaseCrash"] = "True",
    ["DFFlagPerformanceControlEnableMemoryProbing3"] = "True",
    ["DFFlagEnableCollectiblesJsonStringWriter1"] = "True",
    ["DFFlagAddKtxTranscodedWidthHeight"] = "True",
    ["DFFlagTaskSchedulerAvoidSleep"] = "True",
    ["DFFlagDebugSkipMeshVoxelizer"] = "True",
    ["DFFlagDebugForceAnisoOff"] = "True",
    ["DFFlagSimOptimizeSetSize"] = "True",
    ["DFFlagReduceCPUWhenBG"] = "True",
    ["DFFlagDebugPerfMode"] = "True",
    ["DFFlagVoiceChatPossibleDuplicateSubscriptionsTelemetry"] = "False",
    ["DFFlagCLI_151369_CheckMatchmakingAttributesJsonLength"] = "False",
    ["DFFlagSimSolverImprovedPartialSleepDefaultEnabled"] = "False",
    ["DFFlagEmitSafetyTelemetryInCallbackEnable"] = "False",
    ["DFFlagSimSolverUpdateImprovedSleepEnabled"] = "False",
    ["DFFlagRccLoadSoundLengthTelemetryEnabled"] = "False",
    ["DFFlagRenderShaderLoadReportInformation"] = "False",
    ["DFFlagSimAdaptiveUseNewVelocityCriteria"] = "False",
    ["DFFlagWindowsWebViewTelemetryEnabled"] = "False",
    ["DFFlagJsonParserUsesDepthLimit"] = "False",
    ["DFFlagAlwaysSkipDiskCache"] = "False",
    ["FFlagPerformanceControlEnablePortTextureManagerTrimMemory"] = "True",
    ["FFlagEnableHarmonyOnFrameRateManager4"] = "True",
    ["FFlagDebugApplyHSRForTransparentMesh"] = "True",
    ["FFlagRealTimeAnimationEnableRefactor"] = "True",
    ["FFlagAvoidUnnecessaryQuadtreeLock"] = "True",
    ["FFlagDebugForceFSMCPULightCulling"] = "True",
    ["FFlagSHUseNewComputeLevelUsesOBB"] = "True",
    ["FFlagClearCachedChannelOnLaunch"] = "True",
    ["FFlagDebugCheckRenderThreading"] = "True",
    ["FFlagOptimizeCFrameUpdatesIC4"] = "True",
    ["FFlagQuaternionPoseCorrection"] = "True",
    ["FFlagVideoFixSoundVolumeRange"] = "True",
    ["FFlagLuaMenuPerfImprovements"] = "True",
    ["FFlagUserShowGuiHideToggles2"] = "True",
    ["FFlagOptimizeCFrameUpdates4"] = "True",
    ["FFlagUserShowGuiHideToggles"] = "True",
    ["FFlagHSRClusterImprovement"] = "True",
    ["FFlagSHUseNewComputeLevel"] = "True",
    ["FFlagNewLightAttenuation"] = "True",
    ["FFlagPreloadMinimalFonts"] = "True",
    ["FFlagRenderCBRefactor2"] = "True",
    ["FFlagDebugSSAOForce"] = "True",
    ["FFlagDisablePostFx"] = "True",
    ["FFlagSlimService9"] = "True",
    ["DFIntPolicyServiceReportDetailIsNotSubjectToChinaPoliciesHundredthsPercentage"] = "10000",
    ["DFIntNetworkStreamingGCUrgentMaxMicroSecondLimitPartsModels"] = "0",
    ["DFIntVoiceChatTaskStatsTelemetryThrottleHundrethsPercent"] = "0",
    ["DFIntNetworkStreamingGCMaxMicroSecondLimitPartsModels"] = "0",
    ["DFIntWindowsWebViewTelemetryThrottleHundredthsPercent"] = "0",
    ["DFIntJoinInstanceTypeBreakdownJsonSizeLimit"] = "104857600",
    ["DFIntGraphicsOptimizationModeMaxFrameTimeTargetMs"] = "18",
    ["DFIntGraphicsOptimizationModeMinFrameTimeTargetMs"] = "17",
    ["DFIntMacWebViewTelemetryThrottleHundredthsPercent"] = "0",
    ["DFIntNetworkStreamingGCUrgentMaxMicroSecondLimit"] = "0",
    ["DFIntSignalRHubConnectionHeartbeatTimerRateMs"] = "1000",
    ["DFIntMatchmakingAttributesJsonLengthLimit"] = "1000000",
    ["DFIntTrackCountryRegionAPIHundredthsPercent"] = "10000",
    ["DFIntRbxStorageTelemetryIntervalMS"] = "2147483647",
    ["DFIntNetworkStreamingGCMaxMicroSecondLimit"] = "0",
    ["DFIntSignalRHubConnectionBaseRetryTimeMs"] = "100",
    ["DFIntTelemetryProfilerHundredthsPercentage"] = "0",
    ["DFIntSignalRCoreKeepAlivePingPeriodMs"] = "250",
    ["DFIntPercentileTelemetryHundredPercent"] = "0",
    ["DFIntSignalRCoreHandshakeTimeoutMs"] = "3000",
    ["DFIntSignalRCoreRpcQueueSize"] = "2147483647",
    ["DFIntVideoMaxNumberOfVideosPlaying"] = "0",
    ["DFFlagMadeByPingInFFM"] = "True",
    ["DFIntDebugFRMQualityLevelOverrideISTHEFFLAGTHATSETYOURQUALITYBARTO1"] = "True",
    ["DFIntDebugFRMQualityLevelOverride"] = "1",
    ["DFIntAnimationLodFacsDistanceMax"] = "0",
    ["DFIntAnimationLodFacsDistanceMin"] = "0",
    ["DFIntJsonParserMaxDepth"] = "2147483647",
    ["DFIntSignalRCoreHubBaseRetryMs"] = "10",
    ["DFIntNetworkStreamMinGrowSize"] = "0",
    ["DFIntSchemaNetworkStreamSize"] = "0",
    ["DFIntApiRateLimit"] = "2147483647",
    ["DFIntCLI61964inKB"] = "2147483647",
    ["DFIntNetworkStreamInitSize"] = "0",
    ["DFIntSignalRCoreTimerMs"] = "50",
    ["DFIntMaxFrameBufferSize"] = "4",
    ["DFIntLuauGcStepSizeKb"] = "7",
    ["DFIntLuauGcStepMul"] = "100",
    ["DFIntLuaGcMaxKb"] = "185",
    ["DFIntLuaGcBoost"] = "3",
    ["FIntTaskSchedulerMaxTempArenaSizeBytes"] = "2147483647",
    ["FIntFullscreenTitleBarTriggerDelayMillis"] = "3600000",
    ["FIntStudioWebView2TelemetryHundredthsPercent"] = "0",
    ["FIntCameraMaxZoomDistance"] = "2147483647",
    ["FIntRenderMeshOptimizeVertexBuffer"] = "1",
    ["FIntTaskSchedulerAutoThreadLimit"] = "3",
    ["FIntLDLStasisCachePurgeRate"] = "1200",
    ["FIntRenderLocalLightUpdatesMax"] = "1",
    ["FIntRenderLocalLightUpdatesMin"] = "0",
    ["FIntMininumRequiredMemoryInGB"] = "0",
    ["FIntMininumRequiredMemoryInMB"] = "0",
    ["FIntRenderGrassDetailStrands"] = "0",
    ["FIntLDLMaxBundleDimension"] = "128",
    ["FIntLDLStasisCacheMaxAge"] = "2400",
    ["FIntLuauGcGoalCore"] = "100",
    ["FIntLuauGcGoal"] = "83",
    ["FIntRenderLocalLightFadeInMs_enabled"] = "99999",
    ["FIntStartupInfluxHundredthsPercentage"] = "0",
    ["FIntRenderGrassHeightScaler"] = "0",
    ["DFIntCullFactorPixelThresholdShadowMapLowQuality"] = "2147483647",
    ["FFlagUISUseLastFrameTimeInUpdateInputSignal"] = "True",
    ["FFlagEnableRuntimeThreadVisQueries4"] = "True",
    ["FFlagVignetteEffectEnabled4"] = "False",
    ["FFlagShoeSkipRenderMesh"] = "False",
    ["FFlagEnableVisBugChecks28"] = "True",
    ["FStringDebugLuaLogPattern"] = "ExpChat/mountClientApp",
    ["FFlagRemoveRedundantFontPreloading"] = "True",
    ["DFIntEnableVisBugChecksHundredthPercent"] = "1000",
    ["FFlagLuauCodegen"] = "True",
    ["FFlagCSGDecalOptimizeVB"] = "True",
    ["DFIntRuntimeConcurrency"] = "4",
    ["FFlagOcclusionCullingBetaFeature"] = "True",
    ["FIntEnableCullableScene2HundredthPercent3"] = "100",
    ["FFlagRenderLegacyShadowsQualityRefactor"] = "True",
    ["DFIntPerformanceControlFrameTimeMax"] = "1",
    ["DFFlagOrder66"] = "True",
    ["FFlagRenderDynamicResolutionScale8"] = "true",
    ["FIntActivatedCountTimerMSMouse"] = "0",
    ["DFIntMaximumFreefallMoveTimeInTenths"] = "1000",
    ["FIntMeshContentProviderForceCacheSize"] = "268435456",
    ["FIntEmotesAnimationsPerPlayerCacheSize"] = "16777216",
    ["FIntLmsClientRollout2"] = "0",
    ["DFIntUserIdPlayerNameCacheSize"] = "33554432",
    ["DFFlagDebugOverrideDPIScale"] = "True",
    ["FFlagReconnectDisabled"] = "True",
    ["FFlagGraphicsFixMsaaInGuiScene"] = "True",
    ["FIntCSGVoxelizerFadeRadius"] = "0",
    ["DFFlagRakNetUseSlidingWindow4"] = "True",
    ["FLogNetwork"] = "7",
    ["DFFlagDisableDPIScale"] = "True",
    ["FFlagDebugLightGridShowChunks"] = "False",
    ["DFIntDebugSimPrimalStiffness"] = "0",
    ["FFlagAnimationClipMemCacheEnabled"] = "True",
    ["DFFlagDualWriteRakNetBandwidthParquetPoint"] = "True",
    ["FFlagHighlightOutlinesOnMobile"] = "False",
    ["FFlagEngineAPICloudProcessingUseNotificationClient"] = "False",
    ["DFFlagOptimizeIsA"] = "True",
    ["FFlagVideoTextureSupportHardwareRender2"] = "True",
    ["FFlagEnablePreferredTextSizeStyleFixesInPlayerList"] = "True",
    ["FFlagUseNotificationServiceIsConnected"] = "False",
    ["FIntOcclusionCullingBetaFeatureRolloutPercent"] = "100",
    ["FFlagUserHideCharacterParticlesInFirstPerson"] = "True",
    ["DFFlagOpenCloudV1CreateUserNotificationAsync"] = "False",
    ["FFlagDebugEnableVRFTUXExperienceInStudio"] = "True",
    ["FFlagPreOptimizeNoCollisionPrimitive"] = "True",
    ["FFlagBetaBadgeLearnMoreLinkFormview"] = "False",
    ["FIntFriendRequestNotificationThrottle"] = "0",
    ["FFlagSelfViewAvoidErrorOnWrongFaceControlsParenting"] = "False",
    ["FFlagShaderLightingRefactor"] = "True",
    ["FFlagDebugDeterministicParticles"] = "False",
    ["FFlagEnablePreferredTextSizeStyleFixesGameTile"] = "True",
    ["FFlagEnablePreferredTextSizeStyleFixesAddFriends"] = "True",
    ["FIntVRTouchControllerTransparency"] = "0",
    ["DFIntMicroProfilerDpiScaleOverride"] = "100",
    ["FIntEnableVisBugChecksHundredthPercent27"] = "100",
    ["FFlagLuaAppGamesPagePreloadingDisabled"] = "False",
    ["FIntRomarkStartWithGraphicQualityLevel"] = "1",
    ["FFlagFixOutdatedTimeScaleParticles"] = "False",
    ["FFlagGuiHidingApiSupport2"] = "True",
    ["FFlagEnablePreferredTextSizeConnection"] = "True",
    ["FIntStudioExternalNotificationImplMessageWriteTimeOut"] = "0",
    ["FFlagSelfViewFixes"] = "False",
    ["FFlagEnableBetterHapticsResultHandling"] = "True",
    ["FFlagEnableChildrenLockFromLua"] = "False",
    ["FFlagSelfieViewEnabled"] = "True",
    ["FFlagEnableChildrenLockFromLua2"] = "False",
    ["FFlagFixSettingsHubVRBackgroundError"] = "True",
    ["FIntVertexSmoothingGroupTolerance"] = "1",
    ["FIntCAP1544DataSharingUserRolloutPercentage"] = "0",
    ["FFlagAXPortraitSplitAdaptiveScrollingFix2"] = "True",
    ["FIntFixForBulkPresenceNotifications"] = "0",
    ["DFFlagUseVisBugChecks"] = "True",
    ["FFlagEnablePreferredTextSizeStyleFixesInAvatarExp"] = "True",
    ["FFlagFixCountOfUnreadNotificationError"] = "False",
    ["DFFlagSimSolverOptimizeGeometricStiffness4"] = "True",
    ["FIntRefreshRateLowerBound"] = "120",
    ["FFlagDontRerenderForBadTexture"] = "True",
    ["DFIntHACDPointSampleDistApartTenths"] = "2147483647",
    ["DFStringAltTelegrafAddress"] = "127.0.0.1",
    ["FFlagRenderShadowSkipHugeCulling"] = "True",
    ["FFlagAXAdaptiveScrollingAvatarEditor2"] = "True",
    ["FFlagCoreGuiSelfViewVisibilityFixed"] = "False",
    ["FFlagUserFixLoadAnimationError"] = "True",
    ["FFlagSelfViewHumanoidNilCheck"] = "False",
    ["FFlagEnablePreferredTextSizeScalePerLayerCollector"] = "True",
    ["FFlagSelfViewMoreNilChecks"] = "False",
    ["FFlagSelfViewRemoveVPFWhenClosed"] = "False",
    ["FFlagSelfViewUpdatedCamFraming"] = "False",
    ["FFlagWindowsReportAbuseNotification"] = "False",
    ["FFlagAXAdaptiveScrollingImprovementIXPEnabled"] = "True",
    ["FFlagSelfViewLookUpHumanoidByType"] = "False",
    ["FFlagNewOptimizeNoCollisionPrimitiveInMidphase637"] = "True",
    ["DFIntDefaultTimeoutTimeMs"] = "10000",
    ["FFlagVRMouseMoveOptimization"] = "True",
    ["DFFlagNotificationServiceIsConnectedProperty"] = "False",
    ["FFlagGraphicsGLEnableSuperHQShadersExclusion"] = "False",
    ["DFFlagJointIrregularityOptimization"] = "True",
    ["FFlagInExperienceUpsellSelfViewFix"] = "False",
    ["DFIntCullFactorPixelThresholdShadowMapHighQuality"] = "2147483647",
    ["FFlagFixReducedMotionStuckIGM2"] = "True",
    ["FIntTextureCompositorLowResFactor"] = "4",
    ["FFlagDebugSelfViewPerfBenchmark"] = "False",
    ["DFFlagUnifyLegacyJointGeometry"] = "True",
    ["FFlagAXAdaptiveScrollingItemResetFix2"] = "True",
    ["FIntDirectionalAttenuationMaxPoints"] = "1",
    ["FIntCAP1209DataSharingTOSVersion"] = "0",
    ["FFlagEnableVisBugChecks27"] = "True",
    ["DFFlagEnableExperienceNotificationOptInPrompt"] = "False",
    ["FFlagAXSearchLandingPageIXPEnabled4"] = "False",
    ["FFlagFixChunkLightingUpdate2"] = "True",
    ["FFlagLoginPageOptimizedPngs"] = "True",
    ["FFlagViewCollisionFadeToBlackInVR"] = "False",
    ["FFlagGraphicsGLEnableHQShadersExclusion"] = "False",
    ["FFlagPreferredTextSizeSettingBetaFeature"] = "True",
    ["DFFlagTeleportPreloadingMetrics5"] = "True",
    ["FFlagLuaAppEnableToastNotificationsCoreScripts4"] = "False",
    ["FFlagEnableCullableScene2OptimizeStep"] = "True",
    ["FFlagFixSelfViewPopin"] = "False",
    ["DFFlagVoiceChatTurnOnMuteUnmuteNotificationHack"] = "False",
    ["FFlagMockOpenSelfViewForCameraUser"] = "False",
    ["FFlagFRMRefactor"] = "False",
    ["FFlagDebugCodegenOptSize"] = "True",
    ["FFlagEnableRemoveIsFromToastNotification"] = "False",
    ["FFlagEnableIOSWebViewCookieSyncFix"] = "False",
    ["FFlagEnableChromeFTUX"] = "True",
    ["FFlagSimEnableDCD16"] = "True",
    ["FStringVoiceBetaBadgeLearnMoreLink"] = "null",
    ["FIntSelfViewTooltipLifetime"] = "0",
    ["FFlagNotificationsNoLongerRequireControllerState"] = "False",
    ["FFlagVisBugChecksThreadYield"] = "True",
    ["FFlagEnablePreferredTextSizeStyleFixesInAppShell3"] = "True",
    ["FIntRuntimeMaxNumOfThreads"] = "2400",
    ["FFlagGraphicsTextureCopy"] = "True",
    ["FFlagEnablePreferredTextSizeStyleFixesInPurchasePrompt"] = "True",
    ["DFFlagSimDcdRecompUseClosedVoxel4"] = "True",
    ["FFlagDisableChromeV3StaticSelfView"] = "False",
    ["FFlagSettingsHubIndependentBackgroundVisibility"] = "True",
    ["FFlagVRFixCursorJitterLua"] = "True",
    ["FIntAXAdaptiveScrollingJustSelectedMillis"] = "2000",
    ["FFlagEnablePreferredTextSizeScale"] = "True",
    ["FFlagEnablePreferredTextSizeStyleFixesInReportMenu"] = "True",
    ["FFlagRenderDebugCheckThreading2"] = "True",
    ["FIntPreferredTextSizeSettingBetaFeatureRolloutPercent"] = "100",
    ["FFlagNotificationButtonTypeVariantMappingEmphasis"] = "False",
    ["DFStringTelegrafAddress"] = "127.0.0.1",
    ["FFlagFixExitDialogBlockVRView"] = "True",
    ["DFFlagSimRefactorCollisionGeometry2"] = "True",
    ["FFlagEnablePreferredTextSizeStyleFixesInExperienceMenu"] = "True",
    ["FFlagDebugStudioForceSystemDeprecationNotification"] = "False",
    ["DFFlagSimSkipVoxelCDECMerge"] = "True",
    ["FFlagEnablePreferredTextSizeStyleFixesInAppShell4"] = "True",
    ["FFlagDebugEnableDirectAudioOcclusion2"] = "True",
    ["FFlagRenderOptimizeDecalTransparencyInvalidation"] = "True",
    ["DFFlagEnableMeshPreloading2"] = "True",
    ["FFlagSelfViewCameraDefaultButtonInViewPort"] = "False",
    ["FFlagEnableVRFTUXExperienceV2"] = "True",
    ["FFlagSelfViewTweaksPass"] = "False",
    ["DFStringWebviewUrlAllowlist"] = "",
    ["FFlagDisableFeedbackSoothsayerCheck"] = "False",
    ["FFlagRenderLightGridEfficientTextureAtlasUpdate"] = "True",
    ["FIntTargetRefreshRate"] = "144",
    ["FFlagFixIGMTabTransitions"] = "True",
    ["FFlagPreferredTextSizeStyleFixEventDescriptionExperienceTile"] = "True",
    ["FFlagToastNotificationsReceivedAndDismissedSignals"] = "False",
    ["FFlagAXFixAdaptiveScrollingSnapAndroid"] = "True",
    ["FFlagFixParticleAttachmentCulling"] = "False",
    ["FIntUnifiedLightingBlendZone"] = "1",
    ["FFlagSelfViewGetRidOfFalselyRenderedFaceDecal"] = "False",
    ["FFlagSortKeyOptimization"] = "True",
    ["FFlagTaskSchedulerLimitTargetFpsTo2402"] = "False",
    ["FFlagLuaAppGenreUnderConstruction"] = "False",
    ["FFlagAXAdaptiveScrollingSnapItemEditor"] = "True",
    ["DFFlagOptimizePartsInPart"] = "True",
    ["FFlagAdaptiveScrollingFrameOnServer"] = "True",
    ["FFlagEnablePreferredTextSizeStyleFixesInCaptureMenu"] = "True",
    ["FStringInExperienceNotificationsLayer"] = "",
    ["FFlagFixParticleEmissionBias2"] = "False",
    ["FStringGraphicsDisableUnalignedDxtGPUNameBlacklist"] = "null",
    ["FFlagEnablePreferredTextSizeSettingInMenus2"] = "True",
    ["FFlagRenderTestEnableDistanceCulling"] = "True",
    ["DFFlagOptimizeClusterCacheAlloc"] = "True",
    ["DFFlagOptimizeInstanceQueries"] = "True",
    ["FFlagEnablePreferredTextSizeGuiService"] = "True",
    ["FFlagRemovedRbxRenderingPreProcessor"] = "False",
    ["FFlagRbxStorageUseMemCache"] = "True",
    ["DFFlagEnableTexturePreloading"] = "True",
    ["DFFlagEnableMeshPreloading"] = "True",
    ["DFFlagEnableSoundPreloading"] = "True",
    ["FFlagPreloadTextureItemsOption4"] = "True",
    ["FFlagMigrateTextureManagerIsLocalAsset"] = "True",
}

-- ============================================
-- FPS UNLOCK — set các flag ép cứng, chạy SAU CÙNG
-- ============================================
local FPS_UNLOCK_FLAGS = {
    ["FFlagTaskSchedulerLimitTargetFpsTo2402"] = "False",
    ["FFlagGameBasicSettingsFramerateCap5"] = "False",
    ["FFlagGameBasicSettingsFramerateCap6"] = "False",
    ["FFlagGameBasicSettingsFramerateCap7"] = "False",
    ["FFlagGameBasicSettingsFramerateCap8"] = "False",
    ["FFlagFRMRefactor"] = "False",              -- tắt FRM mới để không override cap
    ["FFlagEnableFrameRateCap"] = "False",
    ["FFlagDisableFrameRateCap"] = "True",
    ["FIntRenderFRMTargetFps"] = "9999",         -- frame rate manager target
    ["FIntFRMMinimumFps"] = "9999",
    ["FIntFRMMaximumFps"] = "9999",
    ["DFIntRenderFRMTargetFPS"] = "9999",
    ["FIntRobloxGuiFpsCap"] = "9999",
    ["FIntTargetRefreshRate"] = "240",
    ["FIntRefreshRateLowerBound"] = "240",
    ["FIntRefreshRateUpperBound"] = "240",
    ["DFIntTaskSchedulerTargetFps"] = "999999",   -- SET CUỐI
}

-- ============================================
-- OPTIMIZE STATE
-- ============================================
local optimizeActive = false

local function applyFlags()
    if not hasSetFFlag then return 0 end
    local n = 0
    for k, v in pairs(FFLAGS) do
        pcall(function() setfflag(k, tostring(v)); n = n + 1 end)
    end
    -- Set FPS unlock flags SAU CÙNG
    for k, v in pairs(FPS_UNLOCK_FLAGS) do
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
        if n > 0 then print("[Legacy v3.2] Applied " .. n .. " flags") end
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
        t = t + dt; fn(t)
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
-- COUNTER UI
-- ============================================
local statsGui = Instance.new("ScreenGui")
statsGui.Name = "LegacyStatsV32"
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

local sideAccent = Instance.new("Frame")
sideAccent.Size = UDim2.new(0, 2, 1, -16)
sideAccent.Position = UDim2.new(0, 0, 0, 8)
sideAccent.BackgroundColor3 = Color3.fromRGB(255,255,255)
sideAccent.BorderSizePixel = 0
sideAccent.Parent = root
Instance.new("UICorner", sideAccent).CornerRadius = UDim.new(1, 0)
startRGB(function(t) sideAccent.BackgroundColor3 = rgb(t, 0.2) end)

-- FPS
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

-- PING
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

-- SWITCH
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
switchKnob.Position = UDim2.new(0, 2, 0.5, -7)
switchKnob.BackgroundColor3 = Color3.fromRGB(255,255,255)
switchKnob.BorderSizePixel = 0
switchKnob.Parent = switchBg
Instance.new("UICorner", switchKnob).CornerRadius = UDim.new(1, 0)

local switchBtn = Instance.new("TextButton")
switchBtn.Size = UDim2.new(1,0,1,0)
switchBtn.BackgroundTransparency = 1
switchBtn.Text = ""
switchBtn.Parent = switchBg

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

local switchRGBConn
local switchOn = false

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

print("Legacy Optimizer v3.2 loaded")