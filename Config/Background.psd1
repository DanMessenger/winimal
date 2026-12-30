@{
    Tweaks = @(
        @{
            Id='RestrictBackgroundApps'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications'; Name='GlobalUserDisabled'; Value=1; Kind='DWord'
            Description='Restrict legacy background app activity'
            Note='Some Windows 11 apps ignore this preference.'
            Verify='Check notifications and sync.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableAppRestart'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Winlogon'; Name='RestartApps'; Value=0; Kind='DWord'
            Description='Stop reopening restartable apps at sign-in'
            Note='Save work first.'
            Verify='Sign out with a test app open.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableExplorerRestore'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='PersistBrowsers'; Value=0; Kind='DWord'
            Description='Stop reopening Explorer windows at sign-in'
            Note='Reopen folders manually after signing in.'
            Verify='Sign out with a test folder open and check the next sign-in.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableDesktopPeek'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='DisablePreviewDesktop'; Value=1; Kind='DWord'
            Description='Disable desktop peek on hover'
            Note='Build-dependent. Behaviour varies by shell version.'
            Verify='Hover over the desktop corner.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableAeroPeek'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\DWM'; Name='EnableAeroPeek'; Value=0; Kind='DWord'
            Description='Disable Aero Peek previews'
            Note='Build-dependent. Hovering may no longer reveal the desktop behind windows.'
            Verify='Inspect window previews when hovering over taskbar buttons.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableThumbnailCaching'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\DWM'; Name='AlwaysHibernateThumbnails'; Value=0; Kind='DWord'
            Description='Avoid retaining inactive window thumbnails'
            Note='Build-dependent. Minimised windows may need to redraw their previews.'
            Verify='Compare taskbar previews after minimising an app.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSelectionFade'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ListviewAlphaSelect'; Value=0; Kind='DWord'
            Description='Use a plain Explorer selection rectangle'
            Note='The selection rectangle may be harder to see on busy backgrounds.'
            Verify='Drag a selection rectangle in Explorer and inspect its fill.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableIconShadows'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ListviewShadow'; Value=0; Kind='DWord'
            Description='Remove desktop icon label shadows'
            Note='Contrast may decrease.'
            Verify='Inspect labels on light and dark backgrounds.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableWindowContentsOnDrag'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Control Panel\Desktop'; Name='DragFullWindows'; Value='0'; Kind='String'
            Description='Show only the window outline while dragging'
            Note='Some apps draw their own contents.'
            Verify='Move a window after signing in.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableFontSmoothing'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Control Panel\Desktop'; Name='FontSmoothing'; Value='0'; Kind='String'
            Description='Turn off font smoothing'
            Note='Text may be harder to read.'
            Verify='Compare text legibility after signing back in.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableStartupDelay'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize'; Name='StartupDelayInMSec'; Value=0; Kind='DWord'
            Description='Request immediate launch of startup apps'
            Note='Build-dependent. Earlier launches may increase contention.'
            Verify='Compare repeated sign-ins.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableStorageSense'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy'; Name='01'; Value=0; Kind='DWord'
            Description='Stop automatic Storage Sense cleanup'
            Note='Manual cleanup may be needed.'
            Verify='Inspect Storage Sense and monitor free space.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='HideThumbnailTypeIcons'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowTypeOverlay'; Value=0; Kind='DWord'
            Description='Hide file type icons on thumbnails'
            Note='File types may be less obvious.'
            Verify='Inspect a folder of mixed media.'
            MinBuild=22000; Restart='Unknown'
        }
    )
}
