BeforeAll {
    $root = Split-Path -Parent $PSScriptRoot
    $catalogue = @(
        foreach ($file in Get-ChildItem (Join-Path $root Config) -Filter '*.psd1' -File) {
            (Import-PowerShellDataFile -LiteralPath $file.FullName).Tweaks
        }
    )
    $registry = @($catalogue | Where-Object { $_.Type -eq 'Registry' })
}
Describe 'Catalogue and profile invariants' {
    It 'has unique IDs and registry targets' {
        @($catalogue | Group-Object { $_.Id } | Where-Object Count -GT 1).Count | Should -Be 0
        @($registry | Group-Object { "$($_.Path)|$($_.Name)" } | Where-Object Count -GT 1).Count | Should -Be 0
    }
    It 'has only recognised types and modules' {
        foreach ($t in $catalogue) {
            $t.Type | Should -BeIn @('Registry','App','Feature')
            $t.Module | Should -BeIn @('Debloat','Optimise')
            $t.Level | Should -BeIn @('Conservative','Balanced','Minimal','Custom')
        }
    }
    It 'does not modify protected security or servicing settings' {
        foreach ($t in $registry) {
            $t.Path | Should -Not -Match 'Defender|WindowsUpdate|Firewall|SecurityCenter|\\Services\\|\\Policies\\'
            $t.Kind | Should -BeIn @('DWord','String')
        }
    }
    It 'uses exact Appx package names' {
        foreach ($t in $catalogue | Where-Object { $_.Type -eq 'App' }) {
            $t.Name | Should -Match '^[A-Za-z0-9]+(\.[A-Za-z0-9]+)+$'
        }
    }
    It 'resolves all IDs in every profile' {
        foreach ($file in Get-ChildItem (Join-Path $root Profiles) -Filter '*.psd1') {
            $ids = (Import-PowerShellDataFile -LiteralPath $file.FullName).Tweaks
            foreach ($id in $ids) { @($catalogue | Where-Object { $_.Id -eq $id }).Count | Should -Be 1 }
            @($ids | Group-Object | Where-Object Count -GT 1).Count | Should -Be 0
        }
    }
    It 'keeps Conservative registry-only and Custom features out of default profiles' {
        $ids = (Import-PowerShellDataFile (Join-Path $root 'Profiles/Conservative.psd1')).Tweaks
        foreach ($t in $catalogue | Where-Object { $_.Id -in $ids }) { $t.Type | Should -Be Registry }
        foreach ($name in @('Conservative','Balanced','Minimal')) {
            $ids = (Import-PowerShellDataFile (Join-Path $root "Profiles/$name.psd1")).Tweaks
            @($catalogue | Where-Object { $_.Id -in $ids -and $_.Type -eq 'Feature' }).Count | Should -Be 0
        }
    }
}
Describe 'PowerShell parser' {
    It 'parses every script and data file' {
        $files = Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object Extension -In @('.ps1','.psm1','.psd1')
        foreach ($file in $files) {
            $tokens=$null; $parseErrors=$null
            $null=[System.Management.Automation.Language.Parser]::ParseFile($file.FullName,[ref]$tokens,[ref]$parseErrors)
            @($parseErrors).Count | Should -Be 0 -Because $file.FullName
        }
    }
}

Describe 'CLI selection safety' {
    It 'rejects an empty selection before resolving a default profile' {
        { & (Join-Path $root Setup.ps1) -Tweaks @() -WhatIf } | Should -Throw -ExceptionType ([System.Management.Automation.ParameterBindingException])
    }
    It 'rejects a blank rollback ID at parameter binding' {
        { & (Join-Path $root Setup.ps1) -Rollback '' -WhatIf } | Should -Throw -ExceptionType ([System.Management.Automation.ParameterBindingException])
    }
}
