# Changelog

All notable changes to **Toki** are documented in this file.

## [v0.0.3] - 2027-01-01

### Highlights / 核心更新

- **macOS Desktop Widgets (`WidgetKit` + Zero-Certificate Ambient Widget) / 桌面常驻小组件**
  - Added **Small (`170×170`)**, **Medium (`356×170`)**, and **Large (`356×372`)** desktop widgets displaying live dates, lunar almanac, statutory off-day/workday badges, 42-day mini month grid, event dots, and upcoming agenda with 1-click meeting join.
  - Works out-of-the-box without an Apple Developer certificate via **Settings → General → Show Widget on Desktop** or the menu-bar right-click menu (supports multi-monitor negative coordinates, automatic screen-edge clamping on resize, right-click size switching, and minute-bucketed ~0.0% idle CPU updates), alongside a native `TokiWidgetExtension` (`WidgetKit` `.appex`) target.
  - 新增**小 / 中 / 大三档尺寸 macOS 桌面小组件**：同时提供免证书开箱即用的原生桌面常驻小组件（支持多显示器负坐标记忆、切换尺寸自动边缘夹紧、右键快捷切换与分钟级零耗电刷新）与原生 `TokiWidgetExtension`（`WidgetKit` `.appex`）扩展 Target。

- **Recurring Events & Reminders (`EKRecurrenceRule`) / 重复日程与待办创建**
  - Full recurrence authoring & editing (`Never`, `Every Day`, `Every Weekday`, `Every Week`, `Every 2 Weeks`, `Every Month`, `Every Year` + optional `End Repeat` date) in the event editor while losslessly preserving complex custom external `EKRecurrenceRule`s.
  - Bilingual natural-language recurrence parsing in Quick Entry (e.g., `每周五 16:00 团队周会 /工作`, `每周天 10:00 家庭聚餐`, `Standup every weekday at 9:30am`).
  - 新建与编辑窗口支持完整重复周期与「结束重复」日期设置（无损保留外部日历复杂自定义重复规则），中英双语自然语言速记支持直接识别重复指令。

- **Event Attendees & 1-Click Open in Apple Maps / 参会人状态与一键打开地图**
  - Event detail popover now displays meeting **Organizer** and **Attendees** with live `EventKit` RSVP statuses (`Accepted`, `Tentative`, `Pending`, `Declined`).
  - Physical event locations automatically strip embedded conference links, filter virtual meeting placeholders (`Zoom`, `Teams Meeting`, `腾讯会议`, `飞书会议`, etc.), and open in **Apple Maps** on a single click.
  - 日程详情浮窗新增组织者与参会人接受 / 可能参加 / 待回复 / 已拒绝状态列表；智能过滤线上会议占位词，线下物理地址支持一键拉起 Apple 地图。

- **Global Holiday Grid Subtitles & `2015–2027` Statutory Schedule / 全球订阅节假日映射与 13 年历史调休数据**
  - Subscribed macOS regional holiday calendars (US, Japan, Korea, Germany, France, Spain, Hong Kong, Taiwan, etc.) automatically map onto month-grid cell subtitles.
  - Localized fixed international solar holidays across all 12 UI languages (including Simplified vs. Traditional Chinese distinctions).
  - Bundled `2015.json`–`2019.json` offline `holiday-cn` schedules, expanding offline statutory off-day/make-up workday coverage to **`2015–2027` (13 years)**.
  - 自动将系统已订阅的各国/地区节假日日历映射至月历数字下方副标题，补齐 `2015–2019` 历史法定调休数据（离线完整覆盖 `2015–2027` 共 13 年），并细分简/繁等 12 语种固定公历节日。

- **Homebrew Tap, In-App Update Checker & About Credits / Homebrew 安装源与关于页增强**
  - Official Homebrew Tap support (`brew install --cask i-bing/tap/toki`) with automated CI SHA-256 tap synchronization and postflight Gatekeeper quarantine cleanup.
  - Added 12-language **Check for Updates** button, author credit (`Yun`), and clickable GitHub repository link in **Settings → About**.
  - Added Spanish documentation (`docs/i18n/README_ES.md`), completing README coverage for all 12 supported languages, and refreshed the dual-theme hero preview.
  - 支持通过 `brew install --cask i-bing/tap/toki` 一键安装与升级；「偏好设置 → 关于」新增 12 语种版本更新检测、作者 `Yun` 与 GitHub 仓库直达链接，并补齐全部 12 语种 README 文档。

---

## [v0.0.2] - 2026-12-31

- Added live in-app **12-language UI localization** (`English`, `简体中文`, `繁體中文`, `日本語`, `한국어`, `Deutsch`, `Français`, `Español`, `Polski`, `Português (Brasil)`, `Українська`, `Русский`) without restarting.
- Expanded bundled offline statutory holiday data to `2020–2027` with cross-year boundary lookup.
- Fixed Settings window immediate trackpad/mouse-wheel scrolling focus when opened from the menu bar, and ensured full-row click hit targets across calendar and settings rows.
- Added AI engineering & contributor documentation (`AGENTS.md`, `CONTRIBUTING.md`, `llms.txt`).

---

## [v0.0.1] - 2026-12-30

- Initial native **Swift 6** (`SwiftUI` + `AppKit` + `EventKit`) macOS menu-bar calendar, multi-timezone clock, offline Chinese lunar almanac & Jean Meeus 24 solar terms, bilingual natural-language quick entry, and 1-click video meeting join (`Zoom`, `Teams`, `Google Meet`, `Feishu / Lark`, `Tencent Meeting`, `DingTalk`, `Webex`).
