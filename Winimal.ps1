#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess,DefaultParameterSetName='Select')]
param(
    [Parameter(ParameterSetName='Select')][switch]$Apply,
    [Parameter(ParameterSetName='Select')][ValidateNotNullOrEmpty()][string[]]$Include,
    [Parameter(ParameterSetName='Select')][ValidateNotNullOrEmpty()][string[]]$Exclude,
    [Parameter(ParameterSetName='Select')][ValidateNotNullOrEmpty()][string[]]$Only,
    [Parameter(ParameterSetName='Select')][switch]$RemoveApps,
    [Parameter(ParameterSetName='Select')][switch]$DisableFeatures,
    [Parameter(ParameterSetName='Select')][Parameter(ParameterSetName='List')][Parameter(ParameterSetName='Compatibility')][Parameter(ParameterSetName='CompareConfig',Mandatory)]
    [ValidateNotNullOrEmpty()][string]$Config,
    [Parameter(ParameterSetName='CompareConfig',Mandatory)][switch]$CompareConfig,
    [Parameter(ParameterSetName='List',Mandatory)][switch]$List,
    [Parameter(ParameterSetName='Guide',Mandatory)][ValidateNotNullOrEmpty()][string]$Guide,
    [Parameter(ParameterSetName='Compatibility',Mandatory)][switch]$Compatibility,
    [Parameter(ParameterSetName='Audit',Mandatory)][switch]$Audit,
    [Parameter(ParameterSetName='Inventory',Mandatory)]
    [ValidateSet('Apps','Startup','Services','Tasks','Storage','Power')][string]$Inventory,
    [Parameter(ParameterSetName='Audit')][ValidateRange(1,20)][int]$Samples=1,
    [Parameter(ParameterSetName='Audit')][ValidateRange(0,600)][int]$SettleSeconds=0,
    [Parameter(ParameterSetName='Audit')][Parameter(ParameterSetName='Select')]
    [ValidateSet('Unspecified','Idle','Typical','Busy')][string]$Workload='Unspecified',
    [Parameter(ParameterSetName='History',Mandatory)][switch]$History,
    [Parameter(ParameterSetName='RecoveryGuide',Mandatory)][switch]$RecoveryGuide,
    [Parameter(ParameterSetName='Restore',Mandatory)][switch]$Restore,
    [Parameter(ParameterSetName='Compare',Mandatory)][switch]$Compare,
    [Parameter(ParameterSetName='Restore')][Parameter(ParameterSetName='Compare')][Parameter(ParameterSetName='RecoveryGuide')]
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
if ($Guide) {
    $guides = (Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot 'Docs/Guides.psd1') -ErrorAction Stop).Items
    if ($Guide -eq 'List') {
        $guides | ForEach-Object { [pscustomobject]$_ } | Select-Object Id,Location
        return
    }
    $item = @($guides | Where-Object { $_.Id -eq $Guide })
    if ($item.Count -ne 1) { throw 'Unknown guide. Use -Guide List for available IDs.' }
    Write-Host "Manual setting | $($item[0].Location)"
    Write-Host $item[0].Action
    Write-Host 'Record the previous setting first. Winimal cannot restore manual changes.'
    return
}
if ($Inventory) {
    Get-WinimalInventory -Report (Get-WinimalAudit) -Inventory $Inventory
    return
}
if ($Audit) {
    Measure-WinimalAudit -Samples $Samples -SettleSeconds $SettleSeconds -Workload $Workload
    return
}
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
if ($RecoveryGuide) {
    Show-WinimalRecoveryGuide -Catalogue $catalogue -RunId $RunId
    return
}
if ($Compatibility) {
    $evidence = Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot 'Docs/Compatibility.psd1')
    Get-WinimalCompatibility $catalogue $build $os.EditionID $evidence.Results
    return
}
if ($CompareConfig) {
    Compare-WinimalConfig $catalogue @(Get-WinimalCatalogue) $build
    return
}
if ($List) {
    $catalogue | ForEach-Object { [pscustomobject]$_ } |
        Format-List Id,Category,Tier,Enabled,Risk,Description,Note,KeepIf,Recovery,Restart,MinBuild,Verify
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
    Invoke-WinimalApply $plan -RemoveApps:$RemoveApps -DisableFeatures:$DisableFeatures -Workload $Workload @common
}
