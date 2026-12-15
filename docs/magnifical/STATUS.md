# Restart checkpoint · 15 December 2026

**Work resumed while the system update is pending.** If interrupted, check all worktrees for uncommitted work before restarting builds. All paths are relative to the private repository unless indicated. Temporary build products can be regenerated.

## Saved progress

| Commit | Outcome |
| --- | --- |
| `73866ce` | [Direction](README.md), [five Duo design states](duo.html), [layout rationale](duo.md), [integration plan](integration.md) and [test matrix](validation.md). The Duo UI remains a proposal. |
| `18351db` | Matched the existing local Xcode version change against clean XcodeGen output byte for byte. Committed v0.6.0 build 12 alignment. |
| `ff03a8b` | Removed private JSON dumps from the phone and iPad app resources. The public project no longer needs those excluded files. Generated reproducible synthetic workloads, corrected the mobile version keys and enabled higher-refresh-rate support. |
| `d81449b` | Reproduced lost pending edits when a remote update landed inside the local save delay. Added per-calendar durable pending operations, revision-aware receipts, replay, undo rebasing and batch merging. Fixed the phone's current-day centering and flush on suspension. |
| `2adaad0` | Added [CalendarEntryDraft](../../native/MagnifiCalKit/Sources/CalendarEngine/CalendarEntryDraft.swift), stale-form checks, one-step save/undo for timed events, bands and deadlines, and conflict-checked scope notes. |
| `4ddb776` | Enabled mobile editing, search, date and calendar navigation and sync status. |
| `88a571b` | Added a simulator-only MobileUITests target and all four iPad orientations. |
| `174b923` | Check the private iCloud account before starting sync or opening a provider session. A different Apple account pauses sync on this local store. |
| `eea9134` | Merged initial iPad docking and resize support, the provider clients, authorization and session, and shared rendering improvements. |

Private development is in `libirabu` on `main`. Sibling worktrees are `../mgc-mobile` (feat/mobile-calendar), `../mgc-direction` (docs/magnifical-direction), `../mgc-integrations` (feat/calendar-interop), `../mgc-ipad` (feat/ipad-workspace) and `../mgc-perf` (perf/frame-pacing). These are Git worktrees of the private repository. The separate `../magnifical` checkout is the public distribution repository. No public commit, binary release, tag, TestFlight upload, provider write or email was made in this checkpoint. An isolated export passed the script's data scan and diff check. Recreate the export and run its builds and tests before the next major public source update.

## What was actually verified

- macOS 26.5, Xcode 26.6, iOS runtimes 26.2 and 26.5 before update. The starting Swift package had 312 passing tests. After the changes, **354 tests passed with zero failures**. The original remote-during-debounce regression failed before the fix and passed afterward. Signed-device CloudKit was not exercised.
- MagnifiCalPhoneDebug built for iOS 26.5 on a separate iPhone 17 Pro simulator named **MagnifiCal QA iPhone 17 Pro**. Synthetic launch screenshots confirmed the current-day centering fix. App bundle inspection found zero JSON fixtures and version 0.6.0 (12). The combined build uses its window’s screen and compiles without the UIScreen.main warning. Three flow tests passed before integrating the iPad layout, including create/find/edit/delete/undo, save/reopen a dashboard note and cancel/keep/discard a draft.
- The interactive Duo study passed static validation and scripted interaction checks for all five poses, including note continuity. The in-app browser was unavailable for visual review. There was no Duo simulator in Xcode 26.6. No physical-device frame rates or iPad test results have been claimed.

## Resume in this order

1. Check `sw_vers`, `xcodebuild -version`, `xcode-select -p`, `xcrun simctl list runtimes` and `xcrun simctl list devices available`. Xcode 27.1 or newer with its matching runtime is needed for Duo Device Hub. See [setup](duo.md). Open the study for feedback before native fold-specific work.
2. The phone now has editor, search, calendar, dashboard and history controls on the mobile branch. Check the synthetic iPhone 17 Pro launch for the revised toolbar. Rerun the mobile flow tests after integrating changes. The app now enables writes. Verify first-run registry discovery and account isolation before signed-device testing.
3. Integrate remaining iPad, provider UI and performance checkpoints after testing. Initial agent checkpoints include geometry tests, two provider clients and a deterministic animation benchmark. Check each branch head for newer work.
4. Implement the private, iCloud-backed display cache for external accounts. Keep provider access and mail credentials on the authorized device. Finish invitation composition, export and delivery with isolated tests. Never send real messages or touch personal fixtures.
5. Simulator cloud access is opt-in with CC_SIMULATOR_CLOUD=1 and an entitled build. Demo mode always disables sync. Perform signed-device convergence and frame-pacing checks separately. Review the isolated public export after major work.
