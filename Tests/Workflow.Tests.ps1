BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../Modules/UI/UI.psm1') -Force
    $catalogue = @(Get-WinimalCatalogue)
}
Describe 'One maximum configuration' {
    It 'uses only matching evidence and gives build requirements precedence' {
        $item = @($catalogue | Where-Object Id -eq ShowExtensions)
        $record = @{Id='ShowExtensions'; Build=26100; Edition='Core'; HostMajor=$PSVersionTable.PSVersion.Major
                    Outcome='NoEffect'; Evidence='Synthetic observation'}
        (Get-WinimalCompatibility $item 26100 Core @($record)).Status | Should -Be NoEffect
        (Get-WinimalCompatibility $item 26100 Professional @($record)).Status | Should -Be Untested
        (Get-WinimalCompatibility $item 19045 Core @()).Status | Should -Be 'Unsupported build'
        $record.HostMajor = 99
        (Get-WinimalCompatibility $item 26100 Core @($record)).Status | Should -Be Untested
    }
    It 'distinguishes exclusions from later defaults without changing selection' {
        $file = Join-Path $TestDrive baseline.psd1
        "@{Baseline='0.3.0';Enabled=@('ShowHidden')}" | Set-Content $file
        $custom = @(Get-WinimalCatalogue -Config $file)
        $future = @{Id='FutureSetting';Type='Registry';Enabled=$false;MinBuild=22000;Tier='Optional'}
        $shipped = $future.Clone()
        $shipped.Enabled = $true
        $rows = @(Compare-WinimalConfig ($custom + $future) ($catalogue + $shipped) 26100)
        ($rows | Where-Object Id -eq ShowHidden).Selection | Should -Be Enabled
        ($rows | Where-Object Id -eq DisableXps).Selection | Should -Be Excluded
        ($rows | Where-Object Id -eq DisableXps).CliRequirement | Should -Be '-DisableFeatures'
        ($rows | Where-Object Id -eq FutureSetting).Selection | Should -Be 'New default (off)'
        $future.Enabled | Should -BeFalse
    }
    It 'provides recovery and verification guidance for every candidate' {
        $recovery = @{Registry='Registry restore'; App='Manual reinstall'; Feature='Manual re-enable'}
        foreach ($t in $catalogue) {
            $t.Recovery | Should -Be $recovery[$t.Type]
            $t.Verify | Should -Not -BeNullOrEmpty
            $t.Restart | Should -BeIn @('Unknown','SignOut','ReopenApp','PossibleReboot')
            if ($t.Type -ne 'Registry') { $t.KeepIf | Should -Not -BeNullOrEmpty }
        }
    }
    It 'shows only pending recovery counts and keep guidance in both previews' {
        $states = @{ShowExtensions='Change'; ShowHidden='Configured'; RemovePhoneLink='Remove'
                    RemoveXboxOverlay='Absent or protected'; DisableXps='Check on apply'}
        $rows = @(foreach ($t in $catalogue) {
            if ($states.ContainsKey($t.Id)) {
                [pscustomobject]@{
                    Tweak=$t; Id=$t.Id; Category=$t.Category; Description=$t.Description; Note=$t.Note
                    Status=$states[$t.Id]; Pending=$states[$t.Id] -notin 'Configured','Absent or protected'
                }
            }
        })
        foreach ($details in $false,$true) {
            $output = (Show-WinimalPlan $rows -Details:$details 6>&1) -join "`n"
            $output | Should -Match 'Registry restore \| 1 pending'
            $output | Should -Match 'Manual reinstall \| 1 pending'
            $output | Should -Match 'Manual re-enable \| 1 pending'
            $output | Should -Match 'sync phone messages'
            $output | Should -Match 'print documents to XPS'
            $output | Should -Match 'permanently delete'
            $output | Should -Not -Match 'record clips with Game Bar'
            if ($details) { $output | Should -Match 'Verify manually: Check that Explorer' }
        }
    }
    It 'keeps experimental preferences out of the 33 shipped selections' {
        $optional = @($catalogue | Where-Object { -not $_.Enabled })
        $optional.Count | Should -Be 112
        @($optional | Where-Object { $_.Type -eq 'App' -or $_.Tier -eq 'Recommended' }).Count | Should -Be 0
        @(Get-WinimalSelection $catalogue -Only $optional.Id -DisableFeatures -Build 26100).Count | Should -Be 112
        $all = @(Get-WinimalSelection $catalogue -Build 26100 -RemoveApps -DisableFeatures)
        $all.Count | Should -Be 33
        $base = @(Get-WinimalSelection $catalogue -Build 26100)
        $base.Count | Should -Be 21
        $base.Id | Should -Contain LongPaths
        $base.Id | Should -Contain ShowHidden
        @($base | Where-Object Type -ne Registry).Count | Should -Be 0
    }
    It 'allows an edited copy with additive and subtractive overrides' {
        $file = Join-Path $TestDrive 'My choices.psd1'
        "@{Enabled=@('HideWidgets','LongPaths')}" | Set-Content $file
        $custom = @(Get-WinimalCatalogue -Config $file)
        $chosen = @(Get-WinimalSelection $custom -Build 26100 -Exclude LongPaths -Include ShowHidden)
        $chosen.Id | Sort-Object | Should -Be @('HideWidgets','ShowHidden')
        @(Get-WinimalSelection $custom -Build 26100 -Only ShowExtensions).Count | Should -Be 1
    }
    It 'does not silently use defaults for an empty file selection' {
        $file = Join-Path $TestDrive empty.psd1
        '@{Enabled=@()}' | Set-Content $file
        $empty = @(Get-WinimalCatalogue -Config $file)
        { Get-WinimalSelection $empty -Build 26100 } | Should -Throw '*No settings*'
    }
    It 'rejects invalid configuration <Ids>' -ForEach @(
        @{Ids="'WrongId'"},@{Ids="'LongPaths','longpaths'"},@{Ids='1'}
    ) {
        $file = Join-Path $TestDrive bad.psd1
        "@{Enabled=@($Ids)}" | Set-Content $file
        { Get-WinimalCatalogue -Config $file } | Should -Throw
    }
    It 'rejects conflicts, unsupported IDs and missing consent' {
        { Get-WinimalSelection $catalogue -Only RemoveCopilot -Build 26100 } | Should -Throw '*RemoveApps*'
        { Get-WinimalSelection $catalogue -Include DisableXps -Build 26100 } | Should -Throw '*DisableFeatures*'
        { Get-WinimalSelection $catalogue -Exclude Wrong } | Should -Throw '*Unknown*'
        { Get-WinimalSelection $catalogue -Exclude LongPaths -Include LongPaths } | Should -Throw '*conflicting*'
        { Get-WinimalSelection $catalogue -Only ShowHidden -Build 19045 } | Should -Throw '*Unsupported*'
    }
    It 'does not call DISM while preparing feature candidates' {
        $selection = @(Get-WinimalSelection $catalogue -Only DisableXps -DisableFeatures -Build 26100)
        (Get-WinimalPreview $selection).Status | Should -Be 'Check on apply'
    }
}
Describe 'Combined workflow' {
    BeforeEach {
        $root = Join-Path $TestDrive ([guid]::NewGuid().ToString('N'))
        $history = Join-Path $root History
        $runs = Join-Path $root Runs
        $machine = $catalogue | Where-Object { $_.Id -eq 'LongPaths' }
        $user = $catalogue | Where-Object { $_.Id -eq 'HideWidgets' }
        $plan = @(
            [pscustomobject]@{Pending=$true;Tweak=$machine;Status='Change'}
            [pscustomobject]@{Pending=$true;Tweak=$user;Status='Change'}
        )
        Mock -ModuleName UI Get-WinimalHistoryRoot { $history }
        Mock -ModuleName UI New-WinimalContext {
            @{RunId='20261228-100000-0123456789abcdef0123456789abcdef';Scope='User';StateRoot=$runs
              SessionLock=$null;Changed=0;Sequence=0;Errors=0;Reboot=$false}
        }
        Mock -ModuleName UI Assert-WinimalScope {}
        Mock -ModuleName UI Open-WinimalLock {}
        Mock -ModuleName UI Get-WinimalAudit { [pscustomobject]@{Schema=1;Metrics=@{ProcessCount=1}} }
        Mock -ModuleName UI Invoke-WinimalMachine {
            [pscustomobject]@{Failed=$false;Changed=1;Backup=$true;Reboot=$false}
        }
        Mock -ModuleName UI Invoke-WinimalRegistryTweak {
            $path = Join-Path $Context.StateRoot $Context.RunId
            New-Item -ItemType Directory -Path $path | Out-Null
            New-Item -ItemType File -Path (Join-Path $path '00001.json') | Out-Null
            $Context.Sequence++
            $Context.Changed++
        }
        Mock -ModuleName UI Restore-WinimalRun {}
    }
    It 'neither writes nor elevates in preview' {
        Invoke-WinimalApply $plan -WhatIf
        Test-Path $root | Should -BeFalse
        Should -Invoke Invoke-WinimalMachine -ModuleName UI -Times 0 -Exactly
        Should -Invoke Invoke-WinimalRegistryTweak -ModuleName UI -Times 0 -Exactly
        Should -Invoke Open-WinimalLock -ModuleName UI -Times 0 -Exactly
        Should -Invoke Get-WinimalAudit -ModuleName UI -Times 0 -Exactly
    }
    It 'skips elevation for an already configured machine setting' {
        $plan[0].Pending = $false
        Invoke-WinimalApply $plan -Confirm:$false
        Should -Invoke Invoke-WinimalMachine -ModuleName UI -Times 0 -Exactly
        Should -Invoke Invoke-WinimalRegistryTweak -ModuleName UI -Times 1 -Exactly
    }
    It 'keeps planned manual recovery visible after registry restore' {
        Mock -ModuleName UI Invoke-WinimalApplication {}
        foreach ($id in 'RemovePhoneLink','DisableXps') {
            $plan += [pscustomobject]@{Pending=$true; Tweak=($catalogue | Where-Object Id -eq $id); Status='Pending'}
        }
        Invoke-WinimalApply $plan -RemoveApps -DisableFeatures -Confirm:$false
        Invoke-WinimalRestore $catalogue -Confirm:$false
        $run = Get-WinimalHistory
        $run.Status | Should -Be 'Registry restored'
        $run.ManualRecoveryPlanned | Should -Be 'Reinstall apps, Re-enable features'
        $run.Available | Should -BeFalse
        $guide = (Show-WinimalRecoveryGuide $catalogue $run.RunId 6>&1) -join "`n"
        $guide | Should -Match 'Microsoft.YourPhone'
        $guide | Should -Match 'Printing-XPSServices-Features'
        $guide | Should -Not -Match 'WorkFolders-Client|Microsoft.GamingApp'
        $guide | Should -Not -Match 'Preview registry recovery'
        Set-Content -LiteralPath "$($run.Path)\selection.json" -Value '["InvalidId"]'
        { Show-WinimalRecoveryGuide $catalogue $run.RunId } | Should -Throw '*Unrecognised*'
    }
    It 'links the two journals, captures both audits and consumes restore history' {
        Invoke-WinimalApply $plan -Confirm:$false
        Should -Invoke Get-WinimalAudit -ModuleName UI -Times 2 -Exactly
        Should -Invoke Invoke-WinimalMachine -ModuleName UI -Times 1 -Exactly -ParameterFilter { $Action -eq 'Apply' -and $Ids -contains 'LongPaths' }
        $run = Get-WinimalHistory
        $run.Available | Should -BeTrue
        $run.UserCount | Should -Be 1
        $run.Machine | Should -BeTrue
        Test-Path "$($run.Path)\before.json" | Should -BeTrue
        Test-Path "$($run.Path)\after.json" | Should -BeTrue
        Invoke-WinimalRestore $catalogue -WhatIf
        Should -Invoke Invoke-WinimalMachine -ModuleName UI -Times 0 -Exactly -ParameterFilter { $Action -eq 'Restore' }
        (Get-WinimalHistory).Available | Should -BeTrue
        Invoke-WinimalRestore $catalogue -Confirm:$false
        (Get-WinimalHistory).Available | Should -BeFalse
        Invoke-WinimalRestore $catalogue -Confirm:$false
        Should -Invoke Invoke-WinimalMachine -ModuleName UI -Times 1 -Exactly -ParameterFilter { $Action -eq 'Restore' -and $RunId -eq $run.RunId }
    }
    It 'stops before user writes on failed elevation and still captures the final audit' {
        Mock -ModuleName UI Invoke-WinimalMachine { throw 'UAC cancelled' }
        { Invoke-WinimalApply $plan -Confirm:$false } | Should -Throw '*cancelled*'
        Should -Invoke Invoke-WinimalRegistryTweak -ModuleName UI -Times 0 -Exactly
        Should -Invoke Get-WinimalAudit -ModuleName UI -Times 2 -Exactly
    }
    It 'does not change anything if baseline capture fails' {
        Mock -ModuleName UI Get-WinimalAudit { throw 'No audit' }
        { Invoke-WinimalApply $plan -Confirm:$false } | Should -Throw '*No audit*'
        Should -Invoke Invoke-WinimalMachine -ModuleName UI -Times 0 -Exactly
        Should -Invoke Invoke-WinimalRegistryTweak -ModuleName UI -Times 0 -Exactly
    }
    It 'does not offer cancelled elevation as a pending restore' {
        Mock -ModuleName UI Invoke-WinimalMachine { throw [OperationCanceledException]::new('Cancelled') }
        { Invoke-WinimalApply $plan -Confirm:$false } | Should -Throw '*Cancelled*'
        (Get-WinimalHistory).Available | Should -BeFalse
        (Get-WinimalHistory).Status | Should -Be 'Cancelled'
    }
    It 'requires separate consent even for a prebuilt plan' {
        $plan[0].Tweak = $catalogue | Where-Object { $_.Id -eq 'DisableXps' }
        $plan[1].Tweak = $catalogue | Where-Object { $_.Id -eq 'RemoveSolitaire' }
        { Invoke-WinimalApply $plan -RemoveApps -Confirm:$false } | Should -Throw '*Feature*'
        { Invoke-WinimalApply $plan -DisableFeatures -Confirm:$false } | Should -Throw '*App removal*'
        Should -Invoke Open-WinimalLock -ModuleName UI -Exactly -Times 0
    }
    It 'never starts machine restore if user preflight detects drift' {
        Invoke-WinimalApply $plan -Confirm:$false
        Mock -ModuleName UI Restore-WinimalRun { $Context.Errors++ }
        { Invoke-WinimalRestore $catalogue -Confirm:$false } | Should -Throw '*drift*'
        (Get-WinimalHistory).Available | Should -BeTrue
        Should -Invoke Invoke-WinimalMachine -ModuleName UI -Exactly -Times 0 -ParameterFilter { $Action -eq 'Restore' }
    }
}

Describe 'Elevation protocol' {
    BeforeEach {
        Mock -ModuleName UI Test-WinimalAdmin { $false }
        Mock -ModuleName UI Start-Process { [pscustomobject]@{ExitCode=1075} }
    }
    It 'reuses an administrator console without asking for UAC again' {
        Mock -ModuleName UI Test-WinimalAdmin { $true }
        InModuleScope UI {
            $null = Invoke-WinimalMachine Apply '20261228-100000-0123456789abcdef0123456789abcdef' @('LongPaths')
            $ctx = @{Protected=$true;StateRoot=$TestDrive}
            Get-WinimalHistoryRoot $ctx | Should -Be (Join-Path $TestDrive History)
        }
        Should -Invoke Start-Process -ModuleName UI -Exactly -Times 1 -ParameterFilter {
            $NoNewWindow -and -not $Verb -and $Wait
        }
    }
    It 'uses one fixed helper with validated switches and decodes its report' {
        InModuleScope UI {
            $id = '20261228-100000-0123456789abcdef0123456789abcdef'
            $result = Invoke-WinimalMachine Apply $id @('LongPaths','DisableXps','DisableWorkFolders') -DisableFeatures
            $result.Reboot | Should -BeTrue
            $result.Changed | Should -Be 3
            $result.Backup | Should -BeTrue
            $result.Failed | Should -BeFalse
        }
        Should -Invoke Start-Process -ModuleName UI -Exactly -Times 1 -ParameterFilter {
            $Verb -eq 'RunAs' -and $Wait -and $PassThru -and $ArgumentList -contains '-NoProfile' -and
            $ArgumentList -contains '-DisableFeatures' -and $ArgumentList -contains '-LongPaths' -and
            $ArgumentList -notcontains '-ExecutionPolicy' -and $ArgumentList -notcontains '-Command' -and
            (Test-Path -LiteralPath ($ArgumentList[3].Trim('"')))
        }
    }
    It 'carries all eleven machine changes without colliding with result flags' {
        Mock -ModuleName UI Start-Process { [pscustomobject]@{ExitCode=1083} }
        InModuleScope UI {
            $ids = @(Get-WinimalCatalogue | Where-Object { (Get-WinimalScope $_) -eq 'Machine' } | ForEach-Object { $_.Id })
            $result = Invoke-WinimalMachine Apply '20261228-100000-0123456789abcdef0123456789abcdef' $ids -DisableFeatures
            $result.Changed | Should -Be 11
            $result.Backup | Should -BeTrue
            $result.Reboot | Should -BeTrue
            $result.Failed | Should -BeFalse
        }
    }
    It 'rejects unrecognised IDs, malformed run IDs and missing consent before launch' {
        InModuleScope UI {
            $id = '20261228-100000-0123456789abcdef0123456789abcdef'
            { Invoke-WinimalMachine Apply $id @('Other') } | Should -Throw
            { Invoke-WinimalMachine Restore '..\other' } | Should -Throw
            { Invoke-WinimalMachine Apply $id @('DisableXps') } | Should -Throw
        }
        Should -Invoke Start-Process -ModuleName UI -Exactly -Times 0
    }
    It 'never treats an ordinary shell failure as a successful operation' {
        Mock -ModuleName UI Start-Process { [pscustomobject]@{ExitCode=1} }
        InModuleScope UI {
            { Invoke-WinimalMachine Restore '20261228-100000-0123456789abcdef0123456789abcdef' } | Should -Throw '*helper failed*'
        }
    }
}
Describe 'Menu selection' {
    It 'can clear the defaults, select two IDs and return to review' {
        $answers = [Collections.Generic.Queue[string]]::new()
        foreach ($answer in 'N','1,2','') { $answers.Enqueue($answer) }
        Mock -ModuleName UI Read-Host { $answers.Dequeue() }
        Mock -ModuleName UI Write-Host {}
        InModuleScope UI {
            $choices = @{Third=$true}
            $items = @(foreach ($id in 'First','Second','Third') {
                @{Id=$id;Description=$id;Category='Interface';Type='Registry';Tier='Optional'}
            })
            Edit-WinimalSelection $items $choices | Should -BeTrue
            $choices.Keys | Sort-Object | Should -Be @('First','Second')
        }
    }
}

Describe 'User apply and automatic restore on a disposable registry key' {
    BeforeAll {
        Import-Module (Join-Path $PSScriptRoot '../Modules/Core/Core.psm1') -Force
        Import-Module (Join-Path $PSScriptRoot '../Modules/UI/UI.psm1') -Force
    }
    It 'applies once and restores with isolated history (Administrator = <Elevated>)' -ForEach @(
        @{Elevated=$false},@{Elevated=$true}
    ) {
        $key = 'HKCU:\Software\WinimalTest-' + [guid]::NewGuid().ToString('N')
        $t = @{Id='Example';Path=$key;Name='Example';Kind='DWord';Value=1;Type='Registry'
               Category='Interface';Description='Isolated preference';Note='Test'}
        $runs = Join-Path $TestDrive "Runs-$Elevated"
        $history = Join-Path $TestDrive History
        Mock -ModuleName Core Get-WinimalRoot { $runs }
        Mock -ModuleName Core Test-WinimalAdmin { $Elevated }
        if ($Elevated) {
            # Simulate only the token and ACL on a non-admin runner.
            New-Item -ItemType Directory -Path $runs | Out-Null
            Mock -ModuleName Core Assert-WinimalMachineAcl {}
        } else {
            Mock -ModuleName UI Get-WinimalHistoryRoot { $history }
        }
        Mock -ModuleName UI Get-WinimalAudit { [pscustomobject]@{Schema=1;Metrics=@{ProcessCount=1}} }
        Mock -ModuleName UI Invoke-WinimalMachine { throw 'No elevation expected' }
        try {
            InModuleScope UI -Parameters @{expected=$runs} {
                param($expected)
                (New-WinimalContext Apply).StateRoot | Should -BeExactly $expected
            }
            $plan = @(Get-WinimalPreview @($t))
            Invoke-WinimalApply $plan -Confirm:$false
            (Get-WinimalRegistryState $key Example).Value | Should -Be 1
            $run = Get-WinimalHistory
            $run.UserCount | Should -Be 1
            $run.Machine | Should -BeFalse
            if ($Elevated) {
                (Split-Path -Parent $run.Path) | Should -Be (Join-Path $runs History)
                Should -Invoke Assert-WinimalMachineAcl -ModuleName Core -Times 1
            }
            $plan = @(Get-WinimalPreview @($t))
            Invoke-WinimalApply $plan -Confirm:$false
            @(Get-WinimalHistory).Count | Should -Be 1
            Should -Invoke Get-WinimalAudit -ModuleName UI -Times 2 -Exactly
            Invoke-WinimalRestore @($t) -WhatIf
            (Get-WinimalRegistryState $key Example).Value | Should -Be 1
            Invoke-WinimalRestore @($t) -Confirm:$false
            (Get-WinimalRegistryState $key Example).Present | Should -BeFalse
            (Get-WinimalHistory).Status | Should -Be 'Registry restored'
        } finally {
            if (Test-Path -LiteralPath $key) { Remove-Item -LiteralPath $key -Force }
        }
    }
}

Describe 'One confirmation for the reviewed plan' {
    BeforeEach {
        $items = @(
            [pscustomobject]@{Status='Remove';Pending=$true;Tweak=@{Type='App'}}
            [pscustomobject]@{Status='Check on apply';Pending=$true;Tweak=@{Type='Feature'}}
        )
        Mock -ModuleName UI Get-WinimalPreview { $items }
        Mock -ModuleName UI Show-WinimalPlan {}
        Mock -ModuleName UI Write-Host {}
        Mock -ModuleName UI Write-Warning { throw $Message } -ParameterFilter { $Message -notlike 'App removal omitted*' }
        Mock -ModuleName UI Invoke-WinimalApply {}
        $responses = [Collections.Generic.Queue[string]]::new()
        Mock -ModuleName UI Read-Host {
            if (-not $responses.Count) { throw 'Unexpected extra prompt' }
            $responses.Dequeue()
        }
    }
    It 'accepts <Answer> for both displayed groups without extra prompts' -ForEach @(
        @{Answer='y'},@{Answer='Y'}
    ) {
        foreach ($inputText in '1','D',$Answer,'0') { $responses.Enqueue($inputText) }
        Show-WinimalMenu $catalogue 26100
        Should -Invoke Invoke-WinimalApply -ModuleName UI -Exactly -Times 1 -ParameterFilter {
            $RemoveApps -and $DisableFeatures -and $Plan.Count -eq 2
        }
        Should -Invoke Read-Host -ModuleName UI -Exactly -Times 4
    }
    It 'makes no changes for Enter, N, the old shortcut or invalid input' {
        foreach ($inputText in '1','','1','n','1','A','1','unexpected','0') { $responses.Enqueue($inputText) }
        Show-WinimalMenu $catalogue 26100
        Should -Invoke Invoke-WinimalApply -ModuleName UI -Exactly -Times 0
    }
    It 'does not consent to groups absent from the plan' {
        $items = @([pscustomobject]@{Status='Change';Pending=$true;Tweak=@{Type='Registry'}})
        foreach ($inputText in '1','y','0') { $responses.Enqueue($inputText) }
        Show-WinimalMenu $catalogue 26100
        Should -Invoke Invoke-WinimalApply -ModuleName UI -Exactly -Times 1 -ParameterFilter {
            -not $RemoveApps -and -not $DisableFeatures
        }
    }
}
