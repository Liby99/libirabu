# iPad workspace validation

The calendar uses its own pane width after system insets and the dashboard. With a 44 pt gutter, widths below 524 pt show three days, 524–715 pt show five and 716 pt or wider show seven. A complete week includes neighboring dates where necessary. Three- and five-day views stop at the first and last day of the focused month. At 1024 and 1032 pt, an undocked year or month fits all 31 columns. Opening the dashboard should restore the previously focused dates.

At least 820 pt of available width and a regular vertical size class allow a 380–420 pt trailing dashboard, leaving at least 440 pt for the calendar. Smaller windows use the system sheet. Preserve the selected tab and scope in both directions. A long title moves the tabs onto a separate row. Editing a note keeps its presenting window or sheet alive until the editor closes.

## How to reproduce

Use a fresh, full-screen iPad simulator. Set `UDID` to its identifier and run these commands from the private checkout. The UI tests set `CC_DEMO=bench-idle` and use the synthetic `empty` and `display` fixtures. No accounts or signed devices are needed. Keep the screenshots in local result bundles.

```sh
CC_DEMO_DATADIR="$(mktemp -d)" swift test --package-path native/MagnifiCalKit --jobs 3
xcodebuild -jobs 4 -project native/MagnifiCalApp/MagnifiCalApp.xcodeproj \
  -scheme MagnifiCalPhoneDebug -destination "platform=iOS Simulator,id=$UDID" \
  -derivedDataPath /tmp/magnifical-ipad -parallel-testing-enabled NO \
  -only-testing:MobileUITests/TabletLayoutTests CODE_SIGNING_ALLOWED=NO test
```

The dashboard test goes from portrait to landscape left, back to portrait and then to landscape right. It checks that the dashboard and calendar occupy separate bounds, the tabs remain tappable, the selected tab and scope survive, and the calendar regains its full width. The complete suite adds three checks.

- Type into a new entry and rotate twice before discarding it.
- Rotate a note draft, save and reopen it, edit again and rotate in the other direction.
- Zoom from year to day, rotate, dock the dashboard, page a day, scroll vertically and pinch back to week.

For a freeform window check on iPadOS 26, open the dashboard in landscape. Drag the bottom corner to narrow the window below 820 pt and expand it again. Check for one dashboard at a time, intact keyboard focus and drafts, a readable status area, and a calendar that retains the same day and hour. Exercise both directions while the note editor is open.

## 2026-12-15 simulator results

Test host with Xcode 26.6 and iOS 26.5 simulator runtime 23F77. Dimensions are full-screen portrait points. Each result describes the checks that passed for that profile.

| Simulator | Size in pt | Checks passed |
| --- | --- | --- |
| iPad Pro 13-inch M5 | 1032 × 1376 | Complete suite |
| iPad Pro 11-inch M5 | 834 × 1210 | Complete suite |
| iPad Pro 11-inch 4th generation | 834 × 1194 | Dashboard |
| iPad Air 13-inch M4 | 1024 × 1366 | Dashboard |
| iPad Air 10.5-inch 3rd generation | 834 × 1112 | Dashboard |
| iPad A16 | 820 × 1180 | Dashboard |
| iPad 10.2-inch 9th generation | 810 × 1080 | Note draft through dock and sheet, save and reopen |
| iPad mini 8.3-inch A17 Pro | 744 × 1133 | Dashboard and freeform resize in the initial harness |
| iPad mini 7.9-inch 5th generation | 768 × 1024 | Complete suite |

### Findings and revisions

- `62043a6` added coverage for month shapes from 2024 through 2031, insets and scroll bounds. All 331 package tests passed at `947afa3`. A temporary harness caught wrapped tabs on the 11-inch Pro and verified the adjusted header. Dragging the A17 Pro mini from 1133 × 744 to 375 × 621 moved the dashboard into a sheet.
- The integrated editor at `eea9134` passed on the 11-inch Pro. On the 10.2-inch iPad, a note draft disappeared when rotation replaced its presenting dashboard. `114d8aa` fixed this, added the four UI tests and passed the failing case in both directions. The 13-inch Pro and 7.9-inch mini passed all four tests with that fix.
- `5386663` preserved per-quarter and month anchors as all 31 days fit and then became scrollable again. All 372 package tests passed. The native mobile test target built successfully. Subsequent profile checks used this build.
- On the 10.2-inch iPad, XCTest waited for animation notifications in 60-second intervals after rotation and eventually passed. An additional editor run on the A17 Pro mini was stopped after the same wait. A live screenshot showed the cancel alert already open. Repeat this extended check and verify input latency on a physical device.

Use the [validation matrix](validation.md) for physical keyboard and pointer behavior, sustained presentation rates on hardware and signed CloudKit sync. The simulator checks here establish only layout, gestures and local editing behavior.
