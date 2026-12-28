@{
    Tweaks = @(
        @{ Id='RemoveSolitaire'; Type='App'; Module='Debloat'; Name='Microsoft.MicrosoftSolitaireCollection'; Level='Balanced'; Description='Solitaire Collection'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveBingNews'; Type='App'; Module='Debloat'; Name='Microsoft.BingNews'; Level='Balanced'; Description='Microsoft News'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveClipchamp'; Type='App'; Module='Debloat'; Name='Clipchamp.Clipchamp'; Level='Balanced'; Description='Clipchamp video editor'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveBingWeather'; Type='App'; Module='Debloat'; Name='Microsoft.BingWeather'; Level='Minimal'; Description='Microsoft Weather'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveOfficeHub'; Type='App'; Module='Debloat'; Name='Microsoft.MicrosoftOfficeHub'; Level='Minimal'; Description='Microsoft 365 hub (not installed Office desktop apps)'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveFeedbackHub'; Type='App'; Module='Debloat'; Name='Microsoft.WindowsFeedbackHub'; Level='Minimal'; Description='Feedback Hub'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveXboxApp'; Type='App'; Module='Debloat'; Name='Microsoft.GamingApp'; Level='Minimal'; Description='Xbox app; may affect Game Pass'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveXboxOverlay'; Type='App'; Module='Debloat'; Name='Microsoft.XboxGamingOverlay'; Level='Minimal'; Description='Xbox Game Bar; may affect recording'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemovePhoneLink'; Type='App'; Module='Debloat'; Name='Microsoft.YourPhone'; Level='Custom'; Description='Phone Link; disconnects phone integration'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveCopilot'; Type='App'; Module='Debloat'; Name='Microsoft.Copilot'; Level='Custom'; Description='Copilot app; does not modify Recall or system AI'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
    )
}
