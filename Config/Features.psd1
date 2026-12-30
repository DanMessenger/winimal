@{
    Tweaks = @(
        @{
            Id='DisableXps'; Type='Feature'; Risk='Compatibility'; Name='Printing-XPSServices-Features'
            Description='Microsoft XPS Document Writer'
            Note='Disables the feature if enabled and keeps its payload.'
            KeepIf='You print documents to XPS.'
            Verify='Check the optional feature state and XPS printer list after any required reboot.'
            MinBuild=22000; Restart='PossibleReboot'
        }
        @{
            Id='DisableWorkFolders'; Type='Feature'; Risk='Compatibility'; Name='WorkFolders-Client'
            Description='Work Folders client'
            Note='Disables the feature if enabled and keeps its payload.'
            KeepIf='You sync work files with Work Folders.'
            Verify='Check the feature state and Work Folders availability in a test account.'
            MinBuild=22000; Restart='PossibleReboot'
        }
    )
}
