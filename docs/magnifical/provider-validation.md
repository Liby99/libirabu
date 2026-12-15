# Provider integration validation

See [account setup and repeatable checks](../../native/MagnifiCalKit/docs/provider-calendars.md) for public-client registrations, redirect URIs, device grants and the offline Mac screen fixture.

Run the following from the private repository root.

```sh
MGC_PROVIDER_CAPTURE_DIR=/tmp/magnifical-provider-screens \
    swift test --package-path native/MagnifiCalKit -j 2 --filter Provider
```

The suite uses synthetic responses and temporary stores. Provider credentials are never needed. Verify unsigned Mac and iOS builds separately with the project schemes in [the validation guide](validation.md).

## Year coverage

Run `swift test --package-path native/MagnifiCalKit -j 2 --filter ProviderCoverageTests` to exercise both direct providers. The fake account grants calendar reads only. The tests verify the actual request bounds, a move across years with a replacement occurrence ID on page two, an event in an intervening year, changes to the preview, and preservation of the last complete display and cursor after failure or cancellation during the final page. A synthetic incoming display copy during a fetch invalidates that response and its cursor. The normal suite also includes a Mac screenshot fixture for the year picker.

A successful expansion re-reads the entire continuous interval, even after a long jump. The session never infers coverage for an unfetched gap from two non-contiguous results. The display store remains responsible for reconciling incoming copies from other devices. The provider transport rejects malformed pages, repeated continuation links and responses requiring more than 1,000 pages in a single request chain. A failed year expansion can be retried explicitly. Its proposed year is kept in the open sheet and becomes part of future refreshes only when the new display copy is saved.

## Write and time-zone checks

The provider fixtures verify conditional writes, partially returned pages, a changed preflight with an unchanged entity tag, and delayed update or delete visibility. A stale readback leaves the display intact, discards the stale in-memory event versions for that window and makes the next refresh download the entire calendar range. A moved overnight continuation must resolve to the saved event’s canonical ID. The package test checks the resulting selection, while the mobile sheet transitions still need device testing.

The date fixtures cover explicit UTC offsets, Google IANA and Outlook Windows time zones, subsecond boundaries and both DST transitions. They inspect the JSON to confirm that changing only the end leaves a differently zoned start, notes, attachments and location untouched. Outlook events with multiple locations or structured room details reject a plain-text location change even if the extra data appears only during preflight.

## Signed-device acceptance

Use approved disposable accounts with empty test calendars. These checks involve live grants and writes and require explicit permission. Keep production iCloud and personal calendars out of testing.

1. Connect each provider on Mac. Cancel once and deny calendar access once. Verify the correct error and that a prior connection still works. Complete consent with the intended account and verify that no display copy appears until selecting **Show**.
2. Select one read-only calendar and one writable calendar. Check titles, display count and coverage. Open on an iPhone and iPad using the same iCloud account, with no provider configured. Verify the same occurrences and visible last update. Calendar edits there require local sign-in.
3. Create a timed event crossing a UTC boundary and an all-day event covering the spring DST change. Verify actual local times and inclusive last days in both provider web UIs. Edit only the title. The meeting body and unrelated fields should remain untouched.
4. Move one instance of a recurring event. Verify siblings and exceptions separately. Delete another occurrence and confirm that the recurring master remains. Meetings with guests and special event types should remain view-only.
5. Change the original from another client while an edit is open. Attempt Save in MagnifiCal. Verify the conflict notice and that the newer copy survives. Revoke permission during editing and verify that no unauthorized write is submitted.
6. Disconnect the network during a paged refresh. The prior complete display remains. Restore connectivity, refresh, relaunch, and verify the Keychain grant and selected calendar survive. Reconnect as a different account and verify replacement is blocked.
7. Sign out of the provider on Mac. Display copies remain visible on all devices. Explicitly remove the display copy, check the removal propagates and verify that another authorized device does not resurrect it by refreshing. Confirm that deliberate re-selection works after a complete fetch.
8. Switch MagnifiCal calendars and Apple Accounts while a refresh is active. The old response and grant must stay isolated. Check the signed-out, resolving and wrong-account messages and restore the original account.
9. While viewing a year outside the initial range, connect each provider and verify that the downloaded events also cover today. Choose **Refresh by year…** on a read-only calendar. Check the full preview, choose a year well before the current coverage, then a year after it. Confirm a known event in the intervening years and verify that an instance moved into the new year appears only once. Repeat offline and interrupt the second page. The previous dates must remain on both devices. Then reconnect and retry the chosen year.
10. On iPhone and iPad, edit the second day of an event that crosses midnight on New Year’s Eve. Move it into a different year and save. Both sheets should close and the original event should be selected on its new date. Repeat for an ordinary local event. Cancel should return to the detail sheet, and deleting should clear the selection.

## Import identifier cost

On 15 December 2026 an optimized Swift build of the identifier routine and the synthetic test loop produced median times of **222.35 ms before** and **5.23 ms after** for 10,000 imported IDs across five trials. The full Release package test repeated the comparison at **194.61 ms before** and **4.79 ms after**. The test checks every resulting ID for equality. The decimal UTF-8 length framing and lowercase SHA-256 contract are unchanged. The previous implementation formatted each digest byte with Foundation. The replacement encodes UTF-8 bytes directly. This measures the identifier step alone and cannot establish a frame-rate improvement.

To run the same comparison in the release package test suite, set `MGC_PROVIDER_ID_BENCH=1` and run `swift test -c release --package-path native/MagnifiCalKit -j 2 --filter ProviderIdentityTests`. The regular suite verifies the same output contract with a smaller workload and fixed vectors for empty components, ambiguous separators and Unicode.
