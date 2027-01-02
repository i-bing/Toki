<div align="center">
 <img src="../images/icon.png" width="120" alt="Toki" />
 <h1>Toki</h1>
 <p><b>Быстрый нативный календарь в строке меню macOS с лунным календарём, метками праздников, вводом на естественном языке и подключением к встречам в один клик</b></p>
  <p><i>Происходит от классического восточноазиатского слова, обозначающего время и ритм четырёх сезонов, и перекликается с чётким тик-так часов.</i></p>
 <p><a href="../../README.md">English</a> · <a href="README_CN.md">中文</a> · <a href="README_TW.md">繁體</a> · <a href="README_JA.md">日本語</a> · <a href="README_KR.md">한국어</a> · <a href="README_DE.md">Deutsch</a> · <a href="README_FR.md">Français</a> · <a href="README_ES.md">Español</a> · <a href="README_PL.md">Polski</a> · <a href="README_PT-BR.md">Português</a> · <a href="README_UA.md">Українська</a> · Русский</p>
 <a href="https://gophers.work/toki/"><img src="https://img.shields.io/badge/website-gophers.work%2Ftoki-EA5445?style=flat-square" alt="Website"></a>
 <a href="https://github.com/i-bing/Toki/stargazers"><img src="https://img.shields.io/github/stars/i-bing/Toki?style=flat-square" alt="Stars"></a>
 <a href="https://github.com/i-bing/Toki/releases"><img src="https://img.shields.io/github/v/release/i-bing/Toki?label=version&style=flat-square" alt="Version"></a>
 <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square" alt="License"></a>
 <img src="https://img.shields.io/badge/macOS-15.0%2B-orange?style=flat-square" alt="macOS 15.0+">
 <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
</div>

<br />

<p align="center">
 <img src="../images/preview.png" width="900" alt="Предпросмотр Toki в светлой и тёмной темах" />
</p>

## Возможности

- **100% локальная двусторонняя синхронизация**: Напрямую интегрируется с Календарём и Напоминаниями Apple для чтения, создания и редактирования событий и напоминаний из iCloud, Google, Outlook/Exchange, Feishu/Lark и CalDAV — без облачной регистрации и без какой-либо телеметрии.
- **Лунный календарь, солнечные сезоны и праздники**: Встроенный лунный календарь, знаки зодиака, 24 солнечных сезона по астрономическим алгоритмам Жана Меуса, а также метки официальных выходных и рабочих переносов на `2015–2027` годы с обновлением `holiday-cn` в один клик.
- **Подключение к видеовстречам в один клик**: Автоматически распознаёт ссылки **Zoom, Microsoft Teams, Google Meet, Webex, Tencent Meeting, Feishu/Lark и DingTalk** в поле места или заметок и выводит кнопку `[Войти]` (клавиша `J` мгновенно открывает ближайшую встречу).
- **Быстрый ввод на естественном языке**: Нажмите `N`, чтобы добавить событие или задачу на английском или китайском языке с мгновенной подсветкой распознанных параметров:
 - `Pickleball with Tom tomorrow from 10 to 12 /sport`
 - `Architecture review Friday 15:00-16:00 /work`
 - `!todo Submit weekly release notes tomorrow at 17:30`
- **Часы с несколькими часовыми поясами и эффект матового стекла**: Форматы нескольких часовых поясов в строке меню (`HH:mm | HH:mm@UTC 'UTC'`), обратный отсчёт до следующей встречи, 5 уровней прозрачности (`Ultra Thin` — `Opaque`), адаптивная светлая и тёмная тема, переключение месяцев свайпом двумя пальцами по трекпаду, закрепление окна поверх рабочего стола и URL-схема `toki://` (`open toki://today` или `open toki://date/2026-12-31`).
- **Нативный опыт macOS и приватность офлайн**: Создан специально для macOS — календарь в строке меню и виджеты на рабочем столе гармонично сочетаются со светлой и тёмной темами. Работает на 100% локально без регистрации аккаунтов, без привязки к облаку и без отслеживания, напрямую со встроенными Календарём и Напоминаниями Mac.

## Установка

### Скачать готовое приложение

Скачайте `Toki-v0.0.2-macos-arm64.dmg` со страницы [GitHub Releases](https://github.com/i-bing/Toki/releases/latest), распакуйте архив и переместите `Toki.app` в `/Applications`.

> Поскольку приложение подписано локальной ad-hoc подписью, при появлении предупреждения Gatekeeper во время первого запуска выполните один раз в Терминале: `xattr -cr /Applications/Toki.app`.

### Сборка из исходного кода

Требования: macOS 15.0+ и Swift 6.0+ (Command Line Tools или Xcode):

```bash
git clone https://github.com/i-bing/Toki.git
cd Toki

# Запуск модульных тестов
swift test

# Сборка и подпись dist/Toki.app
chmod +x scripts/build_app.sh
./scripts/build_app.sh

# Запуск или копирование в /Applications
open dist/Toki.app
# cp -R dist/Toki.app /Applications/
```

## Горячие клавиши

| Сочетание | Действие |
| :--- | :--- |
| `⌥⌘C` (Настраивается) | Глобально показать / скрыть панель `Toki` |
| `Space` | Вернуться к сегодняшней дате |
| `← / →`, `↑ / ↓` | Предыдущий / следующий день, предыдущая / следующая неделя |
| `[` / `]` или `⌘← / ⌘→` | Предыдущий / следующий месяц (также работает свайп двумя пальцами) |
| `N` / `⌘N` | Строка быстрого ввода / Открыть отдельное окно редактора события |
| `G` | Быстрый переход к году / месяцу |
| `P` | Закрепить / открепить календарь поверх рабочего стола |
| `J` | В один клик подключиться к ближайшей онлайн-встрече |
| `⌘,` | Открыть окно настроек (5 вкладок) |

## Поддержка проекта

Если `Toki` экономит ваше время каждый день, поставьте **Star** репозиторию, создайте issue/PR или поддержите проект через **GitHub Sponsors**:

<p align="center">
  <a href="https://github.com/sponsors/i-bing" target="_blank">
    <img src="https://img.shields.io/badge/Sponsor-GitHub_Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="Sponsor on GitHub" />
  </a>
</p>

<details>
  <summary>Показать QR-коды Alipay / WeChat Pay</summary>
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

## Благодарности

- [bylinxx/MacCalendar](https://github.com/bylinxx/MacCalendar) — Вдохновение для отображения лунного календаря и праздников в строке меню
- [NateScarlet/holiday-cn](https://github.com/NateScarlet/holiday-cn) — Формат данных праздничных дней

## Лицензия

[MIT License](../../LICENSE)
