@{
    Tweaks = @(
        @{
            Id='DisableNearbySharing'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\CDP'; Name='NearShareChannelUserAuthzPolicy'; Value=0; Kind='DWord'
            Description='Turn off Nearby sharing'
            Note='Nearby PCs will no longer be able to send you files through this feature.'
            Verify='Check the Nearby sharing control and transfer a test file only if needed.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSharedExperiences'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\CDP'; Name='CdpSessionUserAuthzPolicy'; Value=0; Kind='DWord'
            Description='Restrict cross-device experiences'
            Note='Handoff between devices may stop.'
            Verify='Check sharing across devices.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableThemeSync'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\SettingSync\Groups\Personalization'; Name='Enabled'; Value=0; Kind='DWord'
            Description='Stop roaming personalisation preferences'
            Note='Build-dependent. Local themes should remain.'
            Verify='Check theme sync on another device.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableBrowserSettingsSync'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\SettingSync\Groups\BrowserSettings'; Name='Enabled'; Value=0; Kind='DWord'
            Description='Turn off legacy browser preference roaming'
            Note='Build-dependent. Edge profile sync has separate controls.'
            Verify='Review synced settings.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableLanguageSync'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\SettingSync\Groups\Language'; Name='Enabled'; Value=0; Kind='DWord'
            Description='Stop roaming language preferences'
            Note='Build-dependent. Configure keyboard layouts separately on each device.'
            Verify='Check keyboard and language settings on another device.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableAccessibilitySync'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\SettingSync\Groups\Accessibility'; Name='Enabled'; Value=0; Kind='DWord'
            Description='Stop roaming accessibility preferences'
            Note='Set up assistive preferences on each device before relying on it.'
            Verify='Check that required accessibility settings remain available on each device.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableWindowsSettingsSync'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\SettingSync\Groups\Windows'; Name='Enabled'; Value=0; Kind='DWord'
            Description='Stop roaming other Windows preferences'
            Note='Build-dependent. File backup is a separate control.'
            Verify='Inspect Windows Backup preferences.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableCredentialSync'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\SettingSync\Groups\Credentials'; Name='Enabled'; Value=0; Kind='DWord'
            Description='Stop roaming saved credentials'
            Note='Prepare independent access to saved sign-ins.'
            Verify='Check Windows Backup preferences.'
            MinBuild=22000; Restart='Unknown'
        }
    )
}
