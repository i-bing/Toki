# Toki Roadmap

This document tracks planned features and architectural milestones for **Toki**, prioritized by daily utility while preserving our core engineering invariants (`< 30 MB` idle physical memory, `0` idle wakeups/sec, 100% local privacy, and zero third-party runtime bloat).

## Shipped Highlights

- **v0.0.1**: Native Swift 6 + AppKit (`NSStatusItem` & floating `NSPanel`) + SwiftUI (`@Observable`) menu bar calendar, two-way `EventKit` (`EKEvent` + `EKReminder`) sync, offline lunar almanac & Jean Meeus 24 solar terms, `2024–2027` statutory badges, bilingual natural-language quick entry, domestic & global 1-click video meeting join, multi-timezone status-bar clock, and `toki://` URL scheme.
- **v0.0.2**: Live zero-restart **12-language UI localization** (`en`, `zh-Hans`, `zh-Hant`, `ja`, `ko`, `de`, `fr`, `es`, `pl`, `pt-BR`, `uk`, `ru`), expanded `2020–2027` offline statutory holiday & make-up workday coverage (with cross-year lookup), immediate mouse-wheel focus in Preferences, idle footprint optimization (~16.5 MB RAM), and AI-collaborative engineering docs (`AGENTS.md`, `CONTRIBUTING.md`, `llms.txt`).

---

## Upcoming Milestones

### 1. AI Agent Attention & Bot Schedule Hub
Unify human calendar time with background AI coding agents and scheduled bots directly in the macOS menu bar (event-driven, `0` background polling wakeups):
- [ ] **Persistent Menu-Bar Agent Inbox (`Waiting Approval` / `Done` / `Failed`)**: Surface pending approvals and completions from multi-agent orchestrators and CLIs (**AGY / Antigravity**, **Orca (`stablyai/orca`)**, **T3 Code**, **Claude Code**, **Codex**, **Gemini CLI**, **OpenCode**, **Cursor**) with a persistent status-bar badge (`⚡`) that never vanishes like 5-second macOS banners.
- [ ] **1-Click Lifecycle Hook Installer & Host/Worktree Auto-Detection**: Toggle automatic lifecycle hooks in `Settings → AI & Bots` (`~/.gemini/config/hooks.json`, `~/.claude/settings.json`, `~/.codex/config.toml`, `~/.cursor/hooks.json`); automatically trace parent process ancestry and Git worktree branch so clicking a card jumps straight back to the exact **Orca / T3 / AGY / Terminal** window.
- [ ] **Bot Scheduled Tasks on the Daily Timeline (Statutory Workday Aware)**: Project recurring bot runs and timed reminders (`🤖`) onto Toki's agenda timeline, supporting `Daily`, `Cron`, and **Chinese Statutory Workday (`@workday_cn`)** schedules powered by bundled `holiday-cn` off-day / make-up workday rules.
- [ ] **Meeting-Aware Smart Do-Not-Disturb (DND)**: Automatically mute non-urgent bot/agent completion popups while an active calendar video meeting is in progress, summarizing queued items as soon as the meeting ends.
- [ ] **Native `Toki --mcp` Server, `toki notify` CLI & Smart Message Capture**: Built-in zero-dependency `stdio` MCP server + CLI/URL-scheme endpoints so agents and bots can query free slots, check statutory holidays, schedule reminders, or parse pasted multi-item chat messages (via macOS on-device `FoundationModels` or local Ollama / BYOK API).

### 2. Global Holidays & Full Historical Coverage
- [ ] **System Holiday Calendar Grid Mapping**: Automatically surface subscribed macOS `EventKit` regional holiday calendars (US, Japan, Korea, Germany, France, UK, Hong Kong, Taiwan, etc.) as month-grid cell subtitles when Lunar overlay is disabled or in non-Chinese locales.
- [ ] **Regional Public Holiday Selector**: Optional country/region holiday presets in `Settings → Calendar` for offline holiday badges and localized festival labels across major regions.
- [ ] **Extended Historical `holiday-cn` Archive (`2015–2019`)**: Bundle `2015.json`–`2019.json` so historical statutory off-day / workday lookup spans `2015–2027+`.

### 3. Recurring Event & Reminder Authoring
- [ ] **Recurrence Picker in Event Editor**: Native `EKRecurrenceRule` selector (`None`, `Daily`, `Weekdays`, `Weekly`, `Biweekly`, `Monthly`, `Yearly`) in `EventEditorWindowView`, complementing existing single/future occurrence deletion.
- [ ] **Natural-Language Recurrence Parsing**: Recognize recurring phrases in `QuickEntryParser` (e.g., `every Monday 10:00`, `每周三 15:00 周会`).

### 4. Meeting Attendees & Physical Location Maps
- [ ] **Attendee & RSVP Status View**: Display organizer and participant statuses (`Accepted`, `Tentative`, `Declined`, `Pending` via `EKParticipant`) inside `EventDetailPopoverView`.
- [ ] **One-Click Maps & Location Preview**: Click physical event addresses to open in Apple Maps, with an optional lightweight `MapKit` snapshot preview (torn down immediately on popover close).

### 5. Open-Source Distribution & Update Checks
- [x] **In-App GitHub Release Checker**: Lightweight on-demand "Check for Updates" button in `Settings → About` querying GitHub Releases API (zero background daemon or telemetry).
- [x] **Homebrew Tap / Cask**: Install and upgrade directly via `brew install --cask i-bing/tap/toki`.

### 6. macOS Desktop Widgets (`WidgetKit`)
- [ ] **Companion Widget Extension**: Optional Xcode distribution target providing Small, Medium, and Large macOS desktop & Notification Center widgets (Month Grid + Lunar + Today's Agenda) while keeping the core menu bar binary lean.
