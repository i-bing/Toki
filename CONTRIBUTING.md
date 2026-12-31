# Contributing to Toki

Thanks for contributing to **Toki**! Whether you are submitting a fix by hand or collaborating with an AI coding agent (Claude Code, Codex, Antigravity, Cursor), please follow the workflow below.

> **AI Agents**: Read [`AGENTS.md`](./AGENTS.md) first — it documents all architectural invariants, CommandLineTools constraints, memory/CPU budgets, and layout regression rules.

## Local Development Setup

Toki requires **macOS 15.0+** and **Swift 6.0+** (works out of the box with either macOS Command Line Tools or full Xcode — no external dependencies or paid Apple Developer certificate needed).

```bash
# Run the Swift Testing unit & geometry regression suite
swift test

# Build and ad-hoc sign dist/Toki.app
./scripts/build_app.sh

# Launch locally
open dist/Toki.app
```

### Visual Snapshot Verification (UI & Localization Changes)

Whenever you modify SwiftUI layouts, materials, or translations, export rendered PNG snapshots and inspect them for clipping or truncation across Light/Dark themes and long-word languages (e.g., German, Russian):

```bash
./dist/Toki.app/Contents/MacOS/Toki --export-snapshots /tmp/toki-snapshots
open /tmp/toki-snapshots
```

## Adding Translations or Holiday Data

- **UI Localization**: Toki supports **12 built-in languages** (`en`, `zh-Hans`, `zh-Hant`, `ja`, `ko`, `de`, `fr`, `es`, `pl`, `pt-BR`, `uk`, `ru`) in [`Sources/TokiKit/Services/L10n.swift`](./Sources/TokiKit/Services/L10n.swift). Add new keys to `L10nStrings` so the compiler verifies all 12 language tables at build time.
- **Statutory Holiday Data**: Offline holiday/workday schedules follow the [`NateScarlet/holiday-cn`](https://github.com/NateScarlet/holiday-cn) JSON schema under [`Sources/TokiKit/Resources/Holidays/`](./Sources/TokiKit/Resources/Holidays/) (`2015.json`–`2027.json`). Add unit test assertions in [`Tests/TokiTests/TokiTests.swift`](./Tests/TokiTests/TokiTests.swift) when adding a new year.

## Commit & Pull Request Conventions

1. Follow **Conventional Commits** in English:
   - `feat(i18n): add 12-language live switcher in settings`
   - `fix(settings): activate window focus on open for immediate wheel scrolling`
   - `perf(panel): release hosting views on close to keep idle memory under 25MB`
   - `docs: add AGENTS.md and AI development guide`
   - `test: cover 2020-2024 statutory holiday badges`
2. Ensure `swift test` and `./scripts/build_app.sh` pass with **zero warnings** before opening a PR or pushing.
3. Do not commit `dist/` build artifacts; GitHub Actions (`.github/workflows/ci.yml` and `.github/workflows/release.yml`) automatically verifies builds on `macos-15` and packages `.dmg` / `.zip` assets whenever a `v*` tag is pushed.
