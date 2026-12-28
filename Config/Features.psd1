@{
    Tweaks = @(
        @{ Id='DisableXps'; Type='Feature'; Module='Debloat'; Name='Printing-XPSServices-Features'; Level='Custom'; Description='Microsoft XPS Document Writer'; Note='Optional feature disable, no payload removal, manual re-enable; may need reboot. Check workflow dependencies.'; MinBuild=22000 }
        @{ Id='DisableWorkFolders'; Type='Feature'; Module='Debloat'; Name='WorkFolders-Client'; Level='Custom'; Description='Work Folders client'; Note='Optional feature disable, no payload removal, manual re-enable; may need reboot. Check workflow dependencies.'; MinBuild=22000 }
    )
}
