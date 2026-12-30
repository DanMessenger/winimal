@{
    Tweaks = @(
        @{
            Id='HideRecentFiles'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'; Name='ShowRecent'; Value=0; Kind='DWord'
            Description='Hide recent files in Explorer Home'
            Note='History may be cleared.'
            Verify='Open two documents and inspect Home.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='HideFrequentFolders'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'; Name='ShowFrequent'; Value=0; Kind='DWord'
            Description='Hide frequent folders in Explorer Home'
            Note='Previous rankings may be lost.'
            Verify='Inspect Home after visiting several folders.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='HideCloudRecommendations'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'; Name='ShowCloudFilesInQuickAccess'; Value=0; Kind='DWord'
            Description='Hide cloud file recommendations in Explorer'
            Note='Build-dependent. Sync should continue.'
            Verify='Check Home with a connected account.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableRecentDocuments'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='Start_TrackDocs'; Value=0; Kind='DWord'
            Description='Stop showing recently opened items'
            Note='Restoring the switch cannot recreate history.'
            Verify='Check Jump Lists and Start.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='ShowExplorerStatus'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowStatusBar'; Value=1; Kind='DWord'
            Description='Show Explorer status bar'
            Note='The status bar uses space at the bottom of the window.'
            Verify='Select files and check the status bar.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableExplorerInfoTips'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowInfoTip'; Value=0; Kind='DWord'
            Description='Hide file and folder tooltips'
            Note='Details require an extra step.'
            Verify='Hover over a file.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='ShowCompressedColour'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowCompColor'; Value=1; Kind='DWord'
            Description='Colour compressed and encrypted file names'
            Note='Name colours may differ from the current theme.'
            Verify='Check the names of a compressed and an ordinary test file.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='ShowItemCheckboxes'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='AutoCheckSelect'; Value=1; Kind='DWord'
            Description='Show selection checkboxes in Explorer'
            Note='Checkboxes occupy space alongside file names.'
            Verify='Select several files using the checkboxes.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='HideEmptyDrives'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='HideDrivesWithNoMedia'; Value=1; Kind='DWord'
            Description='Hide empty drives in Explorer'
            Note='A reader may disappear until you insert media.'
            Verify='Check an empty card reader before and after inserting media.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='ExpandCurrentFolder'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='NavPaneExpandToCurrentFolder'; Value=1; Kind='DWord'
            Description='Expand navigation to the open folder'
            Note='The navigation tree can scroll as you browse.'
            Verify='Open a nested folder and inspect the navigation tree.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='SimplifyNavigation'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='NavPaneShowAllFolders'; Value=0; Kind='DWord'
            Description='Hide extra folders in the navigation tree'
            Note='Some shell folders will require a different route.'
            Verify='Inspect the tree and verify access to needed locations.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableThumbnails'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='IconsOnly'; Value=1; Kind='DWord'
            Description='Show file icons instead of thumbnails'
            Note='Image previews will be lost.'
            Verify='Inspect a picture folder in large icon view.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisablePreviewHandlers'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowPreviewHandlers'; Value=0; Kind='DWord'
            Description='Disable preview handlers in Explorer'
            Note='Inline previews may stop.'
            Verify='Preview a document in the preview pane.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='SeparateExplorerWindows'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='SeparateProcess'; Value=1; Kind='DWord'
            Description='Request a separate Explorer folder process'
            Note='This can increase memory use.'
            Verify='Reopen Explorer and inspect processes.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='HideDesktopIcons'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='HideIcons'; Value=1; Kind='DWord'
            Description='Hide all desktop icons'
            Note='Files stay on disk.'
            Verify='Check the desktop and Desktop folder separately.'
            MinBuild=22000; Restart='Unknown'
        }
    )
}
