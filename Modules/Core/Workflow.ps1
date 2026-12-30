function Invoke-WinimalMachine {
    param([ValidateSet('Apply','Restore')][string]$Action,
          [ValidatePattern('\A[0-9]{8}-[0-9]{6}-[a-f0-9]{32}\z')][string]$RunId,
          [string[]]$Ids,[switch]$DisableFeatures)
    if ($WhatIfPreference) { throw 'Cannot start an elevated process in preview.' }
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $helper = Join-Path $PSScriptRoot 'Machine.ps1'
    $arguments = @('-NoProfile','-NonInteractive','-File',('"{0}"' -f $helper),'-RunId',$RunId,'-Sid',$sid,'-Action',$Action)
    foreach ($id in $Ids) {
        switch -Exact ($id) {
            LongPaths { $arguments += '-LongPaths' }
            DisableXps { $arguments += '-DisableXps' }
            DisableWorkFolders { $arguments += '-DisableWorkFolders' }
            DisableTelnet { $arguments += '-DisableTelnet' }
            DisableTftp { $arguments += '-DisableTftp' }
            DisableSimpleTcp { $arguments += '-DisableSimpleTcp' }
            DisableDirectPlay { $arguments += '-DisableDirectPlay' }
            DisableProjFs { $arguments += '-DisableProjFs' }
            DisableNfsClient { $arguments += '-DisableNfsClient' }
            DisableTiffFilter { $arguments += '-DisableTiffFilter' }
            DisablePrintToPdf { $arguments += '-DisablePrintToPdf' }
            default { throw 'Unknown machine operation.' }
        }
        if ($id -ne 'LongPaths' -and -not $DisableFeatures) { throw 'Feature consent required.' }
    }
    if ($DisableFeatures) { $arguments += '-DisableFeatures' }
    $exe = Join-Path ([Environment]::SystemDirectory) 'WindowsPowerShell\v1.0\powershell.exe'
    $launch = @{}
    if (Test-WinimalAdmin) {
        $launch.NoNewWindow = $true
    } else {
        $launch.Verb = 'RunAs'
        Write-Host 'Approve the Windows prompt using the same account.'
    }
    try {
        $process = Start-Process -FilePath $exe -ArgumentList $arguments -WorkingDirectory ([Environment]::SystemDirectory) @launch -PassThru -Wait -ErrorAction Stop
    } catch {
        $cause = $_.Exception.GetBaseException()
        if ($cause -is [ComponentModel.Win32Exception] -and $cause.NativeErrorCode -eq 1223) {
            throw [OperationCanceledException]::new('Elevation cancelled. No changes were started.')
        }
        throw
    }
    $code = $process.ExitCode
    if ($code -eq 32) { throw [OperationCanceledException]::new('Elevation requires the original Windows account.') }
    if ($code -lt 1024 -or $code -gt 1151 -or ($code -band 15) -gt 11) {
        throw 'Machine helper failed. Check the account, script policy and protected journal before retrying.'
    }
    [pscustomobject]@{ Changed=($code -band 15); Backup=[bool]($code -band 16); Reboot=[bool]($code -band 32); Failed=[bool]($code -band 64) }
}

function Get-WinimalHistoryRoot {
    param($Context)
    if ($Context['Protected']) { return (Join-Path $Context.StateRoot 'History') }
    [IO.Path]::Combine([Environment]::GetFolderPath('LocalApplicationData'),'Winimal','History')
}

function Get-WinimalHistory {
    $ctx = New-WinimalContext Rollback
    $root = Get-WinimalHistoryRoot $ctx
    $storage = if ($ctx['Protected']) { $ctx } else { @{StateRoot=$root} }
    Assert-WinimalPath $storage $root
    if (-not [IO.Directory]::Exists($root)) { return }
    foreach ($dir in Get-ChildItem -LiteralPath $root -Directory | Sort-Object CreationTimeUtc -Descending) {
        if ($dir.Name -cnotmatch '\A[0-9]{8}-[0-9]{6}-[a-f0-9]{32}\z') { continue }
        $path = $dir.FullName
        Assert-WinimalPath $storage $path
        $userPath = Join-Path $ctx.StateRoot $dir.Name
        Assert-WinimalPath $ctx $userPath
        $count = 0
        if ([IO.Directory]::Exists($userPath)) {
            $count = @(Get-ChildItem -LiteralPath $userPath -File -Filter '*.json' | Where-Object Name -Match '^[0-9]{5}\.json$').Count
        }
        $machine = [IO.File]::Exists("$path\machine.requested") -and -not [IO.File]::Exists("$path\machine.empty")
        $finished = [IO.File]::Exists("$path\restored")
        $state = if ($finished) { 'Registry restored' }
                 elseif ([IO.File]::Exists("$path\cancelled")) { 'Cancelled' }
                 elseif (-not [IO.File]::Exists("$path\complete")) { 'Check interrupted run' }
                 elseif (-not ($count -or $machine)) { 'No registry changes' }
                 else { 'Available' }
        # These markers describe intent only. A run may stop before either operation.
        $manual = @(
            if ([IO.File]::Exists("$path\apps.requested")) { 'Reinstall apps' }
            if ([IO.File]::Exists("$path\features.requested")) { 'Re-enable features' }
        )
        [pscustomobject]@{
            ManualRecoveryPlanned=$manual -join ', '
            RunId=$dir.Name; Date=$dir.CreationTime; Path=$path; Status=$state
            UserCount=$count; Machine=$machine; Available=(-not $finished -and ($count -or $machine))
        }
    }
}

function Show-WinimalRecoveryGuide {
    param([array]$Catalogue,[string]$RunId)
    $run = Get-WinimalHistory | Where-Object { -not $RunId -or $_.RunId -ceq $RunId } |
        Select-Object -First 1
    if (-not $run) { throw 'No matching history. Check the account and console type.' }
    Write-Host "Recovery guide | $($run.RunId) | $($run.Status)"
    if ($run.Available) {
        Write-Host "Preview registry recovery with .\Winimal.ps1 -Restore -RunId $($run.RunId) -WhatIf"
    }
    if ($run.Status -eq 'Cancelled') { Write-Host 'Cancelled before changes started.'; return }
    $ctx = New-WinimalContext Rollback
    $root = Get-WinimalHistoryRoot $ctx
    $storage = if ($ctx['Protected']) { $ctx } else { @{StateRoot=$root} }
    $file = Join-Path $run.Path 'selection.json'
    Assert-WinimalPath $storage $file
    if (-not [IO.File]::Exists($file)) { Write-Warning 'No saved selection. Review the run logs.'; return }
    # Only use history to look up known IDs. Never execute or display stored command text.
    $raw = [IO.File]::ReadAllText($file)
    if (-not $raw.TrimStart().StartsWith('[')) { throw 'Invalid saved selection.' }
    # Windows PowerShell emits a JSON array as one pipeline object.
    # Assign before wrapping so both hosts enumerate the individual IDs.
    $decoded = ConvertFrom-Json -InputObject $raw -ErrorAction Stop
    $ids = @($decoded)
    foreach ($id in $ids) {
        if ($id -isnot [string] -or $id -notin $Catalogue.Id) {
            throw 'Unrecognised saved selection. Review the original run logs.'
        }
    }
    $manual = @($Catalogue | Where-Object { $_.Id -in $ids -and $_.Type -in 'App','Feature' })
    if (-not $manual.Count) { Write-Host 'No apps or features in the saved plan.'; return }
    Write-Warning 'Planned items only. Check run.log for completed changes before taking action.'
    foreach ($t in $manual) {
        Write-Host "  $($t.Description) [$($t.Name)]"
        if ($t.Type -eq 'App') {
            Write-Host '    If removed, check Microsoft Store Library for this account and reinstall if available.'
            Write-Host '    Reinstalling may not recover local data. Check your backups.'
        } else {
            Write-Host '    Check the protected machine log for an enabled original state and confirmed disable.'
            Write-Host '    Resolve pending restarts first. If still disabled, review in Administrator Windows PowerShell:'
            Write-Host "    Enable-WindowsOptionalFeature -Online -FeatureName $($t.Name) -All -NoRestart"
        }
    }
}

function Save-WinimalSnapshot {
    param([string]$Path,[string]$Phase,[string]$Workload)
    $snapshot = Get-WinimalAudit -Phase $Phase -Workload $Workload
    Write-WinimalFile $Path ($snapshot | ConvertTo-Json -Depth 8)
}

function Invoke-WinimalApply {
    [CmdletBinding(SupportsShouldProcess)]
    param([array]$Plan,[switch]$RemoveApps,[switch]$DisableFeatures,
          [ValidateSet('Unspecified','Idle','Typical','Busy')][string]$Workload='Unspecified')
    $work = @($Plan | Where-Object Pending | ForEach-Object { $_.Tweak })
    if (-not $work.Count) { Write-Host 'Nothing to change.'; return }
    $machine = @($work | Where-Object { (Get-WinimalScope $_) -eq 'Machine' })
    $user = @($work | Where-Object { (Get-WinimalScope $_) -eq 'User' } | Sort-Object Type -Descending)
    foreach ($t in $work) {
        if ($t.Type -eq 'App' -and -not $RemoveApps) { throw 'App removal requires explicit consent.' }
        if ($t.Type -eq 'Feature' -and -not $DisableFeatures) { throw 'Feature changes require explicit consent.' }
    }
    if (-not $PSCmdlet.ShouldProcess(($work.Id -join ', '),'Apply reviewed Winimal changes and save audits')) { return }
    $ctx = New-WinimalContext Apply
    Assert-WinimalScope $ctx
    $ctx.HoldLock = $true
    $ctx.Quiet = $true
    $root = Get-WinimalHistoryRoot $ctx
    $folder = Join-Path $root $ctx.RunId
    $storage = if ($ctx['Protected']) { $ctx } else { @{StateRoot=$root} }
    Assert-WinimalPath $storage $folder
    $started = $false
    try {
        Open-WinimalLock $ctx -Create
        New-Item -Path $folder -ItemType Directory -ErrorAction Stop | Out-Null
        Assert-WinimalPath $storage $folder
        Write-Host "Run $($ctx.RunId)"
        Write-Progress -Activity Winimal -Status 'Capturing baseline' -PercentComplete 0
        Save-WinimalSnapshot "$folder\before.json" BeforeApply $Workload
        Write-WinimalFile "$folder\selection.json" (ConvertTo-Json -InputObject @($work.Id))
        if ('App' -in $work.Type) { Write-WinimalFile "$folder\apps.requested" 'App removal' }
        if ('Feature' -in $work.Type) { Write-WinimalFile "$folder\features.requested" 'Feature disable' }
        $started = $true
        if ($machine.Count) {
            Write-Progress -Activity Winimal -Status 'Machine settings' -PercentComplete 15
            if ('LongPaths' -in $machine.Id) { Write-WinimalFile "$folder\machine.requested" 'LongPaths' }
            try { $result = Invoke-WinimalMachine Apply $ctx.RunId $machine.Id -DisableFeatures:$DisableFeatures }
            catch [OperationCanceledException] {
                Write-WinimalFile "$folder\machine.empty" 'Cancelled'
                Write-WinimalFile "$folder\cancelled" 'No changes'
                throw
            }
            $ctx.Changed += $result.Changed
            $ctx.Reboot = $result.Reboot
            if (-not $result.Backup -and 'LongPaths' -in $machine.Id) { Write-WinimalFile "$folder\machine.empty" 'No registry change' }
            if ($result.Failed) { throw 'Machine changes failed. Review the protected journal. User changes were not started.' }
        }
        $index = 0
        foreach ($t in $user) {
            Write-Progress -Activity Winimal -Status $t.Description -PercentComplete (25 + 65 * $index / $user.Count)
            if ($t.Type -eq 'Registry') { Invoke-WinimalRegistryTweak $ctx $t -Confirm:$false }
            else { Invoke-WinimalApplication $ctx $t -RemoveApps:$RemoveApps -Confirm:$false }
            if ($ctx.Errors) { throw "Stopped at $($t.Id). Review the journal before retrying." }
            $index++
        }
        Write-WinimalFile "$folder\complete" ([string]$ctx.Changed)
    } finally {
        try {
            if ($started) {
                Write-Progress -Activity Winimal -Status 'Capturing final audit' -PercentComplete 95
                try { Save-WinimalSnapshot "$folder\after.json" AfterApply $Workload }
                catch { Write-Warning "Could not save final audit. $($_.Exception.Message)" }
            }
        } finally {
            if ($ctx.SessionLock) { $ctx.SessionLock.Dispose() }
            Write-Progress -Activity Winimal -Completed
        }
    }
    Write-Host "Changes applied $($ctx.Changed) | Already configured $(@($Plan | Where-Object Status -eq Configured).Count) | Errors $($ctx.Errors)"
    if ($ctx.Reboot) { Write-Warning 'Restart needed. Restart manually when ready.' }
    if ($ctx.Sequence) { Write-Host 'Some preferences may require signing out and back in.' }
    Write-Host "History and audits saved in $folder"
}

function Invoke-WinimalRestore {
    [CmdletBinding(SupportsShouldProcess)]
    param([array]$Catalogue,[string]$RunId)
    $history = @(Get-WinimalHistory | Where-Object Available)
    if ($RunId) { $history = @($history | Where-Object RunId -CEQ $RunId) }
    if (-not $history.Count) {
        if ($RunId) { throw 'No matching pending run.' }
        Write-Host 'No pending registry changes.'
        return
    }
    $run = $history[0]
    $ctx = New-WinimalContext Rollback
    Assert-WinimalScope $ctx
    $registry = @($Catalogue | Where-Object Type -eq Registry)
    Write-Host "Restore $($run.Date) | $($run.RunId) | Registry values only"
    if ($run.UserCount) {
        Restore-WinimalRun $ctx $run.RunId $registry -WhatIf
        if ($ctx.Errors) { throw 'User registry drift detected. Nothing restored.' }
    }
    if ($run.Machine) { Write-Host 'LongPaths will be checked against the protected machine journal after elevation.' }
    if (-not $PSCmdlet.ShouldProcess($run.RunId,'Restore registry values')) { return }
    # Hold the same user lock as apply until both journals have been processed.
    $ctx.HoldLock = $true
    try {
        Open-WinimalLock $ctx
        if ($run.Machine) {
            $result = Invoke-WinimalMachine Restore $run.RunId
            if ($result.Failed) { throw 'Machine restore failed. Check for drift or incomplete records.' }
        }
        if ($run.UserCount) {
            Restore-WinimalRun $ctx $run.RunId $registry -Confirm:$false
            if ($ctx.Errors) { throw 'Restore incomplete. Check registry drift.' }
        }
        Write-WinimalFile "$($run.Path)\restored" 'Verified'
    } finally {
        if ($ctx.SessionLock) { $ctx.SessionLock.Dispose() }
    }
    Write-Host 'Registry restore complete. Apps and optional features require manual recovery.'
}
