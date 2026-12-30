@{
    Tweaks = @(
        @{
            Id='PreferDriveLetters'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer'; Name='ShowDriveLettersFirst'; Value=4; Kind='DWord'
            Description='Show drive letters before labels'
            Note='Build-dependent. Mapped drives may look different in file dialogs.'
            Verify='Compare drive names in This PC after reopening Explorer.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableFolderSizeTips'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='FolderContentsInfoTip'; Value=0; Kind='DWord'
            Description='Hide folder size estimates in tooltips'
            Note='Use Properties to inspect folder size instead.'
            Verify='Hover over a large test folder with tooltips enabled.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSharingWizard'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='SharingWizardOn'; Value=0; Kind='DWord'
            Description='Use advanced folder sharing controls'
            Note='Existing shares should be unchanged.'
            Verify='Check folder sharing properties.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='ShowFolderMergeConflicts'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='HideMergeConflicts'; Value=0; Kind='DWord'
            Description='Show folder merge conflicts'
            Note='Merging folders may require an extra confirmation.'
            Verify='Merge two disposable folders and inspect the confirmation prompt.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='HideProtectedFiles'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowSuperHidden'; Value=0; Kind='DWord'
            Description='Hide protected operating system files'
            Note='This preference is separate from ordinary hidden files.'
            Verify='Check Folder Options.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='EnableCompactExplorer'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='UseCompactMode'; Value=1; Kind='DWord'
            Description='Use compact spacing in Explorer'
            Note='Touch targets may be smaller.'
            Verify='Compare row spacing.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='ShowFullPath'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\CabinetState'; Name='FullPath'; Value=1; Kind='DWord'
            Description='Show full paths in Explorer title bars'
            Note='Paths may appear in screen shares.'
            Verify='Inspect a nested folder.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='ShowExplorerMenus'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='AlwaysShowMenus'; Value=1; Kind='DWord'
            Description='Keep classic folder menus visible where supported'
            Note='Build-dependent. Modern Explorer may ignore this.'
            Verify='Check legacy file dialogs.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='ScrollInactiveWindows'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Control Panel\Desktop'; Name='MouseWheelRouting'; Value=2; Kind='DWord'
            Description='Scroll inactive windows when pointed at'
            Note='Scrolling can move content in a window that lacks focus.'
            Verify='Hover over a background window and scroll without clicking.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableAutomaticAccent'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Control Panel\Desktop'; Name='AutoColorization'; Value=0; Kind='DWord'
            Description='Stop deriving accent colour from wallpaper'
            Note='Build-dependent. Future background changes may leave the accent colour unchanged.'
            Verify='Change the wallpaper and inspect the accent colour.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableTaskbarAccent'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name='ColorPrevalence'; Value=0; Kind='DWord'
            Description='Remove accent colour from Start and taskbar'
            Note='Start and the taskbar use neutral colours where supported.'
            Verify='Inspect Start and taskbar in dark mode.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableTitleBarAccent'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\DWM'; Name='ColorPrevalence'; Value=0; Kind='DWord'
            Description='Remove accent colour from window borders'
            Note='Active and inactive windows can be harder to distinguish.'
            Verify='Compare title bars on active and inactive windows.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSnapFlyout'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='EnableSnapAssistFlyout'; Value=0; Kind='DWord'
            Description='Hide Snap layouts over the maximise button'
            Note='Keyboard snapping may still be available.'
            Verify='Hover over maximise and check Win+Z separately.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSnapBar'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='EnableSnapBar'; Value=0; Kind='DWord'
            Description='Hide the Snap bar when dragging to the top'
            Note='Dragging to the top edge may no longer offer layouts.'
            Verify='Drag a test window to the top edge and check Snap options.'
            MinBuild=22621; Restart='Unknown'
        }
        @{
            Id='DisableSnapSuggestions'; Type='Registry'; Risk='Low'; Tier='Optional'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='SnapAssist'; Value=0; Kind='DWord'
            Description='Stop suggesting other windows after snapping'
            Note='Arrange the remaining windows yourself after snapping one.'
            Verify='Snap a test window and check whether other windows are suggested.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableSnapGroups'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='EnableTaskGroups'; Value=0; Kind='DWord'
            Description='Hide snapped groups in task switching'
            Note='Build-dependent. Switching between saved window groups may take more steps.'
            Verify='Check Alt+Tab and taskbar previews after snapping two windows.'
            MinBuild=22000; Restart='Unknown'
        }
    )
}
