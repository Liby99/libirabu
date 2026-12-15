# MagnifiCal on iPhone Duo

**15 December 2026 · Xcode 27.3 · iOS 27.3 (24C64)**

These are native simulator captures from MagnifiCalPhoneDebug. The calendar contains one fictional appointment, **Harbor fold**, and a separate test note. The demo clock in the calendar is fixed at 4 p.m. The status area shows the simulator's local clock. The [earlier interactive study](../duo.html) shows the design before implementation.

## Try the five layouts

Start with the cover closed. Choose **More → Go to current → Day**. The date in the upper left should read **2026 › December › Week 3 › Tuesday, 15** for this date when there is room. Tap a date component to zoom out. A tighter window drops the weekday first. On the cover, create a timed appointment from 9 to 10 a.m. and save it.

| Cover | Open flat in landscape |
| --- | --- |
| ![The cover keeps a complete date trail and four controls beside the system area](cover.png) | ![Wide day with the 9 a.m. appointment and no middle seam](wide.png) |

Use **More → Find or go to date**, find the appointment and open its details. Fold into a book without closing the details. The appointment stays visible and the controls remain accessible.

| Open landscape with details | Partly folded landscape |
| --- | --- |
| ![The appointment occupies the left side of a wide continuous calendar with a docked inspector](wide-details.png) | ![The hinge separates the appointment on the left from the inspector on the right](book.png) |

Flatten the phone and rotate to a tall inner display. The same inspector moves below the schedule. Fold into tabletop mode. The selected event should still be legible above the fold.

| Open portrait with details | Partly folded portrait |
| --- | --- |
| ![The selected 9 a.m. block remains fully visible above the details](tall.png) | ![The schedule and toolbar clear the horizontal fold above event details](tabletop.png) |

## Keep an unfinished edit

Tap **Edit** on the lower page. The editor opens below the fold. The system raises the text field when the software keyboard needs that space. Append “ draft”, then open and rotate into book mode. Close the phone, save on the cover and find **Harbor fold draft** again.

| Tabletop before typing | Book while typing | Back on the cover |
| --- | --- | --- |
| ![The editor opens on the lower page](tabletop-form.png) | ![The unsaved title is on the right with the split keyboard visible](book-draft.png) | ![The same unsaved text and Save button on the cover](cover-draft.png) |

Repeat with a daily note. In book mode, open the dashboard's **NOTE** tab and begin typing. Switch to tabletop, tall, cover and wide. Save after folding back to the book and reopen the note. The date and text should match.

![The note editor opens opposite the calendar](book-note.png)

## Repeat the automated checks

The simulator on this Mac is named **MagnifiCal QA iPhone Duo**. From the private repository root use the following command on an idle QA simulator. The two tests move the actual simulator hinge, check the resulting application window and inspect the saved data through the UI. Both use isolated demo stores. The tests skip on devices without a simulator hinge.

    xcodebuild -jobs 2 -project native/MagnifiCalApp/MagnifiCalApp.xcodeproj \
      -scheme MagnifiCalPhoneDebug \
      -destination 'platform=iOS Simulator,name=MagnifiCal QA iPhone Duo,OS=27.3' \
      -derivedDataPath /tmp/magnifical-duo-tests \
      -parallel-testing-enabled NO \
      -only-testing:MobileUITests/CalendarFlowTests/testDuoFivePosesKeepSelectionAndDraft \
      -only-testing:MobileUITests/CalendarFlowTests/testDuoDatePathAndNoteSurviveChangingDisplays test

In XCTest the same physical orientation can give a tall cover and a wide inner display. The application frame can remain portrait even when the visible window has rotated. Check the actual window, controls and inspector bounds after each change. The app responds to safe areas, occlusions and active division regions. Only the tests set hinge angles.

## Results on this Mac

Both hinge tests passed together after the layout changes, then passed again at `f80f422` alongside `testPagingBackAndForthAcrossNewYear`. That third test uses a synthetic all-day event from December 31, 2026 to January 2, 2027. It follows the same boundary forward and backward in Day, Week, Month and Year. The cover and inner display use different physical orientations for a landscape window.

After a fresh simulator boot the [public app at b794bde](https://github.com/Liby99/magnifical/commit/b794bde3d05225bb53a7ee0926001092ca0cbda4) passed both hinge flows again in 110.66 seconds total. The QA simulator was shut down afterward.

**Simulator startup warning.** On this Mac, `simctl bootstatus` reported `Data Migration Failed` on the original iOS 27.3 Duo and on a freshly created control Duo before MagnifiCal was installed. The control's system log attributed the failure to the migration progress window. The three plugin counters for crashes, watchdog timeouts and false returns were zero. The warning is still reproducible. Verify that the simulator launches the app and that the two tests actually run. A migration warning alone provides no evidence about calendar sync. The original QA simulator was preserved.

## Still to verify on hardware

Check comfort near the camera and hinge, one-handed reach, VoiceOver focus, text selection, large text and dark mode. Interrupt a pinch or drag by folding. Repeat with a disposable signed development calendar while a second device edits it. Use a Release build for [frame pacing](../performance.md). Simulator screenshots demonstrate placement and continuity. They cannot establish physical display latency or iCloud delivery.
