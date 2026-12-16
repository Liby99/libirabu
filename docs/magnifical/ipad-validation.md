# iPad workspace validation

The calendar uses its own pane width after system insets and the dashboard. With a 44 pt gutter, widths below 524 pt show three days, 524–715 pt show five and 716 pt or wider show seven. A complete week includes neighboring dates where necessary. Three- and five-day views stop at the first and last day of the focused month. At 1024 and 1032 pt, an undocked year or month fits all 31 columns. Opening the dashboard should restore the previously focused dates.

At least 820 pt of available width and a regular vertical size class allow a 380–420 pt trailing dashboard, leaving at least 440 pt for the calendar. Smaller windows use the system sheet. Preserve the selected tab and scope in both directions. A long title moves the tabs onto a separate row. At accessibility text sizes, the sheet opens at full height with a Close dashboard button to leave space below the wrapped heading. Editing a note keeps its presenting window or sheet alive until the editor closes.

## iPad Pro screenshots

These native captures show the same synthetic calendar on the two M5 Pro simulators running iPadOS 27.3. Open an image for a closer view. The dashboard stays docked on the right in both orientations. In a 375 pt window it opens as a sheet.

| 11-inch Pro | 13-inch Pro |
| --- | --- |
| [![11-inch landscape with docked to-do list](ipad-validation/11-landscape.png)](ipad-validation/11-landscape.png) | [![13-inch landscape with docked to-do list](ipad-validation/13-landscape.png)](ipad-validation/13-landscape.png) |
| [![11-inch portrait with notes beside the calendar](ipad-validation/11-portrait.png)](ipad-validation/11-portrait.png) | [![13-inch portrait with notes beside the calendar](ipad-validation/13-portrait.png)](ipad-validation/13-portrait.png) |
| [![Saved note in the 11-inch narrow dashboard](ipad-validation/11-window.png)](ipad-validation/11-window.png) | [![13-inch narrow note editor showing separate To-do and Attach rows](ipad-validation/13-window.png)](ipad-validation/13-window.png) |

At maximum text size, create the note **Arrive by 10**, resize the editor and save. The lower right shows the draft and the lower left shows the saved note. Run both steps on each device. Confirm the day and reopen the note after expanding the window.

## How to reproduce

Use a fresh, full-screen iPad simulator. Set `UDID` to its identifier and run these commands from the private checkout. The UI tests set `CC_DEMO=bench-idle` and use the synthetic `empty` and `display` fixtures. No accounts or signed devices are needed. Keep the screenshots in local result bundles.

```sh
CC_DEMO_DATADIR="$(mktemp -d)" swift test --package-path native/MagnifiCalKit --jobs 2
xcodebuild -jobs 2 -project native/MagnifiCalApp/MagnifiCalApp.xcodeproj \
  -scheme MagnifiCalPhoneDebug -destination "platform=iOS Simulator,id=$UDID" \
  -derivedDataPath /tmp/magnifical-ipad -parallel-testing-enabled NO \
  -only-testing:MobileUITests/TabletLayoutTests CODE_SIGNING_ALLOWED=NO test
```

The dashboard test goes from portrait to landscape left, back to portrait and then to landscape right. It checks that the dashboard and calendar occupy separate bounds, the tabs remain tappable, the selected tab and scope survive, and the calendar regains its full width. Every docked toolbar action must stay in the calendar pane with at least a 44 × 44 pt target. The expanded suite adds eight checks.

- Type into the focused new-entry title and verify its exact text after each rotation before discarding it.
- Rotate a note draft, save and reopen it, edit again and rotate in the other direction.
- With the dashboard open in portrait, use the calendar toolbar to start and cancel a new event. Verify that the same dashboard tab and scope return.
- Open the dashboard with ⌘J. Keep editing a note, then discard and reopen it. Confirm that ⌘N opens a new event and ⌘J closes the dashboard after the editors dismiss.
- Zoom from year to day, rotate, dock the dashboard, page a day, scroll vertically and pinch back to week. On the 11-inch Pro one contact lands inside the year button, so the recognizer needs to see both the toolbar and the adjacent calendar.
- At the default, XXXL and largest accessibility text sizes, measure the heading, calendar controls, tabs and note action. Check that text grows, buttons stay inside their panes and the tabs never overlap the heading.
- At the largest text size, retain the selected day across rotation and cancelling a search. Type into a note, check that Save and Cancel clear the keyboard, save and reopen the exact draft.
- On the 11-inch (834 × 1210 pt) and 13-inch (1032 × 1376 pt) M4 or M5 Pro, start a note at the largest text size. Drag the window corner to 375 pt, check that To-do and Attach occupy separate rows, then save. Check the active date, close the sheet and verify the five toolbar targets. Restore full screen, check the day in the dock and reopen the note to compare the text. Return to portrait. Other screen sizes skip this specific corner gesture.

For a separate invitation check, use `-only-testing:MobileUITests/CalendarFlowTests/testInvitationReviewAndExport` with the same command. Check that the [review](integration.md#apple-mail-draft-validation) shows **Pier 2**, **Jamie Bell** as organizer and **Alex Chen** as the guest. The private reminder and direct Send action should be absent. The two Files sheets should propose `invite.ics` and `invitation.eml`. Files can hide the extensions. Dismiss both without saving.

The text-size tests set the app launch argument `-UIPreferredContentSizeCategoryName` for each launch. No simulator preferences need to change.

For a freeform window check on iPadOS 26, open the dashboard in landscape. Drag the bottom corner to narrow the window below 820 pt and expand it again. Check for one dashboard at a time, intact keyboard focus and drafts, a readable status area, and a calendar that retains the same day and hour. Exercise both directions while the note editor is open.

## 2026-12-15 simulator results

Xcode 26.6 with simulator runtime 26.5 (23F77) offers 34 iPad device types across nine full-screen portrait sizes. One simulator was run directly at each size. The last column lists the other profiles with the same logical dimensions. They share geometry coverage only. Hardware performance and device-specific input behavior require separate checks.

| Points | Simulator tested directly | Checks passed | Other profiles represented by this size |
| --- | --- | --- | --- |
| 1032 × 1376 | Pro 13-inch M5, 12 GB | Original four tests | Pro 13-inch M5 16 GB and both M4 configurations |
| 834 × 1210 | Pro 11-inch M5, 12 GB | Original four tests, keyboard shortcuts, freeform note resize, dashboard to editor, invitation pickers and Dynamic Type | Pro 11-inch M5 16 GB and both M4 configurations |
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

### Dynamic Type and resizable windows

On the 11-inch M5 Pro, a portrait measurement before the change (`461534f`) found a 79.5 × 16 pt year menu and a 143.5 × 23 pt December 2026 heading at every text size. An instrumented run of the revised layout measured the following accessibility frames. The largest heading wraps across two lines.

| System text size | Year menu in pt | Month heading in pt |
| --- | --- | --- |
| Default | 79.5 × 44 | 143.5 × 23 |
| XXXL | 98.5 × 44 | 185.5 × 30 |
| Accessibility XXXL | 108 × 45 | 260 × 128 |

At maximum text size, a live window drag from 1210 × 834 to 375 × 764.5 and then 375 × 623 preserved the selected day and unsaved note. The To-do and Attach labels originally broke mid-word. They now occupy separate 221.5 × 63.5 and 224.5 × 65.5 pt rows. Saving returned to the same date and Note tab. Reopening showed the exact draft. Closing the dashboard exposed five 44 × 44 pt toolbar targets. Widening to 862 × 679 restored the dock with the same date.

A larger year button initially intercepted one finger of a pinch that began over the toolbar. The same pinch failed with the new button and passed on the baseline. Moving pinch recognition to the shared calendar pane lets a gesture begin on the toolbar and continue on the grid. Single taps stay with their own controls.

The app in `30c67ac` passed the three new text-size tests on the 11-inch Pro. The default portrait dashboard matched all 3,929,808 pixels in the original screenshot below the top 32 pt occupied by the status area. The day stayed selected through landscape rotation and cancelling a search. Save and Cancel remained visible above the software keyboard. A note saved at the largest text size reopened with its exact contents. All 463 Swift package tests passed in an isolated store.

The original window test restored the full frame just before rotating, but iPadOS sometimes reopened the 375 pt window on the next landscape launch. Closing the sheet, maximizing and verifying the dock before rotation fixed the test isolation issue. The revised window test and the following landscape day, paging and pinch test passed in a single run. The remaining iPad sizes retain their earlier coverage in the table above.

Use the [validation matrix](validation.md) for physical keyboard and pointer behavior, sustained presentation rates on hardware and signed CloudKit sync. These simulator checks cover layout, gestures, local editing and the invitation review and export interface.

## Fold-aware layout regression on 15 December 2026

With Xcode 27.3 and iOS 26.5, the 13-inch M5 Pro passed five selected flows including entry and note drafts, two-way rotation, pinch and day paging, and ⌘J after discarding an edit. A fresh 11-inch M5 Pro passed all nine TabletLayoutTests at 6b8627a, including the narrow window and larger text cases. These were headless XCTest runs with fictional data.

The older 11-inch test device sometimes restored the narrow landscape window after maximizing in portrait. The rotation check now restores and verifies the expected full screen while retaining the separate narrow window tests. One shortcut check failed there on both the new and earlier code. Tapping Today alone did not help. After a simulator shutdown and restart, the same ⌘J test passed on that original device as well. Physical keyboard and prolonged window-switching checks are still needed.

After the native Duo changes at `f80f422`, the 13-inch M5 Pro passed six checks on 26.5 in one run. These covered New Year paging, an accessible day after search and note editing, event and note drafts through rotation, the dashboard and pinch zoom with day paging. The 11-inch M5 Pro then passed all nine tablet tests on 26.5 in one run. That included narrow-window reflow, text scaling, keyboard shortcuts after discarding, portrait dashboard restoration and both draft types.

## Both Pro sizes in resizable windows · 15 December 2026

On iPadOS 27.3 the public build at `b794bde` passed four selected checks per M5 Pro. The 11-inch run covered text scaling, shortcuts after discarding, portrait dashboard restoration and two-way rotation. The 13-inch run covered entry and note drafts, dashboard rotation, day paging and pinch zoom. Its extra narrow-window check initially skipped because the test expected the 11-inch screen.

The expanded test takes the full screen size from the simulator and restores a previously narrowed window before starting. On iPadOS 27 the former title-bar double tap left the window narrow. The test opens the system window controls and uses Zoom. The iPadOS 26 branch keeps the double tap. Calendar layout code and system settings stayed unchanged.

| M5 Pro | Narrow window in points | iPadOS 26.5 | iPadOS 27.3 |
| --- | --- | --- | --- |
| 11-inch | 375 × 764.5 | Passed | Passed |
| 13-inch | 375 × 945.5 | Passed | Passed |

The final four runs passed without skips. The tests checked the separate button rows, tap targets, active day and exact text after saving, expanding and reopening the note. The 13-inch simulator also recovered from a previous launch at 375 pt. These are synthetic simulator checks. Repeat with a physical keyboard and the owner's usual window arrangements on hardware.
