<div align="center">
 <img src="../images/icon.png" width="120" alt="Toki" />
 <h1>Toki</h1>
 <p><b>Calendrier natif ultra-léger dans la barre des menus macOS avec almanach lunaire, jours fériés, saisie en langage naturel et accès aux réunions en un clic</b></p>
  <p><i>Issu du mot classique d'Asie de l'Est désignant le temps et le rythme des quatre saisons — tout en évoquant le tic-tac précis d'une horloge.</i></p>
 <p><a href="../../README.md">English</a> · <a href="README_CN.md">中文</a> · <a href="README_TW.md">繁體</a> · <a href="README_JA.md">日本語</a> · <a href="README_KR.md">한국어</a> · <a href="README_DE.md">Deutsch</a> · Français · <a href="README_ES.md">Español</a> · <a href="README_PL.md">Polski</a> · <a href="README_PT-BR.md">Português</a> · <a href="README_UA.md">Українська</a> · <a href="README_RU.md">Русский</a></p>
 <a href="https://gophers.work/toki/"><img src="https://img.shields.io/badge/website-gophers.work%2Ftoki-EA5445?style=flat-square" alt="Website"></a>
 <a href="https://github.com/i-bing/Toki/stargazers"><img src="https://img.shields.io/github/stars/i-bing/Toki?style=flat-square" alt="Stars"></a>
 <a href="https://github.com/i-bing/Toki/releases"><img src="https://img.shields.io/github/v/release/i-bing/Toki?label=version&style=flat-square" alt="Version"></a>
 <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square" alt="License"></a>
 <img src="https://img.shields.io/badge/macOS-15.0%2B-orange?style=flat-square" alt="macOS 15.0+">
 <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
</div>

<br />

<p align="center">
 <img src="../images/preview.png" width="900" alt="Aperçu clair et sombre de Toki" />
</p>

## Fonctionnalités

- **Synchronisation bidirectionnelle 100 % locale** : Se connecte directement à Calendrier et Rappels Apple pour afficher, créer et modifier vos événements et rappels sur iCloud, Google, Outlook/Exchange, Feishu/Lark et CalDAV — sans compte externe ni télémétrie.
- **Almanach lunaire, termes solaires et jours fériés** : Calendrier lunaire intégré, cycle sexagésimal et zodiaque, 24 termes solaires calculés via les algorithmes astronomiques de Jean Meeus, ainsi que les badges officiels de congés et jours travaillés pour `2015–2027` (avec synchronisation `holiday-cn` en un clic).
- **Rejoindre une réunion vidéo en un clic** : Détecte automatiquement les liens **Zoom, Microsoft Teams, Google Meet, Webex, Tencent Meeting, Feishu/Lark et DingTalk** dans le lieu ou les notes et affiche un bouton `[Rejoindre]` immédiat (touche `J` pour la prochaine réunion).
- **Saisie rapide en langage naturel** : Appuyez sur `N` pour ajouter un événement ou un rappel en anglais ou en chinois avec aperçu instantané des jetons :
 - `Pickleball with Tom tomorrow from 10 to 12 /sport`
 - `Architecture review Friday 15:00-16:00 /work`
 - `!todo Submit weekly release notes tomorrow at 17:30`
- **Horloge multi-fuseaux horaires et interface translucide** : Formats multi-fuseaux dans la barre des menus (`HH:mm | HH:mm@UTC 'UTC'`), compte à rebours avant la prochaine réunion, 5 matériaux de transparence (`Ultra Thin` à `Opaque`), mode clair/sombre adaptatif, balayage horizontal à deux doigts sur le trackpad pour changer de mois, épinglage sur le bureau et schéma d'URL `toki://` (`open toki://today` ou `open toki://date/2026-12-31`).
- **Expérience native macOS et confidentialité hors ligne** : Pensé pour s'intégrer naturellement à macOS (barre des menus, widgets de bureau, modes clair et sombre) — fonctionnement 100 % local sans compte requis, sans dépendance cloud et sans suivi, directement relié à Calendrier et Rappels d'Apple.

## Installation

### Télécharger l'application précompilée

Téléchargez `Toki-v0.0.2-macos-arm64.dmg` depuis [GitHub Releases](https://github.com/i-bing/Toki/releases/latest), décompressez l'archive et déplacez `Toki.app` dans `/Applications`.

> L'application utilisant une signature ad-hoc, exécutez une fois `xattr -cr /Applications/Toki.app` dans le Terminal si macOS Gatekeeper affiche un avertissement au premier lancement.

### Compiler depuis les sources

Prérequis : macOS 15.0+ et Swift 6.0+ (Command Line Tools ou Xcode) :

```bash
git clone https://github.com/i-bing/Toki.git
cd Toki

# Lancer les tests unitaires
swift test

# Compiler et signer dist/Toki.app
chmod +x scripts/build_app.sh
./scripts/build_app.sh

# Ouvrir ou copier dans /Applications
open dist/Toki.app
# cp -R dist/Toki.app /Applications/
```

## Raccourcis clavier

| Raccourci | Action |
| :--- | :--- |
| `⌥⌘C` (Personnalisable) | Afficher / masquer `Toki` globalement |
| `Space` | Revenir à aujourd'hui |
| `← / →`, `↑ / ↓` | Jour précédent / suivant, semaine précédente / suivante |
| `[` / `]` ou `⌘← / ⌘→` | Mois précédent / suivant (balayage trackpad à deux doigts pris en charge) |
| `N` / `⌘N` | Barre de saisie rapide / Ouvrir l'éditeur complet |
| `G` | Aller directement à une année / un mois |
| `P` | Épingler / détacher le calendrier sur le bureau |
| `J` | Rejoindre la prochaine réunion en ligne en un clic |
| `⌘,` | Ouvrir la fenêtre des préférences (5 onglets) |

## Soutenir le projet

Si `Toki` vous fait gagner du temps au quotidien, n'hésitez pas à laisser une **Star**, ouvrir une issue/PR ou soutenir le projet via **GitHub Sponsors** :

<p align="center">
  <a href="https://github.com/sponsors/i-bing" target="_blank">
    <img src="https://img.shields.io/badge/Sponsor-GitHub_Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="Sponsor on GitHub" />
  </a>
</p>

<details>
  <summary>Afficher les QR codes Alipay / WeChat Pay</summary>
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

## Remerciements

- [bylinxx/MacCalendar](https://github.com/bylinxx/MacCalendar) — Inspiration pour l'affichage de l'almanach lunaire et des jours fériés dans la barre des menus
- [NateScarlet/holiday-cn](https://github.com/NateScarlet/holiday-cn) — Format des données de jours fériés

## Licence

[MIT License](../../LICENSE)
