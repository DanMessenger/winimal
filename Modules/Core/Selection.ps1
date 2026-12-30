function Get-WinimalCatalogue {
    param([string]$Config = (Join-Path $PSScriptRoot '../../Defaults.psd1'))
    $Directory = Join-Path $PSScriptRoot '../../Config'
    $data = Import-PowerShellDataFile -LiteralPath $Config -ErrorAction Stop
    if (@($data.Keys | Where-Object { $_ -notin 'Enabled','Baseline' }).Count -or $data['Enabled'] -isnot [array]) {
        throw 'Expected an Enabled array of tweak IDs and an optional Baseline version.'
    }
    $baseline = $data['Baseline']
    if ($data.ContainsKey('Baseline') -and ($baseline -isnot [string] -or $baseline -notmatch '\A[0-9]+\.[0-9]+\.[0-9]+\z')) {
        throw 'Invalid configuration baseline version.'
    }
    $enabled = @{}
    foreach ($id in $data.Enabled) {
        if ($id -isnot [string] -or $enabled.ContainsKey($id)) { throw 'Invalid or duplicate configuration ID.' }
        $enabled[$id] = $true
    }
    $seen = @{}
    $targets = @{}
    foreach ($file in Get-ChildItem -LiteralPath $Directory -File -Filter '*.psd1' | Sort-Object Name) {
        foreach ($t in (Import-PowerShellDataFile -LiteralPath $file.FullName).Tweaks) {
            if ($t.Id -isnot [string] -or $t.Id -notmatch '\A[A-Za-z][A-Za-z0-9]*\z' -or $seen.ContainsKey($t.Id) -or
                $t.MinBuild -isnot [int] -or $t.MinBuild -lt 22000 -or
                $t.Risk -notin 'Low','Compatibility','DataLoss' -or -not $t.Description -or -not $t.Note -or
                $t.Restart -isnot [string] -or $t.Restart -notin 'Unknown','ReopenApp','SignOut','PossibleReboot' -or
                $t.Name -isnot [string]) { throw "Invalid or duplicate tweak in $($file.Name)." }
            if ($t.Type -in 'App','Feature' -and ($t.KeepIf -isnot [string] -or [string]::IsNullOrWhiteSpace($t.KeepIf))) {
                throw "Missing keep guidance for $($t.Id)."
            }
            $seen[$t.Id] = $true
            if (-not $t.ContainsKey('Tier')) {
                $t.Tier = if ($t.Type -ne 'Registry') { 'Advanced' }
                    elseif ($t.Id -in 'OpenExplorerThisPC','HideTaskbarSearch','AlignTaskbarLeft') { 'Experimental' }
                    else { 'Recommended' }
            }
            if ($t.Tier -isnot [string] -or $t.Tier -notin 'Recommended','Optional','Advanced','Experimental') {
                throw "Invalid tier for $($t.Id)."
            }
            $target = "$($t.Type)|$($t.Name)"
            switch ($t.Type) {
                Registry {
                    $t.Recovery = 'Registry restore'
                    $target += "|$($t.Path)"
                    Assert-WinimalTarget @{Scope=(Get-WinimalScope $t)} $t
                    if ($t.Path -match 'Defender|WindowsUpdate|Firewall|SecurityCenter|\\Services\\|\\Policies\\' -or
                        $t.Kind -notin 'String','DWord' -or ($t.Kind -eq 'String' -and $t.Value -isnot [string]) -or
                        ($t.Kind -eq 'DWord' -and $t.Value -isnot [int])) { throw "Invalid registry setting $($t.Id)." }
                }
                App {
                    if ($t.Name -notin $script:allowedApps) { throw 'Unknown application.' }
                    $t.Recovery = 'Manual reinstall'
                    $t.Verify = "Check that $($t.Name) is absent for the current user."
                }
                Feature {
                    $t.Recovery = 'Manual re-enable'
                    if (-not $script:allowedFeatures.ContainsKey($t.Id) -or
                        $t.Name -ne $script:allowedFeatures[$t.Id]) { throw 'Unknown feature.' }
                }
                default { throw "Unknown tweak type $($t.Type)." }
            }
            if ($t.Verify -isnot [string] -or [string]::IsNullOrWhiteSpace($t.Verify)) {
                throw "Missing verification guidance for $($t.Id)."
            }
            if ($targets.ContainsKey($target)) { throw "Duplicate target $target." }
            $targets[$target] = $true
            $t.Category = $file.BaseName
            $t.Enabled = $enabled.ContainsKey($t.Id)
            $t.Baseline = $baseline
            $t
        }
    }
    foreach ($id in $enabled.Keys) {
        if (-not $seen.ContainsKey($id)) { throw "Unknown configuration ID '$id'." }
    }
}

function Get-WinimalSelection {
    param([array]$Catalogue,[string[]]$Include,[string[]]$Exclude,[string[]]$Only,
          [switch]$RemoveApps,[switch]$DisableFeatures,[int]$Build=[Environment]::OSVersion.Version.Build)
    if ($Only -and ($Include -or $Exclude)) { throw 'Use -Only independently of -Include and -Exclude.' }
    $explicit = @{}
    foreach ($id in @($Include) + @($Exclude) + @($Only)) {
        if ($null -eq $id) { continue }
        if ($id -notin $Catalogue.Id -or $explicit.ContainsKey($id)) { throw "Unknown, duplicate or conflicting ID '$id'." }
        $explicit[$id] = $true
    }
    $selection = @(foreach ($t in $Catalogue) {
        $requested = $t.Id -in $Only -or $t.Id -in $Include
        if ($t.Id -in $Exclude -or (-not $requested -and ($Only -or -not $t.Enabled))) { continue }
        if ($Build -lt $t.MinBuild) {
            if ($requested) { throw "Unsupported Windows build for $($t.Id)." }
            Write-Warning "Skipping unsupported $($t.Id)."
            continue
        }
        if ($t.Type -eq 'App' -and -not $RemoveApps) {
            if ($requested) { throw "$($t.Id) requires -RemoveApps." }
            continue
        }
        if ($t.Type -eq 'Feature' -and -not $DisableFeatures) {
            if ($requested) { throw "$($t.Id) requires -DisableFeatures." }
            continue
        }
        $t
    })
    if (-not $selection.Count) { throw 'No settings selected.' }
    $selection
}

function Get-WinimalPreview {
    param([array]$Selection)
    foreach ($t in $Selection) {
        $status = 'Check on apply'
        if ($t.Type -eq 'Registry') {
            $before = Get-WinimalRegistryState $t.Path $t.Name
            Assert-WinimalOriginal @{Scope=(Get-WinimalScope $t)} $before
            $status = if (Test-WinimalStateEqual $before (Get-WinimalDesiredState $t)) { 'Configured' } else { 'Change' }
        } elseif ($t.Type -eq 'App') {
            if ($PSVersionTable.PSEdition -ne 'Desktop') { throw 'Use Windows PowerShell 5.1 for app removal.' }
            $status = if (Get-WinimalPackage $t.Name) { 'Remove' } else { 'Absent or protected' }
        }
        [pscustomobject]@{
            Id=$t.Id; Category=$t.Category; Status=$status; Description=$t.Description; Note=$t.Note
            Pending=($status -notin 'Configured','Absent or protected'); Tweak=$t
        }
    }
}
