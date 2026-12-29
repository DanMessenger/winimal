@{
    Tweaks = @(
        @{ Id='RemoveSolitaire'; Type='App'; Risk='DataLoss'; Name='Microsoft.MicrosoftSolitaireCollection'; Description='Solitaire Collection'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveBingNews'; Type='App'; Risk='DataLoss'; Name='Microsoft.BingNews'; Description='Microsoft News'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveClipchamp'; Type='App'; Risk='DataLoss'; Name='Clipchamp.Clipchamp'; Description='Clipchamp video editor'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveBingWeather'; Type='App'; Risk='DataLoss'; Name='Microsoft.BingWeather'; Description='Microsoft Weather'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveOfficeHub'; Type='App'; Risk='DataLoss'; Name='Microsoft.MicrosoftOfficeHub'; Description='Microsoft 365 hub (not installed Office desktop apps)'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveFeedbackHub'; Type='App'; Risk='DataLoss'; Name='Microsoft.WindowsFeedbackHub'; Description='Feedback Hub'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveXboxApp'; Type='App'; Risk='DataLoss'; Name='Microsoft.GamingApp'; Description='Xbox app; may affect Game Pass'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveXboxOverlay'; Type='App'; Risk='DataLoss'; Name='Microsoft.XboxGamingOverlay'; Description='Xbox Game Bar; may affect recording'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemovePhoneLink'; Type='App'; Risk='DataLoss'; Name='Microsoft.YourPhone'; Description='Phone Link; disconnects phone integration'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
        @{ Id='RemoveCopilot'; Type='App'; Risk='DataLoss'; Name='Microsoft.Copilot'; Description='Copilot app; does not modify Recall or system AI'; Note='Current-user package only; app data may be lost. Manual reinstall only.'; MinBuild=22000 }
    )
}
