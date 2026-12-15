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

**Invite guests → Compose** prepares one Apple Mail draft. The **To** field accepts comma-separated email addresses and `Name <email>` entries. It passes validated addresses to Mail and uses names for a greeting when every guest has one. No address book, provider login, link service or submission credentials are required. Keep the direct submission flow under **Updates and outgoing mail** and **Review**.

A blank **From** field on a new meeting produces a plain, importable VEVENT. It omits METHOD, ORGANIZER and ATTENDEE. With an organizer address, the attachment uses the exact bytes of the reviewed scheduling request, including the UID, sequence and attendees. Updates and cancellations require an organizer. Both paths use the selected local occurrence and exclude calendar notes and files. Never synthesize an organizer address from an unrelated account. The user must choose the matching From address in Mail. A handoff to Mail or a file export does not write an SMTP receipt or advance a revision.

On macOS, pass the readable body followed by an isolated local `invite.ics` file URL to `NSSharingService(named: .composeEmail)`. The folder is private and unique per draft. Check availability for both items together and retain the file through the callback. Report failure without silently dropping the file. On iOS and iPadOS, use `MFMailComposeViewController` and supply `text/calendar` data before presentation. If Mail is unavailable the fields stay in place and Review offers the calendar file. The user can edit the text in Mail but those changes cannot update the attachment.

### Direct delivery and replies

For direct submission, the sending identity must match the organizer or an authorized delegate. Confirm before sending. Avoid duplicate invitations when an external provider is already notifying attendees.

Use one standards-based calendar request for heterogeneous recipients. Provide a readable text part and a matching text/calendar MIME part with a usable .ics filename. Use a stable UID, an increasing SEQUENCE for updates, DTSTAMP, organizer, attendee RSVP parameters, start/end and escaped UTF-8 text. Preserve UTC instants and exclusive all-day ends. Support REQUEST for new/updated events, CANCEL for removal and REPLY for participation. A recipient's client and account settings determine whether the event is automatically added.

Test long Unicode lines, CRLF injection, duplicate recipients, date changes, cancellation and delivery errors. Verify actual Accept, Tentative, Decline, update and cancellation in Apple Mail/Calendar, Gmail/Google Calendar, Outlook/Microsoft 365 and an independent client using controlled mailboxes. No live test mail without permission. Standards are [iCalendar](https://www.rfc-editor.org/rfc/rfc5545), [iTIP](https://www.rfc-editor.org/rfc/rfc5546), [iMIP](https://www.rfc-editor.org/rfc/rfc6047) and [Internet Message Format](https://www.rfc-editor.org/rfc/rfc5322).

### Apple Mail draft validation

At `022941712`, a synthetic macOS 27.3 run filled the actual SwiftUI sheet offscreen and invoked its default action twice, once per mode. Each run handed exactly one editable draft to a test closure. With `Alex <alex@example.invalid>`, Studio on December 15, 2026 at noon Eastern, Room 2 and `Bring your notebook.`, the copy was 388 bytes and the request was 560 bytes. The system mail service accepted both pairs in `canPerform(withItems:)`. A separate Python iCalendar parser confirmed both start and end instants, location, title and description, with organizer, Alex’s name and RSVP only in the request. Neither wrote a delivery receipt. No personal mail window or inbox was used.

- [Mac calendar copy](invitation-validation/mac-copy.png) · [Mac RSVP request](invitation-validation/mac-request.png) · [Two-minute check in Apple Mail](TRY-IT.md#five-minutes-on-mac)
- A test service checked the message followed by the exact calendar bytes, including delayed reads, refusal, cancellation and cleanup. The independent matrix also verified two organizer-free attachments, eight email/calendar pairs and twelve synthetic replies.
- The iPhone 17 Pro and both 11- and 13-inch iPad Pro simulators passed the unavailable path and both exports on 26.5. Run `MobileUITests/CalendarFlowTests/testInvitationWithMailUnavailable` and `MobileUITests/CalendarFlowTests/testInvitationReviewAndExport`. Check the proposed filenames and dismiss both Files sheets without saving. On the 13-inch iPad, Files starts below the covered sheet. The test now ignores the underlying Cancel button. The final six runs passed without the previous export type warning.
- Pending validation covers attachment presentation in a configured Mail app and how the receiving calendar handles an incoming request. Never infer delivery from a successful draft or preflight.

## Compare devices

In Mac Settings → Account → Compare devices or mobile More → Calendars and sync → Compare devices, open the same calendar on both devices. Compare the top code first. If it differs, compare the counts and the shorter list of group codes. A changed time or a missing occurrence can change a group code even when counts match. Check the source window and refresh gaps before assuming an event has been deleted. Refresh on a connected device, then use Refresh calendars on the receiving device.

The check runs locally in the background only while this screen is open. It uses the stored records, sorted by ID. A recurring series counts once and a change of viewing zone or fetch time alone does not change the code. The check includes time, title, location for saved display copies, notes, tags, repeat rules and the covered dates. It excludes appearance, lane names, original device-only subscriptions, credentials, mail receipts and attachment files. Matching abbreviated SHA-256 codes are diagnostic evidence. They do not establish provider freshness or successful transport.

The optional developer census hides calendar names and uses opaque calendar keys. Mobile debug builds create it only when launched with CC_STORE_CENSUS=1. Release builds no longer write a file or decode every inactive calendar after foregrounding.

## Reproduce the Mac-to-mobile display check

From `native/`, run `scripts/check-display-transfer.sh iPhone-17-Pro-Max iOS-26-5` or `scripts/check-display-transfer.sh iPad-Pro-11-inch-M5-12GB iOS-26-5`. Choose an installed device type and runtime using `xcrun simctl list devicetypes` and `xcrun simctl list runtimes`. The script creates and removes its own simulator. It needs Xcode with the generated project and a matching simulator runtime.

The Mac test encodes two synthetic source records using the CloudKit record and asset codec. The script copies their fields into the simulator’s disposable demo store. The receiver decodes each record twice, starts without provider sign-in, finds both Google meetings and an Outlook trip, and reopens its saved copy after termination. Check the location, access controls, complete Dec 31–Jan 2 date range and comparison code `4C91 20A1 1F14`. The script verifies both saved documents against the original Mac payloads, including randomized revisions, and checks that no upload is pending. The standalone UI test also works without the script using locally generated samples. Only the script verifies that the exact records crossed processes.

This tests the record format, display, duplicate delivery and local persistence. The file handoff substitutes for private iCloud delivery. It cannot verify a deployed CloudKit schema, credentials, push notifications or convergence between signed-in devices.
