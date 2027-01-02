# Toki Agent Guide

> Shared engineering contract for Claude Code, Codex, Antigravity, Cursor, and human contributors working on `Toki`. Keep this file as the single source of truth rather than splitting duplicate `CLAUDE.md` / `.cursorrules` files.

## Project

**Toki** is a lightweight, native macOS menu bar calendar and schedule hub built with **Swift 6**, **AppKit** (`NSStatusItem` + borderless `NSPanel`), **SwiftUI** (`@Observable`), and **EventKit** (`macOS 15.0+`).

- **100% Local & Zero Telemetry**: Reads and writes `EKEvent` and `EKReminder` directly through macOS `EventKit`. Never add cloud accounts, analytics SDKs, or background daemons.
- **Zero External SPM Dependencies**: Compiles cleanly with Apple Command Line Tools (`swift build` / `swift test`) or full Xcode, using ad-hoc signing (`codesign --sign -`).

## Repository Map

- `Package.swift` — Swift 6.0 package manifest (`TokiKit` library, `Toki` executable, `TokiTests` Swift Testing suite).
- `Sources/Toki/main.swift` — Thin executable entry point invoking `TokiBootstrap.run()`.
- `Sources/TokiKit/App/` — AppKit lifecycle (`TokiBootstrap`), menu bar item, lazy floating panels, window focus management (`StatusBarController`), ambient desktop wallpaper widget (`DesktopWidgetController`), dynamic template icon renderer (`StatusItemIconRenderer`), and Carbon global hotkey (`GlobalHotKeyManager`).
- `Sources/TokiKit/Models/` — Pure `Sendable` value models (`CalendarModels`) and CommandLineTools-safe `@LocalState` property wrapper (`LocalState`).
- `Sources/TokiKit/Services/` — Offline lunar almanac, Jean Meeus Ch.25 solar term solver, `holiday-cn` loader (`AlmanacEngine`), async `EventKitService` (with `EKRecurrenceRule`, `EKParticipant` attendees, and subscribed global holiday detection), video conference & Apple Maps extractor (`MeetingLinkDetector`), multi-timezone clock formatter (`MenuBarFormatRenderer`), bilingual natural-language parser (`QuickEntryParser`), GitHub release checker (`UpdateChecker`), and exhaustive 12-language localization catalog (`L10n`).
- `Sources/TokiKit/Store/` — `UserDefaults`-backed `@Observable` preferences (`AppSettings`) and central state/timer coordinator (`AppStore`).
- `Sources/TokiKit/Views/` — SwiftUI floating panel (`PopoverRootView`, `MonthGridView`, `AgendaListView`), standalone event editor (`EventEditorWindowView`), Small/Medium/Large desktop widget views (`DesktopWidgetViews`), and 5-tab preferences (`SettingsWindowView`).
- `Sources/TokiWidgetExtension/` — Native `WidgetKit` (`WidgetBundle` / `TimelineProvider`) Small/Medium/Large macOS widget extension target sharing `TokiKit`.
- `Sources/TokiKit/Resources/Holidays/` — Bundled `NateScarlet/holiday-cn` statutory off-day / workday JSON files (`2015.json`–`2027.json`).
- `Tests/TokiTests/TokiTests.swift` — `Swift Testing` (`@Suite`, `@Test`, `#expect`) verification and geometry regression guards.
- `scripts/build_app.sh` & `scripts/package_dmg.sh` — Local `.app` bundle builder (CoreGraphics `.icns` + `Info.plist` + ad-hoc signing) and `.dmg` packager.
- `.github/workflows/ci.yml` & `.github/workflows/release.yml` — GitHub Actions CI check on push/PR and automated `.dmg` + `.zip` + `SHA256SUMS.txt` GitHub Release publisher on `v*` tags.

## Commands

```bash
# 1. Run unit & layout regression tests (Swift Testing)
swift test

# 2. Build and ad-hoc sign dist/Toki.app (Release)
./scripts/build_app.sh

# 3. Export real rendered PNG snapshots for visual UI verification
./dist/Toki.app/Contents/MacOS/Toki --export-snapshots /tmp/toki-snapshots

# 4. Measure live memory footprint and idle wakeups of running Toki
PID=$(pgrep -x Toki) && vmmap -summary "$PID" | grep "Physical footprint" && top -l 2 -s 2 -pid "$PID" -stats pid,cpu,mem,idlew,power
```

## Load-Bearing Architecture & Invariants

1. **Never Use `@State` Directly in SwiftUI Views (CommandLineTools Constraint)**
   - In `MacOSX27+.sdk` Command Line Tools (without full `Xcode.app`), `SwiftUI.@State` resolves to external macro `SwiftUIMacros.StateMacro` whose plugin dylib (`libSwiftUIMacros.dylib`) is not shipped in Command Line Tools.
   - Always use `@LocalState` (`Sources/TokiKit/Models/LocalState.swift`) for view-local state and `@Observable` / `@Bindable` for shared models so both Command Line Tools and Xcode builds succeed with zero macro errors.
2. **Floating Panel Geometry, Click Toggle & Window Focus**
   - `StatusBarController` uses a custom borderless `NSPanel` (`TokiFloatingPanel`, `level = .statusBar`) triggered on `.leftMouseDown` / `.rightMouseDown`. Do not revert to `.transient` `NSPopover` on `.leftMouseUp` (which suffers from `mouseDown` auto-close / `mouseUp` immediate re-open races and `ViewThatFits` unbounded vertical height blowouts).
   - `AgendaListView` must keep a fixed, stable height (`stableSectionHeight = 200`), and `StatusBarController` hosts `PopoverRootView` inside `TopAnchoredPanelContainerView` with mutually exclusive quick-entry / year-month drawers so switching dates causes zero vertical jump or flicker, locked by `verifyPopoverBoundedIntrinsicGeometry` in `TokiTests.swift`.
   - When opening standard `NSWindow`s (`SettingsWindowView`, `EventEditorWindowView`) from a menu or panel, always close the unpinned `mainPanel` first and re-assert `makeKeyAndOrderFront` on the next runloop tick (`activateAndFocusWindow`) so trackpad/mouse-wheel scrolling works immediately on hover without an extra left-click.
3. **Resource Footprint Red Lines (`< 30 MB` Idle RAM, `0 IDLEW`, `0.0%` Settled CPU)**
   - Unmount `NSHostingView` / `NSHostingController` (`contentView = nil` / `contentViewController = nil`) and unregister `NSEvent` monitors whenever panels and windows close, then call `malloc_zone_pressure_relief(nil, 0)`.
   - In `windowWillClose`, always filter with `!win.isSheet && !(win is NSPanel)` before tearing down primary windows.
   - Keep `HeaderClockStripView` isolated as a leaf view so 1-second clock ticks never invalidate `MonthGridView` or `AgendaListView`. When closed without seconds in the status bar, `AppStore` sleeps strictly until the next `:00.02s` minute boundary.
4. **Full Hit-Testing Sweep**
   - Every `Button` using `.buttonStyle(.plain)` and every tap container containing `Spacer()` must declare `.contentShape(Rectangle())` or `.contentShape(Capsule())` so blank regions never become dead click zones on macOS.
5. **Compile-Time Exhaustive 12-Language Localization (`L10n.swift`)**
   - All user-facing strings live in `L10nStrings` (`Sources/TokiKit/Services/L10n.swift`) across all 12 supported languages: `en`, `zh-Hans`, `zh-Hant`, `ja`, `ko`, `de`, `fr`, `es`, `pl`, `pt-BR`, `uk`, `ru` (plus `.system` auto-detection).
   - Adding a new UI string requires adding a `let` field to `L10nStrings` so the Swift compiler guarantees every language stays 100% complete. Never hardcode single-language UI copy inside `Views/` or `StatusBarController`.

## GitHub Workflow, Review & Release Rules

- **Conventional Commits**: Write clear, imperative English commit subjects (`feat(i18n): ...`, `fix(settings): ...`, `perf(panel): ...`, `docs: ...`, `test: ...`). Keep each commit scoped to a single logical change.
- **Pre-Push Verification Gate**: Before pushing, run `swift test`, `./scripts/build_app.sh`, and `--export-snapshots` (for UI/i18n changes), and perform an independent diff review (`git status`, `git diff`) to ensure zero compiler warnings and no untracked artifacts.
- **Automated Releases via GitHub Actions**:
  - Never commit `dist/` binaries (`.app`, `.dmg`, `.zip`) into Git.
  - Pushing to `main` or opening a PR triggers `.github/workflows/ci.yml` (`swift test` + `./scripts/build_app.sh`).
  - To cut a release, push a semantic version tag (`git tag v0.0.2 && git push origin v0.0.2`); `.github/workflows/release.yml` automatically compiles `Toki.app`, packages `.dmg` and `.zip`, computes `SHA256SUMS.txt`, and publishes the GitHub Release.
