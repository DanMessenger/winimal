$ErrorActionPreference = 'Stop'
if ($env:RUNNER_TEMP) {
    $env:PSModulePath = (Join-Path $env:RUNNER_TEMP WinimalTools) + ';' + $env:PSModulePath
}
Import-Module Pester -RequiredVersion 5.7.1
Import-Module PSScriptAnalyzer -RequiredVersion 1.24.0
$PSVersionTable.PSVersion
$results = @(Invoke-ScriptAnalyzer -Path . -Recurse -Settings ./PSScriptAnalyzerSettings.psd1)
$results | Format-Table -AutoSize
# Pester shares fixtures between setup and test script blocks. The analyzer
# treats each as a separate scope. Keep those diagnostics visible in CI.
$blocking = @($results | Where-Object {
    $_.Severity -eq 'Error' -or
    $_.ScriptPath -notlike '*\Tests\*.Tests.ps1' -or
    $_.RuleName -notin 'PSUseDeclaredVarsMoreThanAssignments','PSReviewUnusedParameter'
})
$tests = Invoke-Pester -Path ./Tests -PassThru -Output Detailed
if ($tests.Result -ne 'Passed' -or $tests.PassedCount -eq 0 -or $tests.SkippedCount) {
    throw 'Pester failed or did not run the full Windows suite.'
}
if ($blocking.Count) { throw "Analyzer found $($blocking.Count) blocking diagnostics." }
