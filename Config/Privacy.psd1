@{
    Tweaks = @(
        @{
            Id='DisableAdvertisingId'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo'; Name='Enabled'; Value=0; Kind='DWord'
            Description='Disable personalised advertising ID'
            Note='Best-effort local preference; Windows build or policy may override it.'
            Verify='Inspect the advertising ID preference in Privacy settings.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableTailoredExperiences'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy'; Name='TailoredExperiencesWithDiagnosticDataEnabled'; Value=0; Kind='DWord'
            Description='Disable tailored experiences'
            Note='Best-effort local preference; Windows build or policy may override it.'
            Verify='Inspect the personalised offers or tailored experiences preference.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableAppLaunchTracking'; Type='Registry'; Risk='Compatibility'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='Start_TrackProgs'; Value=0; Kind='DWord'
            Description='Disable app launch tracking'
            Note='May reduce personalised Start/search shortcuts.'
            Verify='Inspect the app launch tracking preference and Start shortcuts.'
            MinBuild=22000; Restart='Unknown'
        }
    )
}
