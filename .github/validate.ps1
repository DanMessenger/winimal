$ErrorActionPreference = 'Stop'
if ($env:RUNNER_TEMP) {
    $env:PSModulePath = (Join-Path $env:RUNNER_TEMP WinimalTools) + ';' + $env:PSModulePath
}
Import-Module Pester -RequiredVersion 5.7.1
Import-Module PSScriptAnalyzer -RequiredVersion 1.24.0
$PSVersionTable.PSVersion
$results = @(Invoke-ScriptAnalyzer -Path . -Recurse -Settings ./PSScriptAnalyzerSettings.psd1)
$results | Format-Table -AutoSize
$tests = Invoke-Pester -Path ./Tests -PassThru -Output Detailed
if ($tests.Result -ne 'Passed' -or $tests.PassedCount -eq 0 -or $tests.SkippedCount) {
    throw 'Pester failed or did not run the full Windows suite.'
}
if ($results | Where-Object Severity -EQ Error) { throw 'Analyzer errors found' }
