$script:allowedApps = @('Microsoft.MicrosoftSolitaireCollection','Microsoft.BingNews','Clipchamp.Clipchamp','Microsoft.BingWeather','Microsoft.MicrosoftOfficeHub','Microsoft.WindowsFeedbackHub','Microsoft.GamingApp','Microsoft.XboxGamingOverlay','Microsoft.YourPhone','Microsoft.Copilot')
function Invoke-WinimalApplication {
    [CmdletBinding(SupportsShouldProcess)]
    param([hashtable]$Context,[hashtable]$Tweak,[switch]$RemoveApps)

    $lock = $null
    try {
        if ($Tweak.Type -ne 'App') { throw 'Unexpected tweak type.' }
        if ($tweak.Name -notin $allowedApps) { throw 'Package not on the exact-name removal allowlist.' }
        if (-not $RemoveApps) { Write-WinimalLog $Context "$($tweak.Id): requires -RemoveApps; no removal selected" WARN; return }
        if ($Context.Scope -ne 'User') { throw 'App removal requires User scope.' }
        if ($PSVersionTable.PSEdition -ne 'Desktop') { throw 'App removal requires Windows PowerShell 5.1.' }
        $packages = @(Get-WinimalPackage $tweak.Name)
        if (-not $packages.Count) { Write-WinimalLog $Context "$($tweak.Id): absent or protected"; return }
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
                $Context.Changed++
                Write-WinimalLog $Context "$($tweak.Id): removed"
            }
        }
    } catch { Write-WinimalLog $Context "$($Tweak.Id): $($_.Exception.Message)" ERROR }
    finally { if ($lock) { $lock.Dispose() } }
}


function Get-WinimalPackage {
    param([string]$Name)
    @(Get-AppxPackage -Name $Name -ErrorAction Stop | Where-Object { $_.Name -eq $Name -and -not $_.IsFramework -and -not $_.NonRemovable -and -not $_.IsResourcePackage })
}
