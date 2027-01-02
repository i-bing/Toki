<div align="center">
  <img src="../images/icon.png" width="120" alt="Toki" />
  <h1>Toki</h1>
  <p><b>原生轻量 macOS 状态栏日历与日程中枢：农历万年历、法定调休角标、自然语言速记与一键入会</b></p>
  <p><i>源自汉字「時」（四时节气与当下时刻），读音亦如钟表清脆的 Tick-Tock 滴答声。</i></p>
  <p><a href="../../README.md">English</a> · 中文 · <a href="README_TW.md">繁體</a> · <a href="README_JA.md">日本語</a> · <a href="README_KR.md">한국어</a> · <a href="README_DE.md">Deutsch</a> · <a href="README_FR.md">Français</a> · <a href="README_ES.md">Español</a> · <a href="README_PL.md">Polski</a> · <a href="README_PT-BR.md">Português</a> · <a href="README_UA.md">Українська</a> · <a href="README_RU.md">Русский</a></p>
  <a href="https://gophers.work/zh/toki/"><img src="https://img.shields.io/badge/website-gophers.work%2Fzh%2Ftoki-EA5445?style=flat-square" alt="Website"></a>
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

> **名字由来**：**Toki** 源自古汉字**「時」**（《说文解字》：“時，四时也”，从日从寺，古人测日影以定四时节气，恰合日历中的农历与二十四节气）；同时读音上又跨语言呼应英文钟表秒针跳动的 **Tick-Tock** 滴答声——寓意顺应四时节气，抬眼看清当下每一刻，用完即安静隐身。

## 核心特性

- **原生双向同步与重复日程**：直接衔接系统日历与苹果提醒事项，读写 macOS 已登录的 iCloud、Google、Outlook/Exchange、飞书、企业邮箱日历（支持每天 / 工作日 / 每周 / 每两周 / 每月 / 每年重复规则）与待办清单，无需额外登录账号，零云端追踪。
- **全球 17 国/地区法定放假、中式万年历与节气**：内置 17 个国家/地区（中国大陆、香港、台湾、日本、韩国、新加坡、美、加、英、澳、德、法、西、波、巴、乌、俄）离线法定节假日数据包、12 语种休/班角标、1970–2100 本地历法推算与按地区一键在线热更新，并与农历、天干地支及二十四节气自由解耦组合。
- **国内外会议一键入会、参会人状态与地图跳转**：自动识别 **腾讯会议、飞书会议、钉钉会议、Zoom、Microsoft Teams、Google Meet、Webex** 链接渲染一键 `[加入]` 按钮（按 `J` 秒进下一场会议）；详情卡片展示组织者及参会人接受/待定/拒绝状态，点击线下地址一键跳转 Apple 地图。
- **中英双语自然语言速记（含周期识别）**：按 `N` 呼出速记栏，实时高亮解析日期、时间段、重复周期与目标日历/提醒列表：
  - `每周五 15:00-16:00 架构评审 /工作`
  - `!待办 后天 下午3点半 提交周报`
  - `Pickleball with Tom tomorrow from 10 to 12 /sport`
- **桌面小组件、多时区状态栏与毛玻璃交互**：内置大 / 中 / 小三档免证书桌面常驻小组件；支持状态栏多时区时钟格式（`HH:mm | HH:mm@UTC 'UTC'`）与下一场会议倒计时、5 档毛玻璃材质、深浅色自适应、双指轻扫切月、桌面置顶钉住、「关于」页一键检查更新及 `toki://` URL Scheme 跳转。
- **12 国界面语言实时秒切**：在 `偏好设置 → 通用 → 界面语言` 中支持免重启实时切换 **简体中文、繁體中文、English、日本語、한국어、Deutsch、Français、Español、Polski、Português (Brasil)、Українська、Русский**（默认自动跟随系统语言）。
- **原生 macOS 质感与纯本地隐私保护**：专为 macOS 菜单栏与桌面小组件体验打磨，自然融入系统深浅色外观与触控板手势；100% 纯离线本地运行，无需注册任何第三方账号，直接衔接系统自带日历与提醒事项。

## 安装与构建

### 通过 Homebrew 安装（推荐）

```bash
brew install --cask i-bing/tap/toki
```

> 通过 Homebrew Cask 安装时会自动清除隔离属性，安装完成后可直接启动 `Toki.app`，无需手动执行 `xattr` 命令。

**让 AI Agent 帮你安装**（Claude Code、Codex、Cursor、Antigravity）：
> 请阅读 https://raw.githubusercontent.com/i-bing/Toki/main/llms.txt 并帮我安装 Toki

### 直接下载安装包

前往 [GitHub Releases](https://github.com/i-bing/Toki/releases/latest) 下载 `Toki-v0.1.0-macos-arm64.dmg`，打开后将 `Toki.app` 拖入 `Applications`（应用程序）目录即可。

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

## AI 协作开发与贡献指南

本仓库内置面向 Claude Code、Codex、Antigravity、Cursor 等 AI 编程代理与开源贡献者的工程规范：

- **[`AGENTS.md`](../../AGENTS.md)** — 协作开发指南：目录结构、界面视觉快照验证、多语言规范与自动发版流程。
- **[`CONTRIBUTING.md`](../../CONTRIBUTING.md)** — 本地构建、新增多语言词条与 `holiday-cn` 节假日数据、Conventional Commits 提交规范。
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
