<div align="center">
 <img src="../images/icon.png" width="120" alt="Toki" />
 <h1>Toki</h1>
 <p><b>Szybki, natywny kalendarz w pasku menu macOS z kalendarzem księżycowym, oznaczeniami świąt, wpisywaniem w języku naturalnym i dołączaniem do spotkań jednym kliknięciem</b></p>
  <p><i>Nazwa pochodzi od klasycznego wschodnioazjatyckiego słowa oznaczającego czas i rytm czterech pór roku — i przywodzi na myśl wyraźne tik-tak zegara.</i></p>
 <p><a href="../../README.md">English</a> · <a href="README_CN.md">中文</a> · <a href="README_TW.md">繁體</a> · <a href="README_JA.md">日本語</a> · <a href="README_KR.md">한국어</a> · <a href="README_DE.md">Deutsch</a> · <a href="README_FR.md">Français</a> · <a href="README_ES.md">Español</a> · Polski · <a href="README_PT-BR.md">Português</a> · <a href="README_UA.md">Українська</a> · <a href="README_RU.md">Русский</a></p>
 <a href="https://gophers.work/toki/"><img src="https://img.shields.io/badge/website-gophers.work%2Ftoki-EA5445?style=flat-square" alt="Website"></a>
 <a href="https://github.com/i-bing/Toki/stargazers"><img src="https://img.shields.io/github/stars/i-bing/Toki?style=flat-square" alt="Stars"></a>
 <a href="https://github.com/i-bing/Toki/releases"><img src="https://img.shields.io/github/v/release/i-bing/Toki?label=version&style=flat-square" alt="Version"></a>
 <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square" alt="License"></a>
 <img src="https://img.shields.io/badge/macOS-15.0%2B-orange?style=flat-square" alt="macOS 15.0+">
 <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
</div>

<br />

<p align="center">
 <img src="../images/preview.png" width="900" alt="Podgląd Toki w trybie jasnym i ciemnym" />
</p>

## Funkcje

- **100% lokalna synchronizacja dwukierunkowa**: Łączy się bezpośrednio z systemowym Kalendarzem i Przypomnieniami Apple, obsługując wydarzenia i przypomnienia z iCloud, Google, Outlook/Exchange, Feishu/Lark i CalDAV — bez logowania do chmury i bez telemetrii.
- **Kalendarz księżycowy i dni ustawowo wolne**: Wbudowany kalendarz księżycowy, znaki zodiaku, 24 okresy słoneczne obliczane algorytmem astronomicznym Jeana Meeusa oraz oznaczenia dni wolnych i odrabianych na lata `2015–2027` (z aktualizacją online `holiday-cn` jednym kliknięciem).
- **Dołączanie do wideospotkań jednym kliknięciem**: Automatycznie wykrywa linki do **Zoom, Microsoft Teams, Google Meet, Webex, Tencent Meeting, Feishu/Lark oraz DingTalk** w lokalizacji lub notatkach i wyświetla przycisk `[Dołącz]` (skrót `J` otwiera najbliższe spotkanie).
- **Szybkie dodawanie w języku naturalnym**: Naciśnij `N`, aby błyskawicznie dodać wydarzenie lub zadanie po angielsku lub chińsku z podglądem rozpoznanych tokenów:
 - `Pickleball with Tom tomorrow from 10 to 12 /sport`
 - `Architecture review Friday 15:00-16:00 /work`
 - `!todo Submit weekly release notes tomorrow at 17:30`
- **Zegar wielu stref czasowych i efekty półprzezroczystości**: Obsługa wielu stref czasowych w pasku menu (`HH:mm | HH:mm@UTC 'UTC'`), odliczanie do kolejnego spotkania, 5 poziomów rozmycia tła (`Ultra Thin` do `Opaque`), automatyczny tryb jasny/ciemny, przewijanie miesięcy gestem dwóch palców na gładziku, przypinanie okna na pulpicie oraz automatyzacja URL `toki://` (`open toki://today` lub `open toki://date/2026-12-31`).
- **Natywne doświadczenie macOS i prywatność offline**: Zaprojektowany specjalnie dla macOS — kalendarz w pasku menu i widżety na biurku naturalnie współgrają z trybem jasnym i ciemnym. Działa w 100% lokalnie bez zakładania konta, bez chmury i bez śledzenia, bezpośrednio z systemowym Kalendarzem i Przypomnieniami.

## Instalacja

### Pobierz gotową aplikację

Pobierz `Toki-v0.0.2-macos-arm64.dmg` z sekcji [GitHub Releases](https://github.com/i-bing/Toki/releases/latest), rozpakuj archiwum i przenieś `Toki.app` do katalogu `/Applications`.

> Ponieważ aplikacja korzysta z podpisu ad-hoc, przy pierwszym uruchomieniu w razie komunikatu Gatekeepera wykonaj jednorazowo w Terminalu: `xattr -cr /Applications/Toki.app`.

### Kompilacja ze źródeł

Wymagania: macOS 15.0+ oraz Swift 6.0+ (Command Line Tools lub Xcode):

```bash
git clone https://github.com/i-bing/Toki.git
cd Toki

# Uruchomienie testów jednostkowych
swift test

# Zbudowanie i podpisanie dist/Toki.app
chmod +x scripts/build_app.sh
./scripts/build_app.sh

# Uruchomienie lub instalacja w /Applications
open dist/Toki.app
# cp -R dist/Toki.app /Applications/
```

## Skróty klawiszowe

| Skrót | Działanie |
| :--- | :--- |
| `⌥⌘C` (Konfigurowalny) | Globalne otwieranie / zamykanie panelu `Toki` |
| `Space` | Powrót do dzisiejszej daty |
| `← / →`, `↑ / ↓` | Poprzedni / następny dzień, poprzedni / następny tydzień |
| `[` / `]` lub `⌘← / ⌘→` | Poprzedni / następny miesiąc (działa też gest dwóch palców na gładziku) |
| `N` / `⌘N` | Szybkie wpisywanie w języku naturalnym / Nowe okno edytora |
| `G` | Szybki skok do wybranego roku i miesiąca |
| `P` | Przypięcie / odpięcie panelu kalendarza na pulpicie |
| `J` | Dołączenie jednym kliknięciem do najbliższego spotkania online |
| `⌘,` | Otwarcie okna ustawień (5 kart) |

## Wsparcie

Jeśli `Toki` ułatwia Ci codzienną pracę, zostaw **Star** w repozytorium, zgłoś sugestię lub wesprzyj projekt przez **GitHub Sponsors**:

<p align="center">
  <a href="https://github.com/sponsors/i-bing" target="_blank">
    <img src="https://img.shields.io/badge/Sponsor-GitHub_Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="Sponsor on GitHub" />
  </a>
</p>

<details>
  <summary>Pokaż kody QR Alipay / WeChat Pay</summary>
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

## Podziękowania

- [bylinxx/MacCalendar](https://github.com/bylinxx/MacCalendar) — Inspiracja dla prezentacji kalendarza księżycowego i świąt w pasku menu
- [NateScarlet/holiday-cn](https://github.com/NateScarlet/holiday-cn) — Format danych o dniach ustawowo wolnych

## Licencja

[MIT License](../../LICENSE)
