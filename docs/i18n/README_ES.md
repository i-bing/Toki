<div align="center">
  <img src="../images/icon.png" width="120" alt="Toki" />
  <h1>Toki</h1>
  <p><b>Calendario nativo y ultraligero en la barra de menús de macOS con almanaque lunar, días festivos, entrada en lenguaje natural y acceso a reuniones en un clic</b></p>
  <p><i>Inspirado en la palabra clásica de Asia Oriental para el tiempo y el ritmo de las cuatro estaciones, evocando además el nítido tic-tac de un reloj.</i></p>
  <p><a href="../../README.md">English</a> · <a href="README_CN.md">中文</a> · <a href="README_TW.md">繁體</a> · <a href="README_JA.md">日本語</a> · <a href="README_KR.md">한국어</a> · <a href="README_DE.md">Deutsch</a> · <a href="README_FR.md">Français</a> · Español · <a href="README_PL.md">Polski</a> · <a href="README_PT-BR.md">Português</a> · <a href="README_UA.md">Українська</a> · <a href="README_RU.md">Русский</a></p>
  <a href="https://gophers.work/toki/"><img src="https://img.shields.io/badge/website-gophers.work%2Ftoki-EA5445?style=flat-square" alt="Website"></a>
  <a href="https://github.com/i-bing/Toki/stargazers"><img src="https://img.shields.io/github/stars/i-bing/Toki?style=flat-square" alt="Stars"></a>
  <a href="https://github.com/i-bing/Toki/releases"><img src="https://img.shields.io/github/v/release/i-bing/Toki?label=version&style=flat-square" alt="Version"></a>
  <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square" alt="License"></a>
  <img src="https://img.shields.io/badge/macOS-15.0%2B-orange?style=flat-square" alt="macOS 15.0+">
  <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
</div>

<br />

<p align="center">
  <img src="../images/preview.png" width="900" alt="Vista previa de Toki en modo claro y oscuro" />
</p>

## Características

- **Sincronización bidireccional 100 % local**: Se conecta directamente con Calendario y Recordatorios de Apple para mostrar, crear, editar y completar eventos y recordatorios en iCloud, Google, Outlook/Exchange, Lark/Feishu y CalDAV, sin inicio de sesión externo y con cero telemetría.
- **Almanaque lunar, términos solares y días festivos**: Superposición opcional del calendario lunar, ciclo sexagesimal y signo zodiacal, 24 términos solares calculados mediante las fórmulas astronómicas de Jean Meeus e insignias oficiales de días libres y laborables para `2015–2027` integradas sin conexión (con sincronización en línea de `holiday-cn` en un clic).
- **Acceso a videollamadas en un clic**: Detecta automáticamente enlaces de **Zoom, Microsoft Teams, Google Meet, Webex, Tencent Meeting, Lark/Feishu y DingTalk** en la ubicación o en las notas y muestra un botón inmediato `[Unirse]` (pulsa `J` para entrar a la próxima reunión).
- **Entrada rápida en lenguaje natural**: Pulsa `N` para crear eventos o recordatorios en lenguaje natural (compatible con inglés y chino) con resaltado de etiquetas en vivo:
  - `Pickleball with Tom tomorrow from 10 to 12 /sport`
  - `Architecture review Friday 15:00-16:00 /work`
  - `!todo Submit weekly release notes tomorrow at 17:30`
- **Reloj multizona horaria e interfaz translúcida**: Admite formatos con múltiples zonas horarias en la barra de menús (`HH:mm | HH:mm@UTC 'UTC'`), cuenta regresiva para la siguiente reunión, 5 materiales translúcidos (`Ultra Thin` a `Opaque`), modo claro y oscuro adaptable, deslizamiento horizontal con dos dedos en el trackpad para cambiar de mes, fijación en el escritorio y automatización mediante esquema URL `toki://` (`open toki://today` o `open toki://date/2026-12-31`).
- **12 idiomas integrados en la interfaz**: Cambio de idioma instantáneo y sin reiniciar desde `Ajustes → General → Idioma` entre **inglés, chino simplificado, chino tradicional, japonés, coreano, alemán, francés, español, polaco, portugués (Brasil), ucraniano y ruso** (con detección automática del idioma del sistema).
- **Experiencia nativa en macOS y privacidad sin conexión**: Diseñado para integrarse de forma natural con macOS (barra de menús, widgets de escritorio y modo claro/oscuro), funcionando 100 % en local sin registro de cuentas, sin bloqueo en la nube y sin rastreo, conectado directamente con Calendario y Recordatorios de tu Mac.

## Instalación

### Instalar con Homebrew (Recomendado)

```bash
brew install --cask i-bing/tap/toki
```

> El Cask de Homebrew elimina automáticamente el atributo de cuarentena de macOS Gatekeeper durante la instalación, por lo que `Toki.app` se abre directamente sin comandos `xattr` manuales.

### Descargar la aplicación precompilada

Descarga `Toki-v0.0.2-macos-arm64.dmg` desde [GitHub Releases](https://github.com/i-bing/Toki/releases/latest), ábrelo y arrastra `Toki.app` a `/Applications`.

> Dado que `Toki.app` utiliza firma de código ad-hoc, ejecuta una sola vez `xattr -cr /Applications/Toki.app` en Terminal si macOS Gatekeeper muestra un aviso en el primer inicio.

### Compilar desde el código fuente

Requisitos: macOS 15.0+ y Swift 6.0+ (Command Line Tools o Xcode):

```bash
git clone https://github.com/i-bing/Toki.git
cd Toki

# Ejecutar pruebas unitarias con Swift Testing
swift test

# Compilar y firmar dist/Toki.app
chmod +x scripts/build_app.sh
./scripts/build_app.sh

# Iniciar o copiar a /Applications
open dist/Toki.app
# cp -R dist/Toki.app /Applications/
```

## Atajos de teclado

| Atajo | Acción |
| :--- | :--- |
| `⌥⌘C` (Personalizable) | Mostrar u ocultar el panel de `Toki` globalmente |
| `Space` | Volver al día de hoy |
| `← / →`, `↑ / ↓` | Día anterior / siguiente, semana anterior / siguiente |
| `[` / `]` o `⌘← / ⌘→` | Mes anterior / siguiente (también admite deslizamiento con dos dedos en el trackpad) |
| `N` / `⌘N` | Mostrar entrada rápida en lenguaje natural / Abrir ventana completa del editor |
| `G` | Abrir barra de salto rápido a año / mes |
| `P` | Fijar / desfijar el panel del calendario en el escritorio |
| `J` | Unirse en un clic a la próxima reunión en línea |
| `⌘,` | Abrir la ventana de ajustes con 5 pestañas |

## Apoyo

Si `Toki` te ahorra tiempo cada día, no dudes en darle una **Star** al repositorio, abrir un issue o PR, o apoyar su desarrollo a través de **GitHub Sponsors**:

<p align="center">
  <a href="https://github.com/sponsors/i-bing" target="_blank">
    <img src="https://img.shields.io/badge/Sponsor-GitHub_Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="Sponsor on GitHub" />
  </a>
</p>

<details>
  <summary>Mostrar códigos QR de Alipay / WeChat Pay</summary>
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

## Agradecimientos

- [bylinxx/MacCalendar](https://github.com/bylinxx/MacCalendar) — Inspiración para la presentación del calendario lunar y los días festivos en la barra de menús de macOS
- [NateScarlet/holiday-cn](https://github.com/NateScarlet/holiday-cn) — Formato de datos para días festivos oficiales y jornadas compensatorias

## Licencia

[MIT License](../../LICENSE)
