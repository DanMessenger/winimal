Set-StrictMode -Version Latest
Import-Module (Join-Path $PSScriptRoot '../Core/Core.psm1') -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot '../Audit/Audit.psm1') -ErrorAction Stop
. (Join-Path $PSScriptRoot '../Core/Workflow.ps1')
. (Join-Path $PSScriptRoot 'Menu.ps1')
Export-ModuleMember -Function Compare-WinimalConfig,Get-WinimalCompatibility,Measure-WinimalAudit,Show-WinimalRecoveryGuide,Get-WinimalInventory
Export-ModuleMember -Function Get-WinimalCatalogue,Get-WinimalSelection,Get-WinimalPreview,Get-WinimalAudit,Show-WinimalAudit,Get-WinimalHistory,Show-WinimalComparison,Invoke-WinimalRestore,Invoke-WinimalApply,Show-WinimalPlan,Show-WinimalMenu
