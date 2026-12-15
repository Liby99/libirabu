# Installing MagnifiCal on iPhone and iPad

Both use the same CalendarPhone target. The mobile app currently requires iOS or iPadOS 26 or later. Use Xcode 27.1 or newer for Duo. Check the actual version and build number in the installed app. A commit or an open-source export does not deliver a new beta.

## Use a published beta on your own calendars

1. Install [TestFlight](https://apps.apple.com/app/testflight/id899247664) on each device. Accept the MagnifiCal invitation with the Apple Account you use for TestFlight.
2. Select MagnifiCal in TestFlight, then Install or Update. Enable automatic updates if desired. If there is no available build, check tester group access, processing and expiry in [App Store Connect](https://developer.apple.com/help/app-store-connect/test-a-beta-version/add-testers-to-builds/).
3. Use the same iCloud account on Mac, iPhone and iPad. Check Calendars and sync on the mobile app. When the build includes Compare devices, compare the same calendar on all three after uploads and downloads have finished. A new display-copy record type also needs the production schema before a distributed build can sync it.

## Try the checked-out code with development data

1. Open `native/MagnifiCalApp/MagnifiCalApp.xcodeproj` in Xcode. Choose **MagnifiCalPhoneDebug**. In Signing & Capabilities for CalendarPhone, use the team with access to this app ID and its CloudKit container.
2. Connect and trust the iPhone. Use [Device Hub](https://developer.apple.com/documentation/xcode/managing-your-simulated-and-physical-devices-in-device-hub/) to pair it. If prompted, enable [Developer Mode](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device/) in Settings → Privacy & Security and confirm after the device restarts.
3. Choose the device in Xcode and press ⌘R. Repeat for the iPad. Both configurations use the same app identifier, so a development install can replace your TestFlight app. Let pending changes finish syncing first. Do not delete the app to switch builds if it contains unsynced work.
4. A Debug build uses the development database. Use synthetic calendars and a development Mac build to test it. An empty calendar on the first run is expected if only the distributed Mac build has data. For a disposable offline preview, set `CC_DEMO=bench-idle` and `CC_BENCH_PAYLOAD=display` in the Run action. Remove these overrides to test development sync.

Earlier iOS Debug builds requested production CloudKit. The editable Debug build starts in a separate development directory and leaves the old cache intact. It does not migrate previous copies, pending edits, sync state, calendar selection or account connections into development. Keep the old installation data if any changes were local only.

## Try iPhone Duo in Xcode

Open **MagnifiCalPhoneDebug** and choose **MagnifiCal QA iPhone Duo** from the simulator destinations on this Mac. The iOS 27.3 runtime is installed. For an isolated interactive run, set the scheme’s Run environment to **CC_DEMO=bench-idle** and **CC_BENCH_PAYLOAD=empty** for that run only. Press ⌘R. Follow the [five-layout walkthrough](duo-validation/README.md). Disable both variables before testing signed sync.

## Try the Apple Watch companion

The iPhone build embeds **MagnifiCalWatch**, a read-only companion for watchOS 26 or later. In Xcode, select that scheme and the paired Apple Watch destination. Use the same development team for the phone and watch targets, with the companion app ID registered for signing. Install the matching development iPhone app first. Open it on the test calendar, then open the Watch app. If the watch has no copy yet, leave both apps open and the phone nearby for the first transfer.

The Watch starts on Day. Turn the Digital Crown toward Year, pause at Week or Month, then turn back. Swipe to browse dates or pan hours. A saved or incomplete copy keeps its warning. There is no calendar login on the watch. See [native screens and checks](watch/validation/README.md).

## Send a new beta

Use the [distribution guide](../../native/MagnifiCalApp/DISTRIBUTE.md) for the separate upload, testing group and release steps. Archive **MagnifiCalPhoneRelease** for distribution. Check the signed CloudKit and push entitlements and the production schema first. Never use the benchmark or a Debug scheme for this upload.
