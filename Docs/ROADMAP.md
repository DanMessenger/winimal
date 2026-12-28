# Roadmap and implementation review

## Alpha baseline

The [original import](https://github.com/DanMessenger/winimal/commit/55ca7cc)
contains 21 registry preferences, ten optional app removals and two optional
feature changes. Only registry values have automatic rollback. Reinstalling
an app may leave lost data unrecoverable. Feature recovery is manual.

Three of 25 baseline tests failed locally in PowerShell 7. Core obtained a
read-only handle from Get-Item. The writer now opens a writable HKCU or HKLM
key after recording intent. The drift test now checks that apply succeeded
first. Setup also defers journal creation until a change is approved.
GitHub rejected the original dynamic shell fields. Explicit steps now run
the same validation script in each shell.

The alpha defaults to Conservative while Balanced awaits acceptance.
Explicit empty tweak lists previously fell through to a full profile.
Parameter binding now rejects them and blank rollback or comparison paths.

## P0 · Before recommending any profile

1. **Protect elevated operations.** User and Machine scopes now use separate
   privileges and journal roots. Machine access checks cover ACLs, reparse
   points, the trusted LongPaths target and original DWORD values. Confirm
   these checks with real split-token accounts on disposable Windows clients.
   Keep elevated code and configuration in a trusted location.
2. **Close recovery gaps.** Schema 2 adds a scope lock, flushed intent,
   completion checksum, rollback markers and full journal preflight. Pester
   simulates failed writes and interrupted recovery. Run the remaining
   [client recovery checks](VALIDATION.md) with process termination and
   cross-shell restoration. The checksum detects corruption only. A writer
   with permission to replace the entire journal can also replace its markers.
3. **Validate the execution plan.** Setup checks duplicate IDs and targets,
   but lacks a complete schema check. Validate module/type combinations,
   allowed registry paths and names, build ranges, profile membership and
   opt-ins before any write. Use one validated selection for preview and
   apply. Forward explicit confirmation choices through both module wrappers.
   Mock approved Appx and DISM targets to prove preview, audit and declined
   confirmation invoke no mutation command or journal writer.
4. **Run the [client checklist](VALIDATION.md).** Use clean Windows 11 Home
   and Pro snapshots on each supported build. Record build, edition, shell,
   elevation, selected IDs, observed behaviour after sign-out, second-run
   changes and recovery results. Test Update, Defender, Firewall, Store,
   WebView2, recovery, drivers, Hyper-V and WSL before and after. Hold
   Balanced until each included tweak passes or is removed from the profile.

## P1 · Evidence and audit quality

- Add risk, reversibility, restart, evidence, tested builds and an observable
  acceptance check to each PSD1 entry. Generate profile counts and impact
  summaries from that catalogue. Label visual preferences separately from
  measurable changes. Keep unverified entries out of recommended selections.
- Compare-WinimalAudit checks only the baseline schema. Validate both inputs
  and numeric types. Capture host version, elevation, uptime and workload
  notes. Flag mismatches, retain unavailable metrics and compare named
  startup, task, service and package inventories without command arguments.
- Repeat at least three matched idle and workload samples per state. Report
  median, range and sample count. Preserve raw snapshots locally. Treat
  overlapping results as inconclusive pending more measurements.
- Review analyzer warnings in the wrappers and Pester fixtures. Narrow
  exclusions to reviewed cases and gate new warnings in CI.

## P2 · Controlled catalogue growth

Investigate startup, storage, power, services and scheduled tasks individually.
Require evidence of overhead, dependency checks, explicit selection, an
idempotence test and a documented recovery path before adding any mutation.
Keep deployment and software provisioning outside Winimal.

## Design references

- [Win11Debloat](https://github.com/Raphire/Win11Debloat) supports exporting
  selections. A future Winimal export could contain only validated IDs and
  a catalogue version, excluding account details and destructive consent.
- [WinUtil](https://github.com/ChrisTitusTech/winutil) exposes preset contents.
  Generate a reviewable profile diff when Winimal selections change.
- [Sophia Script](https://github.com/farag2/Sophia-Script-for-Windows)
  highlights compatibility warnings. Surface per-tweak blockers before
  confirmation so skipped items are visible.

These are design references. Winimal runs independently of all three.
