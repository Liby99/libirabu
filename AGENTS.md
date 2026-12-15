# MagnifiCal working guide

Start with [the latest checkpoint](docs/magnifical/STATUS.md) and [the four workstreams](docs/magnifical/README.md). Keep this file focused on durable project conventions. Update the checkpoint when handing off work, including the commits, validation actually run, unresolved issues and the next concrete step. Recheck the current checkout and toolchain before relying on the recorded state.

## Product and code

- MagnifiCal is the active product. The older GridCal README, Research OS plans, web stack and desktop wrappers describe earlier work. Focus on the native app unless asked otherwise.
- `native/MagnifiCalApp` contains the Xcode targets. Its `project.yml` is the source for XcodeGen. Inspect diffs after regeneration, including generated plists, schemes and the project file. Preserve unrelated local changes.
- `native/MagnifiCalKit/Sources` contains CalendarGeometry (pure layout), CalendarEngine (edits, stores, imports and sync), CalendarRender (portable SwiftUI rendering and dashboards), and CalendarUI (Mac-specific UI and assistant). iOS uses the first three layers. Share behavior across platforms without introducing AppKit dependencies into iOS.
- Preserve the continuous year → month → week → day interaction, typography, event styling, glass and motion. Optimize with evidence. A simulator can validate behavior and layout. Measure presentation smoothness on real hardware in Release with [the validation matrix](docs/magnifical/validation.md).
- Support ordinary iPhones and five Duo poses. Review [the Duo designs](docs/magnifical/duo.md) before implementing fold-specific behavior. Use actual safe areas, window geometry and system division regions. Preserve navigation, selection and drafts through transitions. Prioritize both iPad Pro sizes, then cover all supported iPad sizes and window widths.
- Keep iCloud central across devices. The minimum for an account connected on Mac is display of successfully pulled events on other devices without provider setup. Gate provider writes on authorization. Prefer minimal server infrastructure. Follow [the integration design](docs/magnifical/integration.md) for Google, Microsoft and provider-independent invitation mail.

## Safe development and validation

- Keep the owner’s desktop available. Prefer terminal builds and one dedicated, headless QA simulator at a time. Avoid controlling the owner’s mouse, keyboard, app windows or personal simulators.
- See [the test plan](docs/magnifical/TRY-IT.md) for the Mac preview. From the private root, `native/scripts/preview-mac.sh --build-only` prepares an isolated sample app without launching it. The owner can run `native/scripts/preview-mac.sh --open` to try the cached build. Check its revision under Settings → Account. Each worktree has its own cache.
- Use isolated stores and synthetic fixtures. Keep personal calendar dumps, signing material, secret feed URLs and tokens out of commits, bundles, captures and the public tree. Never test by changing real calendars or sending real invites. Keep development and production CloudKit data separate.
- Verify sync under delayed saves, cold starts, duplicate delivery, offline edits, calendar switches, deletions, undo, reauthentication and late upload receipts. Test signed-device convergence separately from local tests. A local-only simulator run cannot verify CloudKit.
- From the private root run `swift test --package-path native/MagnifiCalKit`. For simulators use `xcrun simctl list devices available` and `xcodebuild -project native/MagnifiCalApp/MagnifiCalApp.xcodeproj -scheme MagnifiCalPhoneDebug -destination 'platform=iOS Simulator,id=<UDID>' -derivedDataPath /tmp/magnifical-ios CODE_SIGNING_ALLOWED=NO build`. The same target supports iPad. For macOS use MagnifiCalDebug or MagnifiCalRelease. See [the mobile benchmark guide](native/MagnifiCalKit/bench/PHONE.md).
- For visible changes, add a user-facing entry to Unreleased in `native/CHANGELOG.md`. Keep private engineering notes in this repo.

## Git and release channels

- Inspect `git status --short --branch` and `git worktree list` first. Use separate topic worktrees for independent work. Commit meaningful progress, push topic branches and merge tested changes into private `main`, then push and verify the remote. Bring older branches up to date before editing. Preserve work across restarts.
- Major changes also go to the separate GPLv3 [public repository](https://github.com/Liby99/magnifical), normally cloned at `../magnifical`. It has its own history. Check for contributions and local edits first. Run `native/scripts/export-public-repo.sh <isolated-public-clone>` from the private checkout and review the exact diff. The exporter uses `rsync --delete`. Preserve the public license and any upstream changes. Verify the exported tree builds and tests before publishing the reviewed source.
- A source export does not publish an app binary. Direct Mac distribution uses signed and notarized GitHub Releases with Sparkle. The App Store and TestFlight use Apple's channels. Follow the [distribution guide](native/MagnifiCalApp/DISTRIBUTE.md) and check it against current scripts and settings. Treat version bumps, tags and binary releases as deliberate release work.
