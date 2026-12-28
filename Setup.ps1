#Requires -Version 5.1
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('User','Machine')][string]$Scope='User',
    [ValidateSet('Debloat','Optimise','All')][string]$Module='All',
    [ValidateSet('Conservative','Balanced','Minimal','Custom')][Alias('Profile')][string]$ProfileName='Conservative',
    [ValidateNotNullOrEmpty()][string[]]$Tweaks,
    [switch]$Apply,
    [switch]$Audit,
    [switch]$ListTweaks,
    [switch]$SaveAudit,
    [ValidateNotNullOrEmpty()][string]$Compare,
    [ValidateNotNullOrEmpty()][string]$Rollback,
    [switch]$RemoveApps,
    [switch]$DisableFeatures
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$interactive = $PSBoundParameters.Count -eq 0
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) { throw 'Windows only.' }
if (-not [Environment]::Is64BitProcess) { throw 'Use 64-bit PowerShell.' }
$os = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
if ([int]$os.CurrentBuildNumber -lt 22000 -or $os.InstallationType -ne 'Client') { throw 'Windows 11 client required.' }

if ($Apply -and ($Audit -or $Compare -or $SaveAudit -or $ListTweaks)) { throw 'Choose apply or read-only/catalogue operations.' }
if ($Rollback -and ($Apply -or $Audit -or $Compare -or $SaveAudit -or $ListTweaks -or $Tweaks -or $RemoveApps -or $DisableFeatures -or $PSBoundParameters.ContainsKey('ProfileName') -or $PSBoundParameters.ContainsKey('Module'))) { throw 'Use -Rollback independently.' }
if ($Tweaks -and $PSBoundParameters.ContainsKey('ProfileName') -and $ProfileName -ne 'Custom') { throw '-Tweaks requires -Profile Custom (or omit -Profile).' }
if ($Tweaks) { $ProfileName='Custom' }
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$auditRoot = Join-Path $env:LOCALAPPDATA 'Winimal\Audits'
foreach ($name in @('Core','Debloat','Optimise','Audit')) {
    Import-Module (Join-Path $PSScriptRoot "Modules/$name/$name.psm1") -ErrorAction Stop
}
# The configuration files are trusted code-adjacent inputs; review any edits.
$catalogue = @(
    foreach ($file in @(Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'Config') -Filter '*.psd1' -File | Sort-Object Name)) {
        $config = Import-PowerShellDataFile -LiteralPath $file.FullName
        foreach ($entry in $config.Tweaks) { $entry }
    }
)
if (@($catalogue | Group-Object { $_.Id } | Where-Object Count -GT 1).Count) { throw 'Duplicate tweak ID.' }
$registry = @($catalogue | Where-Object { $_.Type -eq 'Registry' })
if (@($registry | Group-Object { "$($_.Path)|$($_.Name)" } | Where-Object Count -GT 1).Count) { throw 'Duplicate registry target.' }

function Get-SelectedTweak {
    param([string]$SelectedProfile,[string]$SelectedModule,[string[]]$ExplicitIds)
    $profileData = Import-PowerShellDataFile (Join-Path $PSScriptRoot "Profiles/$SelectedProfile.psd1")
    $ids = if ($ExplicitIds) { $ExplicitIds } else { $profileData.Tweaks }
    if (@($ids | Group-Object | Where-Object Count -GT 1).Count) { throw "Duplicate selected tweak ID." }
    foreach ($id in $ids) {
        $match = @($catalogue | Where-Object { $_.Id -eq $id })
        if ($match.Count -ne 1) { throw "Unknown or ambiguous tweak: $id" }
        if ($SelectedModule -ne 'All' -and $match[0].Module -ne $SelectedModule) { continue }
        if ([int]$os.CurrentBuildNumber -lt $match[0].MinBuild) { Write-Warning "Unsupported build for $id; skipped."; continue }
        $match[0]
    }
}

function Invoke-WinimalSelection {
    param([string]$Selection,[string]$SelectedProfile,[string]$Mode,[bool]$Preview,[string[]]$ExplicitIds,[bool]$Apps,[bool]$Features)
    $selected = @(foreach ($item in Get-SelectedTweak $SelectedProfile $Selection $ExplicitIds) {
        if ((Get-WinimalScope $item) -eq $Scope) { $item }
        elseif ($ExplicitIds) { throw "$($item.Id) requires -Scope $(Get-WinimalScope $item). Split selections by scope." }
        else { Write-Warning "$($item.Id) skipped. Requires -Scope $(Get-WinimalScope $item)." }
    })
    if (-not $selected.Count) { throw 'No tweaks match the selected profile/module.' }
    $context = New-WinimalContext -Mode $Mode -Scope $Scope
    $context.HoldLock = $true
    if ($Mode -eq 'Apply' -and -not $Preview) { Assert-WinimalScope $context }
    Write-WinimalLog $context "Winimal v0.2.1 | $Scope | $Selection | $SelectedProfile | $Mode | Preview=$Preview | Account=$($identity.Name)"
    try {
        $debloat = @($selected | Where-Object { $_.Module -eq 'Debloat' })
        $optimise = @($selected | Where-Object { $_.Module -eq 'Optimise' })
        if ($debloat.Count) { Invoke-WinimalDebloat -Context $context -Tweaks $debloat -RemoveApps:$Apps -DisableFeatures:$Features -WhatIf:$Preview -Confirm:$false }
        if ($optimise.Count) { Invoke-WinimalOptimise -Context $context -Tweaks $optimise -WhatIf:$Preview -Confirm:$false }
    } catch { Write-WinimalLog $context $_.Exception.Message ERROR }
    finally { if ($context.SessionLock) { $context.SessionLock.Dispose() } }
    Write-WinimalLog $context "Finished. Errors=$($context.Errors); pending feature restart=$($context.Reboot). Sign out/in if shell settings need refresh."
    if ($context.RunPath) { Write-Host "Rollback identifier: $($context.RunId)" }
    return ($context.Errors -eq 0)
}

function Invoke-WinimalRestore {
    param([string]$Id,[bool]$Preview)
    $context = New-WinimalContext -Mode Rollback -Scope $Scope
    Restore-WinimalRun -Context $context -RunId $Id -AllowedTweaks $registry -WhatIf:$Preview -Confirm:$false
    Write-WinimalLog $context "Rollback finished. Errors=$($context.Errors)"
    return ($context.Errors -eq 0)
}

function Invoke-WinimalAuditReport {
    [CmdletBinding(SupportsShouldProcess)]
    param([switch]$Save,[string]$Baseline)
    $report = Get-WinimalAudit
    Show-WinimalAudit $report
    if ($Baseline) {
        $before = Get-Content -LiteralPath $Baseline -Raw -ErrorAction Stop | ConvertFrom-Json
        Compare-WinimalAudit -Before $before -After $report | Format-Table -AutoSize | Out-Host
    }
    if ($Save) {
        $filename = '{0}-{1}.json' -f (Get-Date -Format 'yyyyMMdd-HHmmss'),[guid]::NewGuid().ToString('N')
        $destination = Join-Path $auditRoot $filename
        if ($PSCmdlet.ShouldProcess($destination,'Save private audit snapshot')) {
            if (Test-WinimalAdmin) { throw 'Save audit snapshots from a standard console.' }
            New-Item -Path $auditRoot -ItemType Directory -Force -ErrorAction Stop | Out-Null
            $report | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $destination -Encoding UTF8 -ErrorAction Stop
            Write-Host "Audit snapshot: $destination"
        }
    }
}

if ($ListTweaks) {
    $catalogue | ForEach-Object { [pscustomobject]$_ } | Sort-Object Module,Level,Id | Select-Object Id,Module,Type,Level,Description,Note | Format-Table -Wrap -AutoSize
    return
}
if ($Rollback) {
    if (-not $WhatIfPreference -and -not $PSCmdlet.ShouldProcess($Rollback,'Restore journaled registry values')) { return }
    if (-not (Invoke-WinimalRestore $Rollback ([bool]$WhatIfPreference))) { exit 1 }
    return
}
if ($Audit -or $Compare -or $SaveAudit) {
    Invoke-WinimalAuditReport -Save:$SaveAudit -Baseline $Compare -WhatIf:$WhatIfPreference
    if (-not (Invoke-WinimalSelection $Module $ProfileName Audit $false $Tweaks ([bool]$RemoveApps) ([bool]$DisableFeatures))) { exit 1 }
    return
}
if (-not $interactive) {
    $mode = if ($Apply -or $WhatIfPreference) { 'Apply' } else { 'Audit' }
    if ($mode -eq 'Apply' -and -not $WhatIfPreference -and -not $PSCmdlet.ShouldProcess("$ProfileName / $Module",'Apply selected tweaks')) { return }
    if (-not (Invoke-WinimalSelection $Module $ProfileName $mode ([bool]$WhatIfPreference) $Tweaks ([bool]$RemoveApps) ([bool]$DisableFeatures))) { exit 1 }
    return
}

while ($true) {
    Write-Host ''
    Write-Host "Winimal v0.2.1 | Scope $Scope" -ForegroundColor Cyan
    Write-Host '[1] Debloat  [2] Optimise  [3] All  [4] Audit'
    Write-Host '[5] Save audit  [6] Rollback  [7] List tweaks  [8] Switch scope  [0] Exit'
    $choice = Read-Host 'Select'
    if ($choice -eq '0') { break }
    try {
        if ($choice -eq '8') {
            $Scope = if ($Scope -eq 'User') { 'Machine' } else { 'User' }
            continue
        }
        if ($choice -eq '4') { Invoke-WinimalAuditReport; continue }
        if ($choice -eq '5') { Invoke-WinimalAuditReport -Save; continue }
        if ($choice -eq '7') { $catalogue | ForEach-Object { [pscustomobject]$_ } | Sort-Object Module,Level,Id | Select-Object Id,Module,Type,Level,Description,Note | Format-Table -Wrap -AutoSize | Out-Host; continue }
        if ($choice -eq '6') {
            Get-WinimalRunId (New-WinimalContext Rollback -Scope $Scope) | Write-Host
            $id = Read-Host 'Run identifier (blank to cancel)'
            if (-not $id) { continue }
            if ((Invoke-WinimalRestore $id $true) -and (Read-Host 'Type RESTORE to apply') -ceq 'RESTORE') { $null = Invoke-WinimalRestore $id $false }
            continue
        }
        $selection = switch ($choice) { '1' {'Debloat'} '2' {'Optimise'} '3' {'All'} default {$null} }
        if (-not $selection) { continue }
        $p = Read-Host 'Profile: Conservative (default), Balanced, Minimal, Custom'
        if (-not $p) { $p='Conservative' }
        if ($p -notin @('Conservative','Balanced','Minimal','Custom')) { Write-Warning 'Unknown profile.'; continue }
        $apps = $false; $features = $false
        if ($selection -ne 'Optimise') {
            if ($Scope -eq 'User') { $apps = (Read-Host 'Current-user app removal can delete data; type REMOVE to opt in') -ceq 'REMOVE' }
            if ($Scope -eq 'Machine' -and $p -eq 'Custom') { $features = (Read-Host 'Feature disable may break workflows; type DISABLE to opt in') -ceq 'DISABLE' }
        }
        if ((Invoke-WinimalSelection $selection $p Apply $true @() $apps $features) -and (Read-Host 'Type APPLY to apply previewed changes') -ceq 'APPLY') {
            $null = Invoke-WinimalSelection $selection $p Apply $false @() $apps $features
        }
    } catch { Write-Warning $_.Exception.Message }
}
