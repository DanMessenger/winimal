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
