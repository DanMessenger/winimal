BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../Modules/Core/Core.psm1') -Force
}
Describe 'Registry state comparison' {
    It 'distinguishes absent from a present zero' {
        Test-WinimalStateEqual @{Present=$false;Kind=$null;Value=$null} @{Present=$true;Kind='DWord';Value=0} | Should -BeFalse
    }
    It 'recognises two missing values' {
        Test-WinimalStateEqual @{Present=$false} @{Present=$false} | Should -BeTrue
    }
    It 'compares value kinds' {
        Test-WinimalStateEqual @{Present=$true;Kind='String';Value='1'} @{Present=$true;Kind='DWord';Value=1} | Should -BeFalse
    }
    It 'compares DWORD numeric values' {
        Test-WinimalStateEqual @{Present=$true;Kind='DWord';Value=1} @{Present=$true;Kind='DWord';Value=[long]1} | Should -BeTrue
    }
}
Describe 'Registry apply, preview and rollback (isolated HKCU test key)' -Skip:([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
    BeforeEach {
        Mock -ModuleName Core Test-WinimalAdmin { $false }
        $key = 'HKCU:\Software\WinimalTest-' + [guid]::NewGuid().ToString('N')
        $state = Join-Path $TestDrive ([guid]::NewGuid().ToString('N'))
        $tweak = @{ Id='TestValue'; Path=$key; Name='Test'; Value=1; Enabled=$true; Description='Disposable test setting' }
        $ctx = New-WinimalContext -Mode Apply -StateRoot $state
    }
    AfterEach {
        if (Test-Path -LiteralPath $key) { Remove-Item -LiteralPath $key -Recurse -Force }
    }
    It 'does not create a key or journal in WhatIf' {
        Invoke-WinimalRegistryTweak -Context $ctx -Tweak $tweak -WhatIf
        Test-Path -LiteralPath $key | Should -BeFalse
        Test-Path -LiteralPath $state | Should -BeFalse
    }
    It 'does not create a key or journal on audit' {
        $ctx.Mode='Audit'
        Invoke-WinimalRegistryTweak -Context $ctx -Tweak $tweak
        Test-Path -LiteralPath $key | Should -BeFalse
        Test-Path -LiteralPath $state | Should -BeFalse
    }
    It 'leaves the original untouched when the backup cannot be written' {
        Mock -ModuleName Core Move-Item { throw 'Cannot finalise backup' }
        Invoke-WinimalRegistryTweak -Context $ctx -Tweak $tweak -Confirm:$false
        Should -Invoke Move-Item -ModuleName Core -Times 1 -Exactly
        $ctx.Errors | Should -Be 1
        Test-Path -LiteralPath $key | Should -BeFalse
    }
    It 'applies, detects no-op, and restores an absent original' {
        Invoke-WinimalRegistryTweak -Context $ctx -Tweak $tweak -Confirm:$false
        $ctx.Errors | Should -Be 0
        (Get-WinimalRegistryState $key 'Test').Value | Should -Be 1
        Invoke-WinimalRegistryTweak -Context $ctx -Tweak $tweak -Confirm:$false
        @(Get-ChildItem $ctx.RunPath -Filter '000*.json').Count | Should -Be 1
        $restore = New-WinimalContext -Mode Rollback -StateRoot $state
        Restore-WinimalRun -Context $restore -RunId $ctx.RunId -AllowedTweaks @($tweak) -Confirm:$false
        $restore.Errors | Should -Be 0
        (Get-WinimalRegistryState $key 'Test').Present | Should -BeFalse
    }
    It 'restores the original type and value' {
        New-Item -Path $key -Force | Out-Null
        New-ItemProperty -Path $key -Name Test -PropertyType String -Value 'original' | Out-Null
        Invoke-WinimalRegistryTweak -Context $ctx -Tweak $tweak -Confirm:$false
        $restore = New-WinimalContext -Mode Rollback -StateRoot $state
        Restore-WinimalRun -Context $restore -RunId $ctx.RunId -AllowedTweaks @($tweak) -Confirm:$false
        $restored = Get-WinimalRegistryState $key 'Test'
        $restored.Kind | Should -Be 'String'
        $restored.Value | Should -Be 'original'
    }
    It 'applies and restores a String target' {
        $tweak.Kind='String'
        $tweak.Value='0'
        New-Item -Path $key -Force | Out-Null
        New-ItemProperty -Path $key -Name Test -PropertyType String -Value '1' | Out-Null
        Invoke-WinimalRegistryTweak -Context $ctx -Tweak $tweak -Confirm:$false
        $ctx.Errors | Should -Be 0
        (Get-WinimalRegistryState $key 'Test').Value | Should -Be '0'
        $restore = New-WinimalContext -Mode Rollback -StateRoot $state
        Restore-WinimalRun -Context $restore -RunId $ctx.RunId -AllowedTweaks @($tweak) -Confirm:$false
        $restore.Errors | Should -Be 0
        (Get-WinimalRegistryState $key 'Test').Value | Should -Be '1'
    }
    It 'does not overwrite drift' {
        Invoke-WinimalRegistryTweak -Context $ctx -Tweak $tweak -Confirm:$false
        $ctx.Errors | Should -Be 0
        (Get-WinimalRegistryState $key 'Test').Value | Should -Be 1
        Set-ItemProperty -LiteralPath $key -Name Test -Value 7
        $restore = New-WinimalContext -Mode Rollback -StateRoot $state
        Restore-WinimalRun -Context $restore -RunId $ctx.RunId -AllowedTweaks @($tweak) -Confirm:$false
        $restore.Errors | Should -Be 1
        (Get-WinimalRegistryState $key 'Test').Value | Should -Be 7
    }
    It 'previews rollback without writing' {
        Invoke-WinimalRegistryTweak -Context $ctx -Tweak $tweak -Confirm:$false
        $restore = New-WinimalContext -Mode Rollback -StateRoot $state
        Restore-WinimalRun -Context $restore -RunId $ctx.RunId -AllowedTweaks @($tweak) -WhatIf
        (Get-WinimalRegistryState $key 'Test').Value | Should -Be 1
        $restore.RunPath | Should -BeNullOrEmpty
    }
    It 'rejects a path traversal run ID' {
        { Restore-WinimalRun -Context $ctx -RunId '..\other' -AllowedTweaks @($tweak) -WhatIf } | Should -Throw
    }
}

Describe 'Journal integrity and recovery' {
    BeforeEach {
        Mock -ModuleName Core Test-WinimalAdmin { $false }
        $key = 'HKCU:\Software\WinimalTest-' + [guid]::NewGuid().ToString('N')
        $state = Join-Path $TestDrive ([guid]::NewGuid().ToString('N'))
        $t = @{Id='Isolated';Path=$key;Name='Example';Value=1;Description='Test'}
        $ctx = New-WinimalContext Apply $state
        $restore = New-WinimalContext Rollback $state
        $run = Join-Path $state $ctx.RunId
        $intent = Join-Path $run '00001.json'
        $apply = { Invoke-WinimalRegistryTweak $ctx $t -Confirm:$false }
        $undo = { Restore-WinimalRun $restore $ctx.RunId @($t) -Confirm:$false }
    }
    AfterEach {
        if (Test-Path -LiteralPath $key) { Remove-Item -LiteralPath $key -Recurse -Force }
    }
    It 'refuses incomplete or corrupt runs (<File>)' -ForEach @(
        @{File='manifest.json'},@{File='00001.json'},@{File='00001.done'}
    ) {
        & $apply
        $ctx.Errors | Should -Be 0
        Remove-Item (Join-Path $run $File)
        $undo | Should -Throw
        (Get-WinimalRegistryState $key Example).Value | Should -Be 1
    }
    It 'rejects a changed original even when the altered data has a legal type' {
        & $apply
        $data = Get-Content $intent -Raw | ConvertFrom-Json
        $data.Before = @{Present=$true;Kind='DWord';Value=7}
        $data | ConvertTo-Json -Depth 6 | Set-Content $intent
        $undo | Should -Throw
        (Get-WinimalRegistryState $key Example).Value | Should -Be 1
    }
    It 'rejects a manifest with a foreign or invalid <Field>' -ForEach @(
        @{Field='Sid';Bad='S-1-5-1'},@{Field='Computer';Bad='OTHER-COMPUTER'},
        @{Field='Scope';Bad='Machine'},@{Field='RunId';Bad='different'},
        @{Field='Schema';Bad=1},@{Field='Schema';Bad='2'}
    ) {
        & $apply
        $manifest = Join-Path $run 'manifest.json'
        $data = Get-Content $manifest -Raw | ConvertFrom-Json
        $data.$Field = $Bad
        $data | ConvertTo-Json | Set-Content $manifest -Encoding UTF8
        $undo | Should -Throw
        (Get-WinimalRegistryState $key Example).Value | Should -Be 1
    }
    It 'preflights all records before changing even the last applied value' {
        & $apply
        $second = $t.Clone()
        $second.Id = 'Second'
        $second.Name = 'Second'
        Invoke-WinimalRegistryTweak $ctx $second -Confirm:$false
        $ctx.Errors | Should -Be 0
        { Restore-WinimalRun $restore $ctx.RunId @($second) -Confirm:$false } | Should -Throw '*catalogue*'
        (Get-WinimalRegistryState $key Second).Value | Should -Be 1
        Test-Path (Join-Path $run '00002.undo') | Should -BeFalse
        Restore-WinimalRun $restore $ctx.RunId @($t,$second) -Confirm:$false
        (Get-WinimalRegistryState $key Second).Present | Should -BeFalse
        (Get-WinimalRegistryState $key Example).Present | Should -BeFalse
    }
    It 'leaves no rollback markers or locks in preview' {
        & $apply
        Mock -ModuleName Core Open-WinimalLock { throw 'Unexpected lock' }
        Mock -ModuleName Core Write-WinimalFile { throw 'Unexpected write' }
        Restore-WinimalRun $restore $ctx.RunId @($t) -WhatIf
        Should -Invoke Open-WinimalLock -ModuleName Core -Exactly -Times 0
        Should -Invoke Write-WinimalFile -ModuleName Core -Exactly -Times 0
        (Get-WinimalRegistryState $key Example).Value | Should -Be 1
    }
    It 'requires review after rollback is interrupted before verification' {
        & $apply
        Mock -ModuleName Core Set-WinimalRegistryState { throw 'Interrupted' }
        $undo | Should -Throw '*Interrupted*'
        Test-Path (Join-Path $run '00001.undo') | Should -BeTrue
        Test-Path (Join-Path $run '00001.restored') | Should -BeFalse
        $undo | Should -Throw '*review manually*'
        Should -Invoke Set-WinimalRegistryState -ModuleName Core -Exactly -Times 1
    }
    It 'rejects unexpected files and unfinished intent files' {
        & $apply
        New-Item -ItemType File -Path (Join-Path $run '00002.json.tmp') | Out-Null
        $undo | Should -Throw '*incomplete*'
        (Get-WinimalRegistryState $key Example).Value | Should -Be 1
    }
    It 'refuses rollback after a change to the desired value in the catalogue' {
        & $apply
        $t.Value = 2
        $undo | Should -Throw '*invalid*'
        (Get-WinimalRegistryState $key Example).Value | Should -Be 1
    }
    It 'refuses invalid state <Case> without type coercion' -ForEach @(
        @{Case='absent with payload';Bad=@{Present=$false;Kind=$null;Value=0}},
        @{Case='text flag';Bad=@{Present='false';Kind=$null;Value=$null}},
        @{Case='missing property';Bad=@{Present=$false;Value=$null}},
        @{Case='extra property';Bad=@{Present=$false;Kind=$null;Value=$null;Extra=1}},
        @{Case='overflow';Bad=@{Present=$true;Kind='DWord';Value=[long]2147483648}},
        @{Case='float';Bad=@{Present=$true;Kind='QWord';Value=1.5}},
        @{Case='wrong kind';Bad=@{Present=$true;Kind='Binary';Value=1}},
        @{Case='unencoded string';Bad=@{Present=$true;Kind='String';Value='hello'}},
        @{Case='string numeric';Bad=@{Present=$true;Kind='DWord';Value='1'}}
    ) {
        InModuleScope Core -Parameters @{invalid=$Bad} {
            param($invalid)
            { ConvertFrom-WinimalBackup ([pscustomobject]$invalid) } | Should -Throw
        }
    }
    It 'does not replay a failed write after another writer sets the target' {
        Mock -ModuleName Core Set-WinimalRegistryState { throw 'write failed' }
        & $apply
        $ctx.Errors | Should -Be 1
        Test-Path $intent | Should -BeTrue
        New-Item -Path $key -Force | Out-Null
        New-ItemProperty -Path $key -Name Example -PropertyType DWord -Value 1 | Out-Null
        $undo | Should -Throw
        Should -Invoke Set-WinimalRegistryState -ModuleName Core -Times 1 -Exactly
    }
    It 'refuses replay when verification succeeded but the completion write failed' {
        Mock -ModuleName Core Write-WinimalFile { throw 'completion failed' } -ParameterFilter { $Path -like '*.done' }
        & $apply
        $ctx.Errors | Should -Be 1
        (Get-WinimalRegistryState $key Example).Value | Should -Be 1
        $undo | Should -Throw '*Incomplete*'
        (Get-WinimalRegistryState $key Example).Value | Should -Be 1
    }
    It 'detects a corrupted on-disk backup before attempting the mutation' {
        Mock -ModuleName Core Write-WinimalFile { [IO.File]::WriteAllText($Path,'corrupt') } -ParameterFilter { $Path -like '*.tmp' }
        & $apply
        $ctx.Errors | Should -Be 1
        Test-Path $key | Should -BeFalse
        Test-Path (Join-Path $run '00001.done') | Should -BeFalse
    }
    It 'aborts if the registry changes between backup and mutation' {
        $counter = @{Reads=0}
        Mock -ModuleName Core Get-WinimalRegistryState {
            $counter.Reads++
            return @{Present=$true;Kind='DWord';Value=($counter.Reads + 2)}
        }
        Mock -ModuleName Core Set-WinimalRegistryState { throw 'unexpected mutation' }
        & $apply
        $ctx.Errors | Should -Be 1
        Test-Path $intent | Should -BeTrue
        Should -Invoke Set-WinimalRegistryState -ModuleName Core -Exactly -Times 0
    }
    It 'does not replay a completed rollback when the value later matches the tweak' {
        & $apply
        & $undo
        & $undo
        $restore.Errors | Should -Be 0
        (Get-WinimalRegistryState $key Example).Present | Should -BeFalse
        New-ItemProperty -Path $key -Name Example -PropertyType DWord -Value 1 | Out-Null
        & $undo
        (Get-WinimalRegistryState $key Example).Value | Should -Be 1
    }
    It 'round trips <Kind> without coercing the original' -ForEach @(
        @{Kind='ExpandString';Original='%TEMP%\%PATH%'},
        @{Kind='String';Original='2026-12-28T00:01:02.000Z'},
        @{Kind='String';Original=''},
        @{Kind='QWord';Original=[long]::MaxValue},
        @{Kind='DWord';Original=[int]::MinValue}
    ) {
        New-Item -Path $key -Force | Out-Null
        New-ItemProperty -Path $key -Name Example -PropertyType $Kind -Value $Original | Out-Null
        & $apply
        $ctx.Errors | Should -Be 0
        & $undo
        $restore.Errors | Should -Be 0
        $actual = Get-WinimalRegistryState $key Example
        $actual.Kind | Should -Be $Kind
        $actual.Value | Should -BeExactly $Original
    }
    It 'blocks an elevated caller from replaying a user journal' {
        & $apply
        Mock -ModuleName Core Test-WinimalAdmin { $true }
        $undo | Should -Throw
        (Get-WinimalRegistryState $key Example).Value | Should -Be 1
    }
    It 'blocks a second writer while the scope is locked' {
        & $apply
        $lock = [IO.File]::Open((Join-Path $state 'writer.lock'),'Open','ReadWrite','None')
        try { $undo | Should -Throw } finally { $lock.Dispose() }
        (Get-WinimalRegistryState $key Example).Value | Should -Be 1
        & $undo
        (Get-WinimalRegistryState $key Example).Present | Should -BeFalse
    }
    It 'keeps a single writer lock across a selection and releases it on disposal' {
        $ctx.HoldLock = $true
        try {
            & $apply
            $ctx.SessionLock | Should -Not -BeNullOrEmpty
            $second = $t.Clone()
            $second.Id = 'Second'
            $second.Name = 'Second'
            Invoke-WinimalRegistryTweak $ctx $second -Confirm:$false
            $ctx.Errors | Should -Be 0
            { Open-WinimalLock $restore } | Should -Throw
        } finally { if ($ctx.SessionLock) { $ctx.SessionLock.Dispose() } }
        Restore-WinimalRun $restore $ctx.RunId @($t,$second) -Confirm:$false
        (Get-WinimalRegistryState $key Second).Present | Should -BeFalse
    }
}
