@{
    Tweaks = @(
        @{
            Id='HideWidgets'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarDa'; Value=0; Kind='DWord'
            Description='Hide Widgets button'
            Note='Hides UI only; does not uninstall Widgets.'
            Verify='Check whether the Widgets button disappears from the taskbar.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableWelcome'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SubscribedContent-310093Enabled'; Value=0; Kind='DWord'
            Description='Reduce welcome experience'
            Note='Best-effort local preference; Windows build or policy may override it.'
            Verify='Check the welcome experience setting and observe the next eligible sign-in.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableTips'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SubscribedContent-338389Enabled'; Value=0; Kind='DWord'
            Description='Reduce Windows tips'
            Note='Best-effort local preference; Windows build or policy may override it.'
            Verify='Check the tips and suggestions option in notification settings.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSettingsSuggestions'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SubscribedContent-338393Enabled'; Value=0; Kind='DWord'
            Description='Reduce Settings suggestions'
            Note='Best-effort local preference; Windows build or policy may override it.'
            Verify='Check suggested content preferences and inspect Settings after reopening.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableStartRecommendations'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='Start_IrisRecommendations'; Value=0; Kind='DWord'
            Description='Reduce Start tips and recommendations'
            Note='Documented Windows 11 preference; not all Start recommendations are affected.'
            Verify='Check the Start recommendations toggle and inspect Start suggestions.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSilentAppSuggestions'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SilentInstalledAppsEnabled'; Value=0; Kind='DWord'
            Description='Reduce suggested consumer app installation'
            Note='Best-effort local preference; Windows build or policy may override it.'
            Verify='Compare suggested app installs across equivalent clean profiles over time.'
            MinBuild=22000; Restart='Unknown'
        }
    )
}
