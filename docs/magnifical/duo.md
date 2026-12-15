# MagnifiCal on iPhone Duo · design review

[Open the interactive study](duo.html) in a browser. Select a meeting, change its note, then switch poses. The controls exercise continuity with fictional content. The layouts are proposals, with representative proportions and an exaggerated fold gap. This is separate from shipping Swift code.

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

### Implementation and acceptance

- Use the available window, size classes, safe areas and the system's active division region. A regular-width iPad and an open Duo may have similar bounds. Width alone cannot signal a fold. Avoid a permanent seam. Never use a guessed hinge angle or hardware identifier to route content.
- Use native controls where they adapt automatically. For the custom canvas, split at the actual region in view coordinates. Render each event fully on its side. Keep side controls clear of asymmetric insets, the camera and system gestures. Keep 44-point targets, Dynamic Type, VoiceOver, reduced motion and keyboard access.
- Replay outer → open landscape → book → flat → portrait → tabletop → outer while inspecting an event, editing a note and during a remote change. Check drag cancellation, relayout during a pinch, Split View, light/dark and larger text. No duplicate save, reset to today, lost draft or obscured selection.
- The starting workstation has Xcode 26.6 on macOS 26.5. Duo simulation needs [Xcode 27.1 or newer](https://developer.apple.com/documentation/xcode-release-notes/xcode-27_1-release-notes) and a compatible macOS (26.6 or later for Xcode 27.1). Install the matching runtime in Xcode Settings, then use [Device Hub](https://developer.apple.com/documentation/xcode/managing-your-simulated-and-physical-devices-in-device-hub/) to add iPhone Duo and run MagnifiCalPhoneDebug. Use its fold, open, close and rotate controls, then check on the owner's hardware.

Apple's [Duo design guidance](https://developer.apple.com/design/human-interface-guidelines/designing-for-iphone-duo), [reserved regions](https://developer.apple.com/documentation/uikit/uiview/reservedregion) and [developer walkthrough](https://developer.apple.com/videos/play/tech-talks/111461/) inform these choices.
