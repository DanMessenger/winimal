@{
    Tweaks = @(
        @{ Id='DisableBackgroundCapture'; Type='Registry'; Module='Debloat'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name='HistoricalCaptureEnabled'; Value=0; Kind='DWord'; Level='Balanced'; Description='Disable background game capture'; Note='May affect clip recording; not Game Mode or GPU scheduling.'; MinBuild=22000 }
        @{ Id='DisableGameCapture'; Type='Registry'; Module='Debloat'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name='AppCaptureEnabled'; Value=0; Kind='DWord'; Level='Minimal'; Description='Disable Game Bar capture'; Note='Recording and capture features may stop working.'; MinBuild=22000 }
        @{ Id='DisableGameDvrUser'; Type='Registry'; Module='Debloat'; Path='HKCU:\System\GameConfigStore'; Name='GameDVR_Enabled'; Value=0; Kind='DWord'; Level='Minimal'; Description='Disable user Game DVR preference'; Note='May affect game recording; build-dependent.'; MinBuild=22000 }
        @{ Id='DisableControllerGameBar'; Type='Registry'; Module='Debloat'; Path='HKCU:\Software\Microsoft\GameBar'; Name='UseNexusForGameBarEnabled'; Value=0; Kind='DWord'; Level='Minimal'; Description='Disable controller shortcut to Game Bar'; Note='Controller shortcut only; does not disable Game Mode.'; MinBuild=22000 }
    )
}
