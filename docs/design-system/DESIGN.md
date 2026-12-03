---
version: 1.0-draft
name: Esel Darkroom
decidedAt: 2026-12-03
status: 사용자 확인 전 초안 (교수님 피드백 2단계)
description: |
  Esel은 오늘의 색으로 입은 착장을 올리는 패션 SNS다. 이 디자인 시스템은
  "암실(Darkroom)" 방향이다. 따뜻한 먹색 바탕 위에 착장 사진과 짧은 영상이
  가장 밝게 떠오르고, 화면 장치는 조용히 물러난다. 포인트 색은 그날의 색
  하나뿐이며, 색은 언제나 기존 Esel의 입체 물감(PNG)으로 보여 준다. 제목은
  큰 세리프와 명조, 버튼과 본문은 산세리프. 하단은 홈 · 갤러리 피드 · 옷 등록 ·
  색상 변경 · 내 정보 다섯 칸 탭바.

colors:
  canvas: "#1E1E1C"
  surface: "#282826"
  surface-raised: "#32322F"
  hairline: "rgba(242,241,235,0.10)"
  hairline-strong: "rgba(242,241,235,0.18)"
  ink: "#F2F1EB"
  sub: "#C4C3BB"
  muted: "#9A9991"
  disabled: "#5E5D58"
  on-ink: "#1E1E1C"
  error: "#FF8A7A"
  glass: "rgba(40,40,38,0.72)"
  glass-line: "rgba(255,255,255,0.08)"
  dish: "rgba(242,241,235,0.82)"
  dish-line: "rgba(255,255,255,0.55)"
  scrim: "rgba(0,0,0,0.56)"
  shade-photo-bottom: "linear-gradient(rgba(30,30,28,0), rgba(30,30,28,0.78))"
  shade-photo-top: "linear-gradient(rgba(30,30,28,0.5), rgba(30,30,28,0))"
  today: "{paint.camel.hex}"
  today-mark: "{paint.camel.mark}"

paint:
  sage:       { name: 세이지,      hex: "#A8B5A0", mark: "#A8B5A0" }
  butter:     { name: 버터,        hex: "#E3C878", mark: "#E3C878" }
  powder:     { name: 파우더 블루, hex: "#A9BDDC", mark: "#A9BDDC" }
  coral:      { name: 코랄,        hex: "#EE8C76", mark: "#EE8C76" }
  lilac:      { name: 라일락,      hex: "#BBA6D6", mark: "#BBA6D6" }
  terracotta: { name: 테라코타,    hex: "#C2643F", mark: "#C2643F" }
  burgundy:   { name: 버건디,      hex: "#7A2735", mark: "#924E59" }
  olive:      { name: 올리브,      hex: "#6F7445", mark: "#6F7445" }
  cream:      { name: 크림,        hex: "#E9DEC6", mark: "#E9DEC6" }
  charcoal:   { name: 차콜,        hex: "#3F4043", mark: "#626265" }
  camel:      { name: 카멜,        hex: "#C1945F", mark: "#C1945F" }
  cobalt:     { name: 코발트,      hex: "#2648B0", mark: "#405EB9" }
  asset: "paint/esel-paint-{key}.png (1200x600 투명 PNG, 같은 모양에 색만 다름)"

light:
  canvas: "#F9F9FB"
  surface: "#FFFFFF"
  surface-raised: "#F1F1EE"
  hairline: "#E0E1DC"
  hairline-strong: "#D8D9D3"
  ink: "#292A27"
  sub: "#55574F"
  muted: "#6B6D66"
  on-ink: "#F9F9FB"
  error: "#B3261E"
  glass: "rgba(249,249,251,0.62)"

typography:
  masthead:
    fontFamily: Cormorant Garamond
    fontSize: 96px
    fontWeight: 400
    lineHeight: 0.86
    letterSpacing: -0.05em
  display:
    fontFamily: Cormorant Garamond
    fontSize: 44px
    fontWeight: 400
    lineHeight: 1.0
    letterSpacing: -0.03em
  sign:
    fontFamily: Cormorant Garamond Italic
    fontSize: 28px
    fontWeight: 400
    lineHeight: 1.0
    letterSpacing: -0.02em
  heading-xl:
    fontFamily: Nanum Myeongjo
    fontSize: 30px
    fontWeight: 400
    lineHeight: 1.25
    letterSpacing: -0.02em
  heading-lg:
    fontFamily: Nanum Myeongjo
    fontSize: 24px
    fontWeight: 400
    lineHeight: 1.3
    letterSpacing: -0.02em
  title:
    fontFamily: Instrument Sans + 기기 한글 산세리프
    fontSize: 18px
    fontWeight: 600
    lineHeight: 1.35
  body-lg:
    fontFamily: Instrument Sans + 기기 한글 산세리프
    fontSize: 17px
    fontWeight: 400
    lineHeight: 1.5
  body:
    fontFamily: Instrument Sans + 기기 한글 산세리프
    fontSize: 15px
    fontWeight: 400
    lineHeight: 1.5
  label:
    fontFamily: Instrument Sans + 기기 한글 산세리프
    fontSize: 15px
    fontWeight: 600
    lineHeight: 1.3
  caption:
    fontFamily: Instrument Sans + 기기 한글 산세리프
    fontSize: 13px
    fontWeight: 400
    lineHeight: 1.45
  tab-label:
    fontFamily: Instrument Sans + 기기 한글 산세리프
    fontSize: 12px
    fontWeight: 600
    lineHeight: 1.2
  number:
    fontFamily: DM Mono
    fontSize: 12px
    fontWeight: 400
    lineHeight: 1.4
    letterSpacing: 0.02em

rounded:
  none: 0px
  sm: 8px
  md: 12px
  lg: 20px
  full: 9999px

spacing:
  xxs: 4px
  xs: 8px
  sm: 12px
  md: 16px
  lg: 20px
  xl: 24px
  xxl: 32px
  xxxl: 48px
  gutter-gallery: 16px
  gutter-text: 20px
  gallery-gap: 6px

size:
  screen: 393x852
  touch: 48px
  button: 54px
  chip: 38px
  tab-bar: 74px
  tab-icon: 24px
  register: 50px
  dish: 58px
  dish-paint: 46x23px
  avatar: 34px

elevation:
  flat: "none"
  float: "0 12px 32px rgba(0,0,0,0.5)"
  sheet: "0 -8px 32px rgba(0,0,0,0.45)"

motion:
  ease-out: "cubic-bezier(0.23, 1, 0.32, 1)"
  ease-drawer: "cubic-bezier(0.32, 0.72, 0, 1)"
  ease-in-out: "cubic-bezier(0.77, 0, 0.175, 1)"
  spring-tab: "cubic-bezier(0.34, 1.3, 0.64, 1)"
  press: 160ms
  tab-indicator: 420ms
  color-change: 400ms
  sheet: 360ms
  detail-open: 360ms
  detail-close: 260ms
  stagger-step: 40ms
  login-feed-column: 44s / 52s / 48s

components:
  tab-bar:
    backgroundColor: "{colors.glass}"
    border: "1px {colors.glass-line}"
    rounded: "{rounded.full}"
    height: "{size.tab-bar}"
    inset: "14px 좌우, 아래 26px + 안전 영역"
    shadow: "{elevation.float}"
    items: [홈, 갤러리 피드, 옷 등록, 색상 변경, 내 정보]
  tab-item:
    iconColor: "{colors.muted}"
    typography: "{typography.tab-label}"
    textColor: "{colors.muted}"
  tab-item-active:
    iconColor: "{colors.ink}"
    textColor: "{colors.ink}"
    indicator: "6px 점, {colors.today-mark}, 아이콘 아래 9px"
  tab-register:
    backgroundColor: "{colors.ink}"
    iconColor: "{colors.on-ink}"
    rounded: "{rounded.full}"
    size: "{size.register}"
  button-primary:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    height: "{size.button}"
  button-secondary:
    backgroundColor: "transparent"
    border: "1.5px {colors.hairline-strong}"
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    rounded: "{rounded.md}"
    height: "{size.button}"
  button-text:
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    decoration: "밑줄, 간격 5px"
    minHeight: "{size.touch}"
  chip:
    backgroundColor: "transparent"
    border: "1px {colors.hairline-strong}"
    textColor: "{colors.sub}"
    typography: "{typography.label}"
    rounded: "{rounded.sm}"
    height: "{size.chip}"
  chip-selected:
    backgroundColor: "{colors.ink}"
    textColor: "{colors.on-ink}"
    leading: "오늘의 색 물감 또는 {colors.today-mark} 점"
  paint-dish:
    backgroundColor: "{colors.dish}"
    border: "1px {colors.dish-line}"
    rounded: "{rounded.full}"
    size: "{size.dish}"
    content: "물감 PNG {size.dish-paint}"
    lockedBadge: "오른쪽 아래 자물쇠 16px, {colors.canvas} 원 위"
  paint-fan:
    trigger: "물감 접시 60px, 화면 오른쪽 아래(탭바 위)"
    rings: "반지름 80 추천·구독 / 142 내 후보 3색 / 202 많이 고른 색"
    open: "200ms {motion.ease-out}, 0.9에서 1, 항목마다 25ms"
    close: "바깥 누름 또는 × 접시"
  color-row:
    height: 56px
    content: "물감 PNG 64x32 + 색 이름 {typography.label} + 선택 체크"
    divider: "1px {colors.hairline}"
  gallery-tile:
    rounded: "{rounded.none}"
    gap: "{spacing.gallery-gap}"
    columns: 2
    heights: "190에서 280px 사이를 섞음"
    sign: "{typography.sign} 24px, 사진 그림자 위"
  video-badge:
    backgroundColor: "rgba(30,30,28,0.6)"
    textColor: "{colors.ink}"
    typography: "{typography.caption} 600"
    rounded: 6px
    height: 26px
    content: "재생 삼각형 + 영상"
  video-progress:
    height: 3px
    color: "{colors.today-mark}"
    position: "칸 아래"
  photo:
    rounded: "{rounded.none}"
    overlayText: "{colors.shade-photo-bottom} 위에서만"
  sheet:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.lg} 위쪽만"
    handle: "36x4, {colors.hairline-strong}"
    shadow: "{elevation.sheet}"
  input:
    backgroundColor: "{colors.surface}"
    border: "1px {colors.hairline-strong}, 입력 중 {colors.ink}"
    rounded: "{rounded.md}"
    height: 52px
    errorColor: "{colors.error}"
  login-feed:
    columns: 3
    gap: 4px
    direction: "가운데 줄만 아래로, 나머지는 위로"
    fade: "화면 35%부터 {colors.canvas}로"
    pause: "48px 멈춤 버튼 필수"
---

## Overview

Esel 암실은 **사진이 가장 밝은 화면**이다. 바탕은 순수한 검정이 아니라 인화지 보관함 같은 따뜻한 먹색(`{colors.canvas}` `#1E1E1C`)이고, 그 위에서 착장 사진과 짧은 영상만 밝게 떠오른다. 글자는 살짝 누런 종이빛 흰색(`{colors.ink}` `#F2F1EB`)이라 화면이 차갑게 빛나지 않는다.

화면마다 초점은 하나다. 로그인은 흐르는 사진 줄, 홈은 오늘의 표지 한 장, 갤러리는 크기가 섞인 사진 벽, 색상 변경은 물감 접시. 버튼과 칩은 먹과 흰색만 쓰고, 색은 사진과 물감에 맡긴다.

**핵심 특징**
- 따뜻한 먹색 바탕 + 종이빛 흰 글자. 화면 단계는 바탕 → 면(`surface`) → 올린 면(`surface-raised`) 세 개뿐이다.
- **포인트 색은 그날의 색 하나**(`{colors.today}`). 탭바 점, 영상 진행선, 선택한 칩 앞의 물감에만 쓴다. 버튼·바탕·글자를 그 색으로 칠하지 않는다.
- **색은 언제나 물감으로 보여 준다.** 12색은 기존 Esel의 입체 물감 PNG이고, 색을 고르는 곳에서는 밝은 "물감 접시"(`paint-dish`)에 담는다. 평평한 원이나 색 사각형으로 바꾸지 않는다.
- 제목은 큰 세리프(Cormorant Garamond)와 명조(나눔명조), 나머지는 산세리프.
- 모서리 규칙: 사진 0, 칩 8, 버튼·카드·입력 12, 시트 위쪽 20, 탭바·물감 접시·아바타는 완전한 원.
- 글라스는 **탭바와 물감 접시 두 가지에만**. 그림자도 이 둘과 시트에만.

## Colors

### 바탕
- **Canvas** `#1E1E1C`: 모든 화면의 바탕. 사진 사이 여백도 이 색이다.
- **Surface** `#282826`: 시트, 입력칸, 카드처럼 바탕에서 한 단계 올라온 면.
- **Surface raised** `#32322F`: 시트 안에서 한 번 더 구분할 때(선택한 줄 등).
- **Hairline** 10% / **Hairline strong** 18%: 종이빛 흰색을 투명하게 깐 1px 선. 목록 구분선과 칩·보조 버튼 테두리.

### 글자
| 토큰 | 값 | 바탕 대비 | 쓰는 곳 |
|---|---|---|---|
| ink | `#F2F1EB` | 16.6 : 1 | 제목, 본문, 선택된 아이콘 |
| sub | `#C4C3BB` | 10.6 : 1 | 보조 글, 칩 글자 |
| muted | `#9A9991` | 6.6 : 1 | 쉬는 탭, 날짜·시각. 이보다 흐린 글자는 쓰지 않는다 |
| disabled | `#5E5D58` | 2.8 : 1 | 비활성 상태에만(읽어야 하는 글자에 쓰지 않음) |
| error | `#FF8A7A` | 8.2 : 1 | 오류 문구 |

대비는 모두 `canvas` 기준이고 `surface`에서도 4.5 : 1 이상을 지킨다(muted 6.0 : 1).

### 오늘의 색과 물감
- 하루 후보 3색, 고른 1색이 그날 앱 전체의 `today`가 된다. 색상 변경 탭에서 바꾸면 `today`만 바뀌고, 탭바 점·진행선·칩 물감이 400ms 동안 섞이며 바뀐다.
- `hex`는 물감과 색 이름 옆 견본의 값이다. `mark`는 바탕 위 작은 표시(6px 점, 3px 선)에 쓰는 값으로, 암실 바탕에서 3 : 1이 안 되는 **버건디·차콜·코발트만 밝힌 값**이다(각 3.1 : 1).
- 물감 그림은 `paint/esel-paint-{key}.png` 하나를 쓴다. 물감 옆에는 항상 색 이름을 붙인다.
- 색 위에 글자를 얹지 않는다. 올리브처럼 어떤 글자색으로도 4.5 : 1이 안 되는 색이 있기 때문이다.

### 밝은 모드
암실이 기본이고, 설정에서 밝은 모드를 고를 수 있다(`light` 토큰). 값은 기존 Esel 종이 시안(`#F9F9FB` · `#292A27` · `#6B6D66`)을 이어받는다. 밝은 모드에서 물감 표시선은 `hex`를 그대로 쓰되 크림·버터처럼 흐린 색은 점 대신 물감 그림으로만 보여 준다.

## Typography

| 토큰 | 글꼴 | 크기 / 행간 | 쓰는 곳 |
|---|---|---|---|
| masthead | Cormorant Garamond | 96 / 0.86 | 로그인·홈 표지의 Esel 제호 |
| display | Cormorant Garamond | 44 / 1.0 | 영문 큰 숫자, 호수 |
| sign | Cormorant Garamond Italic | 28 / 1.0 | 사람 이름(영문 닉네임) |
| heading-xl | 나눔명조 | 30 / 1.25 | 화면 제목(갤러리, 색상 변경, 지면 제목) |
| heading-lg | 나눔명조 | 24 / 1.3 | 시트 제목, 빈 화면 문장 |
| title | Instrument Sans + 기기 한글 | 18 / 600 | 목록 제목 |
| body-lg / body | 같은 글꼴 | 17 · 15 / 1.5 | 본문, 캡션 |
| label | 같은 글꼴 | 15 / 600 | 버튼, 칩 |
| caption | 같은 글꼴 | 13 / 1.45 | 보조 설명 |
| tab-label | 같은 글꼴 | 12 / 600 | 탭바 글자. 이보다 작은 글자는 없다 |
| number | DM Mono | 12 | 호수·날짜 숫자에만 |

- 이유: 세리프와 명조는 "잡지 지면"이라는 Esel의 출발점이고, 어두운 바탕에서 가는 획이 사진과 겨루지 않는다. 버튼과 탭은 빠르게 읽혀야 해서 산세리프.
- 넓은 자간의 대문자 라벨은 쓰지 않는다. 고정폭 글꼴은 숫자에만.
- 네 글꼴은 Flutter 앱(`flutter_app/assets/fonts`)에 이미 들어 있다. 한글 산세리프는 기기 글꼴을 쓴다.

## Layout

- 기준 화면 393 × 852. 글이 있는 화면 좌우 여백 20, 갤러리 16.
- 간격은 4 · 8 · 12 · 16 · 20 · 24 · 32 · 48만 쓴다.
- 누르는 곳은 최소 48 × 48. 탭바는 높이 74, 화면 아래 26 + 안전 영역.
- 갤러리는 2줄, 칸 사이 6. 칸 높이를 190에서 280 사이로 섞어 같은 줄 끝이 맞지 않게 한다.
- 사진 위 글자는 아래쪽 그림자(`shade-photo-bottom`) 위에서만 쓴다.

## Components

### 하단 탭바
다섯 칸: **홈 · 갤러리 피드 · 옷 등록 · 색상 변경 · 내 정보**. 모든 칸에 아이콘과 글자를 함께 둔다. 가운데 옷 등록은 종이빛 원(`tab-register`) 안의 옷걸이 + 아이콘. 지금 있는 칸은 아이콘·글자가 `ink`가 되고 아래에 오늘의 색 점이 스프링처럼 옮겨 간다. 탭바만 글라스.

### 물감 접시와 부채 (색상 변경)
색을 고르는 모든 곳은 기존 Esel 방식을 유지한다. 밝은 글라스 원(58px) 안에 물감 PNG를 담고, 오른쪽 아래 접시를 누르면 엄지 둘레로 부채가 펼쳐진다. 안쪽 고리는 추천·구독, 가운데 고리는 내 후보 3색(올리기 전에는 자물쇠), 바깥 고리는 많이 고른 색. 접시를 밝게 두는 이유는 차콜·버건디·코발트 물감도 어두운 바탕에 묻히지 않게 하기 위해서다. 색상 변경 탭 화면에서는 같은 접시를 위에 후보 3색, 아래 나머지 9색으로 늘어놓는다.

### 버튼
- 주요: 종이빛 채움 + 먹색 글자, 높이 54, 모서리 12. 한 화면에 하나.
- 보조: 18% 테두리 + 흰 글자.
- 글자 버튼: 밑줄.
- 누르면 0.97배(160ms). 비활성은 `disabled` 글자와 38% 투명도, 색만으로 상태를 나타내지 않는다.

### 칩
높이 38, 모서리 8, 테두리만. 선택하면 종이빛 채움. "오늘의 색" 칩 앞에는 그날의 물감을 작게 붙인다.

### 갤러리 칸과 영상
사진 칸은 모서리 없음. 영상 칸은 오른쪽 위에 "영상" 표시(재생 삼각형 + 글자), 아래에 오늘의 색 진행선 3px. 영상은 소리 없이 짧게 반복하고, 화면 밖으로 나가면 멈춘다.

### 로그인 세로 피드
사진 세 줄이 서로 다른 속도(44 · 52 · 48초)로 흐르고 가운데 줄만 반대 방향. 화면 아래 35%부터 바탕색으로 녹아들고 그 위에 제호와 로그인 버튼. 계속 움직이므로 오른쪽 위 멈춤 버튼(48px)을 둔다.

### 시트·입력
시트는 `surface`, 위쪽 모서리 20, 손잡이 36 × 4. 입력칸은 `surface` + 18% 테두리, 입력 중 `ink` 테두리, 오류는 `error` 문구를 아래에.

## Iconography
- 한 세트로 통일: 24 × 24 격자, 선 굵기 1.75, 끝과 꺾임 둥글게, 선택된 상태에서만 채움.
- 탭바 24px, 본문 22px. 색은 `ink` 또는 `muted`만.
- 반짝이·마법봉·로봇 같은 AI 장식 아이콘은 쓰지 않는다.
- 3단계(12-03)에서 직접 그린 Esel 세트 59개로 정리했다: [ICONS.md](ICONS.md), `icons/esel-*.svg`, `icons.json`. 지금 앱의 Material 아이콘 55종이 모두 여기에 대응한다. 외부 아이콘을 섞지 않고, 없는 아이콘은 같은 규칙으로 더한다.

## Motion

모든 움직임에는 목적이 하나 있다. 움직임 줄이기 설정에서는 이동 없이 바로 바뀐다.

| 움직임 | 목적 | 값 |
|---|---|---|
| 누름 | 눌렀다는 확인 | 0.97배, 160ms ease-out |
| 탭 점 이동 | 지금 위치 | 420ms spring-tab |
| 오늘의 색 전환 | 바뀐 색 확인 | 400ms ease-in-out |
| 갤러리 칸 → 자세히 보기 | 사진이 어디로 갔는지 | 360ms drawer, 닫힘 260ms |
| 갤러리 첫 진입 | 읽는 순서 안내, 처음 한 번만 | 칸마다 40ms 지연 |
| 부채 펼침 | 고를 것 보여 주기 | 200ms ease-out, 0.9 → 1, 25ms 간격 |
| 시트 열림 | 같은 자리에서 단계 이어짐 | 360ms drawer |
| 로그인 사진 줄 | 가입 전 실제 착장 | 44 · 52 · 48초 반복, 멈춤 버튼 |

넣지 않는 것: 모든 요소에 겹친 떠오르기·튕기기, 계기 없이 도는 반짝임, 폭죽, 화면 전체 화려한 전환.

## Do's and Don'ts

**Do**
- 사진을 화면에서 가장 밝게 둔다.
- 색은 물감 PNG와 색 이름으로 보여 준다.
- 화면마다 초점 하나, 주요 버튼 하나.
- 사람 이름·숫자·날짜가 예시일 때는 예시라고 표시한다.

**Don't**
- 바탕·버튼·글자를 오늘의 색으로 칠하지 않는다.
- 물감을 평평한 원이나 색 사각형으로 바꾸지 않는다.
- 글라스를 탭바·물감 접시 밖으로 넓히지 않는다.
- 회색 글자를 `muted`보다 흐리게 하지 않는다.
- 남의 표지에 좋아요·구독자 숫자를 그리지 않는다(P18).
- 긴 줄표, 버튼마다 붙인 화살표, 보라·파랑 그라데이션, 넓은 자간 대문자 라벨을 쓰지 않는다.

## 출처와 관계
- 형식: getdesign.md의 DESIGN.md 형식(YAML 토큰 + 설명).
- 무드보드: "Esel 무드보드 2"(2026-12-03, Dribbble·motion.dev 레퍼런스).
- 기계용 값: 같은 폴더의 `tokens.json`. 아직 `harness.json`의 `designTokens`와 Flutter `tokens.g.dart`에는 반영하지 않았다(4단계 페이지 적용 때 함께 바꾼다).
