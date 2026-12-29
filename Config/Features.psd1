@{
    Tweaks = @(
        @{ Id='DisableXps'; Type='Feature'; Risk='Compatibility'; Name='Printing-XPSServices-Features'; Description='Microsoft XPS Document Writer'; Note='Optional feature disable, no payload removal, manual re-enable; may need reboot. Check workflow dependencies.'; MinBuild=22000 }
        @{ Id='DisableWorkFolders'; Type='Feature'; Risk='Compatibility'; Name='WorkFolders-Client'; Description='Work Folders client'; Note='Optional feature disable, no payload removal, manual re-enable; may need reboot. Check workflow dependencies.'; MinBuild=22000 }
    )
}
