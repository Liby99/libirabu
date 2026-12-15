# iPhone validation

Use an isolated simulator and synthetic calendars. From the private checkout, select a compatible iOS destination with the installed runtime.

    xcodebuild -project native/MagnifiCalApp/MagnifiCalApp.xcodeproj \
      -scheme MagnifiCalPhoneDebug \
      -destination "platform=iOS Simulator,id=$UDID" \
      -derivedDataPath /tmp/magnifical-phone-tests \
      -parallel-testing-enabled NO \
      -only-testing:MobileUITests/CalendarFlowTests test

The simulator-only target launches an empty demo calendar. It cannot send invitations, sign in to calendar providers or sync with iCloud. The test runner keeps screenshots as attachments in its result bundle. Use the full screen capture for rotation checks, since the application screenshot can retain the initial aspect ratio.

## Evidence from 15 December 2026

| Simulator | Runtime | Checks |
| --- | --- | --- |
| iPhone SE, third generation, 375 × 667 | 26.5 | Seven tests passed together at 2603344, including both landscape orientations, invitation export, time zone selection, preview, save and reopen. |
| iPhone 17 Pro, 402 × 874 | 26.5 | All six tests passed in one run, including editable drafts across both landscape orientations, both invitation export pickers, notes and disabled accounts. Time zone selection, visible preview and event reopening passed separately. |

For the rotation check, the four toolbar actions must remain on screen, hittable and at least 44 points in each dimension. The newly presented editor already focuses its title. Tapping it a second time as the keyboard appears can activate a QuickType suggestion, so the test types straight into the focused field and checks the exact title across the rotation.

The city picker test sets the calendar to New York and enters a 9 a.m. meeting in Tokyo. The simulator showed 7 p.m. on the previous date in December. An initial search left the navigation bar hidden. The next run restored navigation but the title keyboard covered the converted time. The final test requires the keyboard to be gone and the conversion visible on screen, then checks the Tokyo source time after saving and reopening.

The invitation check opens each Files sheet and dismisses it without saving. Independently, eight paired calendar and mail exports and twelve synthetic replies were decoded with Python’s email parser and icalendar library. Both timed and all-day requests, updates and cancellations retained their Unicode subject, guest list, times, sequence and matching MIME and calendar bodies.

Live account behavior, real mail clients and device presentation timing are separate checks. The [Duo validation gallery](duo-validation/README.md) covers all five native layouts.

The 11-inch iPad Pro simulator passed the time-zone flow and Compare devices with a saved event and undo. Inspect only the comparison form in the accessibility tree. The iPad calendar stays visible on either side of the form. Share codes manually if the underlying calendar contains private details.

## Notes and recurring events

The third-generation SE test used two identically named tasks after a heading and a blank line. It checked the second task, reopened the raw note to verify the completion time, then unchecked it. In a separate flow, a weekly event received a series note and a different occurrence note. Completing the occurrence task left the series task unchanged after dismissing and reopening the event.

On this 375-point phone the system sheet scaled a proposed 44-point button to 42.12 points. Both flows passed with a 48-point minimum and assertions on the actual tappable bounds. The release build uses the same control sizes. The tests exercise a demo store. Cross-device delivery still requires separate verification.

## Regression before the first Duo run

Xcode 27.3 with an iPhone 17 Pro running iOS 26.5 passed all 11 ordinary-phone tests in the fold layout worktree. These cover time zones, comparison and undo, event editing, note editing, unsaved changes, offline provider copies after relaunch, both invitation exports, rotation, account gating, recurring notes and individual task toggles. XCTest spent extended intervals waiting for the keyboard to settle in the discard test. Use real device traces to judge input latency. This run did not involve iCloud, external accounts or the Duo hinge.

## New Year paging and folding

At `f80f422` the iPhone Duo (27.3) passed both [folding tests](duo-validation/README.md) and `testPagingBackAndForthAcrossNewYear` together. The latter opens the synthetic **Winter crossing** appointment on Thursday, 31 December 2026, pages to Friday, 1 January 2027 and back, then checks week, month and year navigation. The test caught January paging back to November, skipping December. The month scroller now resets on a year change. A display resize also cancels an unfinished pull.

On iOS 26.5 the third-generation SE passed the same New Year test plus rotation with a partially written event. These checks used isolated demo calendars. The iPhone 17 Pro on 26.5 passed both checks, create → find → edit → delete → undo, and relaunch with Google and Microsoft display copies while signed out.

## Public source on iOS 27.3

The iPhone 17 Pro ran the [public build at b794bde](https://github.com/Liby99/magnifical/commit/b794bde3d05225bb53a7ee0926001092ca0cbda4). The Mac encoded two synthetic provider records with randomized revisions. A file transfer replaced the network leg. After the phone reopened its local copy with no provider credentials, both records and revisions matched exactly and neither was pending upload. This checks the [display transfer](integration.md#reproduce-the-mac-to-mobile-display-check) separately from iCloud.

Creation through undo and New Year paging passed on the first boot. During the following rotation check, XCTest waited three times for 60 seconds for an animation completion notice. Two one-second samples showed the main thread parked in the run loop. Two captures 30 seconds apart before the tap were byte-identical. The editor appeared when the test runner sent the tap. We interrupted the delayed run, shut down just that simulator, then repeated the same three tests on the same build. They all passed with animations enabled and no lost notifications. Rotation took 40.22 seconds from setup through teardown. There is no confirmed cause. Keep actual refresh and hitch timing separate from XCTest waits.
