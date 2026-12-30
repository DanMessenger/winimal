$script:allowedFeatures = @{
    DisableXps='Printing-XPSServices-Features'
    DisableWorkFolders='WorkFolders-Client'
    DisableTelnet='TelnetClient'
    DisableTftp='TFTP'
    DisableSimpleTcp='SimpleTCP'
    DisableDirectPlay='DirectPlay'
    DisableProjFs='Client-ProjFS'
    DisableNfsClient='ServicesForNFS-ClientOnly'
    DisableTiffFilter='TIFFIFilter'
    DisablePrintToPdf='Printing-PrintToPDFServices-Features'
}
function Invoke-WinimalFeature {
    [CmdletBinding(SupportsShouldProcess)]
    param([hashtable]$Context,[hashtable]$Tweak,[switch]$DisableFeatures)

    $lock = $null
    try {
        if ($Tweak.Type -ne 'Feature') { throw 'Unexpected tweak type.' }
        if (-not $script:allowedFeatures.ContainsKey($tweak.Id) -or $tweak.Name -ne $script:allowedFeatures[$tweak.Id]) {
            throw 'Feature not on the disable allowlist.'
        }
        if (-not $DisableFeatures) { Write-WinimalLog $Context "$($tweak.Id): requires -DisableFeatures; no disable selected" WARN; return }
        if ($Context.Scope -ne 'Machine') { throw 'Optional features require Machine scope.' }
        if ($PSVersionTable.PSEdition -ne 'Desktop') { throw 'Feature operations require Windows PowerShell 5.1.' }
        Write-WinimalLog $Context "$($tweak.Id): feature state checked on apply; manual re-enable only" WARN
        # DISM queries write diagnostic logs. Skip even queries during preview and audit.
        if ($Context.Mode -eq 'Audit') { return }
        if ($PSCmdlet.ShouldProcess($tweak.Name,'Disable optional feature without removing payload or restarting')) {
            Assert-WinimalScope $Context
            $lock = Open-WinimalLock $Context -Create
            # Some optional components do not ship on every edition.
            if (-not $Context.ContainsKey('FeatureNames')) {
                $Context.FeatureNames = @(Get-WindowsOptionalFeature -Online -ErrorAction Stop | Select-Object -ExpandProperty FeatureName)
                if (-not $Context.FeatureNames.Count) { throw 'Empty feature inventory.' }
            }
            if ($tweak.Name -notin $Context.FeatureNames) {
                Write-WinimalLog $Context "$($tweak.Id): unavailable on this installation" WARN
                return
            }
            $feature = Get-WindowsOptionalFeature -Online -FeatureName $tweak.Name -ErrorAction Stop
            if ($feature.State.ToString() -in @('Disabled','DisabledWithPayloadRemoved','DisablePending')) {
                Write-WinimalLog $Context "$($tweak.Id): already disabled/pending"
                if ($feature.State.ToString() -eq 'DisablePending') { $Context.Reboot=$true }
                return
            }
            if ($feature.State.ToString() -ne 'Enabled') { throw "Unexpected feature state: $($feature.State). Reboot/review manually." }
            Initialize-WinimalJournal $Context
            Write-WinimalLog $Context "$($tweak.Id) [$($tweak.Name)] original state: Enabled. Requesting disable."
            $result = Disable-WindowsOptionalFeature -Online -FeatureName $tweak.Name -NoRestart -ErrorAction Stop
            if ($result.RestartNeeded) { $Context.Reboot=$true }
            $verified = Get-WindowsOptionalFeature -Online -FeatureName $tweak.Name -ErrorAction Stop
            if ($verified.State.ToString() -notin @('Disabled','DisabledWithPayloadRemoved','DisablePending')) { throw 'Feature disable did not verify.' }
            if ($verified.State.ToString() -eq 'DisablePending') { $Context.Reboot=$true }
            $Context.Changed++
            Write-WinimalLog $Context "$($tweak.Id) [$($tweak.Name)] verified state: $($verified.State)"
        }
    } catch { Write-WinimalLog $Context "$($Tweak.Id): $($_.Exception.Message)" ERROR }
    finally { if ($lock) { $lock.Dispose() } }
}
