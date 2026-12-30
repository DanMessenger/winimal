BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../Modules/Core/Core.psm1') -Force
}

Describe 'Elevation boundary' {
    It 'classifies all catalogue entries' {
        $items = foreach ($file in Get-ChildItem (Join-Path $PSScriptRoot '../Config') -Filter *.psd1) {
            (Import-PowerShellDataFile $file.FullName).Tweaks
        }
        $machine = @($items | Where-Object { (Get-WinimalScope $_) -eq 'Machine' })
        $machine.Id | Sort-Object | Should -Be @('DisableDirectPlay','DisableNfsClient','DisablePrintToPdf','DisableProjFs','DisableSimpleTcp','DisableTelnet','DisableTftp','DisableTiffFilter','DisableWorkFolders','DisableXps','LongPaths')
        foreach ($item in $items | Where-Object { $_.Type -eq 'Registry' }) {
            InModuleScope Core -Parameters @{entry=$item} {
                param($entry)
                Assert-WinimalTarget @{Scope=(Get-WinimalScope $entry)} $entry
            }
        }
    }
    It 'rejects caller-controlled machine roots even after context creation' {
        { New-WinimalContext Apply $TestDrive Machine } | Should -Throw
        Mock -ModuleName Core Test-WinimalAdmin { $true }
        $ctx = New-WinimalContext Apply -Scope Machine
        $ctx.StateRoot = $TestDrive
        { Open-WinimalLock $ctx -Create } | Should -Throw '*overridden*'
    }
    It 'rejects machine writes from a standard token' {
        Mock -ModuleName Core Test-WinimalAdmin { $false }
        $ctx = New-WinimalContext Apply -Scope Machine
        { Open-WinimalLock $ctx -Create } | Should -Throw '*security context*'
        { Initialize-WinimalJournal $ctx } | Should -Throw '*security context*'
    }
    It 'accepts an elevated user operation only with its protected account root' {
        Mock -ModuleName Core Test-WinimalAdmin { $true }
        $ctx = New-WinimalContext Apply
        $ctx.Scope | Should -Be User
        $ctx.Protected | Should -BeTrue
        (Split-Path -Leaf $ctx.StateRoot) | Should -Be "WinimalAdmin-$($ctx.Sid)"
        Assert-WinimalScope $ctx
        { New-WinimalContext Apply $TestDrive } | Should -Throw
        $ctx.StateRoot = $TestDrive
        { Open-WinimalLock $ctx -Create } | Should -Throw '*overridden*'
    }
    It 'refuses a user operation targeting HKLM before any registry access' {
        Mock -ModuleName Core Get-WinimalRegistryState { throw 'unexpected' }
        $ctx = New-WinimalContext Apply
        $t = @{Id='Wrong';Path='HKLM:\Software\Test';Name='Test';Value=1}
        Invoke-WinimalRegistryTweak $ctx $t -Confirm:$false
        $ctx.Errors | Should -Be 1
        Should -Invoke Get-WinimalRegistryState -ModuleName Core -Times 0 -Exactly
    }
    It 'validates the machine ACL and rejects unsafe variants (<Bad>)' -ForEach @(
        @{Bad='O:SYD:P(A;OICI;FA;;;WD)'},
        @{Bad='O:BUD:P(A;OICI;FA;;;BA)(A;OICI;FA;;;SY)(A;OICI;RC;;;OW)'},
        @{Bad='O:BAD:(A;OICI;FA;;;BA)(A;OICI;FA;;;SY)(A;OICI;RC;;;OW)'},
        @{Bad='O:BAD:P(A;OICI;FA;;;BA)(A;OICI;FA;;;SY)(A;OICI;FA;;;OW)'},
        @{Bad='O:BAD:P(A;OICI;FA;;;BA)(A;OICI;FA;;;SY)(A;OICI;RC;;;OW)(A;OICI;FA;;;BU)'}
    ) {
        InModuleScope Core -Parameters @{badAcl=$Bad} {
            param($badAcl)
            $acl = New-WinimalMachineAcl
            Assert-WinimalMachineAcl $acl $true
            $acl.SetSecurityDescriptorSddlForm($badAcl)
            { Assert-WinimalMachineAcl $acl $true } | Should -Throw
        }
    }
    It 'accepts only the exact machine setting and a supported original' {
        InModuleScope Core {
            $ctx = New-WinimalContext Apply -Scope Machine
            $entry = @{Id='LongPaths';Path='HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem';Name='LongPathsEnabled';Kind='DWord';Value=1}
            Assert-WinimalTarget $ctx $entry
            foreach ($field in 'Name','Path','Id','Kind','Value') {
                $bad = $entry.Clone()
                $bad[$field]='Changed'
                { Assert-WinimalTarget $ctx $bad } | Should -Throw
            }
            Assert-WinimalOriginal $ctx @{Present=$false}
            Assert-WinimalOriginal $ctx @{Present=$true;Kind='DWord';Value=0}
            { Assert-WinimalOriginal $ctx @{Present=$true;Kind='String';Value='0'} } | Should -Throw
            { Assert-WinimalOriginal $ctx @{Present=$true;Kind='DWord';Value=2} } | Should -Throw
        }
    }
    It 'round trips a machine journal with simulated privilege, storage ACL and registry' {
        $root = Join-Path $TestDrive 'SimulatedMachine'
        Mock -ModuleName Core Get-WinimalRoot { $root }
        Mock -ModuleName Core Test-WinimalAdmin { $true }
        Mock -ModuleName Core Assert-WinimalMachineAcl {}
        $null = New-Item -Path $root -ItemType Directory
        $box = @{State=@{Present=$true;Kind='DWord';Value=0}}
        Mock -ModuleName Core Get-WinimalRegistryState { $box.State }
        Mock -ModuleName Core Set-WinimalRegistryState { $box.State = $State }
        $entry = (Import-PowerShellDataFile (Join-Path $PSScriptRoot '../Config/Optimisation.psd1')).Tweaks[0]
        $ctx = New-WinimalContext Apply -Scope Machine
        Invoke-WinimalRegistryTweak $ctx $entry -Confirm:$false
        $ctx.Errors | Should -Be 0
        $box.State.Value | Should -Be 1
        $restore = New-WinimalContext Rollback -Scope Machine
        Restore-WinimalRun $restore $ctx.RunId @($entry) -Confirm:$false
        $box.State.Value | Should -Be 0
        Should -Invoke Set-WinimalRegistryState -ModuleName Core -Times 2 -Exactly
    }
    It 'rejects an ancestor junction without following it' {
        $target = New-Item -Path (Join-Path $TestDrive 'real') -ItemType Directory
        $link = Join-Path $TestDrive 'junction'
        $null = New-Item -ItemType Junction -Path $link -Target $target.FullName
        try {
            Mock -ModuleName Core Test-WinimalAdmin { $false }
            $ctx = New-WinimalContext Apply (Join-Path $link 'runs')
            { Open-WinimalLock $ctx -Create } | Should -Throw '*link refused*'
            @(Get-ChildItem -LiteralPath $target.FullName).Count | Should -Be 0
        } finally { [IO.Directory]::Delete($link) }
    }
}

# Exercise Windows inheritance on elevated runners without using ProgramData
# or changing any machine registry value. Standard consoles test SDDL above.
if ([Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Describe 'Administrator-only storage on an elevated Windows runner' {
        It 'validates protected <Scope> storage and inherited permissions' -ForEach @(
            @{Scope='Machine'},@{Scope='User'}
        ) {
            $root = Join-Path $TestDrive "$($Scope)Acl"
            Mock -ModuleName Core Get-WinimalRoot { $root }
            $ctx = New-WinimalContext Apply -Scope $Scope
            $ctx.StateRoot | Should -BeExactly $root
            $lock = Open-WinimalLock $ctx -Create
            try { Initialize-WinimalJournal $ctx } finally { $lock.Dispose() }
            (Get-Acl -LiteralPath $root).AreAccessRulesProtected | Should -BeTrue
            $restore = New-WinimalContext Rollback -Scope $Scope
            Restore-WinimalRun $restore $ctx.RunId @() -WhatIf
            $restore.Errors | Should -Be 0
        }
    }
}
