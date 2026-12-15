# Delivering a calendar to the watch

**First native build.** A dark, read-only calendar with four zoom scales. iCloud stays central. The paired iPhone is the watch’s sole publisher. If the Mac connects to Google or Microsoft, the watch can show events after they reach the phone through iCloud and the phone sends an updated copy. There is no watch sign-in, provider access, new server or write path. An independent watch without a paired iPhone would need [a different distribution and sync design](https://developer.apple.com/documentation/watchos-apps/creating-independent-watchos-apps).

## A narrow boundary in this repository

| Owner | Responsibility |
| --- | --- |
| [XcodeGen project](../../../native/MagnifiCalApp/project.yml) | Embed one [watchOS companion target](https://developer.apple.com/documentation/watchos-apps/setting-up-a-watchos-project) in the iPhone app with its own bundle ID, watchOS 26 floor and matching versions. Confirm iPad and Mac builds stay unchanged. |
| [MagnifiCalKit](../../../native/MagnifiCalKit/Package.swift) | Keep the watch dependency small. The Foundation-only [WatchCalendarCore](../../../native/MagnifiCalKit/Sources/WatchCalendarCore) target owns versioned calendar values, civil dates, revision validation and focus math. Test these on macOS. Keep CalendarEngine, the full rendering stack, EventKit, OAuth, mail and CloudKit off the watch. |
| [CalendarEngine](../../../native/MagnifiCalKit/Sources/CalendarEngine/CalendarEngine+Display.swift) and iPhone | Project committed visible calendar occurrences on the phone. Rebuild after edits, remote changes, scope or visibility changes, zone changes, rollover, activation or an explicit range request. Coalesce changes. Never rebuild during a Crown turn. |
| Watch | Read the validated cache first. Draw the calendar on a single focused surface. Apply a replacement without changing the zoom, date or hour. Use [SwiftUI Crown rotation](https://developer.apple.com/documentation/swiftui/view/digitalcrownrotation%28_%3Afrom%3Athrough%3Asensitivity%3Aiscontinuous%3Aishapticfeedbackenabled%3Aonchange%3Aonidle%3A%29) over a bounded continuous value from 0 to 3. Disable wraparound. Keep vertical time panning touch-only. |

The [existing calendar geometry](../../../native/MagnifiCalKit/Sources/CalendarGeometry/Layout.swift) relies on phone and desktop dimensions. Share the temporal model and zoom order. Use measured watch bounds for grid and lane coordinates. A single normalized zoom amount selects two adjacent layouts and their interpolation fraction. Derive both from the same focus. Interpolate geometry, clip outside the screen, and keep glyphs at their final scale as they appear. On reversal use the current amount directly. Avoid a separate chain of animations that could drift from Crown input.

## Two resolutions, one revision

1. Capture an approved [account](../../../native/MagnifiCalKit/Sources/CalendarEngine/CloudAccountScope.swift), active calendar, environment, display filters and resolved zone. Abort a late result after any change. Send only visible calendar events and calendar spans. Remove cancellations and hidden items before aggregation. Exclude all tasks, reminders, deadlines and previews.
2. For the visible year, make a compact record per civil day with coverage, occupancy and a small palette summary. This is enough for Year and Month. For Week and Day, start with the focused date and up to fifteen dates on either side. Supply timed intervals, all-day spans and short display titles. VoiceOver can read the entire received title even when the screen only fits a few words. When browsing beyond that range, coalesce requests for a new date and its neighbors. The next complete snapshot replaces the previous one. Offline zoom works within the last received ranges.
3. Query each intersecting display year with `displayEvents` and `displayBands`, including carry-in events. Reuse phone recurrence exceptions, visibility rules and imported copy precedence. Resolve full intervals with [externalEvent(for:)](../../../native/MagnifiCalKit/Sources/CalendarEngine/ExternalCalendarSnapshot.swift). Collapse midnight and year fragments for one occurrence using [occurrenceKey](../../../native/MagnifiCalKit/Sources/CalendarGeometry/Recurrence.swift) where applicable. Keep distinct occurrences with identical titles. Use opaque namespaced identifiers.
4. Send instants for timed events and floating civil dates with exclusive ends for all-day spans. Honor [local time rules](../../../native/MagnifiCalKit/Sources/CalendarGeometry/DeadlineTZ.swift). Add calendar days, never fixed 24-hour durations. Slice into half-open intervals between local midnights. Distinguish repeated hours by offset, and skip nonexistent hours. Preserve the original instant across zone changes. A missing conversion marks the day incomplete.
5. Include version, opaque sender and scope, revision, generation time, zone, coverage at each resolution and source check times. Send just the visible event title. Omit URLs, locations, attendees, notes, provider IDs, credentials and attachments. Do not transfer a year of titles to draw a year of marks.

### What qualifies as a verified date

A usable copy belongs to the approved scope and the latest accepted revision. A date is **verified** only when the phone has a successful calendar fetch, no unresolved errors or pending replacement, and evidence that all selected sources cover that date at the required resolution. Check [SyncMonitor](../../../native/MagnifiCalKit/Sources/CalendarEngine/SyncMonitor.swift) and [source intervals](../../../native/MagnifiCalKit/Sources/CalendarEngine/ExternalCalendarCoverage.swift). Test outer bounds as well as gaps. Include sources with no snapshot. Use the oldest contributing source check, since one recent receipt can cover only part of a year. If those checks are unavailable, show partial coverage. Verification describes the phone’s known sources at their last check. Later provider changes can remain unknown.

The warning threshold is 60 minutes. A verified copy becomes **saved** at that age or when the phone becomes unavailable. A failed watch request can leave an intact saved copy. A missing source, source failure, untrusted clock or unverified day is **partial**. Receipt time, reachability and resend success never refresh the underlying checks. Unknown activity and absent timed detail have different states. Neither implies an empty day. Retain saved data only within its declared validity period. Expire the cache seven days after phone generation, independently of coverage range and freshness.

**Current time.** Show a time marker only on a recent, complete timed lane for the actual calendar day and in the visible time window. If using an active-event style, require an uncancelled occurrence in the accepted revision with `start ≤ now < end`. A marker represents the time independently of whether an event exists. Never highlight all-day items, historical lanes or cancelled events as active. Re-evaluate on wake, change of time or zone, accepted revision, local midnight and the next relevant boundary. On midnight rollover, advance Today in the calendar zone. Preserve a manually selected date and remove its marker if it is no longer Today.

### Delivery and privacy

- Activate one [WCSession](https://developer.apple.com/documentation/watchconnectivity/wcsession) per side. Handle pairing, installation, deactivation, Auto Switch and reactivation. A range request may use a message when reachable. Keep the last same-scope view visible on failure. Never queue a message for every frame.
- Send one complete [application context](https://developer.apple.com/documentation/watchconnectivity/wcsession/updateapplicationcontext%28_%3A%29) per change. The first release uses a conservative 48 KiB internal budget for the encoded snapshot. If it exceeds that budget, reduce the interval range around the focused day, clear detail coverage for omitted days and preserve the year summary. If even one day is too dense, send its activity with **Times unavailable**. Handle transport rejections. Never silently present a truncated day as complete. Revisit file transfer only if measurements warrant it.
- Keep a durable sender identity and increasing revision across switches and restarts. Ignore duplicates and older revisions. A scope reset invalidates all previous content. After reinstall or a new sender, require a fresh active context. Validate scope, version, times, coverage and encoded size before replacing the cache.
- Replace the cache atomically in a protected file outside backups. Separate development, demo and production. On a known account or calendar change, opt-out or unpair, invalidate prior rows before showing new data. Send a reset where possible. An offline watch may retain the prior copy until reconnect or expiry. Keep data out of logs, snapshots and inactive screens.

## Gates before distribution

| Check | Pass condition |
| --- | --- |
| Calendar projection | Synthetic phone and watch coverage and occurrence sets agree on each day across overlaps, duplicate titles, hidden rows, all-day travel, leap day, DST changes and Dec 31 → Jan 1. No task data. No false activity marker after expiry, cancellation, end or a date change. |
| Zoom and touch | Repeated Year ↔ Day round trips and mid-turn reversals preserve date and instant. Boundaries clamp without scrolling. Touch panning never changes scale. New data and wrist wake preserve focus. |
| Recovery | Reordered contexts, retries, dead phone, missing details, stale receipts, interrupted writes, resets, account changes and multiple watches expose only the correct data and coverage. |
| Simulator | Synthetic cases at supported 40/41/42/44/45/46/49 mm sizes. Test long names, localization, left and right wrists, maximum type, Reduce Motion, VoiceOver, edge clipping and wrist-down redaction. |
| Paired hardware | A signed development phone and watch using a disposable fixture. Compare occurrences after edit, deletion, reconnect, Auto Switch and display-only imports. Verify normal, reduced and summary-only snapshots. A simulator run cannot establish paired delivery. |
| Motion and energy | On hardware in Release, measure presentation intervals, hitches, input latency, memory, wakeups and transfer sizes at 0, 30, 500 and 5,000 occurrences. Compare cold launch, rapid reversals, panning and a refresh during zoom. No projection, I/O or repeated font layout in the Crown path. No continuous redraw while idle. |

## Reproduce the native screens

The [native watch app](../../../native/MagnifiCalApp/Watch) and [core tests](../../../native/MagnifiCalKit/Tests/WatchCalendarCoreTests) exercise separate layers. Run the portable tests from the repository root with `swift test --package-path native/MagnifiCalKit --filter WatchCalendarCoreTests`. Tests cover the property-list envelope, environment isolation, reset and late delivery, freshness, missing detail, cancellation, overlaps, leap years, DST and day rollover.

Once the Debug watch app is installed in a simulator, supply these launch arguments to reproduce the study.

```text
-WatchCalendarFixture -WatchCalendarZoom 2.5 -WatchCalendarDate 20261215 -WatchCalendarState recent
```

- The explicit fixture flag bypasses both Watch Connectivity and the saved calendar. Other fixture arguments are ignored without it. Release builds exclude this path.
- Use 0, 1, 2 and 3 for Year, Month, Week and Day. Fractional positions such as 2.5 inspect a transition. A date in YYYYMMDD format anchors the fictional calendar at local 10:18 AM. The system clock remains real.
- Compare `recent`, `saved` and `partial` states. In the saved case, the warning reads 9:04 AM for the fixed fixture. In the partial case, the selected day and part of the nearby range lack verified coverage.
- Live Debug builds only accept `dev-` senders and use the `WatchCalendar-Development` cache. Distribution builds require `prod-` and use `WatchCalendar`. A mismatched reset or disk record is rejected.

The offline study and synthetic screens cannot establish physical Crown feel, paired delivery, signed iCloud sync or frame pacing. Use the hardware checks above for those claims.
