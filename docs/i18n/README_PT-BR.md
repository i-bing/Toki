<div align="center">
 <img src="../images/icon.png" width="120" alt="Toki" />
 <h1>Toki</h1>
 <p><b>Calendário nativo e rápido na barra de menus do macOS com almanaque lunar, feriados, entrada em linguagem natural e acesso a reuniões com um clique</b></p>
  <p><i>Inspirado na palavra clássica do Leste Asiático para o tempo e o ritmo das quatro estações — ecoando também o nítido tique-taque de um relógio.</i></p>
 <p><a href="../../README.md">English</a> · <a href="README_CN.md">中文</a> · <a href="README_TW.md">繁體</a> · <a href="README_JA.md">日本語</a> · <a href="README_KR.md">한국어</a> · <a href="README_DE.md">Deutsch</a> · <a href="README_FR.md">Français</a> · <a href="README_ES.md">Español</a> · <a href="README_PL.md">Polski</a> · Português · <a href="README_UA.md">Українська</a> · <a href="README_RU.md">Русский</a></p>
 <a href="https://gophers.work/toki/"><img src="https://img.shields.io/badge/website-gophers.work%2Ftoki-EA5445?style=flat-square" alt="Website"></a>
 <a href="https://github.com/i-bing/Toki/stargazers"><img src="https://img.shields.io/github/stars/i-bing/Toki?style=flat-square" alt="Stars"></a>
 <a href="https://github.com/i-bing/Toki/releases"><img src="https://img.shields.io/github/v/release/i-bing/Toki?label=version&style=flat-square" alt="Version"></a>
 <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square" alt="License"></a>
 <img src="https://img.shields.io/badge/macOS-15.0%2B-orange?style=flat-square" alt="macOS 15.0+">
 <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
</div>

<br />

<p align="center">
 <img src="../images/preview.png" width="900" alt="Prévia do Toki nos modos claro e escuro" />
</p>

## Recursos

- **Sincronização bidirecional 100% local**: Conecta-se diretamente ao Calendário e Lembretes da Apple para exibir, criar e editar eventos e lembretes do iCloud, Google, Outlook/Exchange, Feishu/Lark e CalDAV — sem login externo e com zero telemetria.
- **Almanaque lunar, termos solares e feriados**: Calendário lunar integrado, ciclo sexagesimal e zodíaco, 24 termos solares calculados pelos algoritmos astronômicos de Jean Meeus e indicadores de feriados / dias úteis compensados para `2015–2027` (com atualização online via `holiday-cn` em um clique).
- **Entrar em reuniões com um clique**: Detecta automaticamente links do **Zoom, Microsoft Teams, Google Meet, Webex, Tencent Meeting, Feishu/Lark e DingTalk** no local ou nas notas do evento e exibe um botão instantâneo `[Entrar]` (atalho `J` para a próxima reunião).
- **Entrada rápida em linguagem natural**: Pressione `N` para criar compromissos ou lembretes em inglês ou chinês com pré-visualização em tempo real:
 - `Pickleball with Tom tomorrow from 10 to 12 /sport`
 - `Architecture review Friday 15:00-16:00 /work`
 - `!todo Submit weekly release notes tomorrow at 17:30`
- **Relógio com múltiplos fusos horários e visual translúcido**: Suporte a múltiplos fusos na barra de menus (`HH:mm | HH:mm@UTC 'UTC'`), contagem regressiva para a próxima reunião, 5 níveis de transparência (`Ultra Thin` a `Opaque`), tema claro/escuro adaptável, gesto de deslizar com dois dedos no trackpad para trocar de mês, fixação na mesa e automação via URL `toki://` (`open toki://today` ou `open toki://date/2026-12-31`).
- **Experiência nativa no macOS e privacidade offline**: Criado sob medida para o macOS, com painel na barra de menus e widgets de mesa integrados aos modos claro e escuro — 100% local, sem necessidade de conta, sem dependência de nuvem e sem rastreamento, integrado diretamente ao Calendário e Lembretes do Mac.

## Instalação

### Baixar aplicativo compilado

Baixe `Toki-v0.0.2-macos-arm64.dmg` em [GitHub Releases](https://github.com/i-bing/Toki/releases/latest), extraia o arquivo e mova `Toki.app` para `/Applications`.

> Como o `Toki.app` utiliza assinatura ad-hoc, execute `xattr -cr /Applications/Toki.app` uma vez no Terminal caso o macOS Gatekeeper exiba um aviso na primeira abertura.

### Compilar a partir do código-fonte

Requisitos: macOS 15.0+ e Swift 6.0+ (Command Line Tools ou Xcode):

```bash
git clone https://github.com/i-bing/Toki.git
cd Toki

# Executar testes unitários
swift test

# Compilar e assinar dist/Toki.app
chmod +x scripts/build_app.sh
./scripts/build_app.sh

# Abrir ou copiar para /Applications
open dist/Toki.app
# cp -R dist/Toki.app /Applications/
```

## Atalhos de teclado

| Atalho | Ação |
| :--- | :--- |
| `⌥⌘C` (Personalizável) | Abrir / fechar o painel do `Toki` globalmente |
| `Space` | Voltar para hoje |
| `← / →`, `↑ / ↓` | Dia anterior / seguinte, semana anterior / seguinte |
| `[` / `]` ou `⌘← / ⌘→` | Mês anterior / seguinte (também aceita gesto de dois dedos no trackpad) |
| `N` / `⌘N` | Alternar entrada rápida em linguagem natural / Abrir janela de edição |
| `G` | Ir rapidamente para ano / mês |
| `P` | Fixar / desafixar o painel na área de trabalho |
| `J` | Entrar na próxima reunião online com um clique |
| `⌘,` | Abrir janela de Preferências (5 abas) |

## Apoie o projeto

Se o `Toki` economiza seu tempo todos os dias, deixe uma **Star** no repositório, abra uma issue/PR ou apoie via **GitHub Sponsors**:

<p align="center">
  <a href="https://github.com/sponsors/i-bing" target="_blank">
    <img src="https://img.shields.io/badge/Sponsor-GitHub_Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="Sponsor on GitHub" />
  </a>
</p>

<details>
  <summary>Mostrar códigos QR do Alipay / WeChat Pay</summary>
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

## Agradecimentos

- [bylinxx/MacCalendar](https://github.com/bylinxx/MacCalendar) — Inspiração para a exibição do calendário lunar e feriados na barra de menus
- [NateScarlet/holiday-cn](https://github.com/NateScarlet/holiday-cn) — Formato de dados de feriados

## Licença

[MIT License](../../LICENSE)
