BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../Modules/Audit/Audit.psm1') -Force
}
Describe 'Audit comparison' {
    BeforeEach {
        $before = [pscustomobject]@{Schema=1;Computer='TEST';Sid='S-1-5-1';Build=26100;Metrics=[pscustomobject]@{ProcessCount=100;CurrentUserAppx=$null;SystemDriveFreeGiB=10}}
        $after = [pscustomobject]@{Schema=1;Computer='TEST';Sid='S-1-5-1';Build=26100;Metrics=[pscustomobject]@{ProcessCount=90;CurrentUserAppx=20;SystemDriveFreeGiB=12.5}}
    }
    It 'calculates signed metric deltas' {
        $comparison = @(Compare-WinimalAudit $before $after)
        ($comparison | Where-Object Metric -EQ ProcessCount).Delta | Should -Be -10
        ($comparison | Where-Object Metric -EQ SystemDriveFreeGiB).Delta | Should -Be 2.5
    }
    It 'does not turn unavailable values into zero' {
        $comparison = @(Compare-WinimalAudit $before $after)
        ($comparison | Where-Object Metric -EQ CurrentUserAppx).Delta | Should -BeNullOrEmpty
    }
    It 'rejects cross-machine snapshots' {
        $after.Computer='OTHER'
        { Compare-WinimalAudit $before $after } | Should -Throw
    }
}
