BeforeAll {
    $root = Split-Path -Parent $PSScriptRoot
    $catalogue = @(
        foreach ($file in Get-ChildItem (Join-Path $root Config) -Filter '*.psd1' -File) {
            (Import-PowerShellDataFile -LiteralPath $file.FullName).Tweaks
        }
    )
    $registry = @($catalogue | Where-Object { $_.Type -eq 'Registry' })
}
Describe 'Catalogue invariants' {
    It 'has unique IDs and registry targets' {
        @($catalogue | Group-Object { $_.Id } | Where-Object Count -GT 1).Count | Should -Be 0
        @($registry | Group-Object { "$($_.Path)|$($_.Name)" } | Where-Object Count -GT 1).Count | Should -Be 0
    }
    It 'has only recognised types and risk categories' {
        foreach ($t in $catalogue) {
            $t.Type | Should -BeIn @('Registry','App','Feature')
            $t.Risk | Should -BeIn @('Low','Compatibility','DataLoss')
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
    It 'rejects an empty selection before resolving defaults' {
        { & (Join-Path $root Winimal.ps1) -Only @() -WhatIf } | Should -Throw -ExceptionType ([System.Management.Automation.ParameterBindingException])
    }
    It 'rejects a blank rollback ID at parameter binding' {
        { & (Join-Path $root Winimal.ps1) -Restore -RunId '' -WhatIf } | Should -Throw -ExceptionType ([System.Management.Automation.ParameterBindingException])
    }
}
