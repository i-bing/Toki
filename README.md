<div align="center">
  <img src="docs/images/icon.png" width="120" alt="Toki" />
  <h1>Toki</h1>
  <p><b>A fast, native macOS menu bar calendar with lunar almanac, statutory holidays, natural-language entry, and one-click meeting join</b></p>
  <p>Toki means time, moments, and the rhythm of the seasons.</p>
  <p>English · <a href="docs/i18n/README_CN.md">中文</a> · <a href="docs/i18n/README_TW.md">繁體</a> · <a href="docs/i18n/README_JA.md">日本語</a> · <a href="docs/i18n/README_KR.md">한국어</a> · <a href="docs/i18n/README_DE.md">Deutsch</a> · <a href="docs/i18n/README_FR.md">Français</a> · <a href="docs/i18n/README_ES.md">Español</a> · <a href="docs/i18n/README_PL.md">Polski</a> · <a href="docs/i18n/README_PT-BR.md">Português</a> · <a href="docs/i18n/README_UA.md">Українська</a> · <a href="docs/i18n/README_RU.md">Русский</a></p>
  <a href="https://github.com/i-bing/Toki/stargazers"><img src="https://img.shields.io/github/stars/i-bing/Toki?style=flat-square" alt="Stars"></a>
  <a href="https://github.com/i-bing/Toki/releases"><img src="https://img.shields.io/github/v/release/i-bing/Toki?label=version&style=flat-square" alt="Version"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square" alt="License"></a>
  <img src="https://img.shields.io/badge/macOS-15.0%2B-orange?style=flat-square" alt="macOS 15.0+">
  <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
</div>

<br />

<p align="center">
  <img src="docs/images/preview.png" width="900" alt="Toki Light and Dark Mode Preview" />
</p>

## Features

- **100% Local Two-Way Sync**: Connects directly to macOS `EventKit` to display, create, edit, and toggle events (`EKEvent`) and Apple Reminders (`EKReminder`) across iCloud, Google, Outlook/Exchange, Lark/Feishu, and CalDAV — no account sign-in and zero telemetry.
- **Lunar Almanac, Solar Terms & Statutory Holidays**: Optional lunar calendar overlay, Sexagenary cycle & zodiac year, 24 solar terms calculated via Jean Meeus astronomical formulas, and statutory off-day / make-up workday badges (`2020–2027` bundled offline, plus one-click `holiday-cn` online sync in Settings).
- **One-Click Video Meeting Join**: Automatically extracts **Zoom, Microsoft Teams, Google Meet, Webex, Tencent Meeting, Lark/Feishu, and DingTalk** links from event locations or notes and surfaces an instant `[Join]` button (`J` shortcut joins your next upcoming meeting).
- **Natural-Language Quick Entry**: Press `N` to schedule events or reminders in natural language (English and Chinese supported) with live token highlighting:
  - `Pickleball with Tom tomorrow from 10 to 12 /sport`
  - `Architecture review Friday 15:00-16:00 /work`
  - `!todo Submit weekly release notes tomorrow at 17:30`
- **Multi-Timezone Menu Bar Clock & Vibrancy UI**: Supports multi-timezone clock tokens (`HH:mm | HH:mm@UTC 'UTC'`), next-meeting countdown in the status bar, 5 translucent vibrancy materials (`Ultra Thin` to `Opaque`), adaptive Light/Dark mode, two-finger horizontal trackpad swipe to switch months, pinning to desktop, and `toki://` URL automation (`open toki://today` or `open toki://date/2026-12-31`).
- **12 Built-in UI Languages**: Instant zero-restart language switching in `Settings → General → Language` across **English, Simplified Chinese, Traditional Chinese, Japanese, Korean, German, French, Spanish, Polish, Portuguese (Brazil), Ukrainian, and Russian** (with automatic `System Default` detection).
- **Lightweight Pure Swift 6 Architecture**: Built with `AppKit` (`NSStatusItem` + borderless `NSPanel`) + `SwiftUI` (`@Observable`), ~18 MB idle resident memory footprint, 0 idle wakeups/sec, and ~0.0% idle CPU. Compiles cleanly via Swift Package Manager with ad-hoc signing — no `.xcodeproj` bloat or paid Apple Developer certificate required.

## Installation

### Install via Homebrew (Recommended)

```bash
brew install --cask i-bing/tap/toki
```

> The Homebrew Cask automatically clears macOS Gatekeeper quarantine attributes during installation, so `Toki.app` launches immediately without manual `xattr` commands.

### Download Prebuilt App

Download `Toki-v0.0.2-macos-arm64.dmg` from [GitHub Releases](https://github.com/i-bing/Toki/releases/latest), open it, and drag `Toki.app` into `/Applications`.

> Because `Toki.app` uses ad-hoc code signing without a paid Apple Developer ID, run `xattr -cr /Applications/Toki.app` once if macOS Gatekeeper prompts on first launch.

### Build from Source

Requires macOS 15.0+ and Swift 6.0+ (Command Line Tools or Xcode):

```bash
git clone https://github.com/i-bing/Toki.git
cd Toki

# Run Swift Testing unit tests
swift test

# Build and ad-hoc sign dist/Toki.app
chmod +x scripts/build_app.sh
./scripts/build_app.sh

# Launch or copy to /Applications
open dist/Toki.app
# cp -R dist/Toki.app /Applications/
```

## Keyboard Shortcuts

| Shortcut | Action |
| :--- | :--- |
| `⌥⌘C` (Customizable) | Toggle `Toki` menu bar popover globally |
| `Space` | Jump back to today |
| `← / →`, `↑ / ↓` | Previous / next day, previous / next week |
| `[` / `]` or `⌘← / ⌘→` | Previous / next month (also supports two-finger trackpad swipe) |
| `N` / `⌘N` | Toggle inline natural-language quick entry / Open event editor window |
| `G` | Open quick Year / Month jump bar |
| `P` | Pin / unpin calendar popover on desktop |
| `J` | One-click join the next upcoming online meeting |
| `⌘,` | Open 5-tab Preferences window |

## Roadmap

Planned next steps (tracked in **[`ROADMAP.md`](ROADMAP.md)**):

- **AI Agent Attention & Bot Schedule Hub**: Persistent menu-bar approval & completion inbox for multi-agent workflows (**AGY / Antigravity**, **Orca**, **T3 Code**, **Claude Code**, **Codex**, **Gemini CLI**, **Cursor**) with 1-click worktree window jump, statutory-workday-aware Bot schedules on the daily timeline, Meeting-Aware DND, and a built-in `Toki --mcp` server.
- **Global & Historical Holidays**: Map subscribed macOS regional holiday calendars directly into month-grid subtitles for international locales, add regional holiday presets, and extend historical `holiday-cn` data back to `2015`.
- **Recurring Event Authoring**: Native `EKRecurrenceRule` picker (`Daily` / `Weekly` / `Monthly` / `Yearly`) in the editor and natural-language quick entry.
- **Attendees & Location Maps**: Meeting participant RSVP status badges (`EKParticipant`) and one-click Apple Maps launch in event details.
- **Updates & Homebrew**: On-demand GitHub Releases update check in `Settings → About` and Homebrew Cask distribution.
- **Desktop Widgets**: Optional `WidgetKit` companion extension for macOS desktop & Notification Center widgets.

## AI-Assisted Development & Contributing

Toki is structured for seamless human and AI-agent collaboration (Claude Code, Codex, Antigravity, Cursor):

- **[`AGENTS.md`](AGENTS.md)** — Authoritative engineering contract: module map, CommandLineTools `@LocalState` constraint, `<30 MB` / `0 IDLEW` resource red lines, `--export-snapshots` visual verification, and Conventional Commits / tag-based GitHub Actions release rules.
- **[`CONTRIBUTING.md`](CONTRIBUTING.md)** — Local setup, adding translations or `holiday-cn` datasets, and pull request checklist.
- **[`ROADMAP.md`](ROADMAP.md)** — Prioritized feature roadmap and upcoming milestones.
- **[`llms.txt`](llms.txt)** — Compact LLM index of documentation and core Swift modules.

## Support

If `Toki` saves you time every day, feel free to star the repository, open an issue or PR, or sponsor its development via **GitHub Sponsors**:

<p align="center">
  <a href="https://github.com/sponsors/i-bing" target="_blank">
    <img src="https://img.shields.io/badge/Sponsor-GitHub_Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="Sponsor on GitHub" />
  </a>
</p>

<details>
  <summary>Alipay / WeChat Pay QR Codes</summary>
  <br />
  <div align="center">
    <table>
      <tr>
        <td align="center" width="220">
          <img src="docs/images/alipay.png" width="180" alt="Alipay QR Code" /><br />
          <sub><b>Alipay</b></sub>
        </td>
        <td align="center" width="220">
          <img src="docs/images/wechat.png" width="180" alt="WeChat Pay QR Code" /><br />
          <sub><b>WeChat Pay</b></sub>
        </td>
      </tr>
    </table>
  </div>
</details>

## Acknowledgments

- [bylinxx/MacCalendar](https://github.com/bylinxx/MacCalendar) — Inspiration for native macOS menu bar lunar calendar and statutory holiday presentation
- [NateScarlet/holiday-cn](https://github.com/NateScarlet/holiday-cn) — Statutory holiday and make-up workday dataset format

## License

[MIT License](LICENSE)
