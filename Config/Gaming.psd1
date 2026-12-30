@{
    Tweaks = @(
        @{
            Id='DisableBackgroundCapture'; Type='Registry'; Risk='Compatibility'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name='HistoricalCaptureEnabled'; Value=0; Kind='DWord'
            Description='Disable background game capture'
            Note='May affect clip recording; not Game Mode or GPU scheduling.'
            Verify='Check whether recording what happened is off in Gaming settings.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableGameCapture'; Type='Registry'; Risk='Compatibility'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name='AppCaptureEnabled'; Value=0; Kind='DWord'
            Description='Disable Game Bar capture'
            Note='Recording and capture features may stop working.'
            Verify='Try a manual Game Bar recording in a supported app.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableGameDvrUser'; Type='Registry'; Risk='Compatibility'; Path='HKCU:\System\GameConfigStore'; Name='GameDVR_Enabled'; Value=0; Kind='DWord'
            Description='Disable user Game DVR preference'
            Note='May affect game recording; build-dependent.'
            Verify='Test Game DVR recording with other capture preferences unchanged.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableControllerGameBar'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\GameBar'; Name='UseNexusForGameBarEnabled'; Value=0; Kind='DWord'
            Description='Disable controller shortcut to Game Bar'
            Note='Controller shortcut only; does not disable Game Mode.'
            Verify='Press the controller shortcut and check whether Game Bar opens.'
            MinBuild=22000; Restart='Unknown'
        }
    )
}
