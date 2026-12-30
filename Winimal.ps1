#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess,DefaultParameterSetName='Select')]
param(
    [Parameter(ParameterSetName='Select')][switch]$Apply,
    [Parameter(ParameterSetName='Select')][ValidateNotNullOrEmpty()][string[]]$Include,
    [Parameter(ParameterSetName='Select')][ValidateNotNullOrEmpty()][string[]]$Exclude,
    [Parameter(ParameterSetName='Select')][ValidateNotNullOrEmpty()][string[]]$Only,
    [Parameter(ParameterSetName='Select')][switch]$RemoveApps,
    [Parameter(ParameterSetName='Select')][switch]$DisableFeatures,
    [Parameter(ParameterSetName='Select')][Parameter(ParameterSetName='List')]
    [ValidateNotNullOrEmpty()][string]$Config,
    [Parameter(ParameterSetName='List',Mandatory)][switch]$List,
    [Parameter(ParameterSetName='Audit',Mandatory)][switch]$Audit,
    [Parameter(ParameterSetName='History',Mandatory)][switch]$History,
    [Parameter(ParameterSetName='Restore',Mandatory)][switch]$Restore,
    [Parameter(ParameterSetName='Compare',Mandatory)][switch]$Compare,
    [Parameter(ParameterSetName='Restore')][Parameter(ParameterSetName='Compare')]
    [ValidatePattern('\A[0-9]{8}-[0-9]{6}-[a-f0-9]{32}\z')][string]$RunId
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT -or -not [Environment]::Is64BitProcess) {
    throw 'Use 64-bit PowerShell on Windows 11.'
}
$os = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$build = [int]$os.CurrentBuildNumber
if ($build -lt 22000 -or $os.InstallationType -ne 'Client') { throw 'Windows 11 client required.' }
Import-Module (Join-Path $PSScriptRoot 'Modules/UI/UI.psm1') -Force
$common = @{WhatIf=[bool]$WhatIfPreference}
if ($PSBoundParameters.ContainsKey('Confirm')) { $common.Confirm = $PSBoundParameters['Confirm'] }
if ($Audit) { Show-WinimalAudit (Get-WinimalAudit); return }
if ($History) { Get-WinimalHistory | Select-Object Date,Status,ManualRecoveryPlanned,UserCount,Machine,RunId; return }
if ($Compare) {
    $run = Get-WinimalHistory | Where-Object {
        (-not $RunId -or $_.RunId -ceq $RunId) -and
        [IO.File]::Exists("$($_.Path)\before.json") -and [IO.File]::Exists("$($_.Path)\after.json")
    } | Select-Object -First 1
    if (-not $run) { throw 'No matching pair of audit snapshots.' }
    Show-WinimalComparison $run
    return
}
if (-not $Config) { $Config = Join-Path $PSScriptRoot 'Defaults.psd1' }
$catalogue = @(Get-WinimalCatalogue -Config $Config)
if ($List) {
    $catalogue | ForEach-Object { [pscustomobject]$_ } |
        Format-List Id,Category,Enabled,Risk,Description,Note,KeepIf,Recovery,Restart,MinBuild,Verify
    return
}
if ($Restore) { Invoke-WinimalRestore -Catalogue $catalogue -RunId $RunId @common; return }
if (-not @($PSBoundParameters.Keys | Where-Object { $_ -ne 'Config' }).Count) {
    Show-WinimalMenu $catalogue $build
    return
}
$selection = @(Get-WinimalSelection $catalogue -Include $Include -Exclude $Exclude -Only $Only -Build $build -RemoveApps:$RemoveApps -DisableFeatures:$DisableFeatures)
$plan = @(Get-WinimalPreview $selection)
Show-WinimalPlan $plan -Details
if (-not $Only) {
    if (-not $RemoveApps -and @($catalogue | Where-Object { $_.Enabled -and $_.Type -eq 'App' }).Count) {
        Write-Host 'Apps retained. Use -RemoveApps to opt in.'
    }
    if (-not $DisableFeatures -and @($catalogue | Where-Object { $_.Enabled -and $_.Type -eq 'Feature' }).Count) {
        Write-Host 'Optional features retained. Use -DisableFeatures to opt in.'
    }
}
if ($Apply -or $WhatIfPreference) {
    Invoke-WinimalApply $plan -RemoveApps:$RemoveApps -DisableFeatures:$DisableFeatures @common
}
