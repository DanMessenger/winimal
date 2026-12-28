@{
    Severity = @('Error','Warning')
    # Terminal UI deliberately uses Write-Host; internal state helpers sit behind ShouldProcess.
    ExcludeRules = @('PSAvoidUsingWriteHost','PSUseShouldProcessForStateChangingFunctions')
}
