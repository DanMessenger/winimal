Set-StrictMode -Version Latest

function Get-WinimalAudit {
    [CmdletBinding()]
    param()
    $metrics = [ordered]@{
        TotalMemoryMiB=$null; UsedMemoryMiB=$null; ProcessCount=$null
        RunningServices=$null; AutomaticServices=$null; StartupEntries=$null
        ScheduledTasks=$null; EnabledTasks=$null; CurrentUserAppx=$null
        SystemDriveFreeGiB=$null; SystemDriveCapacityGiB=$null
    }
    $details = [ordered]@{
        TopProcesses=@(); AutomaticServices=@(); StartupEntries=@(); Appx=@(); EnabledTasks=@(); PowerPlan=$null
    }
    $issues = New-Object 'System.Collections.Generic.List[string]'
    $boot = $null
    try {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $metrics.TotalMemoryMiB = [math]::Round($os.TotalVisibleMemorySize / 1024,1)
        $metrics.UsedMemoryMiB = [math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1024,1)
        $boot = $os.LastBootUpTime.ToString('o')
    } catch { $issues.Add("Memory/uptime: $($_.Exception.Message)") }
    try {
        $processes = @(Get-Process -ErrorAction Stop)
        $metrics.ProcessCount = $processes.Count
        $details.TopProcesses = @($processes | Sort-Object WorkingSet64 -Descending | Select-Object -First 10 Name,Id,@{N='WorkingSetMiB';E={[math]::Round($_.WorkingSet64/1MB,1)}})
    } catch { $issues.Add("Processes: $($_.Exception.Message)") }
    try {
        $services = @(Get-CimInstance Win32_Service -ErrorAction Stop)
        $metrics.RunningServices = @($services | Where-Object State -EQ 'Running').Count
        $automatic = @($services | Where-Object StartMode -EQ 'Auto')
        $metrics.AutomaticServices = $automatic.Count
        $details.AutomaticServices = @($automatic | Sort-Object Name | Select-Object Name,DisplayName,State)
    } catch { $issues.Add("Services: $($_.Exception.Message)") }
    try {
        # Do not collect startup command lines, credentials or arguments.
        $startup = @(Get-CimInstance Win32_StartupCommand -ErrorAction Stop)
        $metrics.StartupEntries = $startup.Count
        $details.StartupEntries = @($startup | Sort-Object Name | Select-Object Name,Location)
    } catch { $issues.Add("Startup inventory: $($_.Exception.Message)") }
    try {
        $tasks = @(Get-ScheduledTask -ErrorAction Stop)
        $enabled = @($tasks | Where-Object State -NE 'Disabled')
        $metrics.ScheduledTasks = $tasks.Count
        $metrics.EnabledTasks = $enabled.Count
        $details.EnabledTasks = @($enabled | Sort-Object TaskPath,TaskName | Select-Object TaskPath,TaskName,@{N='State';E={$_.State.ToString()}})
    } catch { $issues.Add("Scheduled tasks: $($_.Exception.Message)") }
    if ($PSVersionTable.PSEdition -eq 'Desktop') {
        try {
            $appx = @(Get-AppxPackage -ErrorAction Stop | Where-Object { -not $_.IsFramework -and -not $_.IsResourcePackage })
            $metrics.CurrentUserAppx = @($appx | Select-Object -ExpandProperty Name | Sort-Object -Unique).Count
            $details.Appx = @($appx | Sort-Object Name | Select-Object Name,@{N='Version';E={$_.Version.ToString()}})
        } catch { $issues.Add("Appx: $($_.Exception.Message)") }
    } else { $issues.Add('Appx inventory requires Windows PowerShell 5.1; metric unavailable.') }
    try {
        $disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$env:SystemDrive'" -ErrorAction Stop
        if (-not $disk -or -not $disk.Size) { throw 'System drive not found.' }
        $metrics.SystemDriveFreeGiB = [math]::Round($disk.FreeSpace/1GB,2)
        $metrics.SystemDriveCapacityGiB = [math]::Round($disk.Size/1GB,2)
    } catch { $issues.Add("Disk: $($_.Exception.Message)") }
    try {
        # Native read-only command; no power configuration changes.
        $powercfg = Join-Path $env:SystemRoot 'System32\powercfg.exe'
        $plan = @(& $powercfg /getactivescheme)
        if ($LASTEXITCODE -ne 0) { throw "powercfg exited $LASTEXITCODE" }
        $details.PowerPlan = $plan -join ' '
    } catch { $issues.Add("Power plan: $($_.Exception.Message)") }
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    [pscustomobject]@{
        Schema=1; Computer=$env:COMPUTERNAME; Sid=$identity.User.Value
        Captured=(Get-Date).ToString('o'); LastBoot=$boot
        Build=[Environment]::OSVersion.Version.Build
        Metrics=[pscustomobject]$metrics; Details=[pscustomobject]$details; Issues=@($issues.ToArray())
    }
}

function Show-WinimalAudit {
    param($Report)
    Write-Host "Winimal audit | $($Report.Captured) | Build $($Report.Build)"
    foreach ($p in $Report.Metrics.PSObject.Properties) {
        $value = if ($null -eq $p.Value) { 'Unavailable' } else { $p.Value }
        Write-Host ('{0,-27} {1}' -f $p.Name,$value)
    }
    Write-Host "Active power plan: $($Report.Details.PowerPlan)"
    if ($Report.Details.TopProcesses.Count) {
        Write-Host 'Largest process working sets (not unique RAM):'
        $Report.Details.TopProcesses | Format-Table -AutoSize | Out-Host
    }
    foreach ($issue in $Report.Issues) { Write-Warning $issue }
    Write-Host 'This is an instantaneous snapshot, not a benchmark. Allow the same idle period on each run.'
}

function Compare-WinimalAudit {
    [CmdletBinding()]
    param($Before,$After)
    if ($Before.Schema -ne 1 -or $Before.Computer -ne $After.Computer -or $Before.Sid -ne $After.Sid) {
        throw 'Baseline must be a Winimal schema-1 audit from the same computer and account.'
    }
    if ($Before.Build -ne $After.Build) { Write-Warning 'Windows build differs from baseline; comparison may be misleading.' }
    foreach ($property in $After.Metrics.PSObject.Properties) {
        $prior = $Before.Metrics.PSObject.Properties[$property.Name]
        $old = if ($prior) { $prior.Value } else { $null }
        $new = $property.Value
        $delta = if ($null -ne $old -and $null -ne $new) { [math]::Round(([double]$new-[double]$old),2) } else { $null }
        [pscustomobject]@{ Metric=$property.Name; Before=$old; After=$new; Delta=$delta }
    }
}
Export-ModuleMember -Function Get-WinimalAudit,Show-WinimalAudit,Compare-WinimalAudit
