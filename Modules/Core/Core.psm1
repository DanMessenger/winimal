Set-StrictMode -Version Latest
. (Join-Path $PSScriptRoot 'Scope.ps1')
. (Join-Path $PSScriptRoot 'Journal.ps1')

function New-WinimalContext {
    [CmdletBinding()]
    param([ValidateSet('Apply','Audit','Rollback')][string]$Mode, [string]$StateRoot, [ValidateSet('User','Machine')][string]$Scope='User')
    $Scope = if ($Scope -eq 'Machine') { 'Machine' } else { 'User' }
    $protected = $Scope -eq 'Machine' -or (Test-WinimalAdmin)
    if ($protected -and $StateRoot) { throw 'Custom protected journal root refused.' }
    if (-not $StateRoot) { $StateRoot = Get-WinimalRoot $Scope }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    @{
        Mode=$Mode; Scope=$Scope; StateRoot=$StateRoot; Sid=$identity.User.Value; Protected=$protected
        Computer=[Environment]::MachineName; RunId=('{0}-{1}' -f (Get-Date -Format 'yyyyMMdd-HHmmss'), [guid]::NewGuid().ToString('N'))
        RunPath=$null; Errors=0; Changed=0; Quiet=$false; Reboot=$false; Sequence=0; HoldLock=$false; SessionLock=$null
    }
}

function Write-WinimalLog {
    param([hashtable]$Context,[string]$Message,[ValidateSet('INFO','WARN','ERROR')][string]$Level='INFO')
    $line = '{0:yyyy-MM-dd HH:mm:ss} [{1}] {2}' -f (Get-Date),$Level,$Message
    if (-not $Context.Quiet -or $Level -eq 'ERROR') { Write-Host $line }
    if ($Level -eq 'ERROR') { $Context.Errors++ }
    if ($Context.RunPath -and -not $WhatIfPreference -and $Context.Mode -eq 'Apply') {
        Assert-WinimalScope $Context
        Assert-WinimalPath $Context (Join-Path $Context.RunPath 'run.log')
        Add-Content -LiteralPath (Join-Path $Context.RunPath 'run.log') -Value $line -Encoding UTF8 -ErrorAction Stop
    }
}

. (Join-Path $PSScriptRoot '../Registry/Registry.ps1')
. (Join-Path $PSScriptRoot '../Applications/Applications.ps1')
. (Join-Path $PSScriptRoot '../Features/Features.ps1')
. (Join-Path $PSScriptRoot 'Selection.ps1')
function Get-WinimalRunId {
    param([hashtable]$Context)
    Assert-WinimalScope $Context
    Assert-WinimalPath $Context $Context.StateRoot
    if ([IO.Directory]::Exists($Context.StateRoot)) {
        Get-ChildItem -LiteralPath $Context.StateRoot -Directory -ErrorAction Stop |
            Where-Object { $_.Name -cmatch '\A[0-9]{8}-[0-9]{6}-[a-f0-9]{32}\z' -and -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } |
            Sort-Object Name -Descending | Select-Object -ExpandProperty Name
    }
}

Export-ModuleMember -Function New-WinimalContext,Write-WinimalLog,Initialize-WinimalJournal,Get-WinimalRegistryState,Test-WinimalStateEqual,Invoke-WinimalRegistryTweak,Restore-WinimalRun,Get-WinimalScope,Assert-WinimalScope,Open-WinimalLock,Test-WinimalAdmin,Get-WinimalRunId,Get-WinimalCatalogue,Get-WinimalSelection,Get-WinimalPreview,Invoke-WinimalApplication,Invoke-WinimalFeature,Assert-WinimalPath,Write-WinimalFile
