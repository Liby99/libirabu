# Trying MagnifiCal

**Start on your Mac.** The calendar canvas and gestures should feel familiar. The clearest new features are in Settings, the event drawer and the mobile editor. A worktree is a separate checkout. When a change reaches `main`, the usual project includes it on the next build. A running copy keeps its old code.

On this Mac, run this in Terminal from any directory to open the prepared build from `main`.

```sh
~/Local/Projects/libirabu/native/scripts/preview-mac.sh --open
```

You can keep the regular MagnifiCal app open. Use **MagnifiCal Preview → Settings → Account** to check the revision. If you prefer Finder, press **⇧⌘G**, paste the following folder path and double-click **MagnifiCal Preview**. This path belongs to the main checkout on this Mac. The Terminal command above also works if the cache has been cleared.

```text
~/Library/Caches/MagnifiCal-Preview/1ec64890cca3/Build/Products/Debug/
```

## Which build do I want?

| Goal | Launch | What to expect |
| --- | --- | --- |
| Try the Mac UI with fictional events | Run `native/scripts/preview-mac.sh --open` from the private repository root. It opens **MagnifiCal Preview** and builds it if missing. Quit the preview with ⌘Q and omit `--open` to rebuild after source changes. | The preview has its own preferences and a new sample calendar on each launch, even from Finder. Cloud sync and background imports are off. The clock marker stays at 4 pm. Calendar changes stay in the temporary folder. |
| Test development sync | Open [MagnifiCalApp.xcodeproj](../../native/MagnifiCalApp/MagnifiCalApp.xcodeproj) from `libirabu` in Xcode. Select **MagnifiCalDebug → My Mac**, then ⌘R. Use [MagnifiCalPhoneDebug](install.md) for your iPhone and iPad. | Use the same test iCloud account and the same calendar on each signed device. An empty development calendar can be normal on first launch. Remove any demo environment variables. |
| Use existing production calendars | Open the installed Mac app or a distributed TestFlight build. | These receive updates separately. Check that everything has synced before replacing an installed app with a Debug build. Keep the old app data if you have unsynced changes. |

On Mac, press **⌘, → Account** and check the small label in iCloud. On iPhone or iPad, open **More → Calendars and sync → iCloud**. Updated Debug builds show **Debug** or **Offline preview**, **main** or **Topic**, and the Git revision. **edits** means source files differed from that commit at build time. A source archive without Git shows **Local build**. Older builds and distributed versions have no such label. The version number alone can be identical across several builds.

## Five minutes on Mac

1. Open **Settings → Account → Compare devices**. Check the active calendar name and the comparison code. **Manage calendar accounts** should offer Google and Microsoft. Connections are disabled in the offline preview.
2. Double-click a saved local timed event. In the 2026 preview, try **Studio** at noon Eastern on December 15. In the drawer, click the **Invite guests** envelope. Use `owner@example.invalid` and `guest@example.invalid`, add a sentence and click **Review**. Check the time, your message, **Export .ics** and **Export .eml**. Sending is disabled in the preview.
3. Add two checklist lines to a test note. Toggle the second item on the dashboard and undo with ⌘Z. Only that line should change.
4. Pinch from year through month and week to day and back. Track one event. Its position should stay coherent through zoom and the calendar should stay responsive. Use a Release build on real hardware for [frame measurements](performance.md).

## Ten minutes with the signed development builds

1. On Mac create a disposable calendar and a timed event called **Harbor 9**. Add a note. Let uploads finish. Open the same calendar on iPhone and iPad without creating it again. Check the event time and note. Relaunch once.
2. On iPhone search for **Harbor 9**, edit the title and move it past midnight. Verify the date, end time and note on Mac and iPad. Delete the test event, undo, and check that it returns exactly once. Switch calendars and back.
3. On iPad Pro open the dashboard and [compare the two sizes](ipad-validation.md#ipad-pro-screenshots). Resize the window and rotate with an unfinished edit. Expect the date, selection and draft to survive. Repeat on smaller screens when available.
4. Compare **Compare devices** after pending uploads drain. Matching codes cover the saved data in the report. If they differ, note the first mismatching group, device, build, calendar and last successful fetch. A code alone cannot establish that a provider supplied every expected date.
5. If a dedicated provider test account is configured, refresh a known range on Mac only. Leave that provider signed out on iPhone and iPad. Check for the same events after sync, then offline after relaunch. A display copy should be searchable, with provider edits unavailable until authorized. Never edit a personal calendar or send real invitations during these tests.

## Fold and watch checks

- **iPhone Duo** — [native screens and five-pose walkthrough](duo-validation/README.md). Follow one event from the outer display to flat and half-folded portrait and landscape. Check the long date trail where space permits, camera clearance, hinge clearance and an unsaved draft.
- **Apple Watch** — [compare native screens](watch/validation/README.md) or [try the interactive study](watch/index.html). Start on today's dark timeline, turn the Crown out to Week, Month and Year, then back. Check the same date and hour, sparse event details and no tasks. Watch design and implementation progress are tracked in the [checkpoint](STATUS.md).

Report the first unexpected result with the build label, device, action and expected outcome. Keep real event titles, account identifiers, links and credentials out of screenshots and logs.
