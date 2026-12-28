Set-StrictMode -Version Latest
Import-Module (Join-Path $PSScriptRoot '../Core/Core.psm1') -ErrorAction Stop

function Invoke-WinimalDebloat {
    [CmdletBinding(SupportsShouldProcess)]
    param([hashtable]$Context,[array]$Tweaks,[switch]$RemoveApps,[switch]$DisableFeatures)
    $allowedApps = @('Microsoft.MicrosoftSolitaireCollection','Microsoft.BingNews','Clipchamp.Clipchamp','Microsoft.BingWeather','Microsoft.MicrosoftOfficeHub','Microsoft.WindowsFeedbackHub','Microsoft.GamingApp','Microsoft.XboxGamingOverlay','Microsoft.YourPhone','Microsoft.Copilot')
    $allowedFeatures = @('Printing-XPSServices-Features','WorkFolders-Client')
    foreach ($tweak in $Tweaks) {
        if ($tweak.Type -eq 'Registry') {
            Invoke-WinimalRegistryTweak -Context $Context -Tweak $tweak -WhatIf:$WhatIfPreference -Confirm:$false
            continue
        }
        $lock = $null
        try {
            if ($tweak.Type -eq 'App') {
                if ($tweak.Name -notin $allowedApps) { throw 'Package not on the exact-name removal allowlist.' }
                if (-not $RemoveApps) { Write-WinimalLog $Context "$($tweak.Id): requires -RemoveApps; no removal selected" WARN; continue }
                if ($Context.Scope -ne 'User') { throw 'App removal requires User scope.' }
                if ($PSVersionTable.PSEdition -ne 'Desktop') { throw 'App removal requires Windows PowerShell 5.1.' }
                $packages = @(Get-AppxPackage -Name $tweak.Name -ErrorAction Stop | Where-Object { $_.Name -eq $tweak.Name -and -not $_.IsFramework -and -not $_.NonRemovable -and -not $_.IsResourcePackage })
                if (-not $packages.Count) { Write-WinimalLog $Context "$($tweak.Id): absent or protected"; continue }
                foreach ($package in $packages) {
                    Write-WinimalLog $Context "$($tweak.Id): installed; removal may lose app data" WARN
                    if ($Context.Mode -ne 'Audit' -and $PSCmdlet.ShouldProcess($package.PackageFullName,'Remove current-user Appx package; manual reinstall only')) {
                        if (-not $lock) { $lock = Open-WinimalLock $Context -Create }
                        Initialize-WinimalJournal $Context
                        Write-WinimalLog $Context "Removing $($package.PackageFullName); no automatic rollback"
                        Remove-AppxPackage -Package $package.PackageFullName -ErrorAction Stop -WhatIf:$false -Confirm:$false
                        if (Get-AppxPackage -Name $tweak.Name -ErrorAction Stop | Where-Object PackageFullName -EQ $package.PackageFullName) {
                            throw 'Removal did not verify.'
                        }
                        Write-WinimalLog $Context "$($tweak.Id): removed"
                    }
                }
            } elseif ($tweak.Type -eq 'Feature') {
                if ($tweak.Name -notin $allowedFeatures) { throw 'Feature not on the disable allowlist.' }
                if (-not $DisableFeatures) { Write-WinimalLog $Context "$($tweak.Id): requires -DisableFeatures; no disable selected" WARN; continue }
                if ($Context.Scope -ne 'Machine') { throw 'Optional features require Machine scope.' }
                if ($PSVersionTable.PSEdition -ne 'Desktop') { throw 'Feature operations require Windows PowerShell 5.1.' }
                Write-WinimalLog $Context "$($tweak.Id): feature state checked on apply; manual re-enable only" WARN
                # DISM queries write diagnostic logs. Skip even queries during preview and audit.
                if ($Context.Mode -eq 'Audit') { continue }
                if ($PSCmdlet.ShouldProcess($tweak.Name,'Disable optional feature without removing payload or restarting')) {
                    Assert-WinimalScope $Context
                    $lock = Open-WinimalLock $Context -Create
                    $feature = Get-WindowsOptionalFeature -Online -FeatureName $tweak.Name -ErrorAction Stop
                    if ($feature.State.ToString() -in @('Disabled','DisabledWithPayloadRemoved','DisablePending')) {
                        Write-WinimalLog $Context "$($tweak.Id): already disabled/pending"
                        if ($feature.State.ToString() -eq 'DisablePending') { $Context.Reboot=$true }
                        continue
                    }
                    if ($feature.State.ToString() -ne 'Enabled') { throw "Unexpected feature state: $($feature.State). Reboot/review manually." }
                    Initialize-WinimalJournal $Context
                    Write-WinimalLog $Context "Disabling $($tweak.Name); manual re-enable only"
                    $result = Disable-WindowsOptionalFeature -Online -FeatureName $tweak.Name -NoRestart -ErrorAction Stop
                    if ($result.RestartNeeded) { $Context.Reboot=$true }
                    $verified = Get-WindowsOptionalFeature -Online -FeatureName $tweak.Name -ErrorAction Stop
                    if ($verified.State.ToString() -notin @('Disabled','DisabledWithPayloadRemoved','DisablePending')) { throw 'Feature disable did not verify.' }
                    if ($verified.State.ToString() -eq 'DisablePending') { $Context.Reboot=$true }
                    Write-WinimalLog $Context "$($tweak.Id): disabled or pending"
                }
            } else { throw "Unknown tweak type: $($tweak.Type)" }
        } catch { Write-WinimalLog $Context "$($tweak.Id): $($_.Exception.Message)" ERROR }
        finally { if ($lock) { $lock.Dispose() } }
    }
}
Export-ModuleMember -Function Invoke-WinimalDebloat
