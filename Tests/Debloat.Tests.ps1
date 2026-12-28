BeforeAll {
    Import-Module (Join-Path $PSScriptRoot '../Modules/Debloat/Debloat.psm1') -Force
}
Describe 'Destructive operation gates' {
    BeforeEach {
        $context = @{Mode='Apply';Errors=0;Reboot=$false;RunPath=$null}
        Mock -ModuleName Debloat Initialize-WinimalJournal { throw 'No journal allowed.' }
        Mock -ModuleName Debloat Write-WinimalLog {}
    }
    It 'does not initialise a journal without app opt-in' {
        $t=@{Type='App';Id='RemoveSolitaire';Name='Microsoft.MicrosoftSolitaireCollection'}
        Invoke-WinimalDebloat -Context $context -Tweaks @($t)
        Should -Invoke Initialize-WinimalJournal -ModuleName Debloat -Times 0 -Exactly
    }
    It 'does not initialise a journal without feature opt-in' {
        $t=@{Type='Feature';Id='DisableXps';Name='Printing-XPSServices-Features'}
        Invoke-WinimalDebloat -Context $context -Tweaks @($t)
        Should -Invoke Initialize-WinimalJournal -ModuleName Debloat -Times 0 -Exactly
    }
    It 'rejects unlisted apps before mutation' {
        $t=@{Type='App';Id='Bad';Name='Microsoft.WindowsStore'}
        Invoke-WinimalDebloat -Context $context -Tweaks @($t) -RemoveApps
        Should -Invoke Initialize-WinimalJournal -ModuleName Debloat -Times 0 -Exactly
        Should -Invoke Write-WinimalLog -ModuleName Debloat -Times 1 -ParameterFilter {$Level -eq 'ERROR'}
    }
    It 'rejects a listed app in Machine scope even with opt-in' {
        $context.Scope = 'Machine'
        $t = @{Type='App';Id='RemoveSolitaire';Name='Microsoft.MicrosoftSolitaireCollection'}
        Invoke-WinimalDebloat -Context $context -Tweaks @($t) -RemoveApps
        Should -Invoke Write-WinimalLog -ModuleName Debloat -Times 1 -ParameterFilter { $Level -eq 'ERROR' -and $Message -like '*User scope*' }
        Should -Invoke Initialize-WinimalJournal -ModuleName Debloat -Times 0 -Exactly
    }
    It 'rejects an allowed feature in User scope even with opt-in' {
        $context.Scope = 'User'
        $t = @{Type='Feature';Id='DisableXps';Name='Printing-XPSServices-Features'}
        Invoke-WinimalDebloat -Context $context -Tweaks @($t) -DisableFeatures
        Should -Invoke Write-WinimalLog -ModuleName Debloat -Times 1 -ParameterFilter { $Level -eq 'ERROR' -and $Message -like '*Machine scope*' }
        Should -Invoke Initialize-WinimalJournal -ModuleName Debloat -Times 0 -Exactly
    }
}
