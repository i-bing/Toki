<div align="center">
 <img src="../images/icon.png" width="120" alt="Toki" />
 <h1>Toki</h1>
 <p><b>음력 만세력, 절기·공휴일 배지, 자연어 빠른 입력 및 원클릭 화상 회의 참여를 지원하는 초경량 네이티브 macOS 메뉴 막대 캘린더</b></p>
  <p><i>시간과 사계절의 리듬을 뜻하는 고전 한자 「時」에서 유래했으며, 시계의 경쾌한 Tick-Tock 똑딱 소리를 닮았습니다.</i></p>
 <p><a href="../../README.md">English</a> · <a href="README_CN.md">中文</a> · <a href="README_TW.md">繁體</a> · <a href="README_JA.md">日本語</a> · 한국어 · <a href="README_DE.md">Deutsch</a> · <a href="README_FR.md">Français</a> · <a href="README_ES.md">Español</a> · <a href="README_PL.md">Polski</a> · <a href="README_PT-BR.md">Português</a> · <a href="README_UA.md">Українська</a> · <a href="README_RU.md">Русский</a></p>
 <a href="https://gophers.work/toki/"><img src="https://img.shields.io/badge/website-gophers.work%2Ftoki-EA5445?style=flat-square" alt="Website"></a>
 <a href="https://github.com/i-bing/Toki/stargazers"><img src="https://img.shields.io/github/stars/i-bing/Toki?style=flat-square" alt="Stars"></a>
 <a href="https://github.com/i-bing/Toki/releases"><img src="https://img.shields.io/github/v/release/i-bing/Toki?label=version&style=flat-square" alt="Version"></a>
 <a href="../../LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square" alt="License"></a>
 <img src="https://img.shields.io/badge/macOS-15.0%2B-orange?style=flat-square" alt="macOS 15.0+">
 <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6">
</div>

<br />

<p align="center">
 <img src="../images/preview.png" width="900" alt="Toki 라이트 및 다크 모드 미리보기" />
</p>

## 주요 기능

- **100% 로컬 양방향 동기화**: Apple 캘린더 및 미리 알림과 직접 연동하여 iCloud, Google, Outlook/Exchange, Feishu/Lark, CalDAV 일정과 미리 알림을 별도 로그인이나 원격 추적 없이 로컬에서 동기화합니다.
- **음력 만세력·24절기·휴일 배지**: 음력 날짜, 천간·지지 띠, Jean Meeus 천문 알고리즘 기반 24절기 및 `2015–2027` 법정 휴일 / 대체 근무일 배지를 내장하며, 설정에서 원클릭 온라인 갱신을 지원합니다.
- **원클릭 화상 회의 참여**: 일정 장소 및 메모에서 **Zoom, Microsoft Teams, Google Meet, Webex, Tencent Meeting, Feishu/Lark, DingTalk** 링크를 자동 감지하여 즉시 `[참여]` 버튼을 표시합니다(`J` 키로 다음 회의 바로 입장).
- **자연어 빠른 일정 입력**: `N` 키를 눌러 영어 또는 중국어 자연어로 일정과 할 일을 실시간 토큰 미리보기와 함께 생성할 수 있습니다:
 - `Pickleball with Tom tomorrow from 10 to 12 /sport`
 - `Architecture review Friday 15:00-16:00 /work`
 - `!todo Submit weekly release notes tomorrow at 17:30`
- **다중 시간대 메뉴 막대 시계 및 반투명 UI**: 다중 시간대 포맷(`HH:mm | HH:mm@UTC 'UTC'`), 다음 회의 카운트다운, 5단계 반투명 머티리얼(`Ultra Thin` ~ `Opaque`), 라이트/다크 모드 자동 전환, 트랙패드 두 손가락 좌우 스와이프 월 이동, 화면 고정(Pin) 및 `toki://` URL 자동화(`open toki://today`, `open toki://date/2026-12-31`)를 지원합니다.
- **네이티브 macOS 경험 및 오프라인 개인정보 보호**: 메뉴 막대와 데스크톱 위젯이 macOS 라이트/다크 모드에 자연스럽게 어우러지며 언제든 즉시 일정을 확인할 수 있습니다. 별도 계정 가입이나 클라우드 전송 없이 Mac 기본 캘린더 및 미리 알림과 100% 로컬로 연동됩니다.

## 설치 방법

### 빌드된 앱 다운로드

[GitHub Releases](https://github.com/i-bing/Toki/releases/latest)에서 `Toki-v0.0.2-macos-arm64.dmg`을 다운로드한 뒤 압축을 풀고 `Toki.app`을 `/Applications` 폴더로 이동하세요.

> Ad-hoc 코드 서명을 사용하므로 첫 실행 시 macOS Gatekeeper 안내가 나타나면 터미널에서 `xattr -cr /Applications/Toki.app`을 한 번 실행해 주세요.

### 소스 코드에서 빌드

요구 사항: macOS 15.0 이상, Swift 6.0 이상(Command Line Tools 또는 Xcode):

```bash
git clone https://github.com/i-bing/Toki.git
cd Toki

# 유닛 테스트 실행
swift test

# dist/Toki.app 빌드 및 Ad-hoc 서명
chmod +x scripts/build_app.sh
./scripts/build_app.sh

# 앱 실행 또는 /Applications로 복사
open dist/Toki.app
# cp -R dist/Toki.app /Applications/
```

## 키보드 단축키

| 단축키 | 동작 |
| :--- | :--- |
| `⌥⌘C` (사용자 지정 가능) | 전역에서 `Toki` 팝오버 열기 / 닫기 |
| `Space` | 오늘 날짜로 이동 |
| `← / →`, `↑ / ↓` | 이전 / 다음 날, 이전 / 다음 주 |
| `[` / `]` 또는 `⌘← / ⌘→` | 이전 / 다음 달 (트랙패드 두 손가락 스와이프 지원) |
| `N` / `⌘N` | 자연어 빠른 입력창 토글 / 새 일정 편집 창 열기 |
| `G` | 연 / 월 빠른 이동 바 열기 |
| `P` | 캘린더 팝오버 데스크톱 최상단 고정 / 해제 |
| `J` | 다음 온라인 회의 원클릭 참여 |
| `⌘,` | 5개 탭 환경설정 창 열기 |

## 후원하기

`Toki`가 매일 시간을 아껴 준다면 저장소에 **Star**를 눌러 주시거나 **GitHub Sponsors**를 통해 응원해 주세요:

<p align="center">
  <a href="https://github.com/sponsors/i-bing" target="_blank">
    <img src="https://img.shields.io/badge/Sponsor-GitHub_Sponsors-ea4aaa?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="Sponsor on GitHub" />
  </a>
</p>

<details>
  <summary>Alipay / WeChat Pay QR 코드 보기</summary>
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

## 감사의 글

- [bylinxx/MacCalendar](https://github.com/bylinxx/MacCalendar) — 메뉴 막대 음력·절기 및 휴일 표시 디자인 영감
- [NateScarlet/holiday-cn](https://github.com/NateScarlet/holiday-cn) — 공휴일 및 대체 근무일 데이터 형식 호환

## 라이선스

[MIT License](../../LICENSE)
