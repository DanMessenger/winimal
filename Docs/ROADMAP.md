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

## P0 | Client acceptance

- Complete the [Windows 11 VM checklist](VALIDATION.md) on Home and Pro.
  Verify cancellation, alternate credentials, same-account UAC, cross-shell
  restore, simultaneous writers and interrupted machine operations.
- Check every selected preference against its visible effect after sign-in.
  Capture Windows build, edition, dependencies and any known side effects.
  Identify settings ignored by Windows or overridden by policy.
- Verify the recovery path for every app and feature. Keep user data loss
  explicit. Ensure servicing, security, networking and recovery still work.

## P1 | Evidence and audit improvements

- Attach evidence, tested builds, restart advice and verification steps to
  catalogue entries. Review risks before expanding the maximum selection.
- Record workload context, elevation and host version. Flag schema, build
  and uptime mismatches. Compare inventory names without command arguments.
- Measure repeated equivalent workloads and publish ranges before claiming
  performance improvements. Keep snapshots private.
- Review Pester fixture warnings and gate new actionable analyzer findings.

## P2 | Catalogue growth

Evaluate startup items, storage, power, services and tasks individually.
Require evidence of overhead, dependency checks, consent, idempotence and
recovery tests before adding a mutation. Provisioning stays out of scope.

## Design references

[Win11Debloat](https://github.com/Raphire/Win11Debloat) informed reusable
selections. [WinUtil](https://github.com/ChrisTitusTech/winutil) illustrates
inspectable presets. [Sophia Script](https://github.com/farag2/Sophia-Script-for-Windows)
highlights compatibility warnings. Winimal runs independently of all three.
