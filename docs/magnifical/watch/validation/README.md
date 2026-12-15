# Apple Watch simulator checks

**15 December 2026 · Xcode 27.3 · watchOS 26.2**. These are screenshots from the native companion. All events are synthetic. The fixture uses Tuesday, December 15 at 10:18 a.m. for the calendar. The system clock shows the simulator's actual time.

## Crown and touch

| Year | Month | Week | Day |
| --- | --- | --- | --- |
| ![Twelve months of activity](40-year.png) | ![December with the 15th selected](40-month.png) | ![Seven time lanes with Tuesday selected](40-week.png) | ![Three short event titles and a current-time tick](40-day.png) |

On the 40 mm SE 3, the first three scales omit titles. Day favors the upcoming appointments. On both the 40 mm SE 3 and 46 mm Series 11, XCTest rotated the simulated Digital Crown one full turn from Day to Year, then back. The spoken date and intervals matched the original Day. Reading the four scales and switching between recent, saved and partial fixtures also passed on the 40 mm simulator. A 49 mm Ultra 3 launched into Week.

| Saved day, 40 mm | Partial month, 40 mm | Paired display, 46 mm | Week, 49 mm |
| --- | --- | --- | --- |
| ![Saved time with the live marker hidden](40-saved-day.png) | ![Hatching on uncovered dates](40-partial-month.png) | ![Synthetic Studio meeting with partial coverage](46-paired.png) | ![Week on the Ultra](49-week.png) |

## Phone delivery

A dedicated iPhone 17 simulator running iOS 26.2 and a paired Series 11 simulator exchanged real WatchConnectivity application contexts. The Watch cached 365 day summaries and 78 visible timed or all-day intervals in 19,370 bytes. A second fixture checked additions, edits, deletion, relaunch, increasing revisions, stable scope, and exclusion of private notes and original event IDs. The local-only simulator cannot verify an iCloud fetch, so its Watch copy correctly showed partial coverage.

Reproduce the paired check with **dedicated, signed-out test simulators** named with the `MagnifiCal QA ` prefix. Pair and boot them, install the Debug products, then run from the private root.

```sh
native/scripts/check-watch-transfer.py "$PHONE_UDID" "$WATCH_UDID"
```

The script launches both QA apps, creates a separate sample store on the simulator and verifies what arrived at the Watch. The handset uses no production account. [Fixture controls](../delivery.md) reproduce individual screens with WatchConnectivity disabled.

## Physical checks still needed

Use the [installation steps](../../install.md) with a test iPhone and Watch. Turn the Crown slowly and quickly in both directions, reverse mid-turn, and confirm it stops at Year and Day. Check touch panning, VoiceOver, the other wrist, larger text, Reduce Motion, wrist-down privacy, large calendars, offline edits, account changes, fresh signed iCloud content and Release frame pacing. Simulators cannot establish physical haptics, hardware frame rate or live provider completeness.
