function Write-WinimalFile {
    param([string]$Path,[string]$Text)
    $bytes = [Text.Encoding]::UTF8.GetBytes($Text)
    $stream = [IO.File]::Open($Path,'CreateNew','Write','None')
    try {
        $stream.Write($bytes,0,$bytes.Length)
        $stream.Flush($true)
    } finally { $stream.Dispose() }
}

function Initialize-WinimalJournal {
    param([hashtable]$Context)
    Assert-WinimalScope $Context
    if ($Context.Mode -ne 'Apply' -or $WhatIfPreference) { throw 'Journal requires approved apply.' }
    if ($Context.RunPath) { return }
    $path = Join-Path $Context.StateRoot $Context.RunId
    Assert-WinimalPath $Context $path
    if (-not [IO.Directory]::Exists($Context.StateRoot)) { throw 'Journal root is not initialised.' }
    New-Item -ItemType Directory -Path $path -ErrorAction Stop | Out-Null
    Assert-WinimalPath $Context $path
    $manifest = [ordered]@{Schema=2;Computer=$Context.Computer;Sid=$Context.Sid;RunId=$Context.RunId;Scope=$Context.Scope}
    Write-WinimalFile (Join-Path $path 'manifest.json') ($manifest | ConvertTo-Json -Compress)
    $Context.RunPath = $path
    Write-WinimalLog $Context "Run journal: $path"
}

function Get-WinimalDigest {
    param([string]$Text)
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return [Convert]::ToBase64String($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($Text))) }
    finally { $sha.Dispose() }
}

function ConvertTo-WinimalBackup {
    param($State)
    # Prefix text so ConvertFrom-Json cannot infer a DateTime on either host.
    $value = $State.Value
    if ($State.Kind -in 'String','ExpandString') { $value = 'text:' + $value }
    return [ordered]@{Present=$State.Present;Kind=$State.Kind;Value=$value}
}

function Assert-WinimalStructure {
    param($Data,[string[]]$Names)
    if ($Data -isnot [pscustomobject] -or @($Data.PSObject.Properties).Count -ne $Names.Count) {
        throw 'Unexpected journal structure.'
    }
    foreach ($name in $Names) {
        if (-not $Data.PSObject.Properties[$name]) { throw "Missing journal field $name." }
    }
}

function ConvertFrom-WinimalBackup {
    param($Data)
    Assert-WinimalStructure $Data @('Present','Kind','Value')
    if ($Data.Present -isnot [bool]) { throw 'Invalid presence flag.' }
    $value = $Data.Value
    if (-not $Data.Present) {
        if ($null -ne $Data.Kind -or $null -ne $value) { throw 'Invalid absent value.' }
    } elseif ($Data.Kind -isnot [string]) { throw 'Invalid kind.' }
    elseif ($Data.Kind -cin 'DWord','QWord') {
        if ($value -isnot [long] -and $value -isnot [int]) { throw 'Expected an integer.' }
        if ($Data.Kind -ceq 'DWord') { $value = [int]$value }
    } elseif ($Data.Kind -cin 'String','ExpandString') {
        if ($value -isnot [string] -or -not $value.StartsWith('text:',[StringComparison]::Ordinal) -or
            $value.Contains([char]0)) { throw 'Invalid registry text.' }
        $value = $value.Substring(5)
    } else { throw 'Unsupported registry kind.' }
    return @{Present=$Data.Present;Kind=$Data.Kind;Value=$value}
}

function Assert-WinimalOriginal {
    param($Context,$State)
    if ($Context.Scope -eq 'Machine' -and $State.Present -and
        ($State.Kind -cne 'DWord' -or $State.Value -notin 0,1)) {
        throw 'Unexpected original LongPathsEnabled value. Review manually.'
    }
}

function Read-WinimalPlan {
    param($Context,$RunId,$AllowedTweaks)
    $path = Join-Path $Context.StateRoot $RunId
    Assert-WinimalPath $Context $path
    $files = @{}
    foreach ($entry in [IO.Directory]::GetFileSystemEntries($path)) {
        Assert-WinimalPath $Context $entry
        $name = [IO.Path]::GetFileName($entry)
        if (-not [IO.File]::Exists($entry) -or $name -cnotmatch '\A(manifest\.json|run\.log|[0-9]{5}\.(json|done|undo|restored))\z') {
            throw "Unexpected or incomplete journal entry $name. Review manually."
        }
        if ($name -eq 'run.log') { continue }
        if ([IO.FileInfo]::new($entry).Length -gt 4MB) { throw 'Journal file exceeds size limit.' }
        $files[$name] = [IO.File]::ReadAllText($entry)
    }
    if (-not $files['manifest.json'] -or $files['manifest.json'] -notmatch '^\s*\{') { throw 'Missing or invalid manifest.' }
    $manifest = ConvertFrom-Json -InputObject $files['manifest.json'] -ErrorAction Stop
    Assert-WinimalStructure $manifest @('Schema','Computer','Sid','RunId','Scope')
    if ($manifest.Schema -isnot [long] -and $manifest.Schema -isnot [int] -or $manifest.Schema -ne 2) {
        throw 'Unsupported journal schema. Legacy journals require manual review.'
    }
    foreach ($name in 'Computer','Sid','Scope','RunId') {
        $expected = if ($name -eq 'RunId') { $RunId } else { $Context[$name] }
        if ($manifest.$name -isnot [string] -or $manifest.$name -cne $expected) { throw "Journal $name mismatch." }
    }
    $files.Remove('manifest.json')
    $count = @($files.Keys | Where-Object { $_ -like '*.json' }).Count
    $seen = @{}
    for ($i=$count; $i -gt 0; $i--) {
        $prefix = '{0:D5}' -f $i
        $text = $files["$prefix.json"]
        $digest = Get-WinimalDigest $text
        if (-not $text -or $text -notmatch '^\s*\{' -or $files["$prefix.done"] -cne $digest) {
            throw "Incomplete or altered record $prefix. Review manually."
        }
        $record = ConvertFrom-Json -InputObject $text -ErrorAction Stop
        Assert-WinimalStructure $record @('Schema','RunId','Sequence','Id','Path','Name','Before','After')
        if (($record.Schema -isnot [long] -and $record.Schema -isnot [int]) -or $record.Schema -ne 2 -or
            ($record.Sequence -isnot [long] -and $record.Sequence -isnot [int]) -or $record.Sequence -ne $i -or
            $record.RunId -isnot [string] -or $record.RunId -cne $RunId) { throw 'Invalid record identity.' }
        if ($record.Id -isnot [string] -or $record.Path -isnot [string] -or $record.Name -isnot [string]) {
            throw 'Invalid record target.'
        }
        $allowed = @($AllowedTweaks | Where-Object {
            $_.Id -ceq $record.Id -and $_.Path -ceq $record.Path -and $_.Name -ceq $record.Name
        })
        $target = "$($record.Path)|$($record.Name)"
        if ($allowed.Count -ne 1) { throw 'Record does not match the current catalogue.' }
        Assert-WinimalTarget $Context $allowed[0]
        # Mutate only the trusted catalogue spelling, never a journal-supplied path.
        $record.Path = $allowed[0].Path
        $record.Name = $allowed[0].Name
        $record.Before = ConvertFrom-WinimalBackup $record.Before
        $record.After = ConvertFrom-WinimalBackup $record.After
        Assert-WinimalOriginal $Context $record.Before
        if ($seen.ContainsKey($target) -or
            -not (Test-WinimalStateEqual $record.After (Get-WinimalDesiredState $allowed[0])) -or
            (Test-WinimalStateEqual $record.Before $record.After)) { throw 'Invalid or duplicate journal target.' }
        $seen[$target] = $true
        $files.Remove("$prefix.json")
        $files.Remove("$prefix.done")
        if ($files.ContainsKey("$prefix.undo")) {
            if ($files["$prefix.undo"] -cne $digest -or $files["$prefix.restored"] -cne $digest) {
                throw "Interrupted rollback of $prefix. Review manually."
            }
            $files.Remove("$prefix.undo")
            $files.Remove("$prefix.restored")
            continue
        }
        [pscustomobject]@{Record=$record;Base=(Join-Path $path $prefix);Digest=$digest}
    }
    if ($files.Count) { throw 'Unmatched journal markers. Review manually.' }
}
