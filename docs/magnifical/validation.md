# Verification plan

Use an isolated development store, disposable accounts and synthetic calendars. Never run destructive checks on the owner's calendar. Record the commit, build type, OS, display, window size, payload, steps, failure conditions and result. A build passing alone says nothing about animation quality or cloud convergence.

## Layout matrix

- Ordinary iPhone — compact SE, standard, Pro and Max. Portrait and landscape. Check the date path, sheet lift, keyboard, day boundaries, scrolling and pinch cancellation. Check the active calendar and a fresh account.
- Duo — [five poses and transitions](duo.md), Split View, keyboard and camera region. Use a real Duo for ergonomics and pacing.
- iPad — first Pro 11 and 13. Then mini (including 7.9 and 8.3), base 10.2/10.9/11, Air 10.5/10.9/11 and 13, and Pro 12.9 where supported. Exercise each distinct logical width, including older compatible sizes even when a hardware profile is unavailable. Test portrait, landscape, narrow windows, live resizing, keyboard, pointer and touch. Distinguish real simulator profiles from size-only tests.
- Mac — desktop and laptop windows on 60 Hz and ProMotion screens. Exercise full-screen and minimum window sizes. Verify appearance in light and dark modes.
- On each surface, create an event, move it, change notes and a task, jump by date, return to today, delete and undo. Change the calendar while observing sync status. Reopen the app and verify durable content. Test recurrence exceptions, all-day events and deadlines across midnight, year boundaries and daylight-saving changes.

## Preview launch and incremental signing

Run these checks in a disposable worktree when changing [the preview launcher](../../native/scripts/preview-mac.sh), [the revision script](../../native/MagnifiCalApp/scripts/debug-revision.sh) or the Xcode build phases. Keep the app closed during the checks.

1. From the worktree root run `native/scripts/preview-mac.sh --build-only`. The command verifies the signature and prints the revision and the exact app path. Compare the revision with `git rev-parse --short=9 HEAD`.
2. Add a temporary untracked file under `native/MagnifiCalApp`, outside the source directories. Rebuild in the same cache and check that **edits** appears. Move the file out and rebuild. Check that **edits** disappears. Repeat with a change to documentation alone committed on the branch. The revision must advance even when the executable code is unchanged.
3. Verify every build with `codesign --verify --deep --strict "$app"`, where `app` is the path reported by the script. A repeat with no changes should preserve the modification date of `Contents/Resources/MagnifiCalBuild.txt`. If a signed build fails verification, fix the build phase and rebuild from source.
4. Repeat the clean and edited checks on a signed iOS simulator build. Its stamp is at the app root. Check that neither Release product contains a stamp. A source archive without Git should report **Local build** in Debug.

The Mac and iOS targets declare the stamp as an output in [project.yml](../../native/MagnifiCalApp/project.yml). Keep this dependency when regenerating the project. Otherwise a new revision can invalidate the signature on a previously valid bundle.

## Smoothness is part of correctness

Use optimized builds and compare the same scenes, size, workload and refresh settings. Repeat at least three times on cool hardware, reporting all runs. Time year and quarter scrolls, month/week/day swipes, pinch and release through all levels, a mid-gesture interruption, opening and closing the inspector, editing notes, resizing and applying a large incoming change. Use sparse, typical, event-dense and task-dense data. Separate the first interaction from warm repeats.

- Target one presentation per available refresh while in motion. At 60 Hz that is 16.67 ms, at 120 Hz 8.33 ms. Check actual frame intervals, missed refresh opportunities, moving p50/p95/p99/worst frame, worst sustained interval, bursts and time spent waiting. Capture the gesture phase. Idle time and paused clocks must not inflate a score or hide a hitch.
- The app's render timestamps are a proxy. Validate final presentation in Instruments with Animation Hitches, SwiftUI and Time Profiler. Correlate with render signposts and video. A simulator can expose a regression or a broken transition but cannot certify device frame rates.
- Compare matching frames at rest, mid-pinch and after settle. Inspect text, glass, colors, shadows, masks, event geometry, badges, selection, deadline labels, scroll position, anchor drift, dropped content and abrupt jumps. Reject changes that improve numbers by removing detail, skipping frames or shortening the animation. Check Reduce Motion separately.
- Start from [mobile benchmarks](../../native/MagnifiCalKit/bench/PHONE.md) and [Mac benchmark scripts](../../native/MagnifiCalKit/scripts/bench-year.sh). Record physical and simulated runs separately. Keep traces containing private data out of Git.

## Sync regression loop

Use two independent local stores plus a third fresh one. Compare item IDs, source and occurrence identity, per-type counts and values. Test initial adoption, restart with pending changes, conflicting edits, incoming changes during a local debounce, duplicate delivery, stale saves after a deletion, out-of-order arrivals, interrupted page fetch, missing attachments, account change, zone switch, expired tokens and reconnect. Then repeat on signed devices with the same iCloud account and the same CloudKit environment. Confirm last-good external events are visible before provider login and failures have an accurate status. No simulator-only result substitutes for the signed-device run.
