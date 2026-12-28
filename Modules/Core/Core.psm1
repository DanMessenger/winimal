Set-StrictMode -Version Latest
. (Join-Path $PSScriptRoot 'Scope.ps1')
. (Join-Path $PSScriptRoot 'Journal.ps1')

function New-WinimalContext {
    [CmdletBinding()]
    param([ValidateSet('Apply','Audit','Rollback')][string]$Mode, [string]$StateRoot, [ValidateSet('User','Machine')][string]$Scope='User')
    $Scope = if ($Scope -eq 'Machine') { 'Machine' } else { 'User' }
    if ($Scope -eq 'Machine' -and $StateRoot) { throw 'Custom machine root refused.' }
    if (-not $StateRoot) { $StateRoot = Get-WinimalRoot $Scope }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    @{
        Mode=$Mode; Scope=$Scope; StateRoot=$StateRoot; Sid=$identity.User.Value
        Computer=[Environment]::MachineName; RunId=('{0}-{1}' -f (Get-Date -Format 'yyyyMMdd-HHmmss'), [guid]::NewGuid().ToString('N'))
        RunPath=$null; Errors=0; Reboot=$false; Sequence=0; HoldLock=$false; SessionLock=$null
    }
}

function Write-WinimalLog {
    param([hashtable]$Context,[string]$Message,[ValidateSet('INFO','WARN','ERROR')][string]$Level='INFO')
    $line = '{0:yyyy-MM-dd HH:mm:ss} [{1}] {2}' -f (Get-Date),$Level,$Message
    Write-Host $line
    if ($Level -eq 'ERROR') { $Context.Errors++ }
    if ($Context.RunPath -and -not $WhatIfPreference -and $Context.Mode -eq 'Apply') {
        Assert-WinimalScope $Context
        Assert-WinimalPath $Context (Join-Path $Context.RunPath 'run.log')
        Add-Content -LiteralPath (Join-Path $Context.RunPath 'run.log') -Value $line -Encoding UTF8 -ErrorAction Stop
    }
}

function Get-WinimalRegistryState {
    [CmdletBinding()]
    param([string]$Path,[string]$Name)
    if (-not (Test-Path -LiteralPath $Path -ErrorAction Stop)) {
        return @{ Present=$false; Kind=$null; Value=$null }
    }
    $key = Get-Item -LiteralPath $Path -ErrorAction Stop
    try {
        if ($key.GetValueNames() -notcontains $Name) {
            return @{ Present=$false; Kind=$null; Value=$null }
        }
        $kind = $key.GetValueKind($Name).ToString()
        if ($kind -notin @('DWord','String','ExpandString','QWord')) {
            throw "Unsupported original registry value kind: $kind"
        }
        return @{ Present=$true; Kind=$kind; Value=$key.GetValue($Name,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames) }
    } finally { $key.Close() }
}

function Test-WinimalStateEqual {
    param($Left,$Right)
    if ([bool]$Left.Present -ne [bool]$Right.Present) { return $false }
    if (-not $Left.Present) { return $true }
    if ($Left.Kind -ne $Right.Kind) { return $false }
    if ($Left.Kind -eq 'DWord' -or $Left.Kind -eq 'QWord') {
        return ([long]$Left.Value -eq [long]$Right.Value)
    }
    return [string]::Equals([string]$Left.Value,[string]$Right.Value,[StringComparison]::Ordinal)
}

function Set-WinimalRegistryState {
    param([string]$Path,[string]$Name,$State)
    if ($State.Present) {
        # Get-Item returns a read-only handle. CreateSubKey opens existing keys
        # for writing without replacing their other values.
        if ($Path -notmatch '^(HKCU|HKLM):\\(.+)$') { throw 'Unsupported registry path.' }
        $hive = if ($Matches[1] -eq 'HKCU') { [Microsoft.Win32.Registry]::CurrentUser } else { [Microsoft.Win32.Registry]::LocalMachine }
        $key = $hive.CreateSubKey($Matches[2])
        try {
            $value = switch ($State.Kind) {
                'DWord' { [int]$State.Value }
                'QWord' { [long]$State.Value }
                'String' { [string]$State.Value }
                'ExpandString' { [string]$State.Value }
                default { throw 'Unsupported registry type' }
            }
            $key.SetValue($Name,$value,[Microsoft.Win32.RegistryValueKind]$State.Kind)
        } finally { $key.Close() }
    } elseif (Test-Path -LiteralPath $Path) {
        Remove-ItemProperty -LiteralPath $Path -Name $Name -ErrorAction Stop -WhatIf:$false
    }
}

function Get-WinimalDesiredState {
    param([hashtable]$Tweak)
    $kind = if ($Tweak.ContainsKey('Kind')) { $Tweak.Kind } else { 'DWord' }
    switch ($kind) {
        'DWord' { return @{ Present=$true; Kind=$kind; Value=[int]$Tweak.Value } }
        'String' { return @{ Present=$true; Kind=$kind; Value=[string]$Tweak.Value } }
        default { throw "Unsupported desired registry kind: $kind" }
    }
}

function Invoke-WinimalRegistryTweak {
    [CmdletBinding(SupportsShouldProcess)]
    param([hashtable]$Context,[hashtable]$Tweak)
    $target = "$($Tweak.Path) / $($Tweak.Name)"
    try {
        Assert-WinimalTarget $Context $Tweak
        $before = Get-WinimalRegistryState -Path $Tweak.Path -Name $Tweak.Name
        $after = Get-WinimalDesiredState $Tweak
        if (Test-WinimalStateEqual $before $after) {
            Write-WinimalLog $Context "$($Tweak.Id): already configured"; return
        }
        $original = if (-not $before.Present) { '<absent>' }
                    elseif ($before.Kind -in 'DWord','QWord') { "$($before.Kind): $($before.Value)" }
                    else { $before.Kind }
        Write-WinimalLog $Context "$($Tweak.Id): $original -> $($after.Kind): $($after.Value) ($($Tweak.Description))"
        if ($Context.Mode -eq 'Audit') { return }
        if (-not $PSCmdlet.ShouldProcess($target,"Set $($after.Kind) to $($after.Value)")) { return }
        if ($Context.Mode -ne 'Apply') { throw 'Expected apply mode.' }
        Assert-WinimalOriginal $Context $before
        $lock = Open-WinimalLock $Context -Create
        try {
            Initialize-WinimalJournal $Context
            $Context.Sequence++
            $record = [ordered]@{
                Schema=2; RunId=$Context.RunId; Sequence=$Context.Sequence
                Id=$Tweak.Id; Path=$Tweak.Path; Name=$Tweak.Name
                Before=(ConvertTo-WinimalBackup $before); After=(ConvertTo-WinimalBackup $after)
            }
            $base = Join-Path $Context.RunPath ('{0:D5}' -f $Context.Sequence)
            $text = $record | ConvertTo-Json -Depth 6 -Compress
            if ([Text.Encoding]::UTF8.GetByteCount($text) -gt 4MB) { throw 'Backup exceeds the recovery size limit.' }
            Write-WinimalFile "$base.json.tmp" $text
            Move-Item -LiteralPath "$base.json.tmp" -Destination "$base.json" -ErrorAction Stop
            Assert-WinimalPath $Context "$base.json"
            if (-not [string]::Equals([IO.File]::ReadAllText("$base.json"),$text,[StringComparison]::Ordinal)) {
                throw 'Backup read-back failed.'
            }
            if (-not (Test-WinimalStateEqual (Get-WinimalRegistryState $Tweak.Path $Tweak.Name) $before)) {
                throw 'Registry changed during preparation. Review incomplete journal manually.'
            }
            Set-WinimalRegistryState -Path $Tweak.Path -Name $Tweak.Name -State $after
            if (-not (Test-WinimalStateEqual (Get-WinimalRegistryState $Tweak.Path $Tweak.Name) $after)) { throw 'Verification failed' }
            Write-WinimalFile "$base.done" (Get-WinimalDigest $text)
            Write-WinimalLog $Context "$($Tweak.Id): registry value verified"
        } finally { if ($lock) { $lock.Dispose() } }
    } catch { Write-WinimalLog $Context "$($Tweak.Id): $($_.Exception.Message)" ERROR }
}

function Restore-WinimalRun {
    [CmdletBinding(SupportsShouldProcess)]
    param([hashtable]$Context,[string]$RunId,[array]$AllowedTweaks)
    if ($RunId -cnotmatch '\A[0-9]{8}-[0-9]{6}-[a-f0-9]{32}\z') { throw 'Invalid run identifier.' }
    if ($Context.Mode -ne 'Rollback') { throw 'Expected rollback mode.' }
    Assert-WinimalScope $Context
    # Materialise the entire plan before the first write, including reverse-order validation.
    $plan = @(Read-WinimalPlan $Context $RunId $AllowedTweaks)
    if (-not $plan.Count) { Write-WinimalLog $Context 'No pending registry records.'; return }
    if (-not $PSCmdlet.ShouldProcess($RunId,'Restore verified registry values')) {
        foreach ($item in $plan) {
            $record = $item.Record
            $current = Get-WinimalRegistryState $record.Path $record.Name
            if (Test-WinimalStateEqual $current $record.Before) { Write-WinimalLog $Context "$($record.Id): already original" }
            elseif (Test-WinimalStateEqual $current $record.After) { Write-WinimalLog $Context "$($record.Id): would restore $($record.Path) / $($record.Name)" }
            else { Write-WinimalLog $Context "$($record.Id): drift detected" ERROR }
        }
        return
    }
    $lock = Open-WinimalLock $Context
    try {
        $locked = @(Read-WinimalPlan $Context $RunId $AllowedTweaks)
        if (($plan.Digest -join ',') -cne (@($locked | ForEach-Object Digest) -join ',')) { throw 'Journal changed during confirmation.' }
        foreach ($item in $locked) {
            $record = $item.Record
            $current = Get-WinimalRegistryState $record.Path $record.Name
            $original = Test-WinimalStateEqual $current $record.Before
            if (-not $original -and -not (Test-WinimalStateEqual $current $record.After)) {
                Write-WinimalLog $Context "$($record.Id): drift detected, refusing to overwrite" ERROR
                continue
            }
            # Consume the record even if another program already restored it.
            Write-WinimalFile "$($item.Base).undo" $item.Digest
            if (-not $original) {
                if (-not (Test-WinimalStateEqual (Get-WinimalRegistryState $record.Path $record.Name) $record.After)) {
                    throw 'Registry changed during rollback. Review manually.'
                }
                Set-WinimalRegistryState $record.Path $record.Name $record.Before
            }
            if (-not (Test-WinimalStateEqual (Get-WinimalRegistryState $record.Path $record.Name) $record.Before)) {
                throw 'Restore verification failed. Review manually.'
            }
            Write-WinimalFile "$($item.Base).restored" $item.Digest
            Write-WinimalLog $Context "$($record.Id): original registry state verified"
        }
    } finally { $lock.Dispose() }
}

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

Export-ModuleMember -Function New-WinimalContext,Write-WinimalLog,Initialize-WinimalJournal,Get-WinimalRegistryState,Test-WinimalStateEqual,Invoke-WinimalRegistryTweak,Restore-WinimalRun,Get-WinimalScope,Assert-WinimalScope,Open-WinimalLock,Test-WinimalAdmin,Get-WinimalRunId
