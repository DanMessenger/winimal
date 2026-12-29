@{
    Tweaks = @(
        @{ Id='ShowExtensions'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='HideFileExt'; Value=0; Kind='DWord'; Description='Show file extensions'; Note='Best-effort local preference; Windows build or policy may override it.'; MinBuild=22000 }
        @{ Id='ShowHidden'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='Hidden'; Value=1; Kind='DWord'; Description='Show hidden files'; Note='Intentional visual preference; does not show protected system files.'; MinBuild=22000 }
        @{ Id='DisableShake'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='DisallowShaking'; Value=1; Kind='DWord'; Description='Disable shake-to-minimise'; Note='Best-effort local preference; Windows build or policy may override it.'; MinBuild=22000 }
        @{ Id='HideTaskView'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowTaskViewButton'; Value=0; Kind='DWord'; Description='Hide Task View button'; Note='Virtual desktops remain available via keyboard.'; MinBuild=22000 }
        @{ Id='DisableTransparency'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name='EnableTransparency'; Value=0; Kind='DWord'; Description='Disable transparency effects'; Note='Appearance change; performance benefit not measured.'; MinBuild=22000 }
        @{ Id='DisableTaskbarAnimations'; Type='Registry'; Risk='Low'; Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarAnimations'; Value=0; Kind='DWord'; Description='Disable taskbar animations'; Note='Best-effort local preference; Windows build or policy may override it.'; MinBuild=22000 }
        @{ Id='DisableWindowAnimations'; Type='Registry'; Risk='Low'; Path='HKCU:\Control Panel\Desktop\WindowMetrics'; Name='MinAnimate'; Value='0'; Kind='String'; Description='Disable minimise/maximise animation'; Note='Sign out and back in; not a global accessibility override.'; MinBuild=22000 }
    )
}
