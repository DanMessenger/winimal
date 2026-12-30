# Catalogue review

Start with a single preference on a disposable Windows 11 VM. Capture the
current setting, preview the ID alone, apply it, inspect the visible effect,
then repeat and restore. Record observations using the [acceptance checklist](VALIDATION.md).
The community references below describe registry preferences. They do
not establish compatibility on a given machine.

| Optional preference | Reference | Check after restore |
| --- | --- | --- |
| OpenExplorerThisPC | [Explorer start folder](https://www.elevenforum.com/t/change-folder-to-open-file-explorer-to-by-default-in-windows-11.675/) | Previous location opens, including Home or a cloud folder |
| HideTaskbarSearch | [Taskbar search modes](https://www.elevenforum.com/t/add-or-remove-search-button-on-taskbar-in-windows-11.1197/) | Previous mode returns, including icon and label variants |
| AlignTaskbarLeft | [Taskbar alignment](https://www.elevenforum.com/t/change-taskbar-icon-alignment-in-windows-11.12/) | Original icon position returns on all displays |

## Review the expanded catalogue

Use `-List` for the current IDs, risk notes and verification steps.
Review individual settings even when related controls share a screen.
Keep the original value and visible behaviour in the test record.

| Example ID | Comparison to make |
| --- | --- |
| DisableLockScreenTips | Compare the overlay with rotation held constant. |
| RestrictAppLocation | Verify supported app access separately from desktop and device permissions. |
| DisablePersonalCloudSearch | Compare local, personal and work matches for the same query. |
| DisableGameAudio | Test with capture enabled. A blocked recording gives no evidence about audio. |
| DisableStorageSense | Check configured cleanup behaviour without deleting test data. |
| HideLegacyCopilotButton | Record whether this build has the old integrated button at all. |
| DisablePrintToPdf | Check printing from two apps before and after manual re-enable. |

## Decisions before extending scope further

| Area | Next question | Reason to defer a change |
| --- | --- | --- |
| Advertising and privacy | Which recommendations remain after the existing consumer settings? | Existing IDs may already control the same surface. |
| Gaming | Can capture be changed independently of Game Bar removal? | Test recording and controller access separately before combining changes. |
| Consumer apps | Does a proposed package have an exact removable identity and a verified Store route? | Shared frameworks, dependencies or local data loss may rule it out. |
| Cloud integration | Can a prompt be hidden without affecting sync or folder backup? | Avoid unlinking accounts or changing file availability. |
| Windows AI | Does the observed change affect an app, a preference or a managed feature? | Removing the Copilot app cannot demonstrate a change to Recall. |
| Startup and tasks | Can the owner, trigger and measured cost be identified? | A name or an enabled state alone cannot justify disabling it. |
| Services | Which apps and system components depend on it? | Exclude servicing, security, networking and recovery dependencies. |
| Storage | What can be reclaimed without deleting personal or recovery files? | Free capacity gives no evidence that a file is disposable. |
| Power | Does a measured benefit persist on battery and mains power? | Keep the current plan until battery, thermal and sleep effects are known. |

For measurements, keep workload, host, build and delay constant across
multiple boots. Retain available sample counts and ranges. Report missing
readings separately. Do not publish raw inventories.
