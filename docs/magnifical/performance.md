# MagnifiCal motion and rendering

## 2026-12-15 checkpoint

The largest confirmed cost was preparing timed events. During month turns the overlay built a fresh index and looked up time-zone labels for an entire year in each of three mounted months. The dense calendar outgrew the 2,048-entry label cache and repeatedly evicted every label. A month sticker never displays those time labels.

`d03a893` caches the source position with the packed month, checks the ID against the current array and uses the live event for title and color previews. It converts times only for visible text. Overnight segments use the original unsplit event. A date change across daylight saving time invalidates its label. `b3a0f21` includes the input count in the layout key so January and December can gain an adjacent year during zoom without reusing single-year packing.

## How much work moved off the frame path

All numbers below are **milliseconds to evaluate the shared SwiftUI event overlay body on a Mac**. The runner excludes SwiftUI layout, Canvas drawing, the rest of the app and the display compositor. It cannot establish device frame rates.

- The host was an Apple M4 Max Mac running macOS 26.5 and Xcode 26.6. All timings use a Release build. The system was also preparing an update and running other development tasks. Load and thermals varied. Use the results to identify CPU costs and rerun on a cool, idle system before release.
- `2ce92f2` introduced the runner. The comparison uses that baseline's second capture and `c1c35b8` for the final capture. The synthetic dense fixture contains 3,285 timed events, 487 bands and 48 deadlines for 2026. The two time zones are New York and Los Angeles.
- Each row shows the first pass, all three warm p50 values and the median warm p95. The initial pass can use caches from earlier viewport sizes in the same process. See [every recorded pass](performance-runs.csv) for all p50, p95 and worst intervals, including extra dense repeats and the typical and empty controls.

| Viewport in points | Gesture | First p50 before → after | Warm p50 before | Warm p50 after | Warm p95 before → after |
|---|---|---|---|---|---|
| 1440 × 840 | Month | 37.54 → 0.50 | 39.16, 38.84, 38.50 | 0.51, 0.51, 0.49 | 40.25 → 0.67 |
| 1440 × 840 | Pinch | 13.04 → 0.27 | 13.05, 13.15, 13.01 | 0.28, 0.28, 0.28 | 16.56 → 0.48 |
| 1032 × 1376 | Month | 39.06 → 0.39 | 38.78, 39.23, 38.80 | 0.38, 0.38, 0.37 | 41.04 → 0.61 |
| 1032 × 1376 | Pinch | 12.76 → 0.17 | 12.83, 13.10, 12.74 | 0.17, 0.17, 0.18 | 14.30 → 0.35 |
| 390 × 844 | Month | 38.51 → 0.18 | 42.15, 38.76, 38.21 | 0.17, 0.17, 0.17 | 79.92 → 0.24 |
| 390 × 844 | Pinch | 12.84 → 0.13 | 12.80, 12.75, 12.73 | 0.13, 0.12, 0.13 | 13.23 → 0.23 |

Between the baseline and `d03a893`, the typical 730-event workload at 1440 × 840 went from a warm median of 0.650 ms to 0.119 ms for a month turn. The empty control stayed at 0.003 ms. The effects are largest on the deliberately stressful dense, cross-time-zone workload.

## Motion and visual checks

- The offscreen runner compared light and dark images at month rest, 45% of a turn, zoom 1.65, week rest, zoom 2.55 and day rest. All 108 PNGs across the three sizes and dense, typical and empty calendars matched byte for byte between the repeated baseline and optimized builds. The 36 dense frames also matched the final build. The initial baseline differed in three desktop images by one unit in an 8-bit color channel. That difference also occurred between unchanged baseline runs. Only synthetic timing summaries are included with this report.
- `c1c35b8` adds monotonic per-gesture timing. The [benchmark guide](../../native/MagnifiCalKit/bench/PHONE.md) explains callback percentiles, missed-refresh estimates, bursts, clock pauses and the worst full 500 ms inside a gesture. The new `2a_timedLayers` probe also uncovered a false day test. The previous 800 ms delay could end while the year-to-day animation was still running. The harness now waits for the engine to land and records the observed zoom range.
- A Release build on iOS 26.5 simulators ran all eight synthetic dense scenes on an iPhone 17 Pro (402 × 874) and a 13-inch iPad Pro M5 (1032 × 1376). After the landing correction, the iPhone repeated all eight scenes. The iPad repeated the day and interrupted-pinch tests before the remaining reruns stopped to reduce system load. Both recorded eight day swipes at zoom [3, 3] and three reversals during the release animation. The temporary simulators were removed.
- A background Mac Release window reported 1440 × 924 points for a requested 1440 × 840 window. It exercised six dashboard toggles and 40 note edits with 500 July tasks, plus dense year flings, month, week and day swipes, full pinches and interrupted pinches. These runs preceded the final landing correction. The windows reported occlusion. They validate scene execution only.
- The package passed 336 tests, including new checks for the frame statistics, pause handling, landing, interruptions, overnight events, live styling, time-zone changes and layout packing. Both the Mac and iOS Release builds succeeded.

## Reproduce

Run these commands from `native/MagnifiCalKit` on each revision. Keep the output directories separate. Use matching OS, toolchain and appearance settings. Compare image directories with `diff -qr`.

```sh
frames=$(mktemp -d /tmp/magnifical-frames.XXXXXX)
SWIFT_DETERMINISTIC_HASHING=1 swift run -j 4 -c release calendar-bench overlay dense "$frames"
swift test -j 4
./scripts/bench-sim.sh
DEVICE_TYPE=iPad-Pro-13-inch-M5-12GB ./scripts/bench-sim.sh
```

For the Mac, run `./scripts/bench-suite.sh` on an unobstructed display. Use `PAYLOAD=todos SCENE=bench-dash-edit ./scripts/bench-year.sh` for the note workload. For mobile hardware use MagnifiCalPhoneBench and the [device protocol](../../native/MagnifiCalKit/bench/PHONE.md).

## Remaining acceptance work

Repeat each scene at least three times on physical 60 Hz and ProMotion displays, including both iPad Pro sizes. Capture actual presentations with Instruments, correlate Animation Hitches, Time Profiler, SwiftUI and gesture markers, and check the full composition including glass, shadows, selection and the release frame. Cover Reduce Motion, resizes, inspector transitions and large incoming sync batches. Follow the [validation matrix](validation.md). Keep personal calendars, screenshots and traces out of commits.

## Adaptive motion follow-up on December 15

The first captures above predate per-window touch geometry. Keep them as the fixed-layout
baseline. The newer `calendar-bench adaptive` workload uses the actual three-, five- and
seven-day windows, the phone's full-width day and the iPad's available calendar width
after docking the dashboard. See the [offline commands and frame indices](../../native/MagnifiCalKit/bench/PHONE.md#review-adaptive-frames-offscreen-on-a-mac).

- `cfcafd6` measures actual mirror position during a gesture and again after the dwell.
  A full-size iPad that fits all 31 columns reports the horizontal sweep as skipped.
  The reverse pinch travels to year view without spending the rest of its input loop
  clamped at zero. On Mac, repeated evaluations of the same frozen animation clock
  no longer add active callbacks. The legacy SwiftUI timestamp fields remain available.
- `scripts/bench_report.py` summarizes individual or repeated captures and compares
  matched runs. All 18 saved synthetic reports from the earlier runs could be read
  offline. They lack the new travel samples and cannot serve as version 2 baselines.
- In a focused Debug pass on the Mac, two offscreen `adaptive display` runs used 730 timed
  events and 143 bands. Of 144 frames, 134 matched byte for byte. The ten remaining
  phone images differed on one to 14 pixels each by a maximum of one unit per 8-bit
  channel. These repeated runs test reproducibility. They do not establish a speedup.
  The comparator rejected a missing frame, a window size mismatch and a swapped day
  frame even with the optional rounding allowance.
- The geometry tests move a noon event through zoom seams in both directions, check
  outgoing and incoming month alignment, and inspect the day crossfade and landing
  over 60 steps in six window configurations. Native compositing, interactive resizing
  and actual display presentations still need hardware validation.

## Pinch reversal checks

The 55 ms interruption scene revealed a positioning bug. On the unpatched engine at
`ef1d073`, a second pinch at zoom 1.687 moved the timeline about 75 points at a 402-point
window width and 46 points at 652. The 1032-point calendar already fit every day.
The reversal was replacing the horizontal month offset while that month was still visible.
Recomputing the two frames at the same zoom isolates this shift from normal animation time.

`PinchReversalTests` intentionally chooses different targets for a second pinch,
with 21 fractional zooms across 402, 652, 834, 1032 and 1440 points. These are stress
cases. Their failure rate does not estimate how often people encounter the bug.
Before the fix, 76 of the 105 cases changed a visible anchor or fade at zero travel.
The corrected engine preserves the anchors of both visible views and seeds only
hidden destinations. All 105 cases pass, including the subsequent reversal and
settle. Fresh pinches and Mac dashboard gesture targeting have separate controls.

```sh
swift test -j 2 --filter 'PinchReversalTests|PhoneBenchTests|TouchViewportTests|AdaptiveMotionTests|BenchMotionTests|BenchStatsTests'
```

The headless tests check geometry. Use `bench-pinch-interrupt` on a physical display
to verify live movement during the release and the absence of a visible jump.

## Preparing external calendar rows on the main actor

The benchmark starts after synthetic snapshots have arrived in memory. It measures
the time until `refreshExternalDisplay()` returns on the main actor, including removal
of the prior projection, native precedence, deduplication, splitting, installing
the new rows and triggering invalidation. No window or observer is attached.
Network requests, disk access, fixture setup, output hashing and drawing are excluded.
The `project` rows in the [recorded results](external-display-runs.csv) time just the
conversion of provider events into ordered timed and all-day rows.

The first change (`81c1745`) reuses Gregorian day boundaries within one refresh,
shares one set for native precedence and provider deduplication, and skips hashing
local IDs when the final external source disappears. The second (`5313932`) reuses
the calendar date for each local day. It looks up the zone offset independently
at each whole-second endpoint and preserves the original floating-point order.
At this checkpoint Foundation supplied day boundaries and fractional-second readings.
Only floating all-day dates use fixed 24-hour days for exact spans. Neither change
introduces a background queue or a cache that survives a refresh.

The following **full refresh times are milliseconds** on the M4 Max Mac above,
using Apple Swift 6.3.3 and a Release build. Each capture measured the first call
then 11 warm calls. The table takes the median of three warm medians per revision
and reports the slowest warm call in all three final captures. The intermediate
revision in the CSV has one capture. Other development tasks were running.

| Fixture | External | Native | Before `9a5adf5` | After `5313932` | Worst after |
|---|---:|---:|---:|---:|---:|
| Dense | 1,000 | 0 | 2.575 | 1.063 | 1.461 |
| Dense | 5,000 | 0 | 12.637 | 2.573 | 3.201 |
| Dense | 10,000 | 0 | 25.856 | 4.804 | 5.430 |
| Overnight | 10,000 | 0 | 36.971 | 6.456 | 6.982 |
| Repeated hour | 10,000 | 0 | 24.866 | 3.797 | 4.394 |
| All day | 10,000 | 0 | 17.548 | 4.625 | 5.247 |
| Mixed | 1,000 | 200 | 2.556 | 1.837 | 2.030 |
| Mixed | 5,000 | 1,000 | 12.677 | 5.962 | 6.276 |
| Mixed | 10,000 | 2,000 | 25.883 | 8.737 | 9.700 |
| Native only | 0 | 10,000 | 6.364 | 0.180 | 0.211 |

Projection alone took 23.143 of the initial 25.856 ms for the densest timed case.
It fell to 3.559 ms. At this checkpoint the largest mixed refresh exceeded the 8.33 ms interval
at 120 Hz before rendering begins. Profile this case during a live pinch on a
physical device, including any subsequent layout and SwiftUI invalidation.
These CPU timings cannot establish delivered frame rates.

The time zone is America/New_York. Dense meetings cover one year. A quarter of
the overnight meetings end exactly at midnight and the rest continue to 01:30,
producing 17,500 timed rows. The repeated-hour case runs from 01:45 EDT to 01:15
EST on November 1, 2026. All-day spans last one to seven days and split at year
boundaries. The mixed fixture spans five years, adds one native event for every
five provider rows and deliberately shadows 10% of provider IDs with native ones.

All 19 ordered output digests matched across every capture. Each digest covers the
complete JSON-encoded timed and band arrays with sorted object keys. The 51 focused
tests included 108 comparisons to Foundation across nine zone settings, plus
duplicate removal, selection, invalidation and time-zone changes. The suite includes
the skipped day in Samoa, a 30-minute transition on Lord Howe Island, absent
midnight in São Paulo, dates before 2001 and partial seconds.

From `native/MagnifiCalKit`, run the first command on each revision in a separate
checkout, substituting a distinct output filename. The wrapper builds the two
Release modules with at most two jobs and links their SwiftPM objects. It uses a
disposable home and store. Compare the ordered counts and digests before reading
timings. Use Bash or Zsh for the process substitution.

```sh
RUNS=11 ./scripts/bench-external-display.sh > /tmp/display-after.csv
diff -u <(cut -d, -f1-6,11 /tmp/display-before.csv) <(cut -d, -f1-6,11 /tmp/display-after.csv)
swift test -j 2 --filter 'ExternalDisplayTests|ExternalMirrorTests|ClockTransitionTests|YearBoundaryTests|ICSTimezoneTests|TimezoneTests|AnchorTZTests|ProviderCoverageTests|SearchCoverageTests'
```

## Five-year refresh and midnight reversals

The [component probes](external-display-components.csv) at `9d6d83d` identified
day-boundary queries as a cost that grows with the number of distinct dates.
For 10,000 mixed events, looking up 1,826 day intervals took 2.416 ms. Generating
2,000 native keys took 1.016 ms, deduplication took 1.039 ms and replacing 9,611
projected rows took 0.339 ms. These are independent operations measured over
21 warm calls. Their timings overlap and should not be added.

An initial experiment deferred interval queries until a meeting appeared to cross
midnight. That lowered the mixed median to 6.261 ms but increased the overnight
median to 7.238 ms. We dropped that variant. Instead, `a248c96` checks the local
offset on both sides of a proposed day, verifies that the instant lies within
the day and checks for a transition. Only stable days use the calculated
midnights. Calendar resolves exceptions. The cache still lives for one refresh.

### Repeated Release captures

The [complete results](external-display-runs.csv) use the same host, fixture and
11 warm calls per capture as above. These are median full refresh times in ms
over three captures per revision. `5313932` is the display code in `d2ff289`.
A separate single control at `9d6d83d` verifies the benchmark refactor. All 19
ordered row digests matched the original across all 14 captures.

| External events | Native | Before `5313932` | Stable days `a248c96` | Final `49353a5` | Worst final |
|---|---:|---:|---:|---:|---:|
| 1,000 mixed | 200 | 1.837 | 1.009 | 0.973 | 1.090 |
| 5,000 mixed | 1,000 | 5.962 | 3.841 | 3.913 | 4.163 |
| 10,000 mixed | 2,000 | 8.737 | 6.745 | 6.616 | 7.485 |
| 10,000 dense | 0 | 4.804 | 4.234 | 4.290 | 4.810 |
| 10,000 overnight | 0 | 6.456 | 6.253 | 6.123 | 6.378 |
| 10,000 repeated hour | 0 | 3.797 | 3.767 | 3.709 | 4.933 |
| 10,000 all day | 0 | 4.625 | 4.725 | 4.610 | 5.246 |

At 120 Hz the final five-year median leaves about 1.72 ms for the rest of the frame.
One intermediate call took 8.934 ms. This remains substantial synchronous work.
Profile the complete app during a large live update and pinch on hardware before
drawing conclusions about presentation. The checks here exclude the cost of
acquiring snapshots and rendering the new content.

### Missing meetings after a rollback

At 00:01 on November 7, 2010, Newfoundland returned to 23:01 on November 6.
For meetings in the repeated 59 minutes, Calendar could report an interval
ending at the first midnight, already in the past. Before `49353a5` the regression
fixture produced three of seven expected rows in each input order. When this
specific non-advancing interval occurs, the new path checks the civil dates on
both sides of the second midnight and uses it only for the repeated stretch.
All seven rows now appear in both orders. A missing interval or a boundary that
cannot be verified still stops segmentation. The change concerns projection
of event starts and leaves provider access and storage unchanged.

The focused Swift suite passed 52 tests, including 792 comparisons with Foundation.
The optional Release sweep exercises seven synthetic spans around each clock
transition reported by the system from 1970 through 2039. It uses the original
Foundation calculation and, for an invalid boundary, checks successive seconds
until the date changes. On this Mac the sweep covered 443 zones, 22,848 changes
and 159,936 spans. The original `9a5adf5` engine disagreed on 126 spans. The
corrected engine matched all of them. Counts depend on the host time-zone data.
The sweep samples transitions and does not exhaust every possible interval.

```sh
BENCH_COMPONENTS=1 RUNS=21 ./scripts/bench-external-display.sh
BENCH_ZONES=1 ./scripts/bench-external-display.sh
```

## Dashboard checkbox refresh

The dashboard must immediately reflect a local checkbox edit while preserving
its displayed order. The engine previously parsed every event and note again,
then rebuilt the entire project chart. With 8,721 tasks, preparing calendar
sources took 13.697 ms, parsing took 140.877 ms and project indexing took
5.041 ms in separate Release probes.

- `440d763` keeps one immutable snapshot per engine. It reuses formatted dates
  when their inputs match, compares source text and metadata byte for byte,
  reparses each changed note as a unit, and merges event tasks in stable order.
  Daily, weekly and monthly notes retain their original key and line order.
  A new day reparses relative tokens. A calendar switch clears the snapshot.
  An older background result cannot replace a newer edit or another calendar.
- `2a264f0` updates projects referenced by either the old or new task lines.
  Event bars and milestones without tasks stay in the affected chart. Context
  changes, including edits to band notes, use the complete project builder.
  Both paths share the same relevance and tie ranking. Task and chart caches
  publish together.

### Time on the main actor after one toggle

The harness calls `applyTodoNote` or `setDailyNote` before starting the timer.
It measures only `todoFeedRefreshNow(today:)`. No provider access, real store,
rendering, animation, persistence, undo handling or output hashing is timed.
The synthetic stores have 250, 1,000 or 2,500 calendar items, 148, 589 or 1,471
daily and scope notes, Tokyo and New York anchors, 18 projects, nested tasks,
repeated occurrences, links, tags, deadlines and bands spanning month ends.

Each entry is the median of three warm medians in milliseconds on the same M4 Max
Mac. Each capture measured the first call separately, then seven warm calls.
The final column is the slowest of those 21 warm calls. The
[measurements and hashes](todo-feed-runs.csv) also include the separate costs of
full source generation, parsing and project indexing. All nine checked-state
SHA-256 digests of the ordered task and project data matched in all nine captures.

| Tasks | Edited note | Before | Cached parsing | Affected projects | Worst final |
|---:|---|---:|---:|---:|---:|
| 873 | Event | 15.785 | 0.991 | 0.770 | 1.013 |
| 873 | Occurrence | 15.742 | 0.979 | 0.730 | 1.017 |
| 873 | Daily | 15.677 | 0.939 | 0.677 | 0.843 |
| 3,489 | Event | 63.632 | 3.645 | 2.671 | 3.495 |
| 3,489 | Occurrence | 63.791 | 3.584 | 2.676 | 2.772 |
| 3,489 | Daily | 62.826 | 3.491 | 2.493 | 2.961 |
| 8,721 | Event | 159.382 | 9.336 | 7.781 | 8.945 |
| 8,721 | Occurrence | 162.735 | 9.990 | 6.997 | 8.586 |
| 8,721 | Daily | 158.587 | 8.882 | 6.404 | 7.737 |

A binary-search merge experiment reduced the largest event median by 0.422 ms
but increased the daily median by 1.128 ms, with a slower worst event. We kept
the simpler stable merge. The worst large-store calls still exceed an 8.33 ms
refresh interval. Checking source inputs and copying the new feed still scale
with the store. A cold cache, a new day or a huge edited note can require a large
parse. Measure the click through actual presentation on a physical display,
including the write, layout and animation, before inferring frame delivery.

The 92 focused tests passed. They cover exact UTF-8, tied tasks and projects,
24 batches of mixed edits, raw line positions, calendar and time-zone switches,
project membership, milestone changes, remote updates and deletes, relaunch and
out-of-order publication. These use isolated local stores and synthetic remote
changes. Signed-device sync remains separate.

To reproduce from the private root, use Bash or Zsh. The control is the
`746de5d` engine with the `440d763` benchmark driver, so every capture goes
through the actual note setters. The commands use disposable source exports.

```sh
results=$(mktemp -d /tmp/magnifical-todo.XXXXXX)
for revision in 746de5d 440d763 2a264f0; do
  folder="$results/$revision"
  mkdir "$folder"
  git archive "$revision" native/MagnifiCalKit | tar -xf - -C "$folder"
  kit="$folder/native/MagnifiCalKit"
  git show 440d763:native/MagnifiCalKit/bench/TodoFeedBench.swift > "$kit/bench/TodoFeedBench.swift"
  for capture in 1 2 3; do
    BENCH_SCRATCH="$folder/build" RUNS=7 "$kit/scripts/bench-todo-feed.sh" > "$folder/$capture.csv"
  done
done
diff -u <(cut -d, -f1-6,10 "$results/746de5d/1.csv") <(cut -d, -f1-6,10 "$results/2a264f0/1.csv")
swift test --package-path native/MagnifiCalKit -j 2 --filter 'TodoFeedCacheTests|TodoFeedTests|TodoIndexTests|ProjIndexTests|DailyNoteSyncTests|MultiCalendarTests|ClockTransitionTests|CalendarAdoptionTests|SyncContinuityTests|YearBoundaryTests|Dashboard|UndoTests|TaskTests|EntityIndex'
```

## One-note refresh on Xcode 27.3

The benchmark linker in `cc7fcd7` handles the single object per module emitted by Swift Build, the older SwiftPM layout and the Watch dependency. Both the external calendar and checkbox probes built and ran on this Mac.

The control for this run is `6c12825`. The change in `5b75804` lets a checkbox refresh reuse the unchanged parts of the task feed when the engine knows the exact note that changed. It only takes that route if the calendar, date, time zone and edit generation still match, and exactly one note write and one underlying data mutation have occurred since the previous snapshot. The engine keeps the prior immutable snapshot available to any older background work. Other edits take the complete comparison path.

The initial version checked the note generation alone. A test that reordered events during a note change caught stale tasks. Counting the underlying mutations fixed it. The tests also cover a same-size edit to another source, old snapshot integrity, changes to the number of lines, weekly and monthly notes, and order across ties.

### Release results

Each value is the median of three warm medians in ms from nine iterations per run. The last column is the slowest of the 27 warm calls after the change, including the write. The first pair measures only synchronous feed refresh. The second includes the checkbox rewrite and note setter. The fixture contains 2,500 items, 1,471 scope notes, 8,721 tasks and 18 projects. Neither measurement includes asynchronous persistence, layout, rendering or display presentation.

| Note | Refresh before | Refresh after | With edit before | With edit after | Worst with edit |
| --- | ---: | ---: | ---: | ---: | ---: |
| Event | 7.048 | 3.834 | 7.387 | 4.211 | 5.341 |
| Occurrence | 7.120 | 3.773 | 7.357 | 4.013 | 5.124 |
| Daily | 6.882 | 3.197 | 7.225 | 3.876 | 4.949 |

The SHA-256 signatures covering ordered tasks and project rows matched for all nine task counts and edit combinations in both sets. See [refresh only](todo-note-update-runs.csv) and [with the edit](todo-edit-runs.csv). The latter also measures 100 successive writes to the first event within one transaction. The median for the full batch rose from 0.089 to 0.105 ms in the largest fixture. This checks for accidental copies of the event array and does not measure a drag animation. For both comparisons the benchmark driver is from `5b75804`. Run the two commands below in `native/MagnifiCalKit` in each checkout, three times each with an isolated scratch directory per revision.

```sh
RUNS=9 ./scripts/bench-todo-feed.sh
MEASURE_EDITS=1 RUNS=9 ./scripts/bench-todo-feed.sh
```

These are CPU measurements on the development Mac. Use the physical device matrix for actual frame delivery and touch latency.

### Offscreen comparison

The two versions rendered identical dense, display and bands overlays at the three fixed sizes, including both appearances. All 108 PNGs matched byte for byte. In the dense adaptive set, the first control vs. optimized comparison had 124 exact matches, 10 within the existing rounding limit and 10 failures. All differences were in the 402 pt profile. The largest channel difference was two values out of 255.

Running the control twice gave exactly the same difference report as that initial comparison. A second control render matched both independent optimized captures byte for byte across all 144 frames. No tolerance was changed. This establishes that the original program can produce those small differences on its own. These screenshots exercise calendar drawing and do not include the dashboard itself. The ordered task and project data checks above cover the changed logic.

### Shared renderer after the Duo changes

At `f80f422`, a fresh Release build repeated the fixed-size overlay runs for dense, display and bands data. All 108 PNGs matched the earlier optimized captures byte for byte. A second pass through the adaptive dense workload matched all 144 PNGs from the repeated optimized capture. These comparisons used deterministic hashing, the same Mac and Xcode 27.3. The harness renders overlays without opening a window. Short calendar windows, the fold, controls and active keyboard have separate [native simulator checks](duo-validation/README.md). The comparisons do not establish presentation timing.
