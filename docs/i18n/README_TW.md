<div align="center">
  <img src="../images/icon.png" width="120" alt="Toki" />
  <h1>Toki</h1>
  <p><b>原生輕量 macOS 狀態列行事曆與行程中樞：農曆萬年曆、法定調休角標、自然語言速記與一鍵入會</b></p>
  <p><i>源自古漢字「時」（四時節氣與當下時刻），讀音亦如鐘錶清脆的 Tick-Tock 滴答聲。</i></p>
  <p><a href="../../README.md">English</a> · <a href="README_CN.md">中文</a> · 繁體 · <a href="README_JA.md">日本語</a> · <a href="README_KR.md">한국어</a> · <a href="README_DE.md">Deutsch</a> · <a href="README_FR.md">Français</a> · <a href="README_ES.md">Español</a> · <a href="README_PL.md">Polski</a> · <a href="README_PT-BR.md">Português</a> · <a href="README_UA.md">Українська</a> · <a href="README_RU.md">Русский</a></p>
  <a href="https://gophers.work/toki/"><img src="https://img.shields.io/badge/website-gophers.work%2Ftoki-EA5445?style=flat-square" alt="Website"></a>
  <a href="https://github.com/i-bing/Toki/stargazers"><img src="https://img.shields.io/github/stars/i-bing/Toki?style=flat-square" alt="Stars"></a>
  <a href="https://github.com/i-bing/Toki/releases"><img src="https://img.shields.io/github/v/release/i-bing/Toki?label=version&style=flat-square" alt="Version"></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square" alt="License"></a>
  <img src="https://img.shields.io/badge/macOS-15.0%2B-orange?style=flat-square" alt="macOS 15.0+">
  <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
</div>

<br />

<p align="center">
  <img src="../images/preview_cn.png" width="900" alt="Toki 淺色與深色模式預覽" />
</p>

## 核心特性

- **原生雙向同步，100% 本機零追蹤**：直接銜接系統行事曆與 Apple 提醒事項，讀寫 macOS 已登入的 iCloud、Google、Outlook/Exchange、飛書、企業信箱行事曆與提醒事項，無需額外登入帳號，不傳送任何雲端遙測資料。
- **農曆萬年曆與節氣假日**：內建農曆、天干地支生肖（如 `丙午馬年`）、Jean Meeus 天文演算法二十四節氣，以及 `2015–2027` 法定休假（`休`）/ 補班（`班`）角標，支援於偏好設定中一鍵同步最新 `holiday-cn` 資料。
- **視訊會議一鍵加入**：自動辨識行程地點與備註中的 **騰訊會議、飛書會議、釘釘會議、Zoom、Microsoft Teams、Google Meet、Webex** 連結，並直接顯示一鍵 `[加入]` 按鈕（按 `J` 鍵即可秒進下一場會議）。
- **中英雙語自然語言速記**：按 `N` 展開速記列，即時標示日期、時段與目標行事曆／提醒事項列表：
  - `明天 15:00-16:00 架構評審 /工作`
  - `!待办 后天 下午3点半 提交周报`
  - `Pickleball with Tom tomorrow from 10 to 12 /sport`
- **多時區狀態列與毛玻璃互動**：支援狀態列多時區時鐘格式（如 `HH:mm | HH:mm@UTC 'UTC'`）與下一場會議倒數；提供 5 檔毛玻璃材質（`Ultra Thin` ~ `純色不透明`）、淺色／深色主題自動切換、觸控式軌跡板雙指左右滑動切換月份、桌面置頂釘選，以及 `toki://` URL Scheme 自動化跳轉（`open toki://today` 或 `open toki://date/2026-12-31`）。
- **原生 macOS 質感與純本機隱私保護**：專為 macOS 選單列與桌面小工具體驗打造，自然融入系統淺色與深色外觀；100% 本機離線運作，無需註冊額外帳號，直接銜接系統內建行事曆與提醒事項。

## 安裝與建置

### 直接下載安裝檔

前往 [GitHub Releases](https://github.com/i-bing/Toki/releases/latest) 下載 `Toki-v0.0.2-macos-arm64.dmg`，開啟後將 `Toki.app` 拖曳至 `Applications`（應用程式）資料夾即可。

> 由於採用開源本機 Ad-hoc 簽章（無付費開發者公證），首次開啟若遇到系統安全性提示，可於終端機執行一次 `xattr -cr /Applications/Toki.app` 放行。

### 從原始碼編譯

系統需求：macOS 15.0+ 與 Swift 6.0+（Command Line Tools 或 Xcode）：

```bash
git clone https://github.com/i-bing/Toki.git
cd Toki

# 執行 Swift Testing 單元測試
swift test

# 編譯並簽章打包 dist/Toki.app
chmod +x scripts/build_app.sh
./scripts/build_app.sh

# 啟動應用程式或複製至 /Applications
open dist/Toki.app
# cp -R dist/Toki.app /Applications/
```

## 面板快速鍵

| 按鍵 | 功能 |
| :--- | :--- |
| `⌥⌘C`（可自訂錄製） | 全域呼出 / 收合 `Toki` 行事曆面板 |
| `Space` | 回到今天 |
| `← / →`、`↑ / ↓` | 前後一天、前後一週 |
| `[` / `]` 或 `⌘← / ⌘→` | 前後一個月（亦支援軌跡板雙指左右滑動） |
| `N` / `⌘N` | 展開自然語言速記列 / 開啟獨立新增行程視窗 |
| `G` | 快速輸入年 / 月跳轉 |
| `P` | 將行事曆面板釘選於桌面最上層 / 取消釘選 |
| `J` | 一鍵加入下一場線上會議 |
| `⌘,` | 開啟 5 分頁偏好設定視窗 |

## 支持與贊助

如果 `Toki` 為你的日常工作帶來便利，歡迎點亮右上角 **Star**，也歡迎透過支付寶、微信或 **GitHub Sponsors** 請作者喝杯咖啡：

<div align="center">
  <table>
    <tr>
      <td align="center" width="240">
        <img src="../images/alipay.png" width="190" alt="支付寶收款碼" /><br />
        <sub><b>支付寶 · Alipay</b></sub>
      </td>
      <td align="center" width="240">
        <img src="../images/wechat.png" width="190" alt="微信收款碼" /><br />
        <sub><b>微信讚賞 · WeChat Pay</b></sub>
      </td>
    </tr>
  </table>
  <p>
    <a href="https://github.com/sponsors/i-bing" target="_blank">
      <img src="https://img.shields.io/badge/Sponsor-GitHub_Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="GitHub Sponsors" />
    </a>
  </p>
</div>

## 致謝

- [bylinxx/MacCalendar](https://github.com/bylinxx/MacCalendar) — 原生選單列農曆、節氣與假日展示體驗的啟發
- [NateScarlet/holiday-cn](https://github.com/NateScarlet/holiday-cn) — 法定假日與調休開源資料格式支援

## 授權條款

[MIT License](../../LICENSE)
