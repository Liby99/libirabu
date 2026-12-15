# MagnifiCal on Apple Watch

**Native preview · 15 December 2026.** The watch opens on a dark calendar. Turning the Digital Crown changes the scale of the same date, from a year of activity down to the hours of one day. Touch moves through time.

![Four dark watch screens zoom from 2026 through December and the week of December 13 to the timeline of Tuesday the 15th. Below are a mid-turn frame, the 40 mm screen, a saved day and a partial month.](watch.svg)

[Try the offline Crown study](index.html) with the slider, scroll wheel or keyboard. [Open the full board](watch.svg) to compare sizes. Both use a fictional calendar. The board is a proposal for watchOS, with no live data, signing or native UI.

[See the native simulator results](validation/README.md) and [installation steps](../install.md).

## One journey, in either direction

Open on **Day** at the current time. Turn outward to compare the week, then the month and year. Turn inward to return to the same date and hour. A new launch uses Today. A brief wrist drop preserves the last view privately. This starting scale is a proposal to test.

| Scale | At a glance | Touch |
| --- | --- | --- |
| Year | Twelve months in four quarter rows. Short activity strips show where events fall in each month. Rose outlines the selected month. | Focus another month. Keep the day number where possible, clamping to its last valid date. Swipe horizontally to move one year. |
| Month | One weekday grid. A small mark means there is an event. A highlighted week and a filled date lead into the next scale. | Touch or drag to focus a date. Swipe horizontally to move a month. |
| Week | Seven lanes share an hour axis. Colored intervals show when people are busy. No event text. | Focus a lane. Swipe horizontally by week or vertically through hours. |
| Day | One continuous timeline, with short titles only where they fit. A rose current-time marker leaves the title legible. | Swipe left or right one day. Drag vertically to see earlier or later hours, including overnight events. |

**Calendar only.** Show timed calendar events and a slim top band for all-day or multi-day calendar spans. Keep simultaneous events side by side. If space runs out, combine their occupied time and indicate overlap with a second edge. Brief events get a visible mark without inflating the represented duration. No agenda feed, task, deadline, notes, detail screen, editor, account setup or complication. Retain the familiar event palette, dark surfaces, typography and rose accent from [MagnifiCal](../../../native/MagnifiCalKit/Sources/CalendarRender/Theme.swift). The few labels that fit should be easy to read.

## Crown behavior

- **One job at every scale.** Turning the Crown inward increases detail. Turning back reverses it, even halfway through a transition. Clamp at Year and Day. Neither endpoint turns into scrolling, day paging or a wraparound. watchOS handles a Crown press. Follow [Apple’s Digital Crown guidance](https://developer.apple.com/design/human-interface-guidelines/digital-crown) and offer equivalent touch and accessibility actions.
- **Hold the date.** Store the civil date, calendar zone and focused instant independently of the zoom amount. A turn changes only the scale. In the board, December opens into its grid, the row containing the 15th widens into seven hour lanes and Tuesday grows into a full timeline. Nearby lanes leave the frame as the selected lane expands. Only then do titles appear. Preserve the same time after zooming all the way out and back.
- **Settle gently.** Use four stops, continuous movement between them and a short settle to the nearest stop when turning ends. Keep finger motion and Crown motion distinct. Avoid shaking at a boundary. Test whether a single subtle haptic at a stop helps. With Reduce Motion, switch at the stops and retain the focus highlight.
- **Touch backup.** Tap the focused region to zoom in one scale. Tap the date heading to zoom out. A single touch on an unfocused region selects it without changing scale. Treat tiny cells as one draggable surface with nearest-date feedback. The entire surface accepts a drag. Keep small visual marks decorative. Provide accessible next and previous date or period actions without requiring precise taps.

## Trust the calendar

The paired iPhone supplies a read-only snapshot of its selected calendar, including imported copies received through iCloud. A complete year of occupancy marks can fit without a year of titles. Separate **day-level activity** from **timed detail**. A day marked busy can have its intervals missing. Zooming into that day must say **Times unavailable** until the phone supplies them. A nearby watch may receive updates later. Reaching the phone alone proves nothing about what the phone downloaded.

| What the watch knows | What the calendar shows |
| --- | --- |
| Recent, complete coverage for the visible dates and scale | Normal calendar. A blank grid means no visible events for that interval. The current-time marker appears only on Today. |
| The phone is unavailable or the oldest relevant check is an hour old | Keep the last usable calendar. Add **Saved · 9:04 AM** in amber, with the date when needed. Hide the live marker. |
| Missing source, unknown dates, failed import or gaps | Hatch affected cells or lanes and add **Partial**. Retain known events. Never draw missing data as free time. This takes precedence over age. |
| First use, expired copy or no matching account | **Open MagnifiCal on iPhone** or **Times unavailable**. Preserve any usable wider scale. No fabricated empty calendar. |
| Inactive, wrist down or system redaction | Hide all event geometry, dates, titles and accessibility content. Leave the system clock only. |

**Time boundaries.** Use the phone calendar’s resolved time zone for day partitions and date labels. Show the zone when it differs from the watch. The system clock stays in the watch zone. On wake, received changes or midnight, re-evaluate Today, coverage and marker from the clock. Follow midnight when tracking Today. Preserve a deliberately selected date while browsing. Remove cancellations immediately on acceptance of the replacement. A cancelled, expired, previously selected or unverified occurrence can never receive a live indication. [Delivery and validation](delivery.md) defines those checks.

## Fit and accessibility

Use measured safe areas. At 162 × 197 pt on the 40 mm SE the Day study shows four hours. At 208 × 248 pt on a 46 mm Series it shows five. Also check 211 × 257 pt on a 49 mm Ultra. These are examples from Xcode 27.3 device profiles. Reveal fewer hours as type grows. At accessibility sizes use a smaller visible range of the same calendar and a readable focused date, with a larger selected lane. Drop peripheral text before reducing legibility.

Expose an [adjustable scale](https://developer.apple.com/documentation/swiftui/view/accessibilityadjustableaction%28_%3A%29) and accessible focus movement. Announce the scale, focused date and coverage warning first. For Day, expose chronologically ordered intervals with complete localized titles and times. Give all-day spans and overlaps their own descriptions. Use a ring, lane shape and hatching alongside color. Aim for [44 × 44 pt controls](https://developer.apple.com/design/human-interface-guidelines/accessibility) or larger. Test VoiceOver with Crown navigation enabled, larger text, increased contrast, both wrists, both Crown positions, right-to-left layouts and [wrist-down privacy](https://developer.apple.com/documentation/watchos-apps/designing-your-app-for-the-always-on-state).

**Design review · 15 December.** Start on Day at the current hour, keep the upper scales sparse and use a read-only copy from the paired iPhone. Validate the starting scale with the owner on a real watch. The [delivery plan](delivery.md) covers scope, offline limits, tests and device validation.
