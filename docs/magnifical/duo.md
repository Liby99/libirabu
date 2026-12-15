# MagnifiCal on iPhone Duo · design review

[Open the interactive study](duo.html) in a browser. Select a meeting, change its note, then switch poses. The controls exercise continuity with fictional content. The study uses representative proportions and an exaggerated fold gap. See the [native screenshots and test steps](duo-validation/README.md) for the implementation.

## Carry one calendar across displays

The existing iPhone uses a compact date gutter, scrollable year strips, three-day week, a floating breadcrumb, an event sheet, and a dashboard for tasks, projects and notes. Keep the timeline and highlighted event in place. Change the number of visible days and the presentation of details as available space changes. Preserve the same logical item, occurrence, calendar, visible time, zoom level, dashboard selection, unsaved edits, text selection and accessibility focus.

| Pose | Calendar | Controls and editing |
| --- | --- | --- |
| Outer | One to three days with a compact gutter. Keep all four zoom levels. | Side controls clear of the camera. Open event details or the dashboard as a sheet. In landscape, shorten the list before shrinking touch targets. |
| Inner landscape, open | Use the full uninterrupted canvas and expand the week. | Side controls stay put. Selecting a meeting can reveal an inspector alongside the calendar. Closing it restores the extra days. |
| Inner landscape, partly folded | Book layout. Keep the focused schedule on the leading page, with its own time labels. | The other page holds the selected event, draft or dashboard. Keep the vertical fold clear of text, hit areas, popovers and drag handles. |
| Inner portrait, open | One tall timeline with more hours visible, or more of the year at once. | Bottom controls and an optional lower sheet. Let the canvas span the inactive fold. |
| Inner portrait, partly folded | Tabletop layout. The upper area keeps the selected day or week visible. | Editing and the dashboard occupy the lower area, clear of the horizontal fold. Scroll the editor into view as the keyboard opens. |

**Alternative to compare on hardware.** When viewing an uninterrupted week with no item selected, divide the week into two independently labeled groups at a vertical fold. This shows more days but adds a second time gutter and makes panning and spanning events harder to follow. Start with the calendar plus inspector for the review.

### Top-left date navigation

Use **2026 › December › Week 3** in week view. Day view adds **Tuesday, 15**. The year, month and week remain individual zoom targets. Use the room in the top left to spell out the month and week. Keep the date inside the schedule pane in book and tabletop modes. If space is tight, drop the weekday before shortening the trail. Keep the complete accessible name.

### Implementation and acceptance

- Use the available window, size classes, safe areas and the system's active division region. A regular-width iPad and an open Duo may have similar bounds. Width alone cannot signal a fold. Avoid a permanent seam. Never use a guessed hinge angle or hardware identifier to route content.
- Use native controls where they adapt automatically. For the custom canvas, split at the actual region in view coordinates. Render each event fully on its side. Keep side controls clear of asymmetric insets, the camera and system gestures. Keep 44-point targets, Dynamic Type, VoiceOver, reduced motion and keyboard access.
- Replay outer → open landscape → book → flat → portrait → tabletop → outer while inspecting an event, editing a note and during a remote change. Check drag cancellation, relayout during a pinch, Split View, light/dark and larger text. No duplicate save, reset to today, lost draft or obscured selection.
- The workstation now has Xcode 27.3 on macOS 27.3. Duo simulation needs [Xcode 27.1 or newer](https://developer.apple.com/documentation/xcode-release-notes/xcode-27_1-release-notes) and a compatible macOS (26.6 or later for Xcode 27.1). iOS 27.3 (24C64) is installed here. Select **MagnifiCal QA iPhone Duo**. On another workstation, install the matching iOS simulator runtime and use [Device Hub](https://developer.apple.com/documentation/xcode/managing-your-simulated-and-physical-devices-in-device-hub/) to add iPhone Duo and run MagnifiCalPhoneDebug. Use its fold, open, close and rotate controls, then check on the owner's hardware.

Apple's [Duo design guidance](https://developer.apple.com/design/human-interface-guidelines/designing-for-iphone-duo), [reserved regions](https://developer.apple.com/documentation/uikit/uiview/reservedregion) and [developer walkthrough](https://developer.apple.com/videos/play/tech-talks/111461/) inform these choices.

### Review notes

The owner requested full names in the top-left breadcrumb. The landscape study was reviewed with the event inspector open. The revised prototype keeps a selected meeting, note content and text selection across all five poses in a scripted DOM check. Six test widths and seven transitions per width yielded 42 checks. This verifies the prototype state changes. Both native continuity tests passed on the iOS 27.3 simulator. Camera clearance and reach still need verification on the physical phone.

For the implementation, use [GeometryProxy reserved regions](https://developer.apple.com/documentation/swiftui/geometryproxy/reservedregions(kind:options:layoutdirectionbehavior:)) in the same coordinates as the custom calendar. The frame already includes the system margin. An inactive division can indicate a continuous inner display. An active division must divide the calendar from the dashboard or event details. Native sheets handle their own keyboard and placement. Only simulator UI tests should set the [test device hinge](https://developer.apple.com/documentation/xcuiautomation/xcuidevice/hinge).
