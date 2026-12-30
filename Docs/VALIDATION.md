# Winimal 0.3.0 acceptance checklist

Run the pinned Pester and PSScriptAnalyzer checks with
`.\.github\validate.ps1` under both 64-bit Windows PowerShell 5.1 and
PowerShell 7. Hosted runners exercise isolated registry keys and simulated
elevation. Only elevated runners exercise real administrator directory ACLs.
Passing these checks does not establish Windows 11 client compatibility.

## Windows 11 VM acceptance

Use clean snapshots of personally managed Home and Pro VMs. Keep recovery
keys and personal backups outside the VM. Record Windows build and edition,
host version, account, selected IDs and observed behaviour. Restore a clean
snapshot before destructive tests. Never disable active Work Folders or
printing workflows.

### Evidence for each candidate

After a VM run, add a sanitised record to [Compatibility.psd1](Compatibility.psd1)
using the build, Edition and HostMajor printed by `-Compatibility`. Keep one
record per combination of those fields and ID. Include the OS revision,
observed result, refresh step and recovery outcome in Evidence. Mark Verified
only after confirming the intended effect and recovery path. Use NoEffect
when the setting is written but has no observed effect, or PolicyOverride
when a policy has been confirmed as the cause. Leave unresolved combinations
unlisted. Keep raw logs and personal data out of the catalogue.

Use `-List` to find the manual check. Record one row per ID and environment
in a local test log. Keep account identifiers and raw audits private.

| ID | Build and edition | Host and scope | Initial state | Readback | Observed effect | Refresh or restart | Recovery result |
| --- | --- | --- | --- | --- | --- | --- | --- |
| ShowExtensions | | | | | | | |
| DisableWindowAnimations | | | | | | | |

For ShowExtensions, repeat with HideFileExt absent, DWORD 1 and DWORD 0.
Check a known .txt file before and after reopening Explorer. Confirm the
configured case needs no write. Restore each changed case and check the
original value type or absence as well as the visible result. Repeat with
DisableWindowAnimations using a string value and signing out and back in.
Record an unchanged visual result separately from a failed registry write.

For a mixed preview, check that absent apps and configured settings do
not contribute to pending counts. Confirm that XPS remains conditional
until apply. After a mixed run and registry restore, verify that history
still identifies planned manual recovery. Check actual results in the logs.

### Client checklist

1. Start `.\Winimal.ps1` from a standard 64-bit Windows PowerShell console.
   Confirm the four choices. Choose Customise, clear the list with N, toggle
   two registry settings and return without applying. Confirm no files or
   registry changes. Repeat using the default preview and Details.
2. Copy Defaults.psd1 to MyWinimal.psd1. Comment out RemovePhoneLink,
   DisableWorkFolders and LongPaths. Check `-Config .\MyWinimal.psd1 -List`.
   Verify these IDs stay off during a full opted-in preview. Check that a
   misspelt ID stops execution. Test -Only, -Include and -Exclude separately.
3. Run `-WhatIf -RemoveApps -DisableFeatures` on 5.1. Check the 33 candidates,
   including absent packages and deferred feature checks. Verify no UAC,
   audit files, run directories, DISM queries or changes. On 7 verify that
   requesting app removal reports the host requirement before changes.
4. Apply a changed user setting with `-Only ShowExtensions -Apply`. Expect
   no UAC. Confirm the recorded original, resulting value, kind and visible
   effect after sign-in. Rerun and expect no new backup or audit pair.
5. Arrange for LongPaths and a user preference to need changes. Cancel the
   single UAC prompt, then try a different admin account. Verify neither
   changes user settings. Complete a fresh run using the original account.
   Check the two journals share one ID. Verify the current account cannot
   edit the machine journal without elevation.
6. Inspect `-History`, `-Compare` and the audit menu. Check that the before
   snapshot precedes mutation, the after snapshot follows it and the history
   stays private. Confirm no inventory is added to the repository.
7. Preview `-Restore -WhatIf`. Expect no elevation or writes. Restore the
   selected run through the menu. Repeat with `-Restore` on a fresh run.
   Verify both original registry states, consume the latest pending run only
   and confirm completed runs disappear from restore choices. Repeat across
   5.1 and 7 in both directions.
8. In disposable snapshots, confirm Enter cancels the entire preview. Select
   one disposable app and one unused feature, review their names and risks,
   then type lowercase y once. Repeat with uppercase Y from an Administrator
   console. Verify no extra UAC prompt in that console. Check both user and
   machine changes and restore in the same console type. Confirm each mode
   lists only its own history and cannot replay the other's backups. Verify
   no all-user or provisioned app changes, payload deletion or automatic
   restart. Check manual reinstall and feature re-enable.
9. After sign-in and restart, verify Update, Defender, Firewall, Store,
   WebView2, recovery, drivers, printing, sleep, networking, Hyper-V and WSL
   where installed. Record any unsupported preference or side effect.

## Failure and recovery exercises

- Try a pre-existing untrusted machine directory and a junction. Expect
  refusal before registry mutation. Inspect parent and child ACLs.
- Test foreign manifests, incomplete records and unrelated registry drift.
  Preserve the original directory and verify Winimal refuses unsafe replay.
- Interrupt the process after intent, before verified completion and between
  rollback markers. Check lock release and manual review warnings. Do not
  delete markers to force restoration.
- Run concurrent writers. Verify that only one enters the change phase.
- Compare equivalent workloads after the same idle interval across several
  boots. Immediate audit deltas alone cannot establish performance gains.
