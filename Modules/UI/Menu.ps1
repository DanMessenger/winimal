function Show-WinimalPlan {
    param([array]$Plan,[switch]$Details)
    if ($Details) {
        foreach ($item in $Plan) {
            Write-Host "  [$($item.Status)] $($item.Description) ($($item.Id))"
            if ($item.Pending) {
                $t = $item.Tweak
                Write-Host "    $($t.Risk) | $($t.Recovery) | $($item.Note)"
                if ($t.Restart -eq 'SignOut') { Write-Host '    Sign out and back in.' }
                if ($t.Restart -eq 'ReopenApp') { Write-Host '    Restart affected apps.' }
                if ($t.Restart -eq 'PossibleReboot') { Write-Host '    Windows may require a restart.' }
                Write-Host "    Verify manually: $($t.Verify)"
            }
        }
    } else {
        $Plan | Where-Object Pending | Group-Object Category |
            Select-Object @{N='Category';E={$_.Name}},@{N='Selected';E={$_.Count}} |
            Format-Table -AutoSize | Out-Host
    }
    $pending = @($Plan | Where-Object Pending)
    foreach ($group in $pending | Group-Object { $_.Tweak.Recovery }) {
        Write-Host "  $($group.Name) | $($group.Count) pending"
    }
    Write-Host "Pending $($pending.Count) | Already configured $(@($Plan | Where-Object Status -eq Configured).Count) | Absent or protected $(@($Plan | Where-Object Status -eq 'Absent or protected').Count)"
    foreach ($row in $pending | Where-Object { $_.Tweak.Type -ne 'Registry' }) {
        $action = if ($row.Tweak.Type -eq 'App') { 'Remove' } else { 'Disable if enabled' }
        Write-Host "  $action - $($row.Description)" -ForegroundColor Yellow
        Write-Host "    Reason to keep: $($row.Tweak.KeepIf)"
    }
    if (@($pending | Where-Object Status -eq Remove).Count) {
        Write-Host 'Removing apps can permanently delete their data.' -ForegroundColor Yellow
    }
    if (@($pending | Where-Object Status -eq 'Check on apply').Count) {
        Write-Host 'Disabled features may break workflows and require manual re-enabling.' -ForegroundColor Yellow
    }
}

function Show-WinimalComparison {
    param($Run)
    $before = [IO.File]::ReadAllText((Join-Path $Run.Path 'before.json')) | ConvertFrom-Json
    $after = [IO.File]::ReadAllText((Join-Path $Run.Path 'after.json')) | ConvertFrom-Json
    Write-Host "Before and after $($Run.Date) | Instantaneous samples, not a benchmark."
    Compare-WinimalAudit $before $after | Format-Table -AutoSize | Out-Host
}

function Select-WinimalHistory {
    param([switch]$Audits)
    $runs = @(Get-WinimalHistory | Where-Object {
        if ($Audits) { [IO.File]::Exists("$($_.Path)\before.json") -and [IO.File]::Exists("$($_.Path)\after.json") }
        else { $_.Available }
    })
    if (-not $runs.Count) { Write-Host 'No matching runs.'; return }
    for ($i=0; $i -lt $runs.Count; $i++) {
        $r = $runs[$i]
        Write-Host "[$($i+1)] $($r.Date)   Registry records $($r.UserCount + [int]$r.Machine)   $($r.Status)"
        if ($r.ManualRecoveryPlanned) { Write-Host "    Planned work outside registry restore: $($r.ManualRecoveryPlanned)" }
    }
    $choice = Read-Host 'Run number or Enter to go back'
    if ($choice -match '^[1-9][0-9]*$' -and [int]$choice -le $runs.Count) { $runs[[int]$choice - 1] }
}

function Edit-WinimalSelection {
    param([array]$Catalogue,[hashtable]$Checked)
    while ($true) {
        for ($i=0; $i -lt $Catalogue.Count; $i++) {
            $t = $Catalogue[$i]
            $mark = if ($Checked[$t.Id]) { 'x' } else { ' ' }
            Write-Host ('{0,2} [{1}] {2,-14} {3}' -f ($i+1),$mark,$t.Category,$t.Description)
        }
        $answer = Read-Host 'Toggle numbers separated by commas, N for none, Enter to review or B to go back'
        if ($answer -eq 'B') { return $false }
        if ($answer -eq 'N') { $Checked.Clear(); continue }
        if (-not $answer) { return $true }
        foreach ($number in $answer -split ',') {
            $n = 0
            if ([int]::TryParse($number,[ref]$n) -and $n -ge 1 -and $n -le $Catalogue.Count) {
                $id = $Catalogue[$n-1].Id
                $Checked[$id] = -not $Checked[$id]
            } else { Write-Warning "Unknown number $number." }
        }
    }
}

function Show-WinimalMenu {
    param([array]$Catalogue,[int]$Build)
    while ($true) {
        Write-Host "`nWinimal 0.3.0  |  Windows 11 build $Build" -ForegroundColor Cyan
        Write-Host '[1] Optimise Windows    [2] Customise'
        Write-Host '[3] System audit        [4] Restore registry    [0] Exit'
        $choice = Read-Host 'Select'
        try {
            if ($choice -eq '0') { return }
            if ($choice -eq '3') {
                Show-WinimalAudit (Get-WinimalAudit)
                if ((Read-Host 'C to compare a saved run or Enter to go back') -eq 'C') {
                    $run = Select-WinimalHistory -Audits
                    if ($run) { Show-WinimalComparison $run }
                }
                continue
            }
            if ($choice -eq '4') {
                $run = Select-WinimalHistory
                if ($run) { Invoke-WinimalRestore $Catalogue $run.RunId -Confirm }
                continue
            }
            if ($choice -notin '1','2') { continue }
            $available = @($Catalogue | Where-Object {
                $Build -ge $_.MinBuild -and ($_.Type -ne 'App' -or $PSVersionTable.PSEdition -eq 'Desktop')
            })
            $checked = @{}
            foreach ($t in $available) { $checked[$t.Id] = $t.Enabled }
            if ($PSVersionTable.PSEdition -ne 'Desktop') { Write-Warning 'App removal omitted. Run Windows PowerShell 5.1 for app removal.' }
            $edit = $choice -eq '2'
            while ($true) {
                if ($edit -and -not (Edit-WinimalSelection $available $checked)) { break }
                $ids = @($checked.Keys | Where-Object { $checked[$_] })
                if (-not $ids.Count) { Write-Host 'Nothing selected.'; break }
                # Include all selected candidates in the review. Only Y authorises this plan.
                $selection = @(Get-WinimalSelection $Catalogue -Only $ids -RemoveApps -DisableFeatures -Build $Build)
                $plan = @(Get-WinimalPreview $selection)
                Show-WinimalPlan $plan
                if (-not @($plan | Where-Object Pending).Count) { break }
                do {
                    $action = Read-Host '[Y] Apply all shown changes  [D] Details  [C] Customise  [Enter] Back'
                    if ($action -eq 'D') { Show-WinimalPlan $plan -Details }
                } while ($action -eq 'D')
                if ($action -eq 'C') { $edit = $true; continue }
                if ($action -ne 'Y') { break }
                $apps = @($plan | Where-Object Status -eq Remove).Count -gt 0
                $features = @($plan | Where-Object Status -eq 'Check on apply').Count -gt 0
                Invoke-WinimalApply $plan -RemoveApps:$apps -DisableFeatures:$features -Confirm:$false
                break
            }
        } catch { Write-Warning $_.Exception.Message }
    }
}
