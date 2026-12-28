@{
    Tweaks = @(
        @{ Id='DisableAdvertisingId'; Type='Registry'; Module='Debloat'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo'; Name='Enabled'; Value=0; Kind='DWord'; Level='Conservative'; Description='Disable personalised advertising ID'; Note='Best-effort local preference; Windows build or policy may override it.'; MinBuild=22000 }
        @{ Id='DisableTailoredExperiences'; Type='Registry'; Module='Debloat'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy'; Name='TailoredExperiencesWithDiagnosticDataEnabled'; Value=0; Kind='DWord'; Level='Balanced'; Description='Disable tailored experiences'; Note='Best-effort local preference; Windows build or policy may override it.'; MinBuild=22000 }
        @{ Id='DisableAppLaunchTracking'; Type='Registry'; Module='Debloat'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='Start_TrackProgs'; Value=0; Kind='DWord'; Level='Balanced'; Description='Disable app launch tracking'; Note='May reduce personalised Start/search shortcuts.'; MinBuild=22000 }
    )
}
