<div align="center">
  <img src="../images/icon.png" width="120" alt="Toki" />
  <h1>Toki</h1>
  <p><b>原生轻量 macOS 状态栏日历与日程中枢：农历万年历、法定调休角标、自然语言速记与一键入会</b></p>
  <p>Toki 源自汉字「時 / 时」，寓意时刻与四时节气。</p>
  <p><a href="../../README.md">English</a> · 中文 · <a href="README_TW.md">繁體</a> · <a href="README_JA.md">日本語</a> · <a href="README_KR.md">한국어</a> · <a href="README_DE.md">Deutsch</a> · <a href="README_FR.md">Français</a> · <a href="README_ES.md">Español</a> · <a href="README_PL.md">Polski</a> · <a href="README_PT-BR.md">Português</a> · <a href="README_UA.md">Українська</a> · <a href="README_RU.md">Русский</a></p>
  <a href="https://github.com/i-bing/Toki/stargazers"><img src="https://img.shields.io/github/stars/i-bing/Toki?style=flat-square" alt="Stars"></a>
  <a href="https://github.com/i-bing/Toki/releases"><img src="https://img.shields.io/github/v/release/i-bing/Toki?label=version&style=flat-square" alt="Version"></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square" alt="License"></a>
  <img src="https://img.shields.io/badge/macOS-15.0%2B-orange?style=flat-square" alt="macOS 15.0+">
  <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
</div>

<br />

<p align="center">
  <img src="../images/preview_cn.png" width="900" alt="Toki 浅色与深色模式预览" />
</p>

## 核心特性

- **原生双向同步，100% 本地零追踪**：直接通过系统 `EventKit` 读写 macOS 已登录的 iCloud、Google、Outlook/Exchange、飞书、企业邮箱日历（`EKEvent`）与苹果提醒事项（`EKReminder`），无需额外登录账号，不上传任何云端数据。
- **中式万年历与法定调休**：内置农历、天干地支生肖（如 `丙午马年`）、Jean Meeus 天文算法二十四节气，以及 `2020–2027` 国务院法定放假（`休`）/ 补班（`班`）角标，支持在设置内一键在线同步最新 `holiday-cn` 节假日数据。
- **国内外会议一键入会**：自动识别日程地点与备注中的 **腾讯会议、飞书会议、钉钉会议、Zoom、Microsoft Teams、Google Meet、Webex** 链接，直接在列表渲染一键 `[加入]` 按钮（按 `J` 键可秒进下一场会议）。
- **中英双语自然语言速记**：按 `N` 呼出速记栏，实时高亮解析日期、时间段与目标日历/提醒列表：
  - `明天 15:00-16:00 架构评审 /工作`
  - `!待办 后天 下午3点半 提交周报`
  - `Pickleball with Tom tomorrow from 10 to 12 /sport`
- **多时区状态栏与毛玻璃交互**：支持状态栏多时区时钟格式（如 `HH:mm | HH:mm@UTC 'UTC'`）与下一场会议倒计时；提供 5 档毛玻璃材质（`Ultra Thin` ~ `纯色不透明`）、深浅色主题自适应、触控板双指左右轻扫切月、桌面置顶钉住，以及外部 URL Scheme 跳转（`open toki://today` 或 `open toki://date/2026-12-31`）。
- **12 国界面语言实时秒切**：在 `偏好设置 → 通用 → 界面语言` 中支持免重启实时切换 **简体中文、繁體中文、English、日本語、한국어、Deutsch、Français、Español、Polski、Português (Brasil)、Українська、Русский**（默认自动跟随系统语言）。
- **纯 Swift 6 极轻常驻体验**：基于 `AppKit`（`NSStatusItem` + 无边框悬浮 `NSPanel`）+ `SwiftUI`（`@Observable`）构建，后台闲置物理内存仅 ~18 MB、每秒空闲唤醒 `0` 次、空闲 CPU `0.0%`；纯 SwiftPM 编译 + 本地 Ad-hoc 签名，无需 `.xcodeproj` 或付费开发者证书。

## 安装与构建

### 通过 Homebrew 安装（推荐）

```bash
brew install --cask i-bing/tap/toki
```

> 通过 Homebrew Cask 安装时会自动清除隔离属性，安装完成后可直接启动 `Toki.app`，无需手动执行 `xattr` 命令。

### 直接下载安装包

前往 [GitHub Releases](https://github.com/i-bing/Toki/releases/latest) 下载 `Toki-v0.0.2-macos-arm64.dmg`，打开后将 `Toki.app` 拖入 `Applications`（应用程序）目录即可。

> 由于采用开源本地 Ad-hoc 签名（无 \$99 付费开发者公证），首次打开若遇到系统安全提示，可在终端执行一次 `xattr -cr /Applications/Toki.app` 放行。

### 从源码编译

环境要求：macOS 15.0+，安装 Swift 6.0+（Command Line Tools 或 Xcode）：

```bash
git clone https://github.com/i-bing/Toki.git
cd Toki

# 运行 Swift Testing 单元测试
swift test

# 编译并签名打包 dist/Toki.app
chmod +x scripts/build_app.sh
./scripts/build_app.sh

# 启动应用或拷贝至应用程序目录
open dist/Toki.app
# cp -R dist/Toki.app /Applications/
```

## 面板快捷键

| 按键 | 功能 |
| :--- | :--- |
| `⌥⌘C`（支持自定义录制） | 全局呼出 / 收起 `Toki` 日历面板 |
| `Space` | 回到今天 |
| `← / →`、`↑ / ↓` | 前后一天、前后一周 |
| `[` / `]` 或 `⌘← / ⌘→` | 前后一个月（同样支持触控板双指左右轻扫） |
| `N` / `⌘N` | 展开自然语言速记栏 / 打开独立新建日程窗口 |
| `G` | 快速输入年/月跳转 |
| `P` | 将日历面板钉在桌面最前 / 取消钉住 |
| `J` | 一键加入下一场在线会议 |
| `⌘,` | 打开 5 标签偏好设置窗口 |

## 开发路线图 (Roadmap)

后续迭代规划（完整清单见 **[`ROADMAP.md`](../../ROADMAP.md)**）：

- **AI Agent 待审批驻留中枢与 Bot 定时任务时间轴**：面向 **AGY (Antigravity)**、**Orca**、**T3 Code**、**Claude Code**、**Codex**、**Gemini CLI**、**Cursor** 等多窗口/多 Worktree 并发工作流，提供菜单栏常驻「待审批 / 已完成」角标与一键跳回对应宿主窗口、支持中国法定调休工作日的 Bot 定时任务时间轴同屏展示、开会期间智能免打扰，以及内置 `Toki --mcp` 与 `toki notify` 接口。
- **全球节假日展示与更早历史年份**：支持将系统已订阅的各国节假日自动映射至月历格子副标题、支持按国家/地区切换公共假期，并补齐 `2015–2019` 历史法定调休数据。
- **新建重复日程规则**：在新建/编辑窗口与自然语言速记中支持原生 `EKRecurrenceRule`（每天 / 每周 / 每月 / 每年重复）。
- **参会人状态与地点地图**：在日程详情卡片展示会议组织者与参会人接受状态（`EKParticipant`），支持线下地址一键跳转 Apple 地图。
- **检查更新与 Homebrew 分发**：在「关于」页提供轻量的 GitHub Releases 版本更新检测，支持 `brew install --cask`。
- **macOS 桌面小组件 (`WidgetKit`)**：提供大 / 中 / 小尺寸桌面与通知中心月历及日程组件。

## AI 协作开发与贡献指南

本仓库内置面向 Claude Code、Codex、Antigravity、Cursor 等 AI 编程代理与开源贡献者的工程规范：

- **[`AGENTS.md`](../../AGENTS.md)** — AI 代理权威开发契约：目录拓扑、CommandLineTools 下 `@LocalState` 约束、`<30 MB` 内存与 `0 IDLEW` 性能红线、`--export-snapshots` 渲染巡检及 GitHub Tag 自动发版规范。
- **[`CONTRIBUTING.md`](../../CONTRIBUTING.md)** — 本地构建、新增多语言词条与 `holiday-cn` 节假日数据、Conventional Commits 提交规范。
- **[`ROADMAP.md`](../../ROADMAP.md)** — 后续功能演进路线图。
- **[`llms.txt`](../../llms.txt)** — 面向大语言模型的紧凑仓库索引。

## 支持与赞赏

如果 `Toki` 对你的日常工作有帮助，欢迎点亮右上角 **Star**，也欢迎通过微信、支付宝或 **GitHub Sponsors** 请作者喝杯咖啡：

<div align="center">
  <table>
    <tr>
      <td align="center" width="240">
        <img src="../images/alipay.png" width="190" alt="支付宝收款码" /><br />
        <sub><b>支付宝 · Alipay</b></sub>
      </td>
      <td align="center" width="240">
        <img src="../images/wechat.png" width="190" alt="微信收款码" /><br />
        <sub><b>微信赞赏 · WeChat Pay</b></sub>
      </td>
    </tr>
  </table>
  <p>
    <a href="https://github.com/sponsors/i-bing" target="_blank">
      <img src="https://img.shields.io/badge/Sponsor-GitHub_Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="GitHub Sponsors" />
    </a>
  </p>
</div>

## 致谢

- [bylinxx/MacCalendar](https://github.com/bylinxx/MacCalendar) — 原生菜单栏农历、节气与法定节假日展示体验的启发
- [NateScarlet/holiday-cn](https://github.com/NateScarlet/holiday-cn) — 国务院法定节假日与调休安排开源数据格式支持

## 开源协议

[MIT License](../../LICENSE)
