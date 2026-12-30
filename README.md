# Winimal

**Windows, minus the unnecessary.**

Winimal 0.3.0 alpha is a dependency-free PowerShell toolkit for existing
Windows 11 PCs. It previews changes, captures local audits and backs up
registry values before applying them.

## Start here

Use **64-bit Windows PowerShell 5.1** in a trusted copy of this repository.
Both standard and Administrator consoles work. PowerShell 7 supports registry changes,
auditing and feature requests. Use 5.1 for current-user app removal.

```powershell
.\Winimal.ps1
```

1. **Optimise Windows** previews the current configuration. Press D to see
   every setting, C to change the selection or Y to apply all displayed
   changes, including the listed app removals and feature disables.
   Lowercase y also works. Enter goes back without applying anything.
2. **Customise** toggles numbered entries for this run. Enter N to clear the
   selection, enter numbers separated by commas, then press Enter to review.
3. **System audit** shows the current system. Press C to compare a saved run.
4. **Restore registry** lists pending registry backups by date. Choose an
   entry to preview and confirm recovery.

Start with a disposable VM snapshot. This is an aggressive alpha configuration.
It can change gaming, privacy and Explorer behaviour. Review the
[acceptance checklist](Docs/VALIDATION.md) before use on a daily driver.

## Keep the things you use

[Defaults.psd1](Defaults.psd1) selects **all 33 tweaks** for maximum
minimisation. Copy it once, then comment out the changes you want to avoid.
For example, comment out `'RemovePhoneLink'` to keep Phone Link, or
`'DisableXps'` to retain XPS printing. The copy is a complete selection.
New IDs added upstream stay off until you add them to your copy.

```powershell
Copy-Item .\Defaults.psd1 .\MyWinimal.psd1
notepad .\MyWinimal.psd1
.\Winimal.ps1 -Config .\MyWinimal.psd1
```

The repository ignores `MyWinimal.psd1`. Use `-Config` each time you want
your copy. The menu changes the current selection in memory only.

| Type | Candidates | What happens |
| --- | ---: | --- |
| Registry | 21 | 20 user preferences plus machine-wide long paths. Journalled and eligible for restore. |
| Apps | 10 | Current account only. App data can be permanently lost. CLI opt-in uses `-RemoveApps`. |
| Features | 2 | XPS printing and Work Folders. Manual recovery only. CLI opt-in uses `-DisableFeatures`. |

The preview groups pending changes by recovery method. Registry restore
requires a valid backup. App and feature changes need manual recovery.
The menu asks once for the whole plan. Use Customise to deselect apps or
features you want to keep before pressing Y. A feature's current state
is checked only during apply because even DISM inventory can write logs.
Keep Work Folders if you sync work files and XPS if your workflow needs it.

## Command line

```powershell
.\Winimal.ps1 -List
.\Winimal.ps1 -WhatIf
.\Winimal.ps1 -Apply
.\Winimal.ps1 -Audit
.\Winimal.ps1 -History
.\Winimal.ps1 -Compare
.\Winimal.ps1 -Restore -WhatIf
.\Winimal.ps1 -Restore
```

`-Apply` runs the selected registry changes immediately. Preview first.
Use `-Confirm` for an additional prompt. A selection without `-Apply`
displays the plan. `-WhatIf` never starts the elevated helper, saves audits,
creates journals, removes apps or invokes DISM.

```powershell
# Review every candidate, including both optional groups.
.\Winimal.ps1 -RemoveApps -DisableFeatures -WhatIf

# Apply an edited copy, including its selected app removals. Keep features.
.\Winimal.ps1 -Config .\MyWinimal.psd1 -RemoveApps -Apply

# Adjust a configuration for one run.
.\Winimal.ps1 -Config .\MyWinimal.psd1 -Include ShowHidden -Exclude HideWidgets -WhatIf

# Select exactly these changes, independent of the defaults.
.\Winimal.ps1 -Only ShowExtensions,LongPaths -WhatIf
.\Winimal.ps1 -Only RemoveSolitaire -RemoveApps -WhatIf
.\Winimal.ps1 -Only DisableXps -DisableFeatures -WhatIf
```

Use `-Only` independently of `-Include` and `-Exclude`. Explicit app or
feature IDs require the corresponding consent switch. Unknown, duplicate
and conflicting IDs stop selection. `-List` includes recovery, risk, impact,
restart advice and a manual check for each ID. An unknown restart means
the requirement is unverified. MinBuild is an eligibility threshold.
Use [VM validation](Docs/VALIDATION.md) to confirm the effect on a build.

## Elevation and recovery

Winimal checks user and machine settings together. A standard console requests
UAC once if machine work is pending. Approve with the **same Windows account**.
An Administrator console uses its existing privileges. Current-user changes
always target the account running PowerShell. Use a reviewed copy of the code
protected against untrusted edits.
Winimal does not change execution policy, automatically restart Windows or
run downloaded scripts.

Each real apply with pending work gets one run ID. The user process and
elevated Windows PowerShell helper keep separate journals. A failure stops
further changes. Previously applied changes can remain in place. Review the
run before retrying. Some preferences need sign-out or an application restart.

| Local location | Contents |
| --- | --- |
| `%LOCALAPPDATA%\Winimal\History` | Standard console selection, status and audit snapshots |
| `%LOCALAPPDATA%\Winimal\Runs` | Standard console user journal and log |
| `%ProgramData%\WinimalAdmin-<SID>` | Administrator console user journals and protected History folder |
| `%ProgramData%\WinimalMachineRuns` | Protected machine journal and log |

Use the **same account and console type** for history, comparison and restore.
Administrator sessions keep their records separate so elevated recovery
cannot replay user-writable backups. `-Restore` restores the latest pending
registry run. `-Compare` compares
the latest complete snapshot pair. Both accept `-RunId` from `-History`.
The restore preview checks user records without launching the helper. Machine
records are validated by the helper during restore. Resolve detected drift before
retrying. Winimal refuses unexpected ACLs, linked journal paths, unsupported
types, foreign manifests and incomplete records.

In history, "Registry restored" covers registry values only.
`ManualRecoveryPlanned` lists recovery options for apps and features in the
original pending plan. Older runs lack this field's underlying markers.
Check logs before acting because a planned change may have been skipped
or interrupted.

Each registry operation flushes and reads back a numbered backup before
writing. A checksum marker records verified completion. Rollback checks
the expected applied value, restores in reverse order within each journal
and records completion. Checksums detect corruption. They cannot authenticate
a journal against someone with write access. Preserve incomplete journals
for manual review. Never edit markers or import another person's backups.
Registry recovery cannot identify a later identical write by another tool.

Reinstall removed apps through Microsoft Store where available. Lost app data
may be unrecoverable. To re-enable a previously enabled feature, check the
original log and use an administrator Windows PowerShell console. Substitute
`WorkFolders-Client` for Work Folders.

```powershell
Enable-WindowsOptionalFeature -Online -FeatureName Printing-XPSServices-Features -All -NoRestart
```

## Audits and limitations

Snapshots contain machine and account identifiers, inventory names, memory,
processes, services, startup items, tasks, storage, power plan and, on 5.1,
Appx inventory. Keep these local files private. Missing measurements remain
unavailable. Immediate deltas include workload noise. Compare equivalent
workloads after the same idle period before drawing performance conclusions.
A verified registry write alone cannot prove a build honours that preference.

Winimal leaves Windows Update, Defender, Firewall, servicing, Store, WebView2,
recovery, drivers, Hyper-V and WSL alone. It does not bulk-disable tasks or
services, install software or claim benchmark gains.

## Upgrading and development

0.3.0 replaces Setup.ps1, named profiles and scope flags. Finish any
0.2.x rollback with the matching reviewed version and catalogue. The new
history index covers runs made with 0.3.0.

Runtime code lives under `Modules` by operation. `Config` defines target
metadata. `Defaults.psd1` controls selection. The following pinned tools are
only needed for development. Run validation under both shells.

```powershell
Install-Module Pester -RequiredVersion 5.7.1 -Scope CurrentUser
Install-Module PSScriptAnalyzer -RequiredVersion 1.24.0 -Scope CurrentUser
.\.github\validate.ps1
```

[Roadmap](Docs/ROADMAP.md) | [Validation](Docs/VALIDATION.md) |
[Attribution](Docs/ATTRIBUTION.md) | [MIT licence](LICENSE)
