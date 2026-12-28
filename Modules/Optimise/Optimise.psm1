Set-StrictMode -Version Latest
Import-Module (Join-Path $PSScriptRoot '../Core/Core.psm1') -ErrorAction Stop
function Invoke-WinimalOptimise {
    [CmdletBinding(SupportsShouldProcess)]
    param([hashtable]$Context,[array]$Tweaks)
    foreach ($tweak in $Tweaks) {
        if ($tweak.Type -ne 'Registry') { throw 'Unexpected optimisation type.' }
        Invoke-WinimalRegistryTweak -Context $Context -Tweak $tweak -WhatIf:$WhatIfPreference -Confirm:$false
    }
}
Export-ModuleMember -Function Invoke-WinimalOptimise
