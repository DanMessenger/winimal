@{
    Tweaks = @(
        @{
            Id='HideTaskbarBadges'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarBadges'; Value=0; Kind='DWord'
            Description='Hide taskbar notification badges'
            Note='Counts may be less visible.'
            Verify='Check an app with unread items.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableTaskbarFlashing'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarFlashing'; Value=0; Kind='DWord'
            Description='Stop taskbar attention flashes'
            Note='Urgent prompts may be easier to miss.'
            Verify='Check an incoming notification.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableDesktopCorner'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarSd'; Value=0; Kind='DWord'
            Description='Disable the far corner Show Desktop shortcut'
            Note='Use Win+D instead of clicking the corner.'
            Verify='Click the far taskbar corner and check Win+D separately.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='ShowTaskbarLabels'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarGlomLevel'; Value=2; Kind='DWord'
            Description='Keep taskbar buttons separate'
            Note='Separate buttons use more taskbar space.'
            Verify='Open two windows of one app and inspect their labels.'
            MinBuild=22631; Restart='Unknown'
        }
        @{
            Id='ShowSecondaryLabels'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='MMTaskbarGlomLevel'; Value=2; Kind='DWord'
            Description='Keep secondary display buttons separate'
            Note='Requires a visible taskbar on another display.'
            Verify='Check two windows on a second monitor.'
            MinBuild=22631; Restart='Unknown'
        }
        @{
            Id='HideSecondaryTaskbars'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='MMTaskbarEnabled'; Value=0; Kind='DWord'
            Description='Show the taskbar only on the primary display'
            Note='Secondary shortcuts will disappear.'
            Verify='Check each display.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='HideClockSeconds'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowSecondsInSystemClock'; Value=0; Kind='DWord'
            Description='Hide seconds in the taskbar clock'
            Note='The clock will show hours and minutes only.'
            Verify='Check the system clock after sign-in.'
            MinBuild=22621; Restart='Unknown'
        }
        @{
            Id='HideEndTask'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings'; Name='TaskbarEndTask'; Value=0; Kind='DWord'
            Description='Hide the taskbar End task shortcut'
            Note='Build-dependent. This leaves Task Manager available.'
            Verify='Check an app context menu.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='PreferStartPins'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='Start_Layout'; Value=1; Kind='DWord'
            Description='Prefer more pins in Start'
            Note='Build-dependent. Newer Start designs may ignore this.'
            Verify='Check the Start layout.'
            MinBuild=22621; Restart='Unknown'
        }
        @{
            Id='DisableWindowSharingShortcut'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarSn'; Value=0; Kind='DWord'
            Description='Hide taskbar window sharing shortcuts'
            Note='Build-dependent. Sharing inside the app may still work.'
            Verify='Check during a supported meeting.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='HideChatButton'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarMn'; Value=0; Kind='DWord'
            Description='Hide the legacy taskbar Chat button'
            Note='Build-dependent. Applies to the old integrated Chat control only.'
            Verify='Check the taskbar on builds that still provide Chat.'
            MinBuild=22000; Restart='Unknown'
        }
    )
}
