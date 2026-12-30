@{
    Tweaks = @(
        @{
            Id='DisableSearchHistory'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings'; Name='IsDeviceSearchHistoryEnabled'; Value=0; Kind='DWord'
            Description='Turn off device search history'
            Note='Restoring the preference cannot recreate old searches.'
            Verify='Check Search permissions.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisablePersonalCloudSearch'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings'; Name='IsMSACloudSearchEnabled'; Value=0; Kind='DWord'
            Description='Exclude personal Microsoft cloud results from Search'
            Note='Local matches may remain.'
            Verify='Search for a known cloud file.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableWorkCloudSearch'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings'; Name='IsAADCloudSearchEnabled'; Value=0; Kind='DWord'
            Description='Exclude work or school cloud results from Search'
            Note='Organisation policy may take precedence.'
            Verify='Check a known work resource.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableOnlineSpeech'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy'; Name='HasAccepted'; Value=0; Kind='DWord'
            Description='Turn off online speech recognition consent'
            Note='Dictation may be unavailable.'
            Verify='Inspect speech privacy settings.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RestrictTypingLearning'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\InputPersonalization'; Name='RestrictImplicitTextCollection'; Value=1; Kind='DWord'
            Description='Restrict typing personalisation'
            Note='Existing dictionary entries may remain.'
            Verify='Review typing suggestions.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RestrictInkLearning'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\InputPersonalization'; Name='RestrictImplicitInkCollection'; Value=1; Kind='DWord'
            Description='Restrict handwriting personalisation'
            Note='Accuracy may change.'
            Verify='Test handwriting recognition.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableContactLearning'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\InputPersonalization\TrainedDataStore'; Name='HarvestContacts'; Value=0; Kind='DWord'
            Description='Stop using contacts for input suggestions'
            Note='Build-dependent. Cached names may persist.'
            Verify='Check contact suggestions in a test account.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableInputPersonalisation'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Personalization\Settings'; Name='AcceptedPrivacyPolicy'; Value=0; Kind='DWord'
            Description='Withdraw input personalisation consent'
            Note='Personalised typing suggestions may become less accurate.'
            Verify='Inspect inking and typing personalisation after signing in.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableTypingFeedback'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Input\TIPC'; Name='Enabled'; Value=0; Kind='DWord'
            Description='Reduce typing and inking feedback'
            Note='Build-dependent. Device policy may override the preference.'
            Verify='Inspect diagnostic input options.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableFeedbackRequests'; Type='Registry'; Risk='Compatibility'; Tier='Experimental'
            Path='HKCU:\Software\Microsoft\Siuf\Rules'; Name='NumberOfSIUFInPeriod'; Value=0; Kind='DWord'
            Description='Reduce Windows feedback requests'
            Note='Build-dependent. Managed devices may ignore this.'
            Verify='Inspect feedback frequency.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableClipboardHistory'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Clipboard'; Name='EnableClipboardHistory'; Value=0; Kind='DWord'
            Description='Disable clipboard history'
            Note='Unsaved history may be permanently lost.'
            Verify='Check Win+V.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableClipboardAutoUpload'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Clipboard'; Name='CloudClipboardAutomaticUpload'; Value=0; Kind='DWord'
            Description='Stop automatic clipboard upload'
            Note='Manual sharing may remain available.'
            Verify='Inspect the clipboard sync mode.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='DisableClipboardSync'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Clipboard'; Name='EnableCloudClipboard'; Value=0; Kind='DWord'
            Description='Turn off clipboard sync across devices'
            Note='Existing cloud data may remain.'
            Verify='Copy test text between two signed-in devices.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RestrictAppLocation'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location'; Name='Value'; Value='Deny'; Kind='String'
            Description='Deny location access for supported apps'
            Note='Weather and navigation may lose location access.'
            Verify='Inspect location permissions.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RestrictAppContacts'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts'; Name='Value'; Value='Deny'; Kind='String'
            Description='Deny contact access for supported apps'
            Note='Address lookup may fail.'
            Verify='Check contacts permissions and a messaging app.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RestrictAppCalendar'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments'; Name='Value'; Value='Deny'; Kind='String'
            Description='Deny calendar access for supported apps'
            Note='Meeting reminders may be affected.'
            Verify='Check calendar permissions.'
            MinBuild=22000; Restart='Unknown'
        }
        @{
            Id='RestrictAccountInfo'; Type='Registry'; Risk='Compatibility'; Tier='Advanced'
            Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userAccountInformation'; Name='Value'; Value='Deny'; Kind='String'
            Description='Deny account information access for supported apps'
            Note='Profile integration may break.'
            Verify='Inspect account information permissions.'
            MinBuild=22000; Restart='Unknown'
        }
    )
}
