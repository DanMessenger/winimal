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
        @{
            Id='DisableTelnet'; Type='Feature'; Risk='Compatibility'; Tier='Advanced'; Name='TelnetClient'
            Description='Telnet Client'
            Note='Check dependencies first. Manual re-enable may require a restart.'
            KeepIf='You connect to equipment using Telnet.'
            Verify='Check the state of TelnetClient after any pending restart.'
            MinBuild=22000; Restart='PossibleReboot'
        }
        @{
            Id='DisableTftp'; Type='Feature'; Risk='Compatibility'; Tier='Advanced'; Name='TFTP'
            Description='TFTP client'
            Note='Check dependencies first. Manual re-enable may require a restart.'
            KeepIf='You transfer firmware or configuration files using TFTP.'
            Verify='Check the state of TFTP after any pending restart.'
            MinBuild=22000; Restart='PossibleReboot'
        }
        @{
            Id='DisableSimpleTcp'; Type='Feature'; Risk='Compatibility'; Tier='Advanced'; Name='SimpleTCP'
            Description='Simple TCP/IP Services'
            Note='Check dependencies first. Manual re-enable may require a restart.'
            KeepIf='You run legacy network diagnostics or test services.'
            Verify='Check the state of SimpleTCP after any pending restart.'
            MinBuild=22000; Restart='PossibleReboot'
        }
        @{
            Id='DisableDirectPlay'; Type='Feature'; Risk='Compatibility'; Tier='Advanced'; Name='DirectPlay'
            Description='DirectPlay'
            Note='Check dependencies first. Manual re-enable may require a restart.'
            KeepIf='You play older games that rely on DirectPlay.'
            Verify='Check the state of DirectPlay after any pending restart.'
            MinBuild=22000; Restart='PossibleReboot'
        }
        @{
            Id='DisableProjFs'; Type='Feature'; Risk='Compatibility'; Tier='Advanced'; Name='Client-ProjFS'
            Description='Projected File System'
            Note='Check dependencies first. Manual re-enable may require a restart.'
            KeepIf='You use virtualised repositories or file providers.'
            Verify='Check the state of Client-ProjFS after any pending restart.'
            MinBuild=22000; Restart='PossibleReboot'
        }
        @{
            Id='DisableNfsClient'; Type='Feature'; Risk='Compatibility'; Tier='Advanced'; Name='ServicesForNFS-ClientOnly'
            Description='Client for NFS'
            Note='Check dependencies first. Manual re-enable may require a restart.'
            KeepIf='You mount NFS network shares.'
            Verify='Check the state of ServicesForNFS-ClientOnly after any pending restart.'
            MinBuild=22000; Restart='PossibleReboot'
        }
        @{
            Id='DisableTiffFilter'; Type='Feature'; Risk='Compatibility'; Tier='Advanced'; Name='TIFFIFilter'
            Description='Windows TIFF IFilter'
            Note='Check dependencies first. Manual re-enable may require a restart.'
            KeepIf='You search scanned TIFF documents by content.'
            Verify='Check the state of TIFFIFilter after any pending restart.'
            MinBuild=22000; Restart='PossibleReboot'
        }
        @{
            Id='DisablePrintToPdf'; Type='Feature'; Risk='Compatibility'; Tier='Advanced'; Name='Printing-PrintToPDFServices-Features'
            Description='Microsoft Print to PDF'
            Note='Check dependencies first. Manual re-enable may require a restart.'
            KeepIf='You print documents to PDF.'
            Verify='Check the state of Printing-PrintToPDFServices-Features after any pending restart.'
            MinBuild=22000; Restart='PossibleReboot'
        }
    )
}
