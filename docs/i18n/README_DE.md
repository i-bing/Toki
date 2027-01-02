<div align="center">
 <img src="../images/icon.png" width="120" alt="Toki" />
 <h1>Toki</h1>
 <p><b>Schneller, nativer macOS-Menüleistenkalender mit Mondkalender, Feiertags-Badges, natürlicher Spracheingabe und Ein-Klick-Meeting-Beitritt</b></p>
  <p><i>Benannt nach dem klassischen ostasiatischen Wort für Zeit und den Rhythmus der vier Jahreszeiten — und anklingend an das klare Tick-Tack einer Uhr.</i></p>
 <p><a href="../../README.md">English</a> · <a href="README_CN.md">中文</a> · <a href="README_TW.md">繁體</a> · <a href="README_JA.md">日本語</a> · <a href="README_KR.md">한국어</a> · Deutsch · <a href="README_FR.md">Français</a> · <a href="README_ES.md">Español</a> · <a href="README_PL.md">Polski</a> · <a href="README_PT-BR.md">Português</a> · <a href="README_UA.md">Українська</a> · <a href="README_RU.md">Русский</a></p>
 <a href="https://gophers.work/toki/"><img src="https://img.shields.io/badge/website-gophers.work%2Ftoki-EA5445?style=flat-square" alt="Website"></a>
 <a href="https://github.com/i-bing/Toki/stargazers"><img src="https://img.shields.io/github/stars/i-bing/Toki?style=flat-square" alt="Stars"></a>
 <a href="https://github.com/i-bing/Toki/releases"><img src="https://img.shields.io/github/v/release/i-bing/Toki?label=version&style=flat-square" alt="Version"></a>
 <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square" alt="License"></a>
 <img src="https://img.shields.io/badge/macOS-15.0%2B-orange?style=flat-square" alt="macOS 15.0+">
 <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
</div>

<br />

<p align="center">
 <img src="../images/preview.png" width="900" alt="Toki Vorschau im hellen und dunklen Modus" />
</p>

## Funktionen

- **100 % lokale Zwei-Wege-Synchronisierung**: Verbindet sich direkt mit Apple Kalender und Erinnerungen, um Termine und Erinnerungen über iCloud, Google, Outlook/Exchange, Feishu/Lark und CalDAV anzuzeigen und zu bearbeiten — ohne Cloud-Login und komplett ohne Telemetrie.
- **Mondkalender, 24 Sonnenbegriffe & Feiertage**: Integrierter chinesischer Mondkalender, Tierkreiszeichen, astronomische Berechnung der 24 Sonnenbegriffe nach Jean Meeus sowie offizielle Feiertags- und Ausgleichsarbeitstags-Badges für `2015–2027` (inkl. Ein-Klick-Online-Sync über `holiday-cn`).
- **Meeting-Beitritt mit einem Klick**: Erkennt automatisch Konferenzlinks von **Zoom, Microsoft Teams, Google Meet, Webex, Tencent Meeting, Feishu/Lark und DingTalk** in Ort oder Notizen und blendet direkt eine `[Beitreten]`-Schaltfläche ein (`J` tritt dem nächsten Meeting sofort bei).
- **Schnelleingabe in natürlicher Sprache**: Drücke `N`, um Termine oder Erinnerungen auf Englisch oder Chinesisch mit Live-Token-Vorschau anzulegen:
 - `Pickleball with Tom tomorrow from 10 to 12 /sport`
 - `Architecture review Friday 15:00-16:00 /work`
 - `!todo Submit weekly release notes tomorrow at 17:30`
- **Multi-Zeitzonen-Uhr & Vibrancy-Oberfläche**: Unterstützt mehrere Zeitzonen in der Menüleiste (`HH:mm | HH:mm@UTC 'UTC'`), Countdown bis zum nächsten Meeting, 5 Transparenzstufen (`Ultra Thin` bis `Opaque`), adaptiven Hell-/Dunkelmodus, Zwei-Finger-Wischgesten auf dem Trackpad zum Monatswechsel, Anheften auf dem Schreibtisch sowie `toki://`-URL-Automatisierung (`open toki://today` oder `open toki://date/2026-12-31`).
- **Natives macOS-Gefühl & Offline-Datenschutz**: Speziell für macOS gestaltet — Menüleistenkalender und Schreibtisch-Widgets fügen sich nahtlos in den hellen und dunklen Modus ein. 100 % lokal ohne Konto-Zwang, ohne Cloud-Bindung und ohne Tracking, direkt verbunden mit Apples Kalender & Erinnerungen.

## Installation

### Vorkompilierte App herunterladen

Lade `Toki-v0.0.2-macos-arm64.dmg` unter [GitHub Releases](https://github.com/i-bing/Toki/releases/latest) herunter, entpacke das Archiv und verschiebe `Toki.app` nach `/Applications`.

> Da `Toki.app` Ad-hoc-signiert ist, führe beim ersten Start ggf. einmalig `xattr -cr /Applications/Toki.app` im Terminal aus, falls macOS Gatekeeper nachfragt.

### Aus dem Quellcode kompilieren

Voraussetzungen: macOS 15.0+ und Swift 6.0+ (Command Line Tools oder Xcode):

```bash
git clone https://github.com/i-bing/Toki.git
cd Toki

# Unit-Tests ausführen
swift test

# Release-App bauen und Ad-hoc-signieren (dist/Toki.app)
chmod +x scripts/build_app.sh
./scripts/build_app.sh

# Starten oder nach /Applications kopieren
open dist/Toki.app
# cp -R dist/Toki.app /Applications/
```

## Tastaturkürzel

| Kürzel | Aktion |
| :--- | :--- |
| `⌥⌘C` (Anpassbar) | `Toki`-Popover global ein-/ausblenden |
| `Space` | Zurück zu heute springen |
| `← / →`, `↑ / ↓` | Vorheriger / nächster Tag, vorherige / nächste Woche |
| `[` / `]` oder `⌘← / ⌘→` | Vorheriger / nächster Monat (auch per Zwei-Finger-Trackpad-Swipe) |
| `N` / `⌘N` | Schnelleingabe ein-/ausblenden / Editor-Fenster öffnen |
| `G` | Direkt zu Jahr / Monat springen |
| `P` | Kalenderfenster auf dem Schreibtisch anheften / lösen |
| `J` | Dem nächsten Online-Meeting mit einem Klick beitreten |
| `⌘,` | Einstellungsfenster mit 5 Tabs öffnen |

## Unterstützung

Wenn dir `Toki` jeden Tag Zeit spart, freue ich mich über einen **Star**, Issues/PRs oder eine Unterstützung über **GitHub Sponsors**:

<p align="center">
  <a href="https://github.com/sponsors/i-bing" target="_blank">
    <img src="https://img.shields.io/badge/Sponsor-GitHub_Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="Sponsor on GitHub" />
  </a>
</p>

<details>
  <summary>Alipay / WeChat Pay QR-Codes anzeigen</summary>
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

## Danksagung

- [bylinxx/MacCalendar](https://github.com/bylinxx/MacCalendar) — Inspiration für die Darstellung von Mondkalender und Feiertagen in der Menüleiste
- [NateScarlet/holiday-cn](https://github.com/NateScarlet/holiday-cn) — Datenformat für gesetzliche Feiertage

## Lizenz

[MIT License](../../LICENSE)
