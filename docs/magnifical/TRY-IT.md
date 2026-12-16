# Trying MagnifiCal

## Five minutes on Mac

**15 December 2026 · MagnifiCal Preview · `main · 8fe17000f`**

Since `022941712`, the Mac checks whether Apple Mail attached **invite.ics**. Both local event envelopes open a [guest-only sheet](invitation-validation/mac-guests-light.png). The subject, room, link, schedule and guest list are generated for you. A repeating event offers the whole series or just one date.

**Quit only the old MagnifiCal Preview with ⌘Q.** Leave your regular calendar open. This build is signed and cached in the main checkout. No rebuild is needed.

```sh
~/Local/Projects/libirabu/native/scripts/preview-mac.sh --open
```

Check **Settings → Account** for `main · 8fe17000f`. Rebuilding after a documentation update can show a newer revision. The sample calendar is isolated, but Compose uses your real Mail app.

### Start here · Apple Mail (2 minutes)

1. Press **⌘F** and search for **Design roundtable**. Press Return to jump to the December 7 meeting at 3pm Eastern. Right-click the highlighted meeting on the calendar and choose **Invite guests…**. The envelope in its detail drawer opens the same sheet.
2. Leave **Entire series** selected. Enter `Alex Chen <alex@example.invalid>`. There should be just one text field. Choose **Compose**. Allow the macOS request to control Mail if you want to open the draft. To stay offline, choose **Review → Export .ics** instead.
3. Check the bottom of the editable Mail draft for **one invite.ics**. Mail may display a calendar icon. Check for the weekly time, sample Zoom link, room **Studio 2, west**, organizer and guest. The private sketchbook reminder must be absent. Close and discard the draft without sending it.
4. Reopen **Invite guests…** and enter Alex again. Switch to **This date**. The date should change to December 7 only and the guest should stay entered. Switch back to **Entire series**, choose **… → Prepare → Updated invitation → Done** and click **Compose**. The subject should start with `Updated invitation:`. Discard the draft.

A new invitation with a fictional organizer has this subject

> Invitation: Design roundtable @ Weekly from 3pm to 4pm on Monday from Mon Jun 8 to Mon Dec 7, 2026 (ET) (host@example.invalid)

The series uses **ET** because it spans the November clock change. The December 7 meeting alone uses **EST**.

For your own events, put `Location: Studio 2` and `Zoom link: https://zoom.us/j/9876-demo` on separate lines in the event notes. Edit the wording in Mail. The attached file is a snapshot. If you change guests, organizer or timing, compose again from MagnifiCal.

If you want to use a different account, set **Settings → Account → Invitation organizer**. For permission issues, check **System Settings → Privacy & Security → Automation**. See [the invitation guide](../../native/MagnifiCalKit/docs/invitations.md).

### Dashboard and undo (2 minutes)

1. Press **⌘, → Account → Compare devices**. Note the top code and the **Dashboard notes** code. A fresh 2026 sample has **731 timed events, 143 all-day events, 24 deadlines and 12 dashboard notes**. If you already made changes, use your current counts as the baseline.
2. Close Settings and return to December 15 in Day view. Press **⌘B** for To-Do and tick **Check dates for the workshop**. The task should update immediately. Its source note should reflect the same check.
3. Reopen **Compare devices**. The overall code and **Dashboard notes** code should change. Counts and the other group codes should stay the same. Return to the calendar and press **⌘Z** once. The task should be unchecked again and both codes should return to their original values.
4. Open **Account → Manage calendar accounts**. The preview says **“Provider accounts are disabled in this session.”** The Google and Outlook connection buttons appear in a configured signed build. No login is needed for the checks above.

### Zoom and direction changes (1 minute)

Pinch over December 15 from Year through Month and Week to Day. Reverse direction halfway through a transition, then zoom back in. The date should stay under your fingers, with no jump to an adjacent column, duplicate appointment or visible pause. Report the zoom level and direction if you see a hitch. Use a Release build on hardware for [frame measurements](performance.md).

The Mac form was exercised offscreen with synthetic data. A separate AppleScript test read the attachment and an independent calendar parser checked the dates and file contents. The iPhone 17 Pro, third-generation SE, Duo cover and both iPad Pro sizes passed the scope, export and unavailable-Mail checks. The owner’s configured Mail app and recipient RSVP controls still need a live check. See [the test record](integration.md#apple-mail-draft-validation).

## Other changes since v0.6.0

| Area | What changed | Most useful next check |
| --- | --- | --- |
| [iPhone](iphone-validation.md) | Event and deadline editing, recurrence, time zones, notes, attachments, search and undo | Move a test event past midnight, delete it and undo. Look for exactly one restored event. |
| [iPhone Duo](duo-validation/README.md) | Five layouts with longer date labels, a side inspector in book mode and an editor below the fold in tabletop mode | Change displays mid-edit. The date, zoom, selection and text should survive. |
| [iPad Pro](ipad-validation.md#ipad-pro-screenshots) | Docked and narrow dashboards, larger text and keyboard shortcuts | Rotate and narrow a window while writing. Save, expand and reopen the note. |
| [Apple Watch](watch/validation/README.md) | Dark, read-only calendar with Crown zoom and a copy from the paired phone | Turn from Day out to Year and back. Check the same day and the absence of task panels. |
| [Calendar accounts and sync](integration.md) | Google and Microsoft connections, edits to supported events, display copies and recovery of pending edits | With signed development builds, connect a test calendar only on Mac. Look for all fetched events on the other device before provider sign-in. |
| [Invitations](../../native/MagnifiCalKit/docs/invitations.md) | Apple Mail composition, editable messages, export and optional direct submission | Try the attachment check above. Discard the draft. |
| [Performance](performance.md#one-note-refresh-on-xcode-273) | Less work when zooming, updating copies and checking off tasks | Reverse a pinch over a busy date. For frame pacing, measure Release builds on hardware. |

## Opening the preview

The main checkout’s standard cache contains the [signed Mail preview](#five-minutes-on-mac). For a fresh build from the current main checkout, quit MagnifiCal Preview and run the script without `--open`.

```sh
~/Local/Projects/libirabu/native/scripts/preview-mac.sh
```

Use **MagnifiCal Preview → Settings → Account** to check the revision. On later launches, `~/Local/Projects/libirabu/native/scripts/preview-mac.sh --open` opens that standard cache. To open it with Finder, press **⇧⌘G**, paste the following folder and double-click **MagnifiCal Preview**.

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

## Ten minutes with the signed development builds

1. On Mac create a disposable calendar and a timed event called **Harbor 9**. Add a note. Let uploads finish. Open the same calendar on iPhone and iPad without creating it again. Check the event time and note. Relaunch once.
2. On iPhone search for **Harbor 9**, edit the title and move it past midnight. Verify the date, end time and note on Mac and iPad. Delete the test event, undo, and check that it returns exactly once. Switch calendars and back.
3. On iPad Pro open the dashboard and [compare the two sizes](ipad-validation.md#ipad-pro-screenshots). Resize the window and rotate with an unfinished edit. Expect the date, selection and draft to survive. Repeat on smaller screens when available.
4. After pending uploads drain, open **Compare devices** on each device. Matching codes cover the saved data in the report. If they differ, note the first mismatching group, device, build, calendar and last successful fetch. A code alone cannot establish that a provider supplied every expected date.
5. If a dedicated provider test account is configured, refresh a known range on Mac only. Leave that provider signed out on iPhone and iPad. Check for the same events after sync, then offline after relaunch. A display copy should be searchable, with provider edits unavailable until authorized. Never edit a personal calendar or send real invitations during these tests.

## Fold and watch checks

- **iPhone Duo** — [native screens and five-pose walkthrough](duo-validation/README.md). Follow one event from the outer display to flat and half-folded portrait and landscape. Check the long date trail where space permits, camera clearance, hinge clearance and an unsaved draft.
- **Apple Watch** — [compare native screens](watch/validation/README.md) or [try the interactive study](watch/index.html). Start on today's dark timeline, turn the Crown out to Week, Month and Year, then back. Check the same date and hour, sparse event details and no tasks. Watch design and implementation progress are tracked in the [checkpoint](STATUS.md).

Report the first unexpected result with the build label, device, action and expected outcome. Keep real event titles, account identifiers, links and credentials out of screenshots and logs.
