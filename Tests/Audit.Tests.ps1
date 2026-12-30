BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../Modules/Audit/Audit.psm1') -Force
}
Describe 'Repeated audit samples' {
    It 'limits startup inventory to names and locations' {
        $item = [pscustomobject]@{Name='Example';Location='User';Command='private'}
        $report = @{Metrics=@{StartupEntries=1};Details=@{StartupEntries=@($item)}}
        $row = Get-WinimalInventory $report Startup
        $row.Name | Should -Be Example
        $row.PSObject.Properties.Name | Should -Not -Contain Command
    }
    It 'waits before each sample and distinguishes zero from unavailable' {
        Mock -ModuleName Audit Start-Sleep {}
        Mock -ModuleName Audit Get-WinimalAudit {
            [pscustomobject]@{Captured='test'; Issues=@(); Metrics=[pscustomobject]@{CountZero=0; Missing=$null}}
        }
        $rows = @(Measure-WinimalAudit -Samples 3 -SettleSeconds 5 -Workload Idle)
        Should -Invoke Start-Sleep -ModuleName Audit -Exactly -Times 3 -ParameterFilter { $Seconds -eq 5 }
        Should -Invoke Get-WinimalAudit -ModuleName Audit -Exactly -Times 3 -ParameterFilter { $Workload -eq 'Idle' }
        $rows[0].Available | Should -Be 3
        $rows[0].Minimum | Should -Be 0
        $rows[1].Available | Should -Be 0
        $rows[1].Maximum | Should -BeNullOrEmpty
    }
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
    It 'rejects an unsupported final schema' {
        $after.Schema = 2
        { Compare-WinimalAudit $before $after } | Should -Throw
    }
    It 'compares distinct names and skips unavailable inventories' {
        foreach ($sample in $before,$after) {
            $sample.Metrics = [pscustomobject]@{CurrentUserAppx=$null; AutomaticServices=1; StartupEntries=0; EnabledTasks=0}
            $sample | Add-Member Details ([pscustomobject]@{Appx=@();AutomaticServices=@();StartupEntries=@();EnabledTasks=@()})
        }
        $after.Metrics.CurrentUserAppx = 1
        $after.Details.Appx = @([pscustomobject]@{Name='UnknownBefore'})
        $before.Details.AutomaticServices = @([pscustomobject]@{Name='Old'})
        $after.Details.AutomaticServices = @([pscustomobject]@{Name='New'})
        $changes = @(Compare-WinimalInventory $before $after)
        $changes.Count | Should -Be 2
        ($changes | Where-Object Change -eq Added).Name | Should -Be New
        ($changes | Where-Object Change -eq Removed).Name | Should -Be Old
    }
}
