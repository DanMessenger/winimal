Set-StrictMode -Version Latest

function New-WinimalContext {
    [CmdletBinding()]
    param([string]$Mode, [string]$StateRoot)
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    @{
        Mode=$Mode; StateRoot=$StateRoot; Sid=$identity.User.Value
        Computer=$env:COMPUTERNAME; RunId=('{0}-{1}' -f (Get-Date -Format 'yyyyMMdd-HHmmss'), [guid]::NewGuid().ToString('N'))
        RunPath=$null; Errors=0; Reboot=$false; Sequence=0
    }
}

function Write-WinimalLog {
    param([hashtable]$Context,[string]$Message,[ValidateSet('INFO','WARN','ERROR')][string]$Level='INFO')
    $line = '{0:yyyy-MM-dd HH:mm:ss} [{1}] {2}' -f (Get-Date),$Level,$Message
    Write-Host $line
    if ($Level -eq 'ERROR') { $Context.Errors++ }
    if ($Context.RunPath) {
        Add-Content -LiteralPath (Join-Path $Context.RunPath 'run.log') -Value $line -Encoding UTF8 -ErrorAction Stop
    }
}

function Initialize-WinimalJournal {
    param([hashtable]$Context)
    if ($Context.RunPath) { return }
    $path = Join-Path $Context.StateRoot $Context.RunId
    New-Item -ItemType Directory -Path $path -Force -ErrorAction Stop -WhatIf:$false | Out-Null
    $Context.RunPath = $path
    @{ Schema=1; Computer=$Context.Computer; Sid=$Context.Sid; RunId=$Context.RunId } |
        ConvertTo-Json | Set-Content -LiteralPath (Join-Path $path 'manifest.json') -Encoding UTF8 -ErrorAction Stop
    Write-WinimalLog $Context "Run journal: $path"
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
    return ([string]$Left.Value -ceq [string]$Right.Value)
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
        $before = Get-WinimalRegistryState -Path $Tweak.Path -Name $Tweak.Name
        $after = Get-WinimalDesiredState $Tweak
        if (Test-WinimalStateEqual $before $after) {
            Write-WinimalLog $Context "$($Tweak.Id): already configured"; return
        }
        $original = if ($before.Present) { "$($before.Kind): $($before.Value)" } else { '<absent>' }
        Write-WinimalLog $Context "$($Tweak.Id): $original -> $($after.Kind): $($after.Value) ($($Tweak.Description))"
        if ($Context.Mode -eq 'Audit') { return }
        if (-not $PSCmdlet.ShouldProcess($target,"Set $($after.Kind) to $($after.Value)")) { return }
        # One durable intent per mutation. A failed write stops the registry change.
        Initialize-WinimalJournal $Context
        $Context.Sequence++
        $record = @{ Schema=1; Id=$Tweak.Id; Path=$Tweak.Path; Name=$Tweak.Name; Before=$before; After=$after }
        $recordPath = Join-Path $Context.RunPath ('{0:D5}.json' -f $Context.Sequence)
        $temp = "$recordPath.tmp"
        $record | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $temp -Encoding UTF8 -ErrorAction Stop
        Move-Item -LiteralPath $temp -Destination $recordPath -ErrorAction Stop -WhatIf:$false
        # Detect intervening changes after capturing the original.
        if (-not (Test-WinimalStateEqual (Get-WinimalRegistryState $Tweak.Path $Tweak.Name) $before)) {
            throw 'Registry changed during preparation; skipped.'
        }
        Set-WinimalRegistryState -Path $Tweak.Path -Name $Tweak.Name -State $after
        if (-not (Test-WinimalStateEqual (Get-WinimalRegistryState $Tweak.Path $Tweak.Name) $after)) { throw 'Verification failed' }
        Write-WinimalLog $Context "$($Tweak.Id): registry value verified"
    } catch { Write-WinimalLog $Context "$($Tweak.Id): $($_.Exception.Message)" ERROR }
}

function Restore-WinimalRun {
    [CmdletBinding(SupportsShouldProcess)]
    param([hashtable]$Context,[string]$RunId,[array]$AllowedTweaks)
    if ($RunId -notmatch '^\d{8}-\d{6}-[a-f0-9]{32}$') { throw 'Invalid run identifier.' }
    $path = Join-Path $Context.StateRoot $RunId
    $manifest = Get-Content -LiteralPath (Join-Path $path 'manifest.json') -Raw -ErrorAction Stop | ConvertFrom-Json
    if ($manifest.Schema -ne 1 -or $manifest.RunId -ne $RunId -or $manifest.Sid -ne $Context.Sid -or $manifest.Computer -ne $Context.Computer) {
        throw 'Journal is not valid for this Windows account/computer.'
    }
    $records = @(Get-ChildItem -LiteralPath $path -File -Filter '*.json' | Where-Object Name -Match '^\d{5}\.json$' | Sort-Object Name -Descending)
    foreach ($file in $records) {
        try {
            $record = Get-Content -LiteralPath $file.FullName -Raw -ErrorAction Stop | ConvertFrom-Json
            $allowed = @($AllowedTweaks | Where-Object { $_.Id -eq $record.Id -and $_.Path -eq $record.Path -and $_.Name -eq $record.Name })
            if ($record.Schema -ne 1 -or $allowed.Count -ne 1 -or -not (Test-WinimalStateEqual $record.After (Get-WinimalDesiredState $allowed[0]))) {
                throw 'Record does not match the current tweak allowlist.'
            }
            if ($record.Before.Present -and $record.Before.Kind -notin @('DWord','QWord','String','ExpandString')) { throw 'Unsupported original value in backup.' }
            $current = Get-WinimalRegistryState $record.Path $record.Name
            if (Test-WinimalStateEqual $current $record.Before) {
                Write-WinimalLog $Context "$($record.Id): already original"; continue
            }
            if (-not (Test-WinimalStateEqual $current $record.After)) {
                Write-WinimalLog $Context "$($record.Id): drift detected; refusing to overwrite" ERROR; continue
            }
            if ($PSCmdlet.ShouldProcess("$($record.Path) / $($record.Name)",'Restore original value')) {
                Initialize-WinimalJournal $Context
                if (-not (Test-WinimalStateEqual (Get-WinimalRegistryState $record.Path $record.Name) $record.After)) { throw 'Registry changed during restore preparation.' }
                Set-WinimalRegistryState $record.Path $record.Name $record.Before
                if (-not (Test-WinimalStateEqual (Get-WinimalRegistryState $record.Path $record.Name) $record.Before)) { throw 'Restore verification failed' }
                Write-WinimalLog $Context "$($record.Id): restored"
            }
        } catch { Write-WinimalLog $Context "$($file.Name): $($_.Exception.Message)" ERROR }
    }
    if ($records.Count -eq 0) { Write-WinimalLog $Context 'No reversible registry records in this run.' WARN }
}

Export-ModuleMember -Function New-WinimalContext,Write-WinimalLog,Initialize-WinimalJournal,Get-WinimalRegistryState,Test-WinimalStateEqual,Invoke-WinimalRegistryTweak,Restore-WinimalRun
