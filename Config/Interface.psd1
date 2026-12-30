@{
    Tweaks = @(
        @{
            Id='ShowExtensions'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='HideFileExt'; Value=0; Kind='DWord'
            Description='Show file extensions'
            Note='Best-effort local preference; Windows build or policy may override it.'
            Verify='Check that Explorer displays the .txt suffix on a known text file.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='ShowHidden'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='Hidden'; Value=1; Kind='DWord'
            Description='Show hidden files'
            Note='Intentional visual preference; does not show protected system files.'
            Verify='Check that Explorer shows a hidden non-system test file.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableShake'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='DisallowShaking'; Value=1; Kind='DWord'
            Description='Disable shake-to-minimise'
            Note='Best-effort local preference; Windows build or policy may override it.'
            Verify='Shake a title bar and check that other windows stay open.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='HideTaskView'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowTaskViewButton'; Value=0; Kind='DWord'
            Description='Hide Task View button'
            Note='Virtual desktops remain available via keyboard.'
            Verify='Check that the Task View button disappears and Win+Tab still works.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableTransparency'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name='EnableTransparency'; Value=0; Kind='DWord'
            Description='Disable transparency effects'
            Note='Appearance change; performance benefit not measured.'
            Verify='Compare the transparency setting and visible background effects.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableTaskbarAnimations'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarAnimations'; Value=0; Kind='DWord'
            Description='Disable taskbar animations'
            Note='Best-effort local preference; Windows build or policy may override it.'
            Verify='Compare taskbar animation when switching apps.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableWindowAnimations'; Type='Registry'; Risk='Low'; Path='HKCU:\Control Panel\Desktop\WindowMetrics'; Name='MinAnimate'; Value='0'; Kind='String'
            Description='Disable minimise/maximise animation'
            Note='Sign out and back in; not a global accessibility override.'
            Verify='Compare minimise and restore animations after signing back in.'
            MinBuild=22000; Restart='SignOut'
        }
    )
}
