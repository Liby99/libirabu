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
| `15a790b` | Added cold-start display copies and private CKAsset transfers with versioned removals. See [schema and device checks](integration.md). |
| `3eccbbd` | Wired the provider sheets into phone and tablet and kept unsaved notes through window changes. |
| `419539d` | Integrated the [provider guide](../../native/MagnifiCalKit/docs/provider-calendars.md), [validation](provider-validation.md), [motion report](performance.md), captures and simulator runner. |
| `01345b7` | Added durable pending operations for calendar creation, renaming and deletion. |
| `c4dfe11` | Added opt-in iCloud display copies for Apple Calendar and iCalendar subscriptions. |
| `52b39b7` | Added standards-based invitations and corrected overnight calendar imports. |
| `02b3eb7` | Integrated [all nine representative iPad sizes](ipad-validation.md), the provider fixes through `c5ca93b`, and authenticated SMTP with revision tracking. |
| `55f656f` | Shared [invitation composer and export](../../native/MagnifiCalKit/docs/invitations.md) for Mac, iPhone and iPad. |
| `97eb447` | Verified both Files pickers on iPhone. Exported the invitations, subscription copies and calendar list recovery to public source. |
| `23f6798` | Scope successful iCloud fetch dates by calendar and account, limit registry fetches to the list and surface failed sync operations. |
| `6efb586` | Verified toolbar actions and event drafts through both landscape orientations on iPhone. |
| `1fedd95` | Preserve disjoint external calendar ranges and show unfetched gaps. A synthetic three-store test covers out-of-order delivery and duplicate messages. |
| `9017175` | Integrated the Google and Microsoft year-range picker and cancellable complete reads. Both unsigned app builds and 421 package tests passed. |
| `47d575b` | Three- and five-day week focus, and matching Today navigation and labels in the selected time zone. Both regressions reproduced and 423 package tests passed. |
| `bc2aa33` | Keep a local or repeating all-day event visible in January and preserve the original span when editing either year. |
| `e0dd873` | Resolve both endpoints on daylight saving transition days and reject skipped clock times in new mobile drafts. |
| `1fb39f7` | Search and reveal archived and future events beyond the short toolbar year menu. |
| `76a3826` | Integrated iPad tests and [motion checks](performance.md) including 105 fractional pinch cases across five layouts. All 447 package tests passed. The iPhone and Mac builds passed at `3d3c0d2`, before the reversal fix. |
| `1c4c75c` | Routed the timed portion of an overnight event to the right January hit-test index and integrated provider write checks from `703f10f`. |
| `8eef1d7` | Searchable mobile event and display time zones. A 17 Pro run opened both city pickers, verified a visible conversion to the preceding date, then saved, found and reopened the original event. |
| `2603344` | Preserved provider time zones, fractional seconds, untouched endpoints and structured Outlook locations. The integrated package passed 463 tests. |
| `6204f75` | Isolated unscoped package tests from app data, Keychain access, background refresh and invitations. |
| `624fa6d` | Compare saved event, recurrence, note and external coverage codes on two devices. This replaces automatic phone diagnostics. Verified the Mac comparison sheet offscreen, 469 tests, and unsigned iOS build-for-testing and Mac build. The mobile comparison check passed later on the 11-inch Pro. |
| `ab40053` | Keep unreadable calendar files intact and retry failed local saves before uploading or changing calendars. Integrated invitation updates and cancellations through 8a5ac11. All 482 tests and both unsigned builds passed. |
| `e43daed` | Integrated faster external calendar refreshes. All 486 tests passed. On the Mac the median for 10,000 dense rows fell from 25.86 to 4.80 ms. The mixed five-year refresh still took 8.74 ms before drawing. See [performance measurements](performance.md). |
| `197d02a` | Keep unreadable or missing lists intact, retry incoming calendar changes, and stop attachment removal if any local document could not be checked. Both unsigned builds and 492 tests passed. |
| `3808778` | Retry unavailable iCloud display assets, mark individual sources for recovery after relaunch, and leave the fetch date unchanged while a copy is incomplete. All 500 package tests passed with synthetic stores and network stubs. |
| `f60e95a` | Combined larger mobile controls and compact note actions (30c67ac), provider delta reconciliation (957b1a9) and clock projection (c1ab58a). All 515 package tests and both unsigned builds passed. Mixed refresh median is now 6.62 ms. The independent time-zone sweep matched 159,936 spans across 443 zones. |
| `8fc5047` | The iPad Pro 11 running iOS 26.5 passed both city pickers and the comparison after save and undo. The comparison form exposes counts and group codes. The calendar behind the sheet remains visible in a screenshot. Integrated iPad accessibility and window restoration tests through b97fc43. |
| `cda24fc` | Mobile task checkboxes, occurrence notes and stale dashboard tap checks. 523 package tests passed. Both additional flows passed together on an SE, including a raw note check and an occurrence reopen. |
| `a8bcf4a` | Mac display transfer with duplicate delivery, cold restart, read-only access, source, location and a New Year trip. Verified all original payloads and randomized revisions on simulated iPhone 17 Pro, 17 Pro Max and 11-inch M5 iPad Pro. 524 package tests and both unsigned builds passed. All ten earlier mobile flows passed on 17 Pro. See [reproduction steps](integration.md#reproduce-the-mac-to-mobile-display-check). No live iCloud traffic. The clock fix in 6edc59b shares the displayed time with the Mac pointer action. |
| Current | Dashboard refresh merged through b38f15e. All 533 package tests and three note and task flows on the SE passed. The 8,721-task Release medians fell from 159–163 ms to 6.4–7.8 ms with matching task and chart output. A worst case of 8.945 ms before drawing still exceeds a 120 Hz frame. |

Private development is in `libirabu` on `main`. Sibling worktrees are `../mgc-mobile` (feat/mobile-calendar), `../mgc-direction` (docs/magnifical-direction), `../mgc-integrations` (feat/calendar-interop), `../mgc-ipad` (feat/ipad-workspace) and `../mgc-perf` (perf/frame-pacing). These are Git worktrees of the private repository. The separate `../magnifical` checkout is the public distribution repository. [Public source 0be3933](https://github.com/Liby99/magnifical/commit/0be3933c20ab0b5c7bb628373510a1c1d73fd2ee) corresponds to private `8fc5047`. The isolated export passed its safety scan, diff review, 515 package tests, seven Python benchmark checks, unsigned Mac build and iOS build-for-testing. The SE passed rotation and the isolated comparison rerun after the first test runner received SIGTERM. The exported invitation tool verified eight email and calendar-file pairs and twelve simulated replies. [GitHub CI passed](https://github.com/Liby99/magnifical/actions/runs/49587256708). Release tags, downloadable binaries and TestFlight remain unchanged. No real invitations, logins or calendar writes were performed.

## What was verified

- macOS 26.5, Xcode 26.6 and iOS simulator runtimes 26.2 and 26.5 before the update. The package started at 312 tests. The integrated mail and provider changes passed 408 tests, including offline create/rename/remove, stale receipts, mail rejection and delivery uncertainty. The sync monitor changes passed 413 tests, including failed and empty batches, relaunch, switching calendar and signing out. The date coverage changes passed 416 tests.
- [iPhone 17 Pro and SE (3rd generation)](iphone-validation.md), iOS 26.5, isolated synthetic QA simulators. All five calendar flows passed together on SE at 97eb447. At 2603344 the SE passed seven flows together including rotations and time zone changes. The 17 Pro passed the original six together, plus the time zone flow separately. Create → find → edit → delete → undo, dashboard note save/reopen and cancel/keep/discard passed before and after the adaptive layout merge. Both iPad Pro 11 and 13 passed rotation, draft, paging and zoom checks. A reproduced lost note on the 10.2-inch iPad was fixed and retested. See [iPad verification](ipad-validation.md) for the follow-up mini passes, Pro Files picker checks and an additional Pro note run that stalled at the XCTest idle wait after confirming saved text. The phone account screen and invitation review passed with synthetic data. On iPhone 17 Pro, both calendar and email exports opened separate Files sheets with the expected names. The picker was dismissed without writing a file. Python email and icalendar parsers verified eight synthetic messages and twelve simulated responses covering requests, updates and cancellations for timed and all-day events.
- All 108 initial synthetic frame comparisons matched. In a second suite of 144 adaptive frames, 134 matched exactly. Ten had differences of one color unit on at most 14 pixels. Dense month overlay preparation in the Mac benchmark fell from a median 38.84 ms to 0.51 ms at 1440 × 840. This is one part of a frame. The performance worktree used compact geometry for the tablet comparison. Measure the full integrated layout on hardware.
- Real CKRecord and CKAsset objects round-tripped through separate synthetic stores. An unauthorized second store could display and search the copy after restart. Provider HTTP exchanges used fixtures. Signed-device CloudKit, real account authorization, App Review and end-to-end mail delivery remain unverified.
- The interactive Duo study passed scripted interaction checks for all five poses, including note continuity. No Duo simulator is installed in Xcode 26.6. Review the study visually before implementing fold-specific behavior.

## Resume in this order

1. Check `sw_vers`, `xcodebuild -version`, `xcode-select -p`, `xcrun simctl list runtimes` and `xcrun simctl list devices available`. See [Duo setup](duo.md).
2. Check all worktrees and the remote heads. The iPad, provider and performance branches are integrated through b97fc43, 957b1a9 and b38f15e respectively. Initial simulator CI command is in [the working guide](../../AGENTS.md). Use the shared MagnifiCalPhoneDebug scheme with `-parallel-testing-enabled NO test` and a disposable simulator.
3. Subscription copies are optional for existing EventKit and iCalendar sources. Verify exported invitations in independent clients, then run signed-device convergence tests when authorized. Use only synthetic fixtures and a fake mail transport while developing.
4. Simulator cloud access is opt-in with `CC_SIMULATOR_CLOUD=1` and an entitled build. Demo mode always disables sync. Review CloudKit schema in development and validate convergence and visual frame pacing on real devices before distribution.
