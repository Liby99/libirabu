# iPad workspace validation

The calendar uses its own pane width after system insets and the dashboard. With a 44 pt gutter, widths below 524 pt show three days, 524–715 pt show five and 716 pt or wider show seven. A complete week includes neighboring dates where necessary. Three- and five-day views stop at the first and last day of the focused month. At 1024 and 1032 pt, an undocked year or month fits all 31 columns. Opening the dashboard should restore the previously focused dates.

At least 820 pt of available width and a regular vertical size class allow a 380–420 pt trailing dashboard, leaving at least 440 pt for the calendar. Smaller windows use the system sheet. Preserve the selected tab and scope in both directions. A long title moves the tabs onto a separate row. Editing a note keeps its presenting window or sheet alive until the editor closes.

## How to reproduce

Use a fresh, full-screen iPad simulator. Set `UDID` to its identifier and run these commands from the private checkout. The UI tests set `CC_DEMO=bench-idle` and use the synthetic `empty` and `display` fixtures. No accounts or signed devices are needed. Keep the screenshots in local result bundles.

```sh
CC_DEMO_DATADIR="$(mktemp -d)" swift test --package-path native/MagnifiCalKit --jobs 2
xcodebuild -jobs 2 -project native/MagnifiCalApp/MagnifiCalApp.xcodeproj \
  -scheme MagnifiCalPhoneDebug -destination "platform=iOS Simulator,id=$UDID" \
  -derivedDataPath /tmp/magnifical-ipad -parallel-testing-enabled NO \
  -only-testing:MobileUITests/TabletLayoutTests CODE_SIGNING_ALLOWED=NO test
```

The dashboard test goes from portrait to landscape left, back to portrait and then to landscape right. It checks that the dashboard and calendar occupy separate bounds, the tabs remain tappable, the selected tab and scope survive, and the calendar regains its full width. Every docked toolbar action must stay in the calendar pane with at least a 44 × 44 pt target. The expanded suite adds five checks.

- Type into the focused new-entry title and verify its exact text after each rotation before discarding it.
- Rotate a note draft, save and reopen it, edit again and rotate in the other direction.
- With the dashboard open in portrait, use the calendar toolbar to start and cancel a new event. Verify that the same dashboard tab and scope return.
- Open the dashboard with ⌘J. Keep editing a note, then discard and reopen it. Confirm that ⌘N opens a new event and ⌘J closes the dashboard after the editors dismiss.
- Zoom from year to day, rotate, dock the dashboard, page a day, scroll vertically and pinch back to week.

For a separate invitation check, use `-only-testing:MobileUITests/CalendarFlowTests/testInvitationReviewAndExport` with the same command. Confirm that the custom message appears, sending is unavailable and the two Files sheets propose `invite.ics` and `invitation.eml`. Files can hide the extensions. Dismiss both without saving.

For a freeform window check on iPadOS 26, open the dashboard in landscape. Drag the bottom corner to narrow the window below 820 pt and expand it again. Check for one dashboard at a time, intact keyboard focus and drafts, a readable status area, and a calendar that retains the same day and hour. Exercise both directions while the note editor is open.

## 2026-12-15 simulator results

Xcode 26.6 with simulator runtime 26.5 (23F77) offers 34 iPad device types across nine full-screen portrait sizes. One simulator was run directly at each size. The last column lists the other profiles with the same logical dimensions. They share geometry coverage only. Hardware performance and device-specific input behavior require separate checks.

| Points | Simulator tested directly | Checks passed | Other profiles represented by this size |
| --- | --- | --- | --- |
| 1032 × 1376 | Pro 13-inch M5, 12 GB | Original four tests | Pro 13-inch M5 16 GB and both M4 configurations |
| 834 × 1210 | Pro 11-inch M5, 12 GB | Original four tests, keyboard shortcuts, freeform note resize, dashboard to editor and invitation pickers | Pro 11-inch M5 16 GB and both M4 configurations |
| 834 × 1194 | Pro 11-inch 4th generation, 8 GB | Dashboard | Pro 11-inch 4th generation 16 GB and generations 1–3 |
| 1024 × 1366 | Air 13-inch M4 | Dashboard | Air 13-inch M2 and M3, Pro 12.9-inch generations 3–5 and both 6th generation configurations |
| 834 × 1112 | Air 10.5-inch 3rd generation | Dashboard | None |
| 820 × 1180 | iPad A16 | Dashboard | iPad 10th generation, Air 4th and 5th generations, Air 11-inch M2, M3 and M4 |
| 810 × 1080 | iPad 10.2-inch 9th generation | Note draft through dock and sheet, save and reopen | iPad 8th generation |
| 744 × 1133 | mini 8.3-inch A17 Pro | All six tablet checks across two runs, plus dashboard note save and freeform resize | mini 6th generation |
| 768 × 1024 | mini 7.9-inch 5th generation | Original four tests | None |

To refresh the catalog after upgrading Xcode, match the selected runtime's `supportedDeviceTypes` from `xcrun simctl list runtimes -j` to `xcrun simctl list devicetypes -j` by identifier. Read each iPad type's `Contents/Resources/profile.plist` under its `bundlePath`. Divide `mainScreenWidth` and `mainScreenHeight` by `mainScreenScale` to get logical points.

### Findings and revisions

- `62043a6` added coverage for month shapes from 2024 through 2031, insets and scroll bounds. All 331 package tests passed at `947afa3`. A temporary harness caught wrapped tabs on the 11-inch Pro and verified the adjusted header. Dragging the A17 Pro mini from 1133 × 744 to 375 × 621 moved the dashboard into a sheet.
- The integrated editor at `eea9134` passed on the 11-inch Pro. On the 10.2-inch iPad, a note draft disappeared when rotation replaced its presenting dashboard. `114d8aa` fixed this, added the four UI tests and passed the failing case in both directions. The 13-inch Pro and 7.9-inch mini passed all four tests with that fix.
- `5386663` preserved per-quarter and month anchors as all 31 days fit and then became scrollable again. All 372 package tests passed. The native mobile test target built successfully. The 11-inch Pro passed the complete suite again on this build. The 4th generation Pro, both Air profiles and the A16 iPad passed the dashboard check on this build.
- Two additional temporary probes passed on the 11-inch Pro M5 at `5386663`. Simulated ⌘J toggled the dashboard and ⌘N opened an editable entry. With an unsaved note open, a live corner drag reduced the window from 1210 × 834 to 375 × 593. Saving returned to the selected Note tab in the sheet. Reopening showed the original text.
- On the 10.2-inch iPad, XCTest waited for animation notifications in 60-second intervals after rotation and eventually passed. An initial editor run on the A17 Pro mini was stopped after the same wait. A live screenshot showed the cancel alert already open. Verify input latency on a physical device.

### Follow-up on 26.5

A clean A17 Pro mini at `c767546` passed all five tablet tests and the shared dashboard note check in one run. The previously interrupted event and note rotations completed without XCTest animation warnings. The event test typed directly into the focused field and verified the exact title after both rotations. The shortcut test verified Keep editing, Discard changes, reopening the empty note and using ⌘N and ⌘J after dismissal.

The first note test checked only the appended words. A screenshot showed they could appear at the beginning when the tap landed below the first line. The strengthened test in `57b86f2` places the insertion point at the end of the line. The mini passed both the exact text checks across rotation and the second save and reopen. Starting a new event from the toolbar below the dashboard sheet and cancelling it also restored the original Note tab and date.

The 11-inch M5 Pro passed the updated dashboard toolbar and shortcut tests. Its portrait dashboard returned to the same tab after opening and cancelling a new event. A separate extended note check displayed the exact edited text on the dashboard but was stopped during another XCTest animation wait after the second save.

At `ffb004f`, the 11-inch Pro passed the shared invitation review and export test. The iPhone gesture had left the two-column Files picker open, so the second capture could show the same calendar file. The iPad test now verifies each filename and uses the picker’s own close control. Both pickers opened from a tag folder without a Save button. The filenames were `invite` and `invitation` with extensions hidden. Review became interactive after each dismissal. Both pickers were dismissed without saving. No invitations were sent.

Use the [validation matrix](validation.md) for physical keyboard and pointer behavior, sustained presentation rates on hardware and signed CloudKit sync. These simulator checks cover layout, gestures, local editing and the invitation review and export interface.
