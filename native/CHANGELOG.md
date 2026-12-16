# MagnifiCal — Changelog (private)

The running, developer-facing log for the native apps (macOS MagnifiCal + iPhone and iPad apps).
Not shipped with the app; the public TestFlight "What to Test" notes are distilled from here at
each release.

**Workflow** (see also `CalendarApp/DISTRIBUTE.md`):
- Every user-visible feature or bug fix lands as a bullet under **[Unreleased]** in the same
  change/PR that implements it. Keep bullets one line, user-visible phrasing, most recent last.
- On a version bump: retitle **[Unreleased]** to the new version + date, distill the public
  changelog from it — BOTH the release notes AND the in-app Help ▸ What's New entries
  (`MagnifiCalKit/Sources/CalendarUI/Help/Changelog.swift`) — start a fresh empty
  **[Unreleased]**, bump `MARKETING_VERSION` + `CURRENT_PROJECT_VERSION` in
  `MagnifiCalApp/project.yml`, tag `vX.Y.Z` in git.
- Versions are semver-ish while pre-1.0: **0.MINOR.PATCH** — MINOR for feature releases,
  PATCH for fix-only releases. Build numbers (`CURRENT_PROJECT_VERSION`) are a separate,
  per-upload counter and never appear here.

## [Unreleased]

### Added
- On iPhone and iPad, tap a checkbox in a dashboard or event note to complete a task. Add a note to one occurrence of a repeating event without changing the rest of the series.
- Compare saved events, notes and external date coverage on two devices with a local code for each group. Open Compare devices in Account on Mac or Calendars and sync on iPhone and iPad.
- Search for a city or time zone when editing an event or deadline on iPhone or iPad. Preview its time on your calendar, or change the display zone in Calendars and sync.
- In Manage calendar accounts, choose whether existing Apple Calendar and iCalendar subscriptions should send display copies to private iCloud. This setting is off until enabled for the active calendar.
- Connect Google Calendar or Microsoft Outlook from Calendar accounts. Choose calendars to display and create, edit or delete supported events with write access.
- A complete provider-calendar refresh can now travel through private iCloud as a read-only display copy. Other devices can search events offline without the provider credentials, and a late refresh cannot undo a deliberate removal.
- On iPhone and iPad, create and edit timed events, all-day spans, deadlines and recurring series. Confirm which occurrences to delete and undo a change from More.
- Edit dashboard notes, add attachments, search events, jump to dates, switch calendars and check sync status from the mobile toolbar.
- Invite guests to a saved event. Review and export .ics or .eml files, or use your own outgoing mail service for invitations, updates and cancellations.
- Choose Refresh by year for a connected Google or Outlook calendar to preview and load earlier or later events. Your saved copy stays visible until every page arrives.
- See the Git revision of a development build in Account on Mac or Calendars and sync on iPhone and iPad. Try a fresh sample calendar with the Mac preview script.
- MagnifiCal on Apple Watch opens on a dark daily timeline. Turn the Digital Crown to zoom between year, month, week and day, and swipe to move through the calendar received from your iPhone.
- If a calendar is removed elsewhere while this device has pending edits, find its saved copy in Account on Mac or Calendars and sync on mobile. Restore under a new name or discard the local copy.
- On iPhone Duo, open an event beside the calendar in book mode or below it in tabletop mode. The date, selection and unfinished edits follow you between displays.
- Enter just the guests and choose Compose. Apple Mail opens a detailed draft with the schedule, guests, labeled room and meeting link. Edit the message in Mail.
- Invite guests to an entire series or one date. The subject and invite.ics follow the same choice, including skipped dates and changes of time zone offset.
- Mac can use Apple Mail’s primary address for calendar replies. You can also save a preferred organizer on each device.

### Fixed
- On Mac, right-click a local event and choose Invite guests to open the same sheet as the event drawer.
- On Mac, Compose now checks that Apple Mail has attached invite.ics before opening the draft. If Mail cannot attach it, Review still lets you export the file.
- A tap on a dashboard task can be undone. If a synced edit moves a different task into its place, the dashboard refreshes without checking the wrong line.
- Opening a repeating event from the continuation of a calendar bar uses the same occurrence note on both sides of the month boundary.
- Google and Outlook refreshes handle moved or cancelled recurring events and recover from expired sync tokens. An event that changed while you were editing is protected from stale updates.
- Events that fall between repeated midnights during historical time zone changes now appear in the right day.
- A missing or damaged iCloud display copy is retried without clearing the last verified events. The last successful fetch date stays put while the copy is missing.
- If the calendar list can’t be read, MagnifiCal keeps your selection and retries after repair. Attachment cleanup waits until it can check every calendar.
- An unreadable calendar stays intact. If a save fails, MagnifiCal keeps your edits in memory, pauses uploads and lets you retry before switching calendars.
- Removing one guest keeps the other invitations active. Cancellations go to the remaining guests, and custom messages preserve emoji and line breaks.
- Editing Google or Outlook events preserves unchanged times, time zones and structured meeting locations. Outlook rooms and addresses remain available to edit in Outlook.
- The January portion of an overnight New Year’s Eve event can be tapped and edited from the correct year.
- After an event moves, the mobile calendar follows the saved date. Google and Outlook edits now check for stale or incomplete replies before showing a successful save.
- Reversing a pinch during a zoom keeps the month, week and day columns under your fingers.
- Search finds earlier and later events from your saved calendars. Opening a result jumps to its date even when the year is outside the toolbar menu.
- The event grid and invitations agree across daylight saving changes. The mobile editor flags local times skipped when clocks move forward.
- All-day trips and repeating events that cross New Year’s Day stay visible in January. Opening either end shows the full date range and edits the same event.
- Today, new event dates and the current-time marker follow the calendar’s selected time zone. Zooming in on a narrow week keeps the focus on a visible day.
- External calendars keep events from separate date ranges even when copies arrive out of order. Calendar accounts shows gaps and the oldest refresh date.
- Sync status now shows the last successful iCloud fetch for this calendar and account, warns when downloads or uploads fail, and retries pending changes on manual refresh.
- An overnight event of up to 24 hours stays on the hourly timeline when imported from an .ics file, even when it crosses New Year’s Eve.
- Apple Calendar imports now include all-day events. Invalid or truncated iCalendar feed responses leave the last good calendar visible.
- Calendar creation, renaming and removal queue up even before iCloud finishes signing in. A delayed receipt can no longer clear a newer calendar change.
- If the signed-in iCloud account changes, sync pauses to protect local edits and device-only credentials. Signing back in to the original account resumes sync.
- Pending item edits and deletions survive a restart, a calendar switch or an incoming iCloud update during a save. Undo retains other devices’ changes.
- Large incoming calendar batches merge by ID in one pass, with duplicate changes applied once.
- Today’s column stays visible on phone launch even in the middle of a month.
- Clicking the “now” marker centers the time shown on your calendar, even when the Mac is in a different time zone.
- On a new device, MagnifiCal waits for the calendar list to finish downloading and keeps your iCloud Main calendar available.
- Development installs on iPhone and iPad keep test edits separate from your TestFlight calendars.
- Today keeps the current hour in view when you zoom in from the bottom of a year. Folding or resizing during an unfinished swipe cancels that swipe.
- The week label and weekly note now follow the middle of a three- or five-day window, and Day shows the week that contains its date.
- MagnifiCal Preview opens after an incremental build even when only the revision label changed.

### Improved
- Returning to the app on iPhone or iPad no longer scans every calendar or writes a diagnostic report to Files.
- On iPad, open the dashboard alongside your calendar when there is room. Rotation and window resizing preserve your date, time and zoom level.
- Refreshing large Google, Outlook and subscription calendar copies takes less time, including meetings that span midnight.
- On iPhone and iPad, dashboard headings, tabs and date controls now follow your text size. Year, month and week are easier to tap, and note actions stack in narrow windows.
- Swiping and pinching on busy calendars reuse month layouts and time zone labels, reducing repeated work during motion.
- The mobile app supports higher refresh rates on ProMotion iPhones and reports its actual version and build in Settings.
- Phone and iPad benchmark scenes now generate synthetic data locally, keeping private calendar fixtures out of app bundles and making the simulator build reproducible from public source.
- On iPhone and iPad, events copied from another device show their calendar, location, complete date range and whether the original is editable here.
- Calendar events without editing access show Check access on Mac, iPhone and iPad.
- Checking a task on a busy dashboard now updates only the affected notes and projects.
- Open MagnifiCal Preview directly from Finder or use `scripts/preview-mac.sh --open`. The preview keeps its own preferences and always starts with a fresh sample calendar.
- Toggling a task in a large dashboard updates the affected note and project rows immediately, with less work on the main thread.
- On iPhone and iPad, pull past the last day, week or month to continue into the next one. Pull the other way to go back across the same boundary.
- Short calendars in landscape and tabletop mode show more of the day while keeping all four all-day rows.

## [0.6.0] — 2026-10-15

### Improved
- Assistant bubbles select as ONE continuous text: a message containing paragraphs, lists,
  and code fences used to stop the selection at every block (SwiftUI text selection is an
  island per text block) — each bubble's markdown now renders in a single selectable text
  view, so a drag covers the whole message, and TRIPLE-click selects the entire message
  (double-click still selects a word) — sent bubbles too. Selection washes match each
  bubble: accent over the assistant's gray, translucent white over the sent bubble's accent
  fill. Bubble look, placement, and animations are exactly the familiar ones. (Cross-MESSAGE
  selection via a single-document transcript was tried and rolled back in favor of bubble
  fidelity.) Expanding a tool chip no longer squeezes every bubble's text into a narrow left
  column — layout probes during the expansion animation were left behind as the live wrap
  width; measurement now runs on a scratch layout stack and the real text always wraps at
  the bubble's actual frame. Tool chips keep ONE footprint collapsed and expanded (340pt,
  centered, same corners, trailing seconds + chevron), so the expansion animates pure height
  instead of jumping between a small leading pill and a centered card.

### Added
- Conversations run CONCURRENTLY: switching chats in the AI window no longer cancels the
  outgoing run — it keeps thinking in a session pool (ask in one thread, switch, ask in
  another; both answer), and re-selecting a running conversation rebinds its live transcript,
  typing bubble and queued messages intact.
- The AI window's sidebar shows each conversation's live status at its right edge: a spinner
  while a run is answering there (in the window or the quick callout), and an accent unread
  dot when AI activity landed while that transcript wasn't visibly open — cleared the moment
  you open it. ⌘O from the quick callout now opens the window with the sidebar revealed, and a
  fresh chat (not yet saved) shows as a selected "New Chat…" placeholder row at the top.
- Message queueing while the assistant is thinking: typing into the composer mid-run turns the
  Stop button into "send & queue" (the up-arrow with a small queue badge) — queued messages
  show as sent bubbles wearing a rotating inset dashed ring, several can stack up, and they
  all go out the moment the current answer ends. Esc with the caret in the composer stops the
  current run and sends the queue immediately (the Stop button does the same); an idle Esc
  still just closes the callout.
- iMessage-style time separators in assistant transcripts: a centered "Today 2:34 PM" /
  "Yesterday …" / weekday / date label appears above the first message and wherever more than
  an hour passed since the previous one, so reopened conversations show when each burst happened.

### Fixed
- The assistant no longer advertises "planned modules": its prompt enumerated not-yet-built
  features as a don't-pretend guard, and the model volunteered the list as product knowledge —
  the guard is now generic (tools are the complete surface; decline honestly; never speculate
  about planned features) with no roadmap to leak.
- ⌘O while the quick AI callout is mid-answer no longer loses the response: the window opened
  on a store snapshot while the run kept finishing in the callout's own session — invisible to
  the window. The window now mirrors the in-flight typing bubble (composer held), and any
  session showing a conversation refreshes when a peer session persists it, so the answer
  lands wherever you're looking.
- The event right-click callout flips to the LEFT of the event when there's no room on the
  right (screen-measured): AppKit's own edge flip kept the right-edge anchor and planted the
  menu on top of the event with the caret on its right border — now the anchor moves to the
  box's left edge and the popover opens leftward, caret pointing right at the event.
- Calendar names are unique now: creating/renaming suffixes a colliding name ("Main 2"), a
  cloud-synced calendar whose name collides with a local one is suffixed on arrival
  (display-side; its cloud name is untouched), and an already-duplicated list heals itself on
  launch — two indistinguishable "Main"s (the bootstrap default beside an adopted cloud
  primary) can no longer sit side by side in the switcher.

## [0.5.0] — 2026-10-01

### Added
- Note attachments (P0, docs/attachments-design.md): paste or drag files/images into any note
  editor — they land in a deduplicated content-addressed store and the note gets a
  `![@kind:name](ccfile:…)` token (highlighted as a pill in the editor). The preview renders
  content cards (≤480pt): images inline (GIF badge), PDFs as their first page, and
  .txt/.json/.md/.js/.c as syntax-highlighted snippets; other types show a metadata card;
  consecutive attachments flow into a responsive ≤3-column grid. Same file attached twice
  stores once.
- Attachment cards have a real right-click menu (was the generic text menu): Open,
  Quick Look, Copy File, Reveal in Finder, "Show in Attachment Browser" (opens the browser
  scrolled to that file's row, briefly highlighted), and "Remove from Note" (deletes the
  token's line from the source; the file itself stays in the store until the sweep).
  Right-clicking selects the card first, so the ring shows what the menu acts on; file
  actions gray out on still-syncing cards. Every item carries its icon, like the system's
  own menus.
- Attachment cards reach full type breadth (P4): every source language self-renders
  syntax-colored (.rs .go .py .jl .swift .java .kt .rb .sh .sql .tex .css .html — Quick Look
  can't thumbnail bare source at all), .csv/.tsv render as a real table (header row + grid
  lines), Office/RTF/iWork files show their actual first page (rendered asynchronously via
  Quick Look, cached on disk; a brief "rendering preview…" card on first sight), and any
  other text-like type gets a plain monospace content card — only genuinely opaque binaries
  keep the icon metadata card. Code fences in notes gain the same new languages.
- Attachment lifecycle (P3): backups now carry attachments — exporting a `.mgc` packs every
  file the calendar's notes reference (web-compatible `attachment` table + `files/` entries),
  and importing restores them hash-verified; older backups import exactly as before. Unused
  files clean themselves up: once a day, files no note has referenced for over 7 days are
  reclaimed automatically (the grace period keeps undo and in-flight sync safe), with a
  "Sweep Attachments Now" button under Settings ▸ Developer.
- Attachment Browser (File ▸ Attachment Browser, or Settings ▸ Developer): a file browser
  over the attachment store — every imported file with type/size/date, everything that
  references it (the reverse index, computed live from the notes across all calendars),
  unreferenced blobs flagged orange, still-syncing tokens shown as waiting rows, and
  reveal-in-Finder per file. Each reference has a "show in calendar" jump that flies the
  main window to the referencing event or dated note, and unreferenced files can be
  removed — per file or all at once — with a confirmation.
- Attachment cards are resizable: select a card and drag its bottom border, right border, or
  bottom-right corner (each shows the matching frame-resize cursor: ↕ / ↔ / ↘) — three size
  classes stepped by drag distance from the grab point (small 170×105 · medium 340×140, the
  default · big 480×240) with an ease-out morph, committed to the source as a `size:small|big`
  token in the name
  (`size:sm/md/bg` accepted; medium is the unwritten default). Preview panel only; grid cells
  stay uniform.
- Attachments sync via iCloud (P2): each calendar's zone carries NoteFile records — the blob
  as a CKAsset plus its hash/name/type — uploaded when a note in that calendar first references
  a file and deleted when the last reference leaves (the local copy stays); inbound blobs are
  hash-verified before storing. A token whose blob hasn't arrived shows a "waiting for iCloud…"
  card that turns into the real thumbnail the moment the asset lands. The iPhone renders
  attachment cards in its note previews (images inline, others as icon rows) — tap for the
  system Quick Look. NOTE: the new "NoteFile" record type must be deployed to the production
  CloudKit schema before shipped builds can sync attachments.
  **space** opens the system Quick Look panel (zooming out of the card, titled with the real
  filename — the Finder loop), **⌘C** copies the actual file (display-named, so a Finder paste
  yields "proposal.pdf"), double-click opens it in the default app, Esc deselects; files can
  also be dropped straight onto the PREVIEW pane (tokens append to the note).

### Improved
- Filter by Tags: the popover lists EVERY tag (the top-10 cap was an app-menu-era limit) in a
  vertical scroll, most-used first, displayed lower-case with case variants merged into one
  row; rows breathe a little more.
- The `#` tag autocomplete in every markdown editor suggests each tag once, in its canonical
  lower-case form — "Work"/"work" no longer appear as two options (typing "#Wo" still matches;
  the inserted tag is lower-case).
- The deadline quick-add "+" is shadow-free in both states: the permanent drop shadow and the
  hover accent glow smudged the day column's edge — now just the flat circle, ring, and plus.

### Fixed
- File drops no longer depend on where the drag entered the window: macOS picks ONE drop
  destination when a drag crosses into the window and sticks with it while the cursor stays
  inside its frame — and the invisible window-wide .ics target could win that pick and hold
  the whole session hostage, so note drops worked or silently died depending on view level
  and entry point. All file drags now land in one window-wide router that re-routes every
  mouse move to the right target (the open drawer's note editor/margin/preview first, then the dated-note panels', then .ics import; panels covered by an open drawer are never targets), with the routing narrated to the log for future field debugging.
- Office/spreadsheet cards no longer stick on "rendering preview…": the finished page
  raster landed on disk but the preview's rebuild key never changed, so the placeholder
  card was never recomposed — thumbnail arrival now bumps the same repaint key a syncing
  blob's arrival does, and the page appears the moment it's rendered.
- Files dragged out of Mail, Outlook, browsers, or Photos now attach: those drags carry a
  file PROMISE instead of a file URL (an .xlsx from an email being the classic case), and
  every note drop target only read URLs — the drop was silently refused. All three targets
  (editor line, editor margin, preview pane) now accept promises too: the file is received
  in the background and its token lands at the drop point when ready. Finder drags are
  unchanged.
- Deleted events can no longer resurrect via the dev build: Debug and the shipped app shared
  one local store while syncing to different CloudKit ENVIRONMENTS, so the dev environment's
  stale copy re-adopted deleted items into the shared store and the next shipped run re-offered
  them to production. Debug builds now use their own data root (Application
  Support/CalendarKit-Dev) — dev sessions can never touch the production store again.
- A pinch zoom can no longer stick halfway between views: a scroll or click landing inside the
  release settle (including the phantom scroll a pinch lift-off can emit) cancelled the settle
  and froze the zoom mid-glide — a safety net in the frame clock now resumes the settle the
  moment everything is quiet.
- The AI assistant's clock can no longer go stale: the system prompt (now carrying the current
  TIME, not just the date) regenerates on every request — including resumed "Continue"/"Allow"
  runs whose stashed transcript previously pinned it to hours earlier — each user message
  carries a send-time stamp so the model can reason about elapsed time across a long
  conversation, and get_screen_state reports the live clock too.

## [0.4.1] — 2026-09-16

### Added
- Band events cross month boundaries: dragging a band in the year view slides it CONTINUOUSLY
  across month rows (straddling positions included — e.g. Jul 30 – Aug 2), and resizing an edge
  can extend into a neighboring month; the band renders one bar per month row it touches, with
  square seams at the boundary. Creating a band by dragging crosses it too (the lane stays the
  anchor's), as do keyboard nudges/resizes, batch moves, paste, and the drawer's
  date pickers (all bounded by the year); todo due-dates, ICS export,
  backups, and the assistant all report the true end date.

### Fixed
- "libirabu" no longer appears in any user-visible string: imported events' managed-note
  markers are now `magnifical:import:*` (notes stored under the old marker still parse, and
  re-sync upgrades them in passing), backup manifests are stamped "magnifical", the not-a-backup
  error and the dev shell's calendar-permission prompt say MagnifiCal, and the internal
  clipboard type was renamed. On-disk/iCloud/Keychain identifiers keep their historic ids —
  they're invisible and renaming would orphan existing data.

## [0.4.0] — 2026-09-11

### Improved
- The edge "now" tag is a click target: clicking it glides the timeline so the current time
  sits centered, with a mild hover effect (stronger tint/border, slight scale) and the
  pointing-hand cursor.
- Deadline edge mini pills too: clicking one glides the timeline so that deadline's hour sits
  centered, with the same hover affordance (hand cursor + mild pill highlight).
- Edge-chrome click priority: when a "now"/deadline tag overlaps an event's edge card (or each
  other), the tag wins — now first, then the deadline pill, then event cards — instead of the
  click gliding to the overlapped event.
- The big CURRENT TIME / deadline labels morph CONTINUOUSLY into their edge mini tags: over the
  last 28px before the line leaves the viewport the pill shrinks toward the mini's size/shape
  (text fading out, "now" fading in), so the handoff at the edge is seamless — scroll-driven,
  like the event edge cards, never a timed animation.
- Day view: pinching OUT over the timeline always scales the hour height, at any pinch angle —
  there's no deeper view to zoom into, so the gesture's direction decides (latched from its
  first movement); pinching in still zooms out to week, and week/month keep the angle rule.
- Time ticks densify with the timeline's hour height: past the midpoint of the scale range a
  label every hour (was always every 2), past 90% half-hour ticks + labels appear too.

### Added
- Right-click a TODO panel row ▸ Edit: the row's text swaps to an inline input in the note
  editor's exact face (Menlo + the same markdown highlighting), editing everything after the
  "- [ ] " prefix in the source line — the checkbox stays live and the row keeps its selected
  dressing (wash + bar + indent) while editing; Return or click-away commits, Esc cancels.
- TODO rows are selectable: mouse-down selects instantly — a content-hugging light accent wash
  with a left accent bar (the event box's selected-bar language) and a slight content indent;
  shift+click multi-selects, and jumping to the source now takes a DOUBLE click; hovering a
  selected row deepens its wash instead of the grey hover; the checkbox never changes the
  selection, and checking a row inside a multi-selection checks/unchecks the whole selection
  at once. Clicking anywhere else — panel empty space or the calendar — and switching to the
  PROJ/NOTE tab deselect. TODO selection and calendar item selection are mutually exclusive:
  picking one drops the other, so Enter always speaks to the system you're in.
- Enter with exactly one selected TODO row opens the inline row editor; row edits and
  multi-selection checkbox sweeps land in the calendar edit history — ⌘Z/⇧⌘Z undo/redo them
  (while the editor is open, ⌘Z stays the field's own text undo).
- ⇧Enter with a selected TODO row adds a sub-item directly under it (above existing children,
  one indent deeper); ⌘Enter adds a SIBLING at the same level, below the item's whole subtree
  (its children stay attached), and the list glides the new row into view when it lands far
  down. Both open the inline editor with the "work on..." placeholder selected — type to
  replace it, Enter to keep it, and Esc cancels the creation entirely (the row vanishes, no
  undo residue). A committed creation is one ⌘Z step; top-level siblings get their created:
  stamp.
- Delete with selected TODO rows asks first — the confirm names the line's home ("from event
  “X”" / "the daily note on 2026-09-12" / the weekly/monthly note), a multi-selection confirms
  as a count — then removes the source line(s) as one undoable edit (row-menu Delete gets the
  same source line + undo).
- A dashboard toggle button in the toolbar, left of Today (the right-sidebar glyph: hollow
  window + filled right half, accent-tinted while pinned) — ⌘B's button form, toggling the
  pinned weekly/monthly dashboard; shown only at month/week zoom.

### Fixed
- Hovering a deadline label now reads as real Liquid Glass, like hovered events: the pill's
  opaque base fades away under the established glass (it was permanently blocking the frost),
  and snaps back on un-hover; the edge mini pill gets the same treatment.
- Where a deadline overlaps a timed event, the pointer now picks the DEADLINE (hover, click,
  and cursor shape) — the label/line draws above the stickers, so it's what you see; events
  previously stole the hover in the overlap.
- Deadline labels render ABOVE the gutter time ticks (day view puts the label over the left
  gutter): the pills moved into the above-chrome layer with the CURRENT TIME tag, so their
  glass frosts the "8:00" labels instead of the labels drawing crisp across the pill.
- The inline TODO row editor rendered as an empty box with a stray caret at the right (a
  zero-width text view — nothing ever drew); the text now renders, sizes to the row, and pans
  horizontally as you type.
- Click-away now actually closes the inline TODO row editor, committing the edit: it only
  committed on focus loss, and clicking empty space (panel or calendar) moves focus nowhere —
  the editor watches for any click outside its box; the click still does its normal job
  (select a row, toggle a checkbox, deselect) afterwards.
- Clicking the empty space to the RIGHT of a todo row now deselects: rows reported full-width
  frames to the click-away test, so that area counted as "on the row" — the test now uses the
  content's true footprint (right-clicks still open the callout anywhere along the row).
- PROJ quick-add no longer shuffles the page: adding an item adopts the write into the frozen
  project ordering (splicing the new row on top of ITS project) instead of re-scoring and
  reordering every project under your cursor; the order still refreshes on tab re-entry or an
  external data change.
- The deadline edge mini pill keeps the FULL label's side through the big↔mini morph — it
  recomputed the default left/right rule while the full pill sat on its solver-assigned side,
  so the tag could jump sides at the handoff while scrolling; the side now only changes when
  the label layout genuinely re-solves (paging left/right, month or deadline-set changes),
  and then both forms change together.

## [0.3.4] — 2026-09-10

### Improved
- The timeline-edge deadline quick-add "+" lights up in the accent color on hover — accent ring
  and plus over a solid near-background accent tint — instead of darkening its edge.

### Fixed
- Todos written by the AI assistant (daily notes, event notes, new events) now
  get their `created:` stamp - the same post-processing a manual edit session runs on
  close never covered AI writes, so AI-added items had no creation date.
- Right-clicking a TODO/PROJ row: the menu appears instantly and Delete no longer freezes the
  app. The callout popover was presented from inside the per-frame dashboard carousel, whose
  ticking position modifiers re-anchored it every frame (an AttributeGraph cycle — seconds-slow
  menu, and a live-lock when Delete's full-window blur hit the dismissing popover); it now
  presents from stable window-root content, exactly like the event callout.

### Added
- A near-vertical trackpad pinch (axis steeper than a tunable cone) over the week/day timeline now
  scales the timeline's hour height — same knob as the edge scale bar, anchored on the hour
  under the fingers — while any other pinch still zooms between views.
- Deadlines scrolled out of the day/week/month timeline leave an edge indicator (like timed
  events' edge cards): a thin line hugging the top/bottom edge with tiny solid end dots, plus
  a small empty pill — the deadline label's shape (rounded corners, side border, caret), fixed
  size, no text.
- The current-time line gets the same treatment: scrolled out of view, it leaves a thin accent
  line at the edge (tiny solid dots) with a small "now" tag — the CURRENT TIME pill's chrome at
  a fixed mini size.

## [0.3.3] — 2026-09-04

### Added
- iPhone: Apple Calendar import — Settings ▸ MagnifiCal ▸ "Import from Apple Calendar"
  brings every calendar on the phone (iCloud, Google, subscriptions) into the calendar as
  read-only events, matching the Mac's import; notes and local copies made on the Mac
  re-attach to the same events.

### Fixed
- Sync can no longer wedge itself: failed sends that can never succeed (foreign-zone
  leftovers, cross-environment tags, server-rejected records) are pruned from the queue
  instead of retrying forever — the retry storms that throttled the container and blocked
  every edit behind them are gone.
- Every send logs an honest summary ("sent: N saved, N deleted, N failed"), and note-sync
  carries permanent breadcrumb diagnostics (dnote[1…6]) so a stuck edit names its dead link.


## [0.3.2] — 2026-09-04

### Fixed
- Daily/weekly/monthly notes now sync (new DailyNote iCloud record type) — they had no
  record type at all, so the phone's NOTE tab and note-sourced todos were always empty.
- Sync self-heals cross-environment change tags (unknownItem re-offers instead of a
  silent permanent drop) and logs successes, give-ups, and a per-calendar store census
  (Settings ▸ Developer ▸ Log Store Census) for systematic device diffing.
- Dragging a deadline by its label pill moves the moment line WITH the pill again — the line's
  canvas never re-recorded during a label drag (its inputs were read inside the draw closure,
  invisible to SwiftUI); it now invalidates exactly when a deadline or its activation changes.

### Improved
- iPhone: month swipes settle with real UIKit paging physics — the slow-crawl settle at the
  end of a flick is gone.

## [0.3.1] — 2026-08-20

### Added
- iPhone: the dashboard drawer — the Mac's TODO / PROJ / NOTE panels as a read-only bottom
  sheet (checklist toolbar button); scope follows the zoom level.
- iPhone: configuration lives in Settings ▸ MagnifiCal (frame-rate HUD, calendar switching,
  version); the toolbar Menu button is gone.
- Settings ▸ Developer ▸ "Push Everything to iCloud" — re-offers the active calendar + the
  calendar registry to the server (recovery for a never-populated production environment).

### Fixed
- iPhone: a fresh install now adopts the primary cloud calendar instead of rendering the empty
  bootstrap default forever, and Debug phone builds read the PRODUCTION CloudKit environment
  (where the shipped Mac app's data lives).
- Cloud sync logs its lifecycle and failures (subsystem dev.magnifical.calendar, category
  cloud) — fetch/send errors were silently swallowed.

### Improved
- iPhone: compact breadcrumb ("2026 › Aug › Wk 4 › 19").
- Improved: the app is ~12MB lighter. Tutorial demos are compact mp4 clips now (sharper
  AND smaller than the old GIFs), and the Help browser's demos/screenshots stream from
  GitHub on first view (cached locally, pinned to the release) instead of shipping in
  the bundle. Also fixed: the dark-theme markdown-notes tutorial slide was a broken
  4KB stub - re-recorded.
- Improved: the menu-bar item is now a calendar (not the AI sparkles), with "Open
  MagnifiCal" on top and a new "Past Conversations" that opens the chat with the
  conversations sidebar revealed.

## [0.3.0] — 2026-08-19

- Added: Help ▸ What's New — the changelog in its own window, each release's entries
  formatted with Added/Improved/Fixed badges (curated in Changelog.swift).
- Added: the Welcome tutorial's dashboard-tour slide is recorded (light + dark); demo
  recordings no longer inherit this device's dashboard prefs (deterministic scenes).
- Improved: the pinned monthly dashboard opens wider by default (0.25 → 0.32 of the
  window; a width you dragged yourself is kept).
- Added: per-subscription default colors for Google/Outlook feeds — a swatch dropdown on
  each Settings row, palette-cycled on subscribe; changing it re-colors the feed's
  imported events you haven't individually recolored (and imported all-day bands now
  honor color choices at all).
- Improved: fully native — removed the retired web-based note editor and its ~3MB of
  bundled JavaScript (smaller app, one less rendering stack).
- Fixed: typing in a note — especially a `#tag` — no longer gets laggier with every
  character. Each keystroke was re-parsing the note's tags and invalidating the display
  caches + the autocomplete index (a full rescan per keypress); the tag cache now settles
  once, ~0.35s after typing pauses.
- Fixed: a line beginning with a `#tag` (no space after `#`) no longer renders as a huge
  heading in note previews — it chips as a tag, matching CommonMark and the editor's own
  highlighting. Real headings (`# Title`, with the space) are unchanged.
- Changed: tags are markdown now — type `#tag` anywhere in an event's note (a space after
  `#` still makes a heading); the drawer's separate Tags UI is gone. Existing tags migrate
  into the notes as `#tokens` automatically (illegal characters become `-`), previews keep
  rendering them as chips, and search/filter/dashboards keep working (the old tags field
  lives on as a cache recomputed on every note save).
- Week/day timelines: events scrolled out of view now hold as small cards pinned at the
  top/bottom edge — event color + accent bar, stacked Apple-Calendar-style as a staircase
  (nearest event tallest and innermost, up to 3 per day column), morphing smoothly with the
  scroll; clicking a stack scrolls the nearest hidden event back into view.
- Fixed: with two note editors open (e.g. the dashboard notepad and an event's note in
  the drawer), Cmd+S could save the editor you weren't typing in - it now saves exactly
  the note holding the cursor.
- Fixed: the Help browser's "Projects & Gantt charts" / "How tokens show up" screenshots
  and the tutorial's AI-assistant recording were stale or mis-captured (wrong tab, a grey
  veil, an interrupted take) - re-captured from the scripted scenes in both themes.

## [0.2.0] — 2026-08-10

- Added: the direct (Developer-ID) build updates itself via Sparkle — App menu ▸
  "Check for Updates…", plus a daily background check against the GitHub releases
  appcast. (Mac App Store builds will exclude Sparkle.)
- Fixed: event marker symbols (recurring/promoted/AI/imported) no longer overflow small event
  boxes — markers that don't fit are dropped, and boxes too small for the row hide it entirely
  (month bands re-center their title when the row hides).
- Added: dashboard TODO layering — each dashboard (daily/weekly/monthly) can choose which
  sources feed its list (event notes / daily / weekly / monthly notes), which collections show,
  and whether deadlines display; configured via a ⚙ cog (bottom-right of the TODO panel) or
  right-click in the list, both popping the same native menu. Defaults: each scope collects
  down to its own granularity (daily skips weekly/monthly notes; weekly skips monthly).
- Improved: the Batch Rename panel is now properly modal — the calendar behind it is blocked,
  Esc cancels from anywhere (reverting the live renames), and the panel has explicit
  Cancel / Rename buttons (Cancel restores the original titles).
- Improved: note preview task checkboxes now match the dashboard TODO list exactly (same custom
  rounded box + accent check), checked items strike through (text only — badges and sub-items
  stay legible), and ticking a box in preview stamps/strips the `done:` time exactly like the
  dashboard toggle. Static note previews show the same done styling.
- Added: project event boxes — a band event whose note (or a recurring band's "This Event"
  occurrence note) carries a bare @project:name line now charts on that project's timeline as a
  rounded region spanning all task tracks over its dates, with the event's name along its top
  edge (clickable to open the event); the box is pointer-transparent so task rows stay usable.
- Fixed: a recurring event's "This Event" (per-occurrence) note was broken twice over — typing
  in This Event scope silently edited the All Events (series) note instead (a stale editor
  binding), and occurrence notes were missing from the CloudKit record mapping so any that WERE
  saved got wiped by the next sync echo. Both fixed; per-occurrence notes now save, preview,
  and round-trip through iCloud correctly.
- Fixed: hover-cursor flicker over events (grab hand fighting the default pointer), worst in
  year view right after launch — the invisible dashboard WebView kept its own mouse tracking
  alive; it is now truly hidden whenever faded out, including at launch.
- Fixed: deleted events could resurrect after a while — records from OTHER calendars' CloudKit
  zones (e.g. migration leftovers) merged into the active calendar on every fetch, while deletes
  only ever targeted the active zone. Inbound sync now filters to the calendar's own zone and
  fetches are zone-scoped. Settings ▸ Developer gains "Prune Orphaned iCloud Zones…" to delete
  the leftover zones (with confirmation; registered calendars and the registry are never touched).
- Fixed: weekly/monthly "TODOs this week/month" no longer list a nested sub-task as an
  isolated row — a qualifying sub-item promotes its parent, which renders with its full
  subtree (same rule as the daily dashboard), deduped against "Completed this week/month".
- Fixed: the daily NOTE tab could wedge showing the static preview with the toggle stuck on
  "Editor" (Enter/⌘-click dead) after an interrupted fly-to-today — an interrupted zoom left the
  zoom level a hair off its resting value and a bit-exact gate never mounted the live editor.
  Interrupted zooms now settle on the level, the gate is tolerant, and a panel render error can
  no longer wedge the dashboard pipeline (contained + logged instead).
- Added: gutter auto-hide — in month/week view with the dashboard pinned, when the window gets
  too narrow the month-name/track sidebar slides off-screen left (animated), giving the calendar
  and dashboard its width back; it slides back in when space allows or the dashboard unpins.
- Improved: the delete dialog is now systematic across every case — promoted lane bars offer
  "Remove from Lane" (the default) alongside delete/hide; imported recurring events gain
  "Hide Occurrence" next to "Hide Series"; a recurring event's first occurrence no longer shows
  the redundant "This & Future" (≡ delete series); and an already-hidden imported event offers
  "Unhide" instead of a dead-end notice.
- Fixed: clicking a note-sourced TODO row now reliably lands in the note editor — it navigates to
  the note's day/week/month, opens the dashboard's NOTE tab, and leaves the editor focused in edit
  mode with the clicked line selected. Previously the landing's "note has content → preview"
  default flipped the editor back to preview right after the jump (losing focus + selection), and
  the focus itself raced the travel on a timed retry. The focus is now a callback that fires the
  moment the target note's editor mounts (the end of the fly-to animation) and is dropped if the
  jump is superseded first (tab switched away, preview toggled, or the flight interrupted).
- Improved: PROJ panel loading no longer lags — task ranking computed scores inside the sort
  comparator (~90ms release / several× that in debug on a busy year, on the main thread at every
  tab open), and all chart/score date math went through Foundation's Calendar (~6.6µs per call,
  under every bar, tick, and axis label). Scores are now computed once before sorting and day
  arithmetic is pure integer math (~100× faster, golden-tested against Calendar). The full-note
  tokenize that feeds the TODO/PROJ panels now rebuilds on a background queue (serve-stale caches,
  serialized publishes) instead of hitching the main thread after edit/sync bursts, and the launch
  prewarm — previously only active in demo mode by accident — warms both feeds on every launch.
- Fixed: .ics import no longer shifts Outlook/Exchange events by the device's UTC offset (the
  consistent "-4h" bug). TZIDs now resolve through a full chain — IANA names, Windows zone names
  ("Eastern Standard Time" → America/New_York, the complete CLDR table), the file's own VTIMEZONE
  rules (seasonal offsets), Mozilla-style path TZIDs, and embedded "(UTC±HH:MM)" offsets — and an
  unresolvable TZID now keeps the sender's wall clock (floating) instead of silently assuming UTC.
  Also: quoted property parameters parse correctly, DURATION is honored when DTEND is absent, and
  STATUS:CANCELLED stubs are skipped. Applies to both file import and Google Calendar feeds.
- Fixed: typing in a dashboard notepad no longer flickers or loses text, and ⌘S no longer makes
  the rendered preview blink old text — the coalesced data round-trip (keystroke → engine →
  dashboard JSON push) runs a few keystrokes behind the editor, and the editor was adopting those
  stale echoes, wiping the newest characters (for good, when more typing raced the revert). Every
  edit post now carries a sequence number that the engine echoes back inside the payload; the
  editor refuses any payload older than its own latest edit. Genuine external rewrites (checkbox
  toggles, undo, cloud sync) arrive caught-up and still sync in.
- Improved: jumping to a MONTHLY note (todo row / gantt title click) while already in month view
  now animates — a fast month-pagination glide toward the target month instead of an instant snap.
- Fixed: todo-row jumps from month/week view now reliably finish on the NOTE tab with the editor
  focused and the clicked line selected — the tab switch happens on LANDING (a new land callback
  for week/month jumps, and the day jump's landing now fires outside the render pass), so the
  "leaving day view resets to the TODO tab" rule can no longer clobber it mid-flight.
- Fixed: closing the calendar window and reopening it no longer loses the view position — month
  view snapped back to January and week view to the month's first week (day view would have
  snapped to the 1st). The recreated invisible pager scroll views reported their initial offset 0
  into the engine before being positioned; they now stay read-only until the first engine→pager
  sync has been applied.

## [0.1.0] — 2026-07-21

Baseline release — first versioned build, covering everything to date:

- Full native calendar: year/month/week/day zoom levels with continuous gesture navigation,
  timed events, multi-day bands, deadlines (with origin timezones), recurrence, promotion to
  band lanes, and full keyboard control (⌘K guide).
- Daily/weekly/monthly dashboards: TODO index over event + daily/scope notes (nested sub-tasks
  with folding), upcoming deadlines, per-scope markdown notes with live editor.
- Markdown notes: CodeMirror editor with task lists, Tab/⇧Tab nesting, todo token DSL
  (`due:` `start:` `p:` `followup:` `done:` `created:` `project:` `#tag` `@entity`), session-end
  `created:` stamping, frosted-glass previews.
- Apple Calendar import (EventKit), .ics import/export, iCloud sync (CloudKit, local-wins),
  multiple calendars, notifications with per-kind preferences.
- AI assistant (read/nav tools + calendar CRUD), event search, tag filtering, Performance Mode.
- iOS read-only companion app over the same CloudKit container.
