@{
    Tweaks = @(
        @{
            Id='HideLegacyCopilotButton'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowCopilotButton'; Value=0; Kind='DWord'
            Description='Hide the legacy Copilot taskbar button'
            Note='Build-dependent. The standalone app remains installed.'
            Verify='Inspect the taskbar on a build with integrated Copilot.'
            MinBuild=22621; Restart='Unknown'
        }
    )
}
