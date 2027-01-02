<div align="center">
 <img src="../images/icon.png" width="120" alt="Toki" />
 <h1>Toki</h1>
 <p><b>Швидкий нативний календар у рядку меню macOS із місячним календарем, позначками свят, введенням природною мовою та приєднанням до зустрічей в один клік</b></p>
  <p><i>Походить від класичного східноазійського слова на позначення часу й ритму чотирьох пір року — і перегукується з чітким тік-так годинника.</i></p>
 <p><a href="../../README.md">English</a> · <a href="README_CN.md">中文</a> · <a href="README_TW.md">繁體</a> · <a href="README_JA.md">日本語</a> · <a href="README_KR.md">한국어</a> · <a href="README_DE.md">Deutsch</a> · <a href="README_FR.md">Français</a> · <a href="README_ES.md">Español</a> · <a href="README_PL.md">Polski</a> · <a href="README_PT-BR.md">Português</a> · Українська · <a href="README_RU.md">Русский</a></p>
 <a href="https://gophers.work/toki/"><img src="https://img.shields.io/badge/website-gophers.work%2Ftoki-EA5445?style=flat-square" alt="Website"></a>
 <a href="https://github.com/i-bing/Toki/stargazers"><img src="https://img.shields.io/github/stars/i-bing/Toki?style=flat-square" alt="Stars"></a>
 <a href="https://github.com/i-bing/Toki/releases"><img src="https://img.shields.io/github/v/release/i-bing/Toki?label=version&style=flat-square" alt="Version"></a>
 <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square" alt="License"></a>
 <img src="https://img.shields.io/badge/macOS-15.0%2B-orange?style=flat-square" alt="macOS 15.0+">
 <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
</div>

<br />

<p align="center">
 <img src="../images/preview.png" width="900" alt="Попередній перегляд Toki у світлій і темній темах" />
</p>

## Можливості

- **100% локальна двостороння синхронізація**: Пряма інтеграція з Календарем і Нагадуваннями Apple для перегляду, створення й редагування подій та нагадувань з iCloud, Google, Outlook/Exchange, Feishu/Lark і CalDAV — без сторонніх облікових записів і без жодної телеметрії.
- **Місячний альманах, сонячні сезони та свята**: Вбудований місячний календар, знаки зодіаку, 24 сонячні сезони за астрономічними формулами Жана Меуса, а також позначки вихідних і робочих субот на `2015–2027` роки з оновленням `holiday-cn` в один клік.
- **Миттєве приєднання до відеозустрічей**: Автоматично розпізнає посилання **Zoom, Microsoft Teams, Google Meet, Webex, Tencent Meeting, Feishu/Lark і DingTalk** у місці або нотатках події та показує кнопку `[Приєднатися]` (клавіша `J` відкриває найближчу зустріч).
- **Швидке введення природною мовою**: Натисніть `N`, щоб миттєво створити подію або нагадування англійською чи китайською мовою з живим попереднім переглядом розпізнаних полів:
 - `Pickleball with Tom tomorrow from 10 to 12 /sport`
 - `Architecture review Friday 15:00-16:00 /work`
 - `!todo Submit weekly release notes tomorrow at 17:30`
- **Годинник для кількох часових поясів і напівпрозорий інтерфейс**: Підтримка кількох часових поясів у рядку меню (`HH:mm | HH:mm@UTC 'UTC'`), зворотний відлік до наступної зустрічі, 5 рівнів матового скла (`Ultra Thin` — `Opaque`), адаптивна світла/темна тема, перегортання місяців свайпом двома пальцями по трекпаду, закріплення поверх вікон та URL-схема `toki://` (`open toki://today` або `open toki://date/2026-12-31`).
- **Нативний досвід macOS і приватність офлайн**: Створено спеціально для macOS — панель у рядку меню та віджети на робочому столі природно поєднуються зі світлою й темною темами. Працює на 100% локально без реєстрації акаунтів, без хмарної прив’язки та без відстеження, напряму з вбудованими Календарем і Нагадуваннями Mac.

## Встановлення

### Завантажити готовий застосунок

Завантажте `Toki-v0.0.2-macos-arm64.dmg` зі сторінки [GitHub Releases](https://github.com/i-bing/Toki/releases/latest), розпакуйте архів і перемістіть `Toki.app` до `/Applications`.

> Оскільки застосунок підписано локальним ad-hoc підписом, під час першого запуску за появи попередження Gatekeeper виконайте один раз у Терміналі: `xattr -cr /Applications/Toki.app`.

### Збирання з вихідного коду

Вимоги: macOS 15.0+ та Swift 6.0+ (Command Line Tools або Xcode):

```bash
git clone https://github.com/i-bing/Toki.git
cd Toki

# Запуск модульних тестів
swift test

# Збирання та підпис dist/Toki.app
chmod +x scripts/build_app.sh
./scripts/build_app.sh

# Запуск або копіювання до /Applications
open dist/Toki.app
# cp -R dist/Toki.app /Applications/
```

## Гарячі клавіші

| Комбінація | Дія |
| :--- | :--- |
| `⌥⌘C` (Налаштовується) | Глобально відкрити / закрити панель `Toki` |
| `Space` | Повернутися до сьогоднішньої дати |
| `← / →`, `↑ / ↓` | Попередній / наступний день, попередній / наступний тиждень |
| `[` / `]` або `⌘← / ⌘→` | Попередній / наступний місяць (також працює свайп двома пальцями) |
| `N` / `⌘N` | Панель швидкого введення / Відкрити окреме вікно редактора події |
| `G` | Швидкий перехід до року / місяця |
| `P` | Закріпити / відкріпити календар поверх робочого столу |
| `J` | В один клік приєднатися до наступної онлайн-зустрічі |
| `⌘,` | Відкрити вікно налаштувань (5 вкладок) |

## Підтримка проєкту

Якщо `Toki` щодня заощаджує ваш час, поставте **Star** репозиторію, створіть issue/PR або підтримайте автора через **GitHub Sponsors**:

<p align="center">
  <a href="https://github.com/sponsors/i-bing" target="_blank">
    <img src="https://img.shields.io/badge/Sponsor-GitHub_Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="Sponsor on GitHub" />
  </a>
</p>

<details>
  <summary>Показати QR-коди Alipay / WeChat Pay</summary>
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

## Подяки

- [bylinxx/MacCalendar](https://github.com/bylinxx/MacCalendar) — Натхнення для відображення місячного календаря та свят у рядку меню
- [NateScarlet/holiday-cn](https://github.com/NateScarlet/holiday-cn) — Формат даних святкових днів

## Ліцензія

[MIT License](../../LICENSE)
