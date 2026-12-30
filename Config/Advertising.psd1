@{
    Tweaks = @(
        @{
            Id='DisableStartSuggestions'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SubscribedContent-338388Enabled'; Value=0; Kind='DWord'
            Description='Reduce suggested content in Start'
            Note='Build-dependent. Suggested apps may disappear alongside promotional shortcuts.'
            Verify='Check Start for suggested apps after sign-in.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSettingsPromotions'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SubscribedContent-353694Enabled'; Value=0; Kind='DWord'
            Description='Reduce promotional Settings content'
            Note='Build-dependent. Some builds ignore this subscription.'
            Verify='Inspect Settings after reopening.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSettingsBanners'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SubscribedContent-353696Enabled'; Value=0; Kind='DWord'
            Description='Reduce additional Settings suggestions'
            Note='Build-dependent. May suppress discovery tips in Settings.'
            Verify='Check banner frequency across several sessions.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSystemPaneSuggestions'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SystemPaneSuggestionsEnabled'; Value=0; Kind='DWord'
            Description='Reduce suggestions in system panes'
            Note='Build-dependent. May hide links to less familiar Windows features.'
            Verify='Inspect Start and system flyouts on the current build.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSoftLanding'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='SoftLandingEnabled'; Value=0; Kind='DWord'
            Description='Reduce onboarding tips'
            Note='Build-dependent. Existing tips may remain.'
            Verify='Check tips on a fresh sign-in.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSuggestedPreinstalls'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='PreInstalledAppsEnabled'; Value=0; Kind='DWord'
            Description='Reduce suggested preinstall offers'
            Note='Build-dependent. Existing packages stay installed.'
            Verify='Check a fresh session.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableOemSuggestions'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='OemPreInstalledAppsEnabled'; Value=0; Kind='DWord'
            Description='Reduce manufacturer app suggestions'
            Note='Build-dependent. Existing vendor apps stay installed.'
            Verify='Check for device-specific offers.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableLockScreenTips'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='RotatingLockScreenOverlayEnabled'; Value=0; Kind='DWord'
            Description='Hide lock screen tips and trivia'
            Note='Build-dependent. Spotlight can override this.'
            Verify='Lock the PC and inspect the overlay.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableLockScreenRotation'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'; Name='RotatingLockScreenEnabled'; Value=0; Kind='DWord'
            Description='Turn off rotating lock screen backgrounds'
            Note='Build-dependent. Save the previous choice first.'
            Verify='Check the lock screen picture after sign-in.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableExplorerPromotions'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowSyncProviderNotifications'; Value=0; Kind='DWord'
            Description='Hide Explorer sync provider notifications'
            Note='Useful provider notices may also disappear.'
            Verify='Check Explorer after reopening.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSetupReminders'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement'; Name='ScoobeSystemSettingEnabled'; Value=0; Kind='DWord'
            Description='Reduce finish-setting-up reminders'
            Note='Build-dependent. You may need to finish account setup manually.'
            Verify='Check additional notification settings after signing back in.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSettingsAccountPrompts'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\SystemSettings\AccountNotifications'; Name='EnableAccountNotifications'; Value=0; Kind='DWord'
            Description='Reduce Settings account prompts'
            Note='Account alerts can be less visible.'
            Verify='Inspect the Settings home page.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableStartAccountPrompts'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='Start_AccountNotifications'; Value=0; Kind='DWord'
            Description='Reduce Start account reminders'
            Note='Build-dependent. Check account and backup status directly in Settings.'
            Verify='Check the profile menu for account notices after sign-in.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSearchHighlights'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings'; Name='IsDynamicSearchBoxEnabled'; Value=0; Kind='DWord'
            Description='Hide search highlights'
            Note='Seasonal artwork and featured topics may disappear.'
            Verify='Open search and check for highlights and rotating illustrations.'
            MinBuild=22000; Restart='Unknown'
        }
    )
}
