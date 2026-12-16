# Calendars, invitations and iCloud

## What the user should experience

Connect on the Mac. Open MagnifiCal on a second device signed in to the same iCloud account and see every successfully imported event, including exceptions and all-day events, without another provider login. Display the last successful refresh and coverage while offline. Request authorization on the second device only for actions requiring the provider. An expired token or a limited result page must never wipe a good snapshot.

## Data ownership

1. Use the existing local stores for fast display and edits, and the user's private CloudKit database as the central copy across devices. Keep app-owned items, provider-owned projections and personal annotations distinct. Key provider data by account, calendar, stable event ID and occurrence identity. Combine a source change and its deletions transactionally. Avoid duplicate rows from the same source on multiple devices.
2. Persist only the event and provenance data needed for display. Scope records to the active calendar and iCloud account. Keep refresh tokens, passwords, secret feed URLs, private keys and paging credentials out of CloudKit event records, exported backups, fixtures, crash reports and logs. Use device Keychain and system authorization. Respect account policies that forbid cloud copies. Make removal of a shared projection an explicit action separate from signing out locally.
3. Start without a MagnifiCal backend. A connected device pulls changes when active, on explicit refresh and during permitted background time. Other devices can view the latest complete snapshot. Provider changes made while all authorized devices sleep cannot arrive instantly. Surface this limit with timestamps and a reconnect action. Consider a minimal push relay only if measured freshness warrants it.
4. Preserve local pending work over incoming batches. Use idempotent saves, version checks, per-calendar cursors and deletion markers. Debounced saves must survive suspension, account changes, calendar switching and failed uploads. Isolate development and production data. Test CloudKit schema and entitlements on signed devices before deployment.

## Private CloudKit deployment and recovery

Use the existing private database and the active MagnifiCal calendar’s zone. A successful provider refresh writes one record per external calendar. Device-only selection, credentials, change cursors and rights stay outside it. A record with no snapshot is a removal marker. Keep it so an offline Mac cannot restore a removed calendar on its next refresh. Explicit re-subscription increments the generation.

| Record type | Field | CloudKit type |
| --- | --- | --- |
| ExternalCalendar | schema | Int64 |
| ExternalCalendar | revision | String |
| ExternalCalendar | digest | Bytes |
| ExternalCalendar | payload | Asset |

The payload carries the schema-v1 JSON representation of ExternalMirrorRecord. It contains opaque identifiers, calendar and event titles, locations when supplied, colors, timed instants or floating all-day dates, exclusive end times, the fetched window, refresh date and generation. Treat the data as private. Local copies and pending revisions are stored outside the editable item backup under each calendar’s display-copies folder. A failed or incomplete refresh leaves the last complete copy in place.

Before distribution, confirm the schema in CloudKit Development, then follow the normal production schema review. With two signed test devices, connect one synthetic source on the Mac and leave the phone unauthorized. Check initial pull, restart offline, calendar switches, event moves, exceptions, deletions, a stale upload after removal, explicit re-subscription, sign-out and restoration of the original Apple account. Compare visible occurrence IDs against the complete received window. The local tests exercise real CKRecord and CKAsset serialization. They do not verify the server, entitlements or push delivery.

## Google and Microsoft

- Keep ICS subscriptions read-only. Provider-authorized calendars need calendar selection, refresh, create, edit, delete, conflicts, permission checks and reconnect. Never silently convert a local edit into an invitation or edit someone else's meeting without the required role.
- Prefer installed-app authorization with PKCE and the system browser. [Google](https://developers.google.com/identity/protocols/oauth2/native-app) and [Microsoft](https://learn.microsoft.com/en-us/entra/identity-platform/v2-oauth2-auth-code-flow) require app registrations and suitable redirects. Do not embed confidential service credentials in the app. Apple Calendar accounts are another path for calendars writable through EventKit.
- [Google synchronization](https://developers.google.com/workspace/calendar/api/guides/sync) uses all pages before committing a sync token. An invalid token calls for a full reload with the old display retained until success. Use [conditional updates](https://developers.google.com/workspace/calendar/api/guides/version-resources) to avoid stomping a newer edit.
- [Microsoft Graph calendar views](https://learn.microsoft.com/en-us/graph/delta-query-events) track changes by date range. Follow each trusted continuation URL, retain the delta link after the final page and extend coverage as the user navigates. Request [stable IDs](https://learn.microsoft.com/en-us/graph/outlook-immutable-id). Preserve exceptions, offsets and exclusive ends.

## Date coverage on receiving devices

Each external display copy can carry a list of non-overlapping date ranges and when each was fetched. Earlier single-range files still load. The account view shows any internal gaps and the oldest retained refresh time. Only the latest complete response covering a date can remove events on that date. A late, wider copy may fill missing dates, while a deliberate source removal takes precedence over the whole copy. Separate imports of the same occurrence retain one opaque ID.

The private CloudKit record fields stay the same. Older builds lack the range metadata and can describe only a single interval. Refresh the entire intended range on an updated, connected device if a legacy copy was assembled from discontinuous data.

## Recovery after an incomplete download

A successful iCloud batch can include a display asset that is unavailable locally. For an unreadable file, bad digest, incompatible revision or failed save, keep the last verified rows on screen. Mark the source for a direct record fetch in the same calendar zone on the next sync. The marker is an empty file named with the opaque source key. The app checks the active account, calendar and current request before applying a response. The upload of that source waits for reconciliation.

A marker that cannot be saved holds back the local CloudKit cursor. A missed asset also prevents the app from advancing the last successful fetch time. Only explicit deletion or a validated replacement can remove displayed events. A failed network request leaves the previous copy intact.

Use the ExternalMirrorTests fixtures for a locked directory, relaunch, another zone, late response, explicit removal, broken digest and loss of network access. These checks use synthetic CKRecord and CKAsset objects with an injected fetch function. Verify the real iCloud path separately with signed development devices.

## Removal while another device has unsent changes

The iCloud calendar list can deliver a removal before this device finishes saving or uploading its work. Flush any open transaction and the delayed save, then check both local documents and external display copies, including for closed calendars. The default Main calendar stays protected. A calendar that was never opened locally needs no backup.

If edits or display copies are pending, write and verify a local copy under `calendar-recovery` in the current store before removing the calendar. The file is keyed by a SHA-256 digest of the calendar contents and pending revisions. Duplicate delivery alone does not create another copy. The shared attachment inventory also checks these notes, so storage cleanup leaves referenced files intact. A locked or damaged document, unreadable mirror or failed backup prevents removal and advancement of the calendar list cursor. While a removal is pending, a late upload confirmation cannot retire the old calendar’s queued changes. Other calendars continue to upload. A superseding calendar-list entry releases that hold.

In **Account** on Mac or **Calendars and sync** on iPhone and iPad, **Saved on this device** appears only when there are copies or a storage problem. Restore makes a new calendar with a unique name and a fresh ID. The first upload includes all live rows and available attachments. Saved external snapshots remain viewable without signing in. Provider credentials, subscriptions, deletion requests, old CloudKit state and settings stay out of the restored calendar. Discard requires confirmation and affects only that local copy.

To test this without touching an iCloud account, run `swift test --package-path native/MagnifiCalKit --filter RemoteCalendarDeletionTests` from the repository root and the simulator-only `CalendarFlowTests/testRestoreAfterRemoteRemovalRequiresConfirmationAndSurvivesRestart`. These checks use temporary stores. A real multi-device development-container run is still needed.

## Custom invitations

Use **Invite guests** from the event drawer or the Mac context menu. Type one or more addresses, optionally as `Name <email>`, and choose **Compose**. Leave subject and message editing to Mail. A one-time organizer override lives in Mac Settings → Account or mobile Calendars and sync. It stays on the current device. No address book or provider login is required. The [user guide](../../native/MagnifiCalKit/docs/invitations.md) describes the controls and supported labels.

The letter, review and attachment derive from one saved local snapshot. Only explicit meeting-link and room lines are extracted from the notes. Keep other text, code examples, imported blocks, tags, files and credentials private. Show the room and link before Compose. Recheck the snapshot and submission receipt before handoff. Never invite on behalf of another organizer on a connected calendar. The context menu’s general **Export .ics** is a separate full export and may include notes.

Use distinct UIDs for a series and a single date. A per-date submission or distinct occurrence details select that date initially. Otherwise default a repeat to the visibly selected series. Timed series preserve the wall clock with TZID, VTIMEZONE, an inclusive UTC UNTIL when bounded, and matching EXDATE values. All-day dates have an exclusive DTEND. Opening a draft or exporting a file never advances the recorded submission revision. For Mail updates choose **Updates and delivery → Updated invitation** and set the revision explicitly.

On macOS the old `NSSharingService` callback could succeed without the calendar file appearing in Mail. Compose now invokes an AppleScript in the signed app bundle with a private property list, never user-generated script text. When there is no organizer override, Compose asks Mail for its primary email and matching account name. The script creates a new hidden outgoing message and attaches `invite.ics` after the last paragraph. It checks the change in attachment count and the filename when exposed, then rechecks the count as the editor opens. It never sends. Preserve the source file in a per-draft private temporary directory after successful or uncertain handoffs. On a subsequent composition, clean up folders older than one day. Check the Automation permission, usage description and packaged resource on both the preview and normal Mac build.

On iOS and iPadOS use `MFMailComposeViewController` with escaped HTML and `text/calendar` data. With no organizer a new draft carries an importable copy without scheduling properties. With a valid organizer the request includes RSVP attendees. Mail edits do not regenerate the file. An unavailable composer preserves guest entries for review and export.

### Direct delivery and replies

For direct submission, the sending identity must match the organizer or an authorized delegate. Confirm before sending. Avoid duplicate invitations when an external provider is already notifying attendees.

Use one standards-based calendar request for heterogeneous recipients. Provide a readable text part and a matching text/calendar MIME part with a usable .ics filename. Use a stable UID, an increasing SEQUENCE for updates, DTSTAMP, organizer, attendee RSVP parameters, start/end and escaped UTF-8 text. Preserve UTC instants and exclusive all-day ends. Support REQUEST for new/updated events, CANCEL for removal and REPLY for participation. A recipient's client and account settings determine whether the event is automatically added.

Test long Unicode lines, CRLF injection, duplicate recipients, date changes, cancellation and delivery errors. Verify actual Accept, Tentative, Decline, update and cancellation in Apple Mail/Calendar, Gmail/Google Calendar, Outlook/Microsoft 365 and an independent client using controlled mailboxes. No live test mail without permission. Standards are [iCalendar](https://www.rfc-editor.org/rfc/rfc5545), [iTIP](https://www.rfc-editor.org/rfc/rfc5546), [iMIP](https://www.rfc-editor.org/rfc/rfc6047) and [Internet Message Format](https://www.rfc-editor.org/rfc/rfc5322).

### Apple Mail draft validation

**15 December 2026 · `8fe17000f`** · [Two-minute check](TRY-IT.md#five-minutes-on-mac) · [One-time event](invitation-validation/mac-single.png) · [Series](invitation-validation/mac-guests-light.png) · [Mac dark](invitation-validation/mac-guests-dark.png) · [iPhone review](invitation-validation/phone-review.png) · [11-inch iPad Pro](invitation-validation/ipad-series.png)

- The previous `022941712` preflight proved only that the sharing service accepted the items. The owner reported a draft without the file. Do not rely on that preflight for attachment verification.
- A macOS 27.3 offscreen SwiftUI run exercised the actual sheet using the sample Design roundtable event. It found one text field. Return invoked an injected test closure once with two guests and no delivery receipt. With a synthetic organizer the weekly attachment was 1,148 bytes and omitted the private reminder. A separate parser found all 27 Mondays at 3pm Eastern. An additional one-time Studio test used a registered synthetic organizer, skipped the Mail lookup and produced a 624-byte file without a repeat rule. The preview signature, script resource, usage text and Apple Events entitlement were checked.
- Tests compile the script against the installed Mail dictionary. The offline script probe reads the real property list and attachment through AppleScript and checks the name. It replaces the Mail operations with file checks. Additional cases exercise refusal, timeouts, unconfirmed handoffs and delayed cleanup.
- Python independently decoded eight email/calendar pairs, two organizer-free copies and twelve simulated replies. It also checked a rich weekly update with a skipped date. All 26 remaining meetings occurred at 3pm Eastern across the November clock change. Both the IANA zone and embedded VTIMEZONE agreed.
- Searching the isolated sample for **Design roundtable** returned the December 7 occurrence. The date-only request and weekly update had different UIDs. The weekly update retained its series UID and used revision 1. The two-guest sample email contained exactly one calendar part. The name and all 1,148 bytes matched the separate calendar file. Both the plain and HTML bodies matched the draft.
- Run `testInvitationReviewAndExport`, `testInvitationWithMailUnavailable` and `testInvitationSeriesScopeAndUpdate` in `MobileUITests/CalendarFlowTests`. On iOS 26.5 all three passed on the 17 Pro, the third-generation SE and both iPad Pro simulators. The SE export rerun passed after moving the test gesture above the keyboard suggestion bar. On iOS 27.3 all three passed on the Duo cover after the [known boot warning](duo-validation/README.md). The exported public tree also passed the final review and export test on the 17 Pro. No files were saved to a real account.
- The owner’s configured Mail app and real recipient behavior still require separate checks. Verify that the visible Mail draft retains the attachment and discard the test draft without sending it.

## Compare devices

In Mac Settings → Account → Compare devices or mobile More → Calendars and sync → Compare devices, open the same calendar on both devices. Compare the top code first. If it differs, compare the counts and the shorter list of group codes. A changed time or a missing occurrence can change a group code even when counts match. Check the source window and refresh gaps before assuming an event has been deleted. Refresh on a connected device, then use Refresh calendars on the receiving device.

The check runs locally in the background only while this screen is open. It uses the stored records, sorted by ID. A recurring series counts once and a change of viewing zone or fetch time alone does not change the code. The check includes time, title, location for saved display copies, notes, tags, repeat rules and the covered dates. It excludes appearance, lane names, original device-only subscriptions, credentials, mail receipts and attachment files. Matching abbreviated SHA-256 codes are diagnostic evidence. They do not establish provider freshness or successful transport.

The optional developer census hides calendar names and uses opaque calendar keys. Mobile debug builds create it only when launched with CC_STORE_CENSUS=1. Release builds no longer write a file or decode every inactive calendar after foregrounding.

## Reproduce the Mac-to-mobile display check

From `native/`, run `scripts/check-display-transfer.sh iPhone-17-Pro-Max iOS-26-5` or `scripts/check-display-transfer.sh iPad-Pro-11-inch-M5-12GB iOS-26-5`. Choose an installed device type and runtime using `xcrun simctl list devicetypes` and `xcrun simctl list runtimes`. The script creates and removes its own simulator. It needs Xcode with the generated project and a matching simulator runtime.

The Mac test encodes two synthetic source records using the CloudKit record and asset codec. The script copies their fields into the simulator’s disposable demo store. The receiver decodes each record twice, starts without provider sign-in, finds both Google meetings and an Outlook trip, and reopens its saved copy after termination. Check the location, access controls, complete Dec 31–Jan 2 date range and comparison code `4C91 20A1 1F14`. The script verifies both saved documents against the original Mac payloads, including randomized revisions, and checks that no upload is pending. The standalone UI test also works without the script using locally generated samples. Only the script verifies that the exact records crossed processes.

This tests the record format, display, duplicate delivery and local persistence. The file handoff substitutes for private iCloud delivery. It cannot verify a deployed CloudKit schema, credentials, push notifications or convergence between signed-in devices.
