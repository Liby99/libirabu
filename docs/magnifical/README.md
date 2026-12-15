# MagnifiCal direction

**15 December 2026 · Starting point v0.6.0.** The native Swift app is the product. Start in [MagnifiCalApp](../../native/MagnifiCalApp) for app targets and [MagnifiCalKit](../../native/MagnifiCalKit) for the shared geometry, calendar engine, renderer and Mac UI. GridCal and the Next.js research dashboard explain the history. The root README describes that older tracker.

The central interaction is the same on every screen. A year of plans becomes a month, week and hourly day on one canvas. Notes, tasks, deadlines, project timelines and the optional assistant belong to that schedule. A screen change should preserve the user's place.

## Four ongoing workstreams

| Priority within a stream | What success looks like | How to check |
| --- | --- | --- |
| 1 · iPhone and iPhone Duo | Move the phone beyond a viewer. Create, edit, delete and undo. Manage notes, tasks, deadlines, recurrence, attachments, calendar selection, search and sync. Keep navigation and drafts intact across the five Duo layouts. | Start with ordinary iPhone simulators. Compare the [Duo study](duo.md) with [native screens and tests](duo-validation/README.md). Then exercise both real phones, including opening and folding mid-edit. |
| 2 · iPadOS | Give the calendar room for full weeks, a dashboard or inspector, resizable windows, keyboard shortcuts, trackpad and touch. Retain the narrow layout for small windows. | Prioritize 11- and 13-inch Pro, including the owner’s Pro. Test each supported size from mini through 12.9/13-inch, both orientations and narrow windows. |
| 3 · Calendar integration and continuity | Full Google Calendar and Microsoft calendar read/create/update/delete. Custom invitations with editable mail and standard calendaring actions. After a Mac connects, a second device can see imported events via private iCloud before provider sign-in. | Compare identities, occurrences and deletions between stores after offline and reconnect cycles. Test outgoing requests, changes and cancellations against independent clients. See [integration plan](integration.md). |
| 4 · Motion and speed | Sustain the display's cadence during zooming, scrolling, editing and sync without removing any visual detail. | Use [the test plan](validation.md). Keep baseline, before/after traces, observed hitches and visual comparisons together. Report simulator correctness separately from physical timing. |

### Sequence

1. Protect existing calendars. Reproduce fresh install, offline edits, simultaneous changes, deletion, resume and calendar switching with synthetic stores. Separate private samples from every shipped artifact.
2. Bring shared editing and reliable sync to ordinary iPhone. Grow the same UI into iPad windows. Design the Duo's book and tabletop behavior first. Measure and test each increment.
3. Make external occurrences available on other devices with reliable source identity, deletion and freshness semantics. Enable writes per authorized account. Independently build message composition, transport and replies.
4. Validate on hardware and across production-equivalent CloudKit environments before promising parity or a frame rate. Continue measuring after every significant layout or synchronization change.

## Apple Watch companion

[Try the Crown study](watch/index.html) or [review the four scales](watch/README.md). Open on a dark timeline of today. The Digital Crown zooms continuously between Year, Month, Week and Day. Touch selects a date and moves through time. Show calendar events only. The paired iPhone supplies a [small offline copy](watch/delivery.md) with an explicit warning when coverage is incomplete.

## Working and publishing

[Try the Mac build and check sync across devices](TRY-IT.md). [Install MagnifiCal on iPhone and iPad](install.md) for development or TestFlight.

- Develop in this private repository, on topic branches with separate worktrees where useful. Make small commits as progress lands, push the branches and merge tested work back to `main`. Record user-visible changes under Unreleased in [the private changelog](../../native/CHANGELOG.md).
- The [public GPLv3 source](https://github.com/Liby99/magnifical) has its own history in the sibling checkout `../magnifical`. For major changes, check for upstream contributions and uncommitted files first. Run [the exporter](../../native/scripts/export-public-repo.sh) into a clean isolated clone, inspect deletions and new files, build and test there, then commit and push the reviewed public subset. The script mirrors with `--delete`. Never copy the monorepo or real calendar payloads. Preserve LICENSE, public contributions and .git.
- Public source synchronization and binary publication are separate operations. Direct Mac builds use [GitHub Releases](https://github.com/Liby99/magnifical/releases) with signed, notarized DMGs and Sparkle. The [release script](../../native/MagnifiCalApp/scripts/release.sh) publishes binaries. Review the generated notes for private details before release. The App Store track uses Apple's update channel. Mobile testing uses TestFlight. See [distribution](../../native/MagnifiCalApp/DISTRIBUTE.md) and [earlier release decisions](../release-roadmap.md). Validate older instructions against project.yml.
- Keep app versions, build numbers, generated Xcode project and What's New in sync on version bumps. Do not tag an engineering checkpoint as a shipped version.
