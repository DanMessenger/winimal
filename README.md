# Winimal

**Windows, minus the unnecessary.**

**v0.2.1 alpha — Windows 11 debloat, optimisation and audit**

A native PowerShell toolkit that runs on an existing Windows 11 client
installation. It does not install developer tools, package managers or any
other software. No custom ISO, unattended setup, or virtualisation platform
is required. Windows PowerShell 5.1 (64-bit) is the recommended host;
PowerShell 7 is supported by design for registry and audit operations.
Appx and optional-feature operations require Windows PowerShell 5.1.

**Experimental.** Automated tests cover isolated registry operations. The
profiles still need Windows 11 acceptance testing. Review the source, back up the machine,
and follow [the validation checklist](Docs/VALIDATION.md) before applying.

## Quick start

Extract this repository and open a PowerShell console in its directory.
Run the read-only audit and a preview first:

```powershell
.\Setup.ps1 -Audit
.\Setup.ps1 -ListTweaks
.\Setup.ps1 -Profile Conservative -WhatIf
```

From a **standard, non-elevated** console, apply the reviewed user settings:

```powershell
.\Setup.ps1 -Profile Conservative -Apply
```

Launch an interactive menu with `.\Setup.ps1`. Select a module and a profile,
review previewed changes, then type APPLY to perform them. The menu supports
audit, snapshot saving, listing tweaks and preview-first rollback.
Use menu option 8 to switch scope. Switching scope never elevates the process.

### User and machine changes

The default `-Scope User` covers HKCU preferences and current-user apps.
User apply, rollback and snapshot saving require a standard console.
Machine apply and rollback require an administrator console and explicit
`-Scope Machine`. Use a reviewed copy of Winimal in a location protected
against unprivileged edits before running any code as administrator.

Profiles span both scopes. A profile run warns about entries outside the
chosen scope and skips them. Explicit IDs in the wrong scope stop selection.
For example, Balanced has 13 user registry settings and one machine setting.
Preview each scope separately. Apply only after reviewing the output.

```powershell
.\Setup.ps1 -Profile Balanced -Scope User -WhatIf
.\Setup.ps1 -Scope Machine -Tweaks LongPaths -WhatIf
# In an administrator console on a disposable test machine
.\Setup.ps1 -Scope Machine -Tweaks LongPaths -Apply
```

CLI selection without `-Apply` or `-WhatIf` performs a read-only registry
configuration audit. `-WhatIf` uses PowerShell ShouldProcess and does not
create toolkit journals, change registry values, remove packages or invoke
DISM. Windows inventory operations may generate routine OS diagnostic logs.
For optional features, DISM inventory is deliberately deferred to apply
because DISM writes logs even when querying.

Winimal does not self-elevate, change execution policy, reboot, or bypass
organisational policy. On downloaded files, follow your normal script
review and security policy rather than disabling execution-policy checks.

## Profiles and selections

| Profile | Scope | Registry settings | App removal candidates |
| --- | --- | ---: | ---: |
| Conservative (alpha default) | Small, low-impact baseline | 5 | 0 |
| Balanced | Consumer suggestions, privacy, UI, long paths, background capture | 14 | 3 |
| Minimal | Balanced plus stronger gaming and visual preferences | 19 | 8 |
| Custom | Explicit selections or edit Profiles/Custom.psd1 | 2 default | 0 default |

Profiles are cumulative except Custom. App removal is **never** performed
without the separate `-RemoveApps` switch (or menu opt-in). Feature disabling
is never included in Conservative/Balanced/Minimal and requires
`-DisableFeatures` and an explicitly selected feature ID.

```powershell
# Preview only Debloat from Balanced; gated app candidates are skipped.
.\Setup.ps1 -Module Debloat -Profile Balanced -WhatIf

# Start from Minimal, but do not remove apps unless additionally opted in.
.\Setup.ps1 -Profile Minimal -WhatIf

# Current-user app removals (app data may be lost).
.\Setup.ps1 -Module Debloat -Profile Balanced -RemoveApps -WhatIf
.\Setup.ps1 -Module Debloat -Profile Balanced -RemoveApps -Apply

# Select individual tweaks (omit -Profile or specify Custom).
.\Setup.ps1 -Tweaks ShowExtensions,DisableTransparency -WhatIf
.\Setup.ps1 -Profile Custom -Tweaks RemoveCopilot -RemoveApps -WhatIf
.\Setup.ps1 -Scope Machine -Profile Custom -Tweaks DisableXps -DisableFeatures -WhatIf
```

Removing apps is limited to an exact allowlist and the current user; no
all-user or provisioning removal. Windows updates may restore applications.
Reinstall from Microsoft Store when available. Removing Phone Link, Xbox
or Copilot may break features you actually use; keep those unselected unless
you understand the impact. The toolkit cannot restore app data.

Optional features are disabled without the DISM Remove parameter, without
component store cleanup and without automatic reboot. They are not included
in automated rollback. To manually restore a feature after checking the
original log, use Windows PowerShell as Administrator:

```powershell
Enable-WindowsOptionalFeature -Online -FeatureName Printing-XPSServices-Features -All -NoRestart
```

Use WorkFolders-Client instead for Work Folders. Reboot manually if required.
Do not enable a feature that was originally disabled.

## Catalogue

Configuration lives in separate PSD1 data files. Each entry has a stable
ID, module, type, level, minimum build, description and impact note.
Registry preferences cover:

- Consumer: Widgets button, tips, welcome, settings/Start recommendations,
  suggested app installation.
- Privacy: advertising ID, tailored experiences and personalised launch
  tracking.
- Gaming: background/game capture and controller Game Bar shortcut.
- Interface: extensions, hidden files (Custom only), shake-to-minimise,
  Task View (Custom only), transparency and animations.
- Optimisation: long paths (compatible applications only).
- Applications: ten exact current-user app names.
- Features: XPS printing and Work Folders (Custom only).

A stored registry value proves the setting was written, not that every
Windows build honours it. Some preferences are best effort and may need a
sign-out/sign-in. Apply only to personally managed PCs. Windows policies can
override local settings, and Winimal does not change Group Policy settings.

### Safety boundaries / intentionally deferred

- No Defender, Firewall, UAC, Windows Update, Store, WebView2, component
  store or recovery changes.
- No bulk service/task disabling, no generic networking/MTU tuning, no
  automatic power plan switch, no deletion of user files or temp data.
  Services, tasks, startup and power plan are audited rather than changed
  until specific safe changes have been validated.
- No changes to diagnostic data policy, network telemetry blocking,
  global background-app policy, or CPU scheduler/priority hacks.
- No OneDrive uninstall (review syncing, Files On-Demand and backups first).
- No Recall snapshot/policy modifications: some policy changes erase
  snapshots. Review Windows Settings for Recall separately.
- No WSL, Hyper-V, printing subsystem, accessibility, remote access or
  device-driver removal. The XPS feature is independently opt-in.
- No benchmarks or performance gains are claimed.

## Audit and before/after comparisons

```powershell
.\Setup.ps1 -Audit
.\Setup.ps1 -Audit -SaveAudit

# Copy the printed snapshot path from the initial run.
.\Setup.ps1 -Compare 'C:\Users\You\AppData\Local\Winimal\Audits\YOUR-SNAPSHOT.json'

# Compare and explicitly save a new snapshot.
.\Setup.ps1 -Compare 'C:\Path\To\Baseline.json' -SaveAudit
```

Audit reports visible memory, processes, automatic/running services,
startup entries, enabled/scheduled tasks, current-user Appx count (5.1),
system drive space, active power plan and the top process working sets.
Saved JSON includes inventory names and local computer/account identifiers;
keep it private. No startup command lines or task arguments are exported.
A missing query is reported as unavailable, not zero.

Snapshots are stored in %LOCALAPPDATA%\Winimal\Audits only when explicitly
requested (and not under WhatIf). Comparisons are constrained to the same
computer/account and show signed deltas. Use the same PowerShell host,
same versions, same workload, same time after boot and repeated runs.
Winimal has no network or export service and does not upload your audit.

## Journal and rollback

Keep the printed run ID, scope and matching catalogue together. Use the same
computer and Windows account for rollback, including preview. User journals
live under `%LOCALAPPDATA%\Winimal\Runs`. Machine journals live under
`%ProgramData%\WinimalMachineRuns` with access restricted to Administrators
and SYSTEM. Winimal refuses unexpected permissions and filesystem links.
It never automatically replays the original schema-1 journals.

```powershell
.\Setup.ps1 -Rollback 'ACTUAL-RUN-ID' -WhatIf
.\Setup.ps1 -Rollback 'ACTUAL-RUN-ID'
# For a separate machine run, use an administrator console
.\Setup.ps1 -Scope Machine -Rollback 'MACHINE-RUN-ID' -WhatIf
.\Setup.ps1 -Scope Machine -Rollback 'MACHINE-RUN-ID'
```

Rollback restores scalar original registry types (DWORD, QWORD, String,
ExpandString) and removes a previously absent named value without deleting
its parent key. It validates the machine/account, current catalogue and
expected applied value, refuses to overwrite drift, and processes the
journal in reverse order. LongPathsEnabled accepts only an absent value or
a DWORD of 0 or 1. Roll back newest runs first. A different tool writing
exactly the same applied value cannot be detected.

Each approved registry change flushes a numbered JSON backup before writing
and creates a matching `.done` checksum only after reading the value back.
Rollback creates `.undo` before restoring and `.restored` after verification.
Completed records are never applied again while these markers are intact.
Checksums detect corruption. Anyone with write access to the journal can
replace them. Keep the directory private and never import someone else's run.

If verification fails or a run was interrupted, preserve the entire directory.
Compare the original, intended and current values manually before taking
further action. Do not fabricate markers or remove incomplete files to force
rollback. A journal is not a full backup. App data, Windows features and
other system state have no automatic recovery.

## Development

No third-party tools are required to run Winimal. The following are optional
only for development and validation:

```powershell
Install-Module Pester -RequiredVersion 5.7.1 -Scope CurrentUser
Install-Module PSScriptAnalyzer -RequiredVersion 1.24.0 -Scope CurrentUser
.\.github\validate.ps1
```

Tests include catalogue/profile invariants, source parsing, ShouldProcess
gates, audit comparisons and disposable HKCU registry apply/rollback tests.
The [CI workflow](https://github.com/DanMessenger/winimal/actions/workflows/test.yml) runs the same checks
under Windows PowerShell 5.1 and PowerShell 7 on Windows runners.
See the [roadmap and review](Docs/ROADMAP.md),
[validation](Docs/VALIDATION.md), [attribution](Docs/ATTRIBUTION.md),
and the MIT licence.

## Layout

```text
winimal/
  Setup.ps1
  Config/{Consumer,Privacy,Gaming,Interface,Optimisation,Applications,Features}.psd1
  Profiles/{Conservative,Balanced,Minimal,Custom}.psd1
  Modules/{Core,Debloat,Optimise,Audit}/
  Tests/
  Docs/
  .github/workflows/test.yml
```
