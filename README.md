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

[Defaults.psd1](Defaults.psd1) selects **33 of 145 tweaks**.
Copy it once, then comment out the changes you want to avoid.
For example, comment out `'RemovePhoneLink'` to keep Phone Link, or
`'DisableXps'` to retain XPS printing. The copy is a complete selection.
New IDs added upstream stay off until you add them to your copy.

```powershell
Copy-Item .\Defaults.psd1 .\MyWinimal.psd1
notepad .\MyWinimal.psd1
.\Winimal.ps1 -Config .\MyWinimal.psd1
.\Winimal.ps1 -Config .\MyWinimal.psd1 -CompareConfig
```

`-CompareConfig` reads the saved list and shipped defaults without applying
changes or checking installed packages. The CLI requirement column shows
host and permission requirements separately from selection.
Leave the copied `Baseline` version unchanged when editing your file.
An excluded ID was in that version's defaults. A new default is still off
until you add it. Older files without a known baseline show omissions
without guessing when they occurred.

The repository ignores `MyWinimal.psd1`. Use `-Config` each time you want
your copy. The menu changes the current selection in memory only.

| Type | Selected by default | What happens |
| --- | ---: | --- |
| Registry | 21 | 20 user preferences plus machine-wide long paths. Journalled and eligible for restore. |
| Apps | 10 | Current account only. App data can be permanently lost. CLI opt-in uses `-RemoveApps`. |
| Features | 2 | XPS printing and Work Folders. Manual recovery only. CLI opt-in uses `-DisableFeatures`. |

The 112 extra IDs are off by default. The full catalogue contains 125
registry preferences, 10 optional Windows features and the original 10
app removals. The 19 manual guides are separate. Select individual IDs in
your file or toggle numbers in Customise. Category names are descriptive.

| Tier | Meaning |
| --- | --- |
| Recommended | Original registry selection. Review compatibility before use. |
| Optional | Off by default. Choose by personal preference. |
| Advanced | May affect dependencies, history, accessibility or privacy. The original app and feature groups still require CLI consent and remain in the default menu plan. |
| Experimental | Off by default. Windows may ignore these values. Check the visible result. |

A tier does not certify a tested build. Run `-Compatibility` for evidence.
Registry recovery cannot recover discarded history or undo synchronised
changes on other devices. Try a single additional ID in a disposable VM.

| ID | Intended effect | What to check |
| --- | --- | --- |
| OpenExplorerThisPC | Open Explorer at This PC | Win+E and the previous start folder after restore |
| HideTaskbarSearch | Hide the search control | Win+S and search accessibility |
| AlignTaskbarLeft | Move taskbar icons left | Layout on each display |

The preview groups pending changes by recovery method. Registry restore
requires a valid backup. App and feature changes need manual recovery.
The menu asks once for the whole plan. Use Customise to deselect apps or
features you want to keep before pressing Y. A feature's current state
is checked only during apply because even DISM inventory can write logs.
Keep Work Folders if you sync work files and XPS if your workflow needs it.

## Command line

```powershell
.\Winimal.ps1 -List
.\Winimal.ps1 -Guide List
.\Winimal.ps1 -Guide Recall
.\Winimal.ps1 -Only DisableSearchHighlights -WhatIf
.\Winimal.ps1 -Only DisableDirectPlay -DisableFeatures -WhatIf
.\Winimal.ps1 -Compatibility
.\Winimal.ps1 -WhatIf
.\Winimal.ps1 -Apply
.\Winimal.ps1 -Audit
.\Winimal.ps1 -History
.\Winimal.ps1 -RecoveryGuide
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

### Manual controls

Use `-Guide List` for individual topics and `-Guide ClickToDo` for one
walkthrough. Guides print instructions only. They cannot be added to
Enabled or passed to `-Apply`. This keeps policy changes, binary preferences,
shell registrations and app-specific controls outside registry restore.
Hiding a legacy Copilot button does not disable Recall or remove Copilot.

### Optional components

Beyond XPS and Work Folders, the eight opt-in feature IDs cover Telnet,
TFTP, Simple TCP/IP Services, DirectPlay, Projected File System, Client
for NFS, TIFF IFilter and Print to PDF. Keep components used for network
shares, development tools, games, searches or printing. A request can be
skipped when the component is absent. Only a confirmed apply checks DISM.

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

### Reviewing a previous run

`-RecoveryGuide` reads the latest run, including cancelled and interrupted
runs. Use `-History` and pass `-RunId` to choose another. The guide shows
how to preview outstanding registry recovery and lists manual options for
planned app and feature changes. It never reinstalls apps, invokes DISM or
elevates. Check the matching run.log files for confirmed changes. If a
feature was already disabled or the recorded state is uncertain, leave it
alone. A pending change may need a restart before it can be assessed.

## Audits and limitations

Use `-Inventory` to view one part of a fresh audit without saving it.
Choose Apps, Startup, Services, Tasks, Storage or Power. Apps requires
Windows PowerShell 5.1. Services lists automatic services and Tasks lists
enabled tasks. These lists alone cannot establish resource usage.

```powershell
.\Winimal.ps1 -Inventory Startup
.\Winimal.ps1 -Inventory Services | Where-Object State -eq Running
.\Winimal.ps1 -Inventory Apps | Sort-Object Name
```

For a repeatable sampling routine, close unrelated apps and use the same
workload and delay on each run. This example waits 30 seconds before each
of five local samples.

```powershell
.\Winimal.ps1 -Audit -Workload Idle -Samples 5 -SettleSeconds 30
```

One sample shows the full audit. Two to twenty samples return the minimum,
maximum and number of available readings for each metric. A blank range
means no readings were available. The delay can be 0 to 600 seconds.
Standalone audits stay in memory. Run the same command again after changes
to compare ranges. Sampling itself creates load.

`-Workload` accepts Idle, Typical, Busy or Unspecified (the default).
It records your description of the session. With `-Apply`, it labels both
automatic snapshots. Sampling delays apply only to standalone audits.

New audits include the Windows edition, PowerShell version, elevation,
uptime and capture phase. Comparison warns when the build, edition, host,
elevation or boot session changes. It also lists names entering or leaving
the app, automatic service, startup and enabled task inventories when both
samples have measurements. A task leaving the enabled set may simply have
been disabled. Name comparisons ignore duplicates and version changes.
Older snapshots lack some context. Record the idle period separately.

### Compatibility evidence

`-Compatibility` lists all candidates, including disabled ones. Use
`-Config .\MyWinimal.psd1 -Compatibility` to see your selection. The
report checks minimum build and host requirements first, then looks for
a [recorded observation](Docs/Compatibility.psd1) matching the Windows
build, edition ID and PowerShell major version. Untested means there is
no matching observation. PolicyOverride describes the test environment.
The report does not inspect active policies, run tweaks or change selection.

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
