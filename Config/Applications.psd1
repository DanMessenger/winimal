@{
    Tweaks = @(
        @{
            Id='RemoveSolitaire'; Type='App'; Risk='DataLoss'; Name='Microsoft.MicrosoftSolitaireCollection'
            Description='Solitaire Collection'
            Note='Current-user package only; app data may be lost. Manual reinstall only.'
            KeepIf='You play Solitaire or need local progress.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RemoveBingNews'; Type='App'; Risk='DataLoss'; Name='Microsoft.BingNews'
            Description='Microsoft News'
            Note='Current-user package only; app data may be lost. Manual reinstall only.'
            KeepIf='You read Microsoft News.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RemoveClipchamp'; Type='App'; Risk='DataLoss'; Name='Clipchamp.Clipchamp'
            Description='Clipchamp video editor'
            Note='Current-user package only; app data may be lost. Manual reinstall only.'
            KeepIf='You edit videos or need local projects.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RemoveBingWeather'; Type='App'; Risk='DataLoss'; Name='Microsoft.BingWeather'
            Description='Microsoft Weather'
            Note='Current-user package only; app data may be lost. Manual reinstall only.'
            KeepIf='You use the Weather app.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RemoveOfficeHub'; Type='App'; Risk='DataLoss'; Name='Microsoft.MicrosoftOfficeHub'
            Description='Microsoft 365 hub (not installed Office desktop apps)'
            Note='Current-user package only; app data may be lost. Manual reinstall only.'
            KeepIf='You use the hub to open Microsoft 365 files.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RemoveFeedbackHub'; Type='App'; Risk='DataLoss'; Name='Microsoft.WindowsFeedbackHub'
            Description='Feedback Hub'
            Note='Current-user package only; app data may be lost. Manual reinstall only.'
            KeepIf='You report Windows issues through Feedback Hub.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RemoveXboxApp'; Type='App'; Risk='DataLoss'; Name='Microsoft.GamingApp'
            Description='Xbox app; may affect Game Pass'
            Note='Current-user package only; app data may be lost. Manual reinstall only.'
            KeepIf='You use Game Pass or manage games through Xbox.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RemoveXboxOverlay'; Type='App'; Risk='DataLoss'; Name='Microsoft.XboxGamingOverlay'
            Description='Xbox Game Bar; may affect recording'
            Note='Current-user package only; app data may be lost. Manual reinstall only.'
            KeepIf='You record clips with Game Bar.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RemovePhoneLink'; Type='App'; Risk='DataLoss'; Name='Microsoft.YourPhone'
            Description='Phone Link; disconnects phone integration'
            Note='Current-user package only; app data may be lost. Manual reinstall only.'
            KeepIf='You sync phone messages, calls or photos.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RemoveCopilot'; Type='App'; Risk='DataLoss'; Name='Microsoft.Copilot'
            Description='Copilot app; does not modify Recall or system AI'
            Note='Current-user package only; app data may be lost. Manual reinstall only.'
            KeepIf='You use the standalone Copilot app.'
            MinBuild=22000; Restart='Unknown'
        }
    )
}
