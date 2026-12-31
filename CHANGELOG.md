# Changelog

All notable changes to **Toki** are documented in this file.

## [v0.0.3] - 2027-01-01

🎉 **Happy New Year 2027!** Wishing you a calm, focused, and productive year ahead.

### What's New

- **macOS Desktop Widgets**: Added **Small**, **Medium**, and **Large** desktop widgets showing live dates, lunar almanac, statutory badges, mini month grid, and upcoming events — available both as a zero-certificate native desktop widget (**Settings → General** or right-click menu) and a `WidgetKit` `.appex` target.
- **Recurring Events & Reminders**: Support creating and editing daily, weekday, weekly, biweekly, monthly, and yearly recurrence rules with optional end dates in both the event editor and bilingual natural-language Quick Entry, while preserving custom `EventKit` rules.
- **Attendees & Apple Maps**: Event detail cards now display meeting organizer and attendee RSVP statuses (`Accepted`, `Tentative`, `Pending`, `Declined`), plus one-click **Apple Maps** navigation for physical locations.
- **Global Holiday Subtitles & `2015–2027` Schedule**: Subscribed macOS regional holiday calendars automatically render under month-grid dates, fixed solar holidays are localized across all 12 languages, and bundled offline statutory holiday data now spans **2015–2027 (13 years)**.
- **Homebrew Tap & Update Checker**: Install or upgrade via `brew install --cask i-bing/tap/toki`, check for new GitHub Releases directly in **Settings → About**, and browse complete README documentation across all 12 languages.

<!-- zh -->

### 更新内容

- **macOS 桌面常驻小组件**：新增**小 / 中 / 大**三档尺寸桌面小组件，实时展示公历、干支农历、法定休/班角标、迷你月历与近期议程；同时提供免证书开箱即用的原生桌面组件（菜单栏右键或「设置 → 通用」开启）与 `WidgetKit` 扩展 Target。
- **重复日程与待办创建**：新建/编辑窗口与中英双语自然语言速记全面支持每天、工作日、每周、每两周、每月、每年重复规则及可选「结束重复」日期，并无损保留外部复杂自定义规则。
- **参会人状态与一键打开地图**：日程详情卡片新增会议组织者与参会人状态展示（已接受 / 可能参加 / 待回复 / 已拒绝）；智能过滤线上会议占位词，点击真实线下地址一键跳转 **Apple 地图**。
- **全球节假日映射与 13 年调休数据**：自动将系统已订阅的各国/地区节假日日历渲染至月历日期下方副标题，补齐 `2015–2019` 离线法定调休数据（完整覆盖 **2015–2027**），并细分简/繁等 12 语种公历节日。
- **Homebrew 安装源与检查更新**：正式支持 `brew install --cask i-bing/tap/toki` 一键安装与升级，「设置 → 关于」新增版本更新检测，并补齐全部 12 语种 README 文档。

---

## [v0.0.2] - 2026-12-31

### What's New

- Live in-app **12-language UI localization** without restarting.
- Expanded bundled offline statutory holiday data to `2020–2027` with cross-year boundary lookup.
- Fixed Settings window immediate scroll focus and full-row click hit targets.
- Added AI & contributor engineering docs (`AGENTS.md`, `CONTRIBUTING.md`, `llms.txt`).

<!-- zh -->

### 更新内容

- 新增应用内 **12 国界面语言免重启实时热切换**。
- 离线法定节假日与调休数据扩展至 `2020–2027` 年，支持跨年调休查询。
- 修复偏好设置窗口打开即获滚轮焦点问题，补齐全界面整行点击热区。
- 新增开源与 AI 协同开发规范文档（`AGENTS.md`、`CONTRIBUTING.md`、`llms.txt`）。

---

## [v0.0.1] - 2026-12-30

### What's New

- Initial native **Swift 6** (`SwiftUI` + `AppKit` + `EventKit`) macOS menu-bar calendar with multi-timezone clock, offline Chinese lunar almanac & 24 solar terms, bilingual natural-language quick entry, and 1-click video meeting join.

<!-- zh -->

### 更新内容

- 首个原生 **Swift 6** macOS 菜单栏日历版本：支持状态栏多时区时钟、离线中式万年历与二十四节气、中英双语自然语言速记及主流视频会议一键入会。
