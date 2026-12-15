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
| iPhone SE, third generation, 375 × 667 | 26.5 | All five original flows passed together. A sixth test passed separately, including a landscape draft with the keyboard up, saving in portrait and reopening the detail in the other landscape orientation. |
| iPhone 17 Pro, 402 × 874 | 26.5 | All six tests passed in one run, including editable drafts across both landscape orientations, both invitation export pickers, notes and disabled accounts. |

For the rotation check, the four toolbar actions must remain on screen, hittable and at least 44 points in each dimension. The newly presented editor already focuses its title. Tapping it a second time as the keyboard appears can activate a QuickType suggestion, so the test types straight into the focused field and checks the exact title across the rotation.

The invitation check opens each Files sheet and dismisses it without saving. Independently, six synthetic message files were decoded with Python’s email parser and icalendar library. Both timed and all-day requests, updates and cancellations retained their Unicode subject, guest list, times, sequence and matching MIME and calendar bodies.

Live account behavior, real mail clients and device presentation timing are separate checks. The five [Duo layouts](duo.md) remain a design study.
