#Requires -Version 5.1
# Private, elevated Windows PowerShell entry point. Never read the caller's
# history, arbitrary command text, registry paths or backup locations.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('\A[0-9]{8}-[0-9]{6}-[a-f0-9]{32}\z')][string]$RunId,
    [Parameter(Mandatory)][ValidatePattern('\AS-1-[0-9-]+\z')][string]$Sid,
    [Parameter(Mandatory)][ValidateSet('Apply','Restore')][string]$Action,
    [switch]$LongPaths,[switch]$DisableXps,[switch]$DisableWorkFolders,[switch]$DisableFeatures,
    [switch]$DisableTelnet,[switch]$DisableTftp,[switch]$DisableSimpleTcp,[switch]$DisableDirectPlay,
    [switch]$DisableProjFs,[switch]$DisableNfsClient,[switch]$DisableTiffFilter,[switch]$DisablePrintToPdf
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'Core.psm1') -Force
$os = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
if (-not [Environment]::Is64BitProcess -or $PSVersionTable.PSEdition -ne 'Desktop' -or
    $os.InstallationType -ne 'Client' -or [int]$os.CurrentBuildNumber -lt 22000) { throw 'Unsupported host.' }
$mode = if ($Action -eq 'Restore') { 'Rollback' } else { 'Apply' }
$ctx = New-WinimalContext $mode -Scope Machine
Assert-WinimalScope $ctx
if ($ctx.Sid -cne $Sid) { exit 32 }
$ctx.HoldLock = $Action -eq 'Apply'
$catalogue = @(Get-WinimalCatalogue | Where-Object { (Get-WinimalScope $_) -eq 'Machine' })
# A reserved exit range distinguishes success from host startup failures.
# Four count bits, then backup, reboot and failure flags.
$result = 1024
try {
    if ($Action -eq 'Restore') {
        $registry = @($catalogue | Where-Object Type -eq Registry)
        Restore-WinimalRun $ctx $RunId $registry -Confirm:$false
    } else {
        $ctx.RunId = $RunId
        $ids = @(if ($LongPaths) { 'LongPaths' }
                 if ($DisableXps) { 'DisableXps' }
                 if ($DisableWorkFolders) { 'DisableWorkFolders' }
                 if ($DisableTelnet) { 'DisableTelnet' }
                 if ($DisableTftp) { 'DisableTftp' }
                 if ($DisableSimpleTcp) { 'DisableSimpleTcp' }
                 if ($DisableDirectPlay) { 'DisableDirectPlay' }
                 if ($DisableProjFs) { 'DisableProjFs' }
                 if ($DisableNfsClient) { 'DisableNfsClient' }
                 if ($DisableTiffFilter) { 'DisableTiffFilter' }
                 if ($DisablePrintToPdf) { 'DisablePrintToPdf' })
        if (-not $ids.Count) { throw 'No machine settings requested.' }
        $selected = @(Get-WinimalSelection $catalogue -Only $ids -DisableFeatures:$DisableFeatures -Build $os.CurrentBuildNumber)
        foreach ($t in $selected | Sort-Object Type -Descending) {
            if ($t.Type -eq 'Registry') { Invoke-WinimalRegistryTweak $ctx $t -Confirm:$false }
            else { Invoke-WinimalFeature $ctx $t -DisableFeatures:$DisableFeatures -Confirm:$false }
            if ($ctx.Errors) { break }
        }
        $result += $ctx.Changed
        if ($ctx.Sequence) { $result += 16 }
        if ($ctx.Reboot) { $result += 32 }
    }
    if ($ctx.Errors) { $result += 64 }
} finally {
    if ($ctx.SessionLock) { $ctx.SessionLock.Dispose() }
}
exit $result
