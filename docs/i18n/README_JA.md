<div align="center">
 <img src="../images/icon.png" width="120" alt="Toki" />
 <h1>Toki</h1>
 <p><b>旧暦・二十四節気・祝日表示・ワンクリック会議参加を備えた高速ネイティブ macOS メニューバーカレンダー</b></p>
  <p><i>古典の「時」（四季の移ろいと今の瞬間）に由来し、時計の軽やかな Tick-Tock（チクタク）の響きも重ねています。</i></p>
 <p><a href="../../README.md">English</a> · <a href="README_CN.md">中文</a> · <a href="README_TW.md">繁體</a> · 日本語 · <a href="README_KR.md">한국어</a> · <a href="README_DE.md">Deutsch</a> · <a href="README_FR.md">Français</a> · <a href="README_ES.md">Español</a> · <a href="README_PL.md">Polski</a> · <a href="README_PT-BR.md">Português</a> · <a href="README_UA.md">Українська</a> · <a href="README_RU.md">Русский</a></p>
 <a href="https://gophers.work/toki/"><img src="https://img.shields.io/badge/website-gophers.work%2Ftoki-EA5445?style=flat-square" alt="Website"></a>
 <a href="https://github.com/i-bing/Toki/stargazers"><img src="https://img.shields.io/github/stars/i-bing/Toki?style=flat-square" alt="Stars"></a>
 <a href="https://github.com/i-bing/Toki/releases"><img src="https://img.shields.io/github/v/release/i-bing/Toki?label=version&style=flat-square" alt="Version"></a>
 <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square" alt="License"></a>
 <img src="https://img.shields.io/badge/macOS-15.0%2B-orange?style=flat-square" alt="macOS 15.0+">
 <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
</div>

<br />

<p align="center">
 <img src="../images/preview.png" width="900" alt="Toki ライト・ダークモードプレビュー" />
</p>

## 主な特徴

- **100% ローカル双方向同期（テレメトリなし）**：Apple カレンダーおよびリマインダーと直接連携し、iCloud、Google、Outlook/Exchange、Feishu/Lark、CalDAV の予定とリマインダーを読み書きします。外部アカウント登録やクラウド送信は一切ありません。
- **旧暦・干支・二十四節気・法定休日バッジ**：旧暦、干支・十二支、Jean Meeus 天文アルゴリズムによる二十四節気、中国国務院の法定休日・振替出勤日バッジを内蔵（`2015–2027` オフライン同梱、設定から `holiday-cn` のワンクリック更新に対応）。
- **ビデオ会議へワンクリック参加**：予定の場所やメモから **Zoom、Microsoft Teams、Google Meet、Webex、Tencent Meeting、Feishu/Lark、DingTalk** の会議 URL を自動検出し、`[参加]` ボタンを表示します（`J` キーで次の会議に即参加）。
- **自然言語クイック入力**：`N` キーを押して英語または中国語の自然文で予定・リマインダーを素早く登録できます：
 - `Pickleball with Tom tomorrow from 10 to 12 /sport`
 - `Architecture review Friday 15:00-16:00 /work`
 - `!todo Submit weekly release notes tomorrow at 17:30`
- **複数タイムゾーン時計と洗練された UI**：メニューバーでの複数タイムゾーン表示（`HH:mm | HH:mm@UTC 'UTC'`）や次の会議までのカウントダウン、5 段階のすりガラス透過マテリアル、ライト／ダークモード自動切替、トラックパッド 2 本指スワイプでの月移動、デスクトップピン留め、`toki://` URL スキーム（`open toki://today` / `open toki://date/2026-12-31`）に対応。
- **macOS ネイティブ体験とプライバシー保護**：メニューバーとデスクトップウィジェットが macOS のライト／ダーク外観に自然に馴染み、いつでも即座に予定を確認可能。外部アカウント登録やクラウド送信なしで、Mac 標準のカレンダー＆リマインダーと完全にローカル連携します。

## インストール

### ビルド済みアプリのダウンロード

[GitHub Releases](https://github.com/i-bing/Toki/releases/latest) から `Toki-v0.0.2-macos-arm64.dmg` をダウンロードし、解凍した `Toki.app` を `/Applications` に移動してください。

> Ad-hoc コード署名を使用しているため、初回起動時に macOS Gatekeeper の警告が表示された場合は、ターミナルで `xattr -cr /Applications/Toki.app` を一度実行してください。

### ソースコードからビルド

動作環境：macOS 15.0 以降、Swift 6.0 以降（Command Line Tools または Xcode）：

```bash
git clone https://github.com/i-bing/Toki.git
cd Toki

# ユニットテストの実行
swift test

# Release ビルドと Ad-hoc 署名（dist/Toki.app を生成）
chmod +x scripts/build_app.sh
./scripts/build_app.sh

# 起動または /Applications へコピー
open dist/Toki.app
# cp -R dist/Toki.app /Applications/
```

## キーボードショートカット

| ショートカット | 動作 |
| :--- | :--- |
| `⌥⌘C`（変更可能） | `Toki` ポップオーバーをグローバルに表示 / 非表示 |
| `Space` | 今日に戻る |
| `← / →`、`↑ / ↓` | 前日 / 翌日、前週 / 翌週へ移動 |
| `[` / `]` または `⌘← / ⌘→` | 前月 / 翌月へ移動（トラックパッドの 2 本指左右スワイプにも対応） |
| `N` / `⌘N` | 自然言語クイック入力バーの切替 / 新規予定ウィンドウを開く |
| `G` | 年・月を指定してジャンプ |
| `P` | カレンダーパネルを最前面にピン留め / 解除 |
| `J` | 次のオンライン会議にワンクリック参加 |
| `⌘,` | 5 タブの環境設定ウィンドウを開く |

## サポート・寄付

`Toki` が日々の作業に役立ちましたら、ぜひ **Star** や Issue / PR、または **GitHub Sponsors** でのサポートをお願いします：

<p align="center">
  <a href="https://github.com/sponsors/i-bing" target="_blank">
    <img src="https://img.shields.io/badge/Sponsor-GitHub_Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="Sponsor on GitHub" />
  </a>
</p>

<details>
  <summary>Alipay / WeChat Pay QR コードを表示</summary>
  <br />
  <div align="center">
    <table>
      <tr>
        <td align="center" width="220">
          <img src="../images/alipay.png" width="180" alt="Alipay QR Code" /><br />
          <sub><b>Alipay</b></sub>
        </td>
        <td align="center" width="220">
          <img src="../images/wechat.png" width="180" alt="WeChat Pay QR Code" /><br />
          <sub><b>WeChat Pay</b></sub>
        </td>
      </tr>
    </table>
  </div>
</details>

## 謝辞

- [bylinxx/MacCalendar](https://github.com/bylinxx/MacCalendar) — メニューバーでの旧暦・節気・休日表示デザインの着想
- [NateScarlet/holiday-cn](https://github.com/NateScarlet/holiday-cn) — 祝日・振替休日データ形式の互換サポート

## ライセンス

[MIT License](../../LICENSE)
