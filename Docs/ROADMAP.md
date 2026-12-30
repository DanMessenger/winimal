# Winimal roadmap

## 0.3.0 alpha | Simplification

The shipped Defaults.psd1 selects the full catalogue. Users can copy it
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

- Link verified builds and editions to catalogue entries. Distinguish
  untested combinations, unsupported hosts and known policy overrides.
  Replace unknown restart advice only after testing.
- Compare a saved selection with shipped defaults. Track its baseline
  version before distinguishing new IDs from deliberate omissions.
  Keep new IDs off and report consent or host exclusions separately.
- Record workload context, elevation and host version. Flag schema, build
  and uptime mismatches. Compare inventory names without command arguments.
- Measure repeated equivalent workloads and publish ranges before claiming
  performance improvements. Keep snapshots private.
- Review Pester fixture warnings and gate new actionable analyzer findings.

## P2 | 0.6.0 catalogue growth

Review advertising, privacy, Explorer, taskbar, gaming, consumer apps,
cloud integration and Windows AI settings. Prioritise reversible changes
with clear user benefits. Keep security and servicing protections intact.

Evaluate startup items, storage, power, services and tasks individually.
Require evidence of overhead, dependency checks, consent, idempotence and
recovery tests before adding a mutation. Provisioning stays out of scope.

## 0.7.0 recovery and 1.0.0 stability

Investigate restoring features only when their previous state was recorded
and verified. Offer guided app reinstallation with explicit data-loss
warnings. Require a documented compatibility matrix, tested recovery and
a stable configuration format for 1.0. Keep the runtime dependency-free.

## Design references

[Win11Debloat](https://github.com/Raphire/Win11Debloat) informed reusable
selections. [WinUtil](https://github.com/ChrisTitusTech/winutil) illustrates
inspectable presets. [Sophia Script](https://github.com/farag2/Sophia-Script-for-Windows)
highlights compatibility warnings. Winimal runs independently of all three.
