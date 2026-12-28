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
7. Apply Balanced separately in User and Machine scope. Keep the two run IDs
   separate and validate each change after signing out/in.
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

## Privilege and recovery acceptance

Use only disposable Windows 11 snapshots. Keep a trusted, administrator-owned
copy of the toolkit and record which account ran each step.

1. Check that standard User apply and rollback work without elevation. Repeat
   in an elevated console and expect refusal. Confirm elevated snapshot saving
   and mixed-scope explicit IDs are rejected.
2. From a standard account, verify that Machine apply and rollback are denied.
   In an administrator console exercise LongPaths separately. Verify the
   machine journal root, child directories, lock, logs and records deny
   standard-user writes. Repeat with a pre-existing user-owned root and a
   junction in its place. Expect refusal before any registry mutation.
3. Apply in 5.1 and roll back in 7, then switch hosts. Confirm the original
   value, kind and presence. Repeat with changed credentials, stale manifests
   and a deliberately modified registry value. Confirm no unrelated change
   is overwritten.
4. Terminate the test process after the numbered intent, after the registry
   write but before completion, and between rollback markers. Verify the OS
   releases the lock and automatic recovery refuses ambiguous records. Revert
   the VM snapshot between trials. Never delete markers to force recovery.
5. Run two writers in one scope and confirm only one enters the change phase.
   A second scope uses independent storage. Check that previews create no
   files and a repeated successful rollback leaves the journal unchanged.
