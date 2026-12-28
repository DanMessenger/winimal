# Validation and acceptance checklist

The [first successful CI run](https://github.com/DanMessenger/winimal/actions/runs/52367397251)
ran Pester and PSScriptAnalyzer on both shells after the baseline registry fix.
The registry tests use disposable HKCU keys. Hosted runners do not establish
Windows 11 client compatibility or prove that Windows honours a preference.
Keep real profile changes, package removal and DISM testing in disposable
Windows 11 environments until the following checks pass.

## Before a daily-driver deployment

1. Back up personal files and verify recovery options, including any
   BitLocker recovery key. A registry journal is not a system backup.
2. Review the code, configuration and preview. Use a personally managed
   Windows test machine or a disposable Windows VM/snapshot if available.
3. Run Pester in both 64-bit Windows PowerShell 5.1 and PowerShell 7.
4. Run `-Audit -SaveAudit`; store the printed baseline path privately.
5. Run `-Profile Conservative -WhatIf`. Verify that no toolkit run journal
   was created and that the registry is unchanged.
6. Apply Conservative, record its ID, inspect the target values and rerun.
   Preview rollback then restore. Check that original types/values return.
7. Apply Balanced and validate each change after signing out/in.
8. Test selected app removals separately in Windows PowerShell 5.1, after
   confirming app data is disposable. Verify Store reinstall if needed.
9. Test the two optional features separately only when unused. Check
   manual re-enable and reboot requirements. Never disable Work Folders
   if active, or XPS if a dependent workflow exists.
10. Check Windows Update, Defender, Firewall, Microsoft Store, existing
    WSL/Docker if applicable, networking, sleep and restart.
11. Reboot, idle for the same duration as the baseline, close the same
    applications, then compare a fresh audit. Repeat for noise/variation.

An audit is an instantaneous snapshot: memory, process counts, startup
activity, disk space and service counts vary with updates and workload.
Measure representative workloads before claiming a performance improvement.
The physical memory metric is used visible memory, not the sum of process
working sets (which may double-count shared memory). Startup inventory is
Win32_StartupCommand, not a complete list of every autostart mechanism.
Missing metrics are reported as unavailable rather than zero.
