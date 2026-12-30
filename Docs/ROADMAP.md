# Winimal roadmap

## 0.3.0 alpha | Simplification

The shipped Defaults.psd1 selects the original 33 tweaks. Users can copy it
and comment out changes to keep. The menu supports a one-run selection.
One Y approves the displayed menu plan. CLI app removal and feature
disabling still require separate opt-in switches.

| Priority | Implemented |
| --- | --- |
| P0 | Replace four profiles with one editable list. Validate IDs, settings and consent before apply. |
| P0 | Plan user and machine work together and request UAC once for pending machine work. Keep the two journals separate. |
| P0 | Replace Setup.ps1 with Winimal.ps1 and a four-choice menu. |
| P1 | Group execution by registry, application and feature operations. Keep preview and apply on the same selection. |
| P1 | Capture before and after audits. Show progress, results and restart requirements. |
| P1 | Link journals by run ID and support dated history, latest restore and audit comparison. |

## P0 | 0.3.x validation and 0.4.0 transparency

Validate the existing 33 candidates before expanding the defaults. Release
numbers below are targets. A registry readback confirms the stored value.
Showing that Windows honours the preference requires a separate check.

### Implemented for review

- Show recovery counts for pending work in compact and detailed previews.
  Explain when to keep each app and feature before the user confirms.
- Derive recovery from the operation type. List risk, impact, minimum build,
  restart guidance and a manual verification step for each ID.
- Label completed recovery as registry-only. Retain the planned manual
  recovery categories in new history entries, including interrupted runs.

### Still to verify

- Complete the [Windows 11 VM checklist](VALIDATION.md) on Home and Pro.
  Verify cancellation, alternate credentials, same-account UAC, cross-shell
  restore, simultaneous writers and interrupted machine operations.
- Start with ShowExtensions and DisableWindowAnimations. Check every
  selected preference against its visible effect after sign-in.
  Capture Windows build, edition, dependencies and any known side effects.
  Identify settings ignored by Windows or overridden by policy.
- Verify the recovery path for every app and feature. Keep user data loss
  explicit. Ensure servicing, security, networking and recovery still work.

## P1 | 0.5.0 compatibility, selection and audits

### In development

- Compare saved selections with shipped defaults using the copied baseline
  version. Keep historical default IDs under `Modules/Core/Baselines`.
  When changing defaults, add a new snapshot and update the shipped
  baseline together. Preserve older snapshots.
- Capture host, edition, elevation, phase and uptime. Compare inventory
  names without command arguments and flag changes in sampling conditions.
- Report matching VM evidence by ID, build, edition and PowerShell major
  version. Leave combinations without evidence marked untested.
- Label workloads and report ranges across repeated standalone samples
  with a configurable delay before each capture.
- Block analyzer errors and warnings in runtime code. Keep Pester fixture
  scope warnings visible while blocking other test diagnostics.

### Remaining work

- Link verified builds and editions to catalogue entries. Distinguish
  untested combinations, unsupported hosts and known policy overrides.
  Replace unknown restart advice only after testing.
- Validate baseline comparisons across releases and preserve older configs.
- Measure repeated equivalent workloads and publish ranges before claiming
  performance improvements. Keep snapshots private.

## P2 | 0.6.0 catalogue growth

The catalogue now has 135 non-app IDs and the original 10 app IDs.
The additional 104 registry settings and eight optional features stay
off until selected individually. Check each preference and restore path
before considering any new defaults. The 19 manual guides are separate.
Use the [candidate review](CANDIDATES.md) for other areas. Keep security
and servicing protections intact.

Read-only inventory views now cover apps, startup items, storage, power,
automatic services and enabled tasks. Evaluate candidates individually.
Require evidence of overhead, dependency checks, consent, idempotence and
recovery tests before adding a mutation. Provisioning stays out of scope.

## 0.7.0 recovery and 1.0.0 stability

The read-only recovery guide now covers app reinstallation and feature
re-enabling. The machine log records the original enabled state and the
observed result. Automatic recovery still covers the registry only.
Before automating features, require a protected record of original state,
completion and current state, plus independent consent and drift checks.
Require a documented compatibility matrix, tested recovery and
a stable configuration format for 1.0. Keep the runtime dependency-free.

## Design references

[Win11Debloat](https://github.com/Raphire/Win11Debloat) informed reusable
selections. [WinUtil](https://github.com/ChrisTitusTech/winutil) illustrates
inspectable presets. [Sophia Script](https://github.com/farag2/Sophia-Script-for-Windows)
highlights compatibility warnings. Winimal runs independently of all three.
