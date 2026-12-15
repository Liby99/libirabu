# Restart checkpoint · 15 December 2026

**Paused for the owner's system and Xcode update.** Resume with the standard iPhone editor UI below. No build, test, release or simulator session needs to stay alive. All paths are relative to the private repository unless indicated. Temporary build products can be regenerated.

## Saved progress

| Commit | Outcome |
| --- | --- |
| `73866ce` | [Direction](README.md), [five Duo design states](duo.html), [layout rationale](duo.md), [integration plan](integration.md) and [test matrix](validation.md). The Duo UI remains a proposal. |
| `18351db` | Matched the existing local Xcode version change against clean XcodeGen output byte for byte. Committed v0.6.0 build 12 alignment. |
| `ff03a8b` | Removed private JSON dumps from the phone and iPad app resources. The public project no longer needs those excluded files. Generated reproducible synthetic workloads, corrected the mobile version keys and enabled higher-refresh-rate support. |
| `d81449b` | Reproduced lost pending edits when a remote update landed inside the local save delay. Added per-calendar durable pending operations, revision-aware receipts, replay, undo rebasing and batch merging. Fixed the phone's current-day centering and flush on suspension. |
| `2adaad0` | Added [CalendarEntryDraft](../../native/MagnifiCalKit/Sources/CalendarEngine/CalendarEntryDraft.swift), stale-form checks, one-step save/undo for timed events, bands and deadlines, and conflict-checked scope notes. The editor has no UI yet. |

Private development is in `libirabu` on `main`. Sibling worktrees are `../mgc-mobile` (feat/mobile-calendar), `../mgc-direction` (docs/magnifical-direction), `../mgc-integrations` (feat/calendar-interop) and `../mgc-perf` (perf/frame-pacing). These are Git worktrees of the private repository. The separate `../magnifical` checkout is the public distribution repository. No public commit, binary release, tag, TestFlight upload, provider write or email was made in this checkpoint. An isolated export passed the script's data scan and diff check. Recreate the export and run its builds and tests before the next major public source update.

## What was actually verified

- macOS 26.5, Xcode 26.6, iOS runtimes 26.2 and 26.5 before update. The starting Swift package had 312 passing tests. After the changes, **326 tests passed with zero failures**. The original remote-during-debounce regression failed before the fix and passed afterward. Signed-device CloudKit was not exercised.
- MagnifiCalPhoneDebug built for iOS 26.5 on a separate iPhone 17 Pro simulator named **MagnifiCal QA iPhone 17 Pro**. It is shut down. Synthetic launch screenshots confirmed the current-day centering fix. App bundle inspection found zero JSON fixtures and version 0.6.0 (12). The build still warns about UIScreen.main for benchmark refresh rate. Resolve the screen from the actual window on resize.
- The interactive Duo study passed static validation and scripted interaction checks for all five poses, including note continuity. The in-app browser was unavailable for visual review. There was no Duo simulator in Xcode 26.6. No physical-device frame rates or iPad test results have been claimed.

## Resume in this order

1. Check `sw_vers`, `xcodebuild -version`, `xcode-select -p`, `xcrun simctl list runtimes` and `xcrun simctl list devices available`. Xcode 27.1 or newer with its matching runtime is needed for Duo Device Hub. See [setup](duo.md). Open the study for feedback before native fold-specific work.
2. In `../mgc-mobile/native/MagnifiCalApp/iOS`, wire the tested draft model into PhoneCalendarView, PhoneEventSheet and PhoneDashboard. Use a detached form, explicit save/cancel, scoped deletion with confirmation, attachments and recurrence. Use GMT and Gregorian date pickers for the model's wall clock. Preserve the source timezone. Add search, Today, direct calendar switching, refresh status and undo/redo. Replace the placeholder assistant button with working actions. The Mac assistant currently lives in AppKit-bound CalendarUI.
3. The shipping phone UI still constructs `CalendarEngine(cloudReadOnly: true)` and sets `NativeDash.readOnly = true`. Enable writes deliberately alongside the editor. Test a stale viewer upgrade, first-run registry discovery, offline edits, simultaneous remote changes, delete/undo and account switches. Review fresh registry publication and outbox ownership across iCloud account changes. Test the new sync code on signed devices before release. Simulator cloud access is opt-in with `CC_SIMULATOR_CLOUD=1` and an entitled build. Demo mode always disables sync.
4. Build a responsive iPad workspace, starting on Pro 11 and 13. The current phone layout writes fixed Layout globals at startup and measures insets only once. Handle resizing, rotation, keyboard and dashboard docking without resetting the date or leaving stale pager closures. Test the full matrix.
5. Continue provider access, iCloud-backed projections, independent invitation composition/transport and animation benchmarks per the linked plans. The integration and performance worktrees are prepared. The Google/Microsoft write paths, invite transport, external event mirroring and device performance measurements are still open.
