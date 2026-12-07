# Flutter 암실 적용 진행 기록

2026-12-03 교수님 피드백 4단계(Flutter 적용). 처음 세션에서 색 토큰·테마까지 하고 사용량 한도로 멈췄고, 같은 날 이어서 아래 "한 일 2"까지 마쳤다.

## 한 일 1: 앱 전체 암실 테마

- 색 토큰 이름은 그대로 두고 값만 바꿨다. `paper` = 바탕 `#121211`, `ink` = 글자 `#F2F1EB`, `muted` `#9A9991`, `hairline` `#282827`, `sub` `#C4C3BB`, `line` `#3A3A38`, `photo` `#1B1B19`, `error` `#FF8A7A`, 글라스 `rgba(27,27,25,0.72)`.
  - `flutter_app/lib/core/design/tokens.g.dart`: 값 교체(생성 파일).
  - `scripts/dev-harness.mjs`: `harness.json`의 `designSystem.theme`이 `darkroom`이면 `docs/design-system/tokens.json`의 dark 값으로 생성한다. 이 PC에 Node가 없어 생성기로 다시 만들어 보지는 못했다(손으로 넣은 값과 생성 규칙이 같도록 맞춤).
  - `legacy_tokens.dart`, `theme.dart`(`EselTheme.darkroom`, `EselTheme.markOf`), `app.dart`.

## 한 일 2: 화면 (같은 날 이어서)

1. **하드코딩 색**: 밝은 바탕 전제였던 색(아바타 바탕, 이미지 대체 칸, 로그인 시트 구분선, 피드 카드, 마이페이지 선, 온보딩 마지막 화면 바탕, 팔레트 안내 카드, 글라스 안쪽 선)을 암실 토큰으로 바꿨다. 사진 위 흰 글자(`Colors.white`)는 그대로 둔다.
2. **5칸 탭바** `lib/core/ui/esel_tab_bar.dart`: 홈 · 갤러리 피드 · 옷 등록 · 색상 변경 · 내 정보. 좌우 14, 높이 74 글라스 알약, 가운데 종이빛 원 50. 지금 칸 아래 오늘의 색 점(6)이 420ms 스프링(`Cubic(0.34,1.3,0.64,1)`)으로 옮겨 간다. 대응: 홈 `AppTab.feed`, 갤러리 피드 `AppTab.stand`, 옷 등록 `AppTab.publish`, 색상 변경 새 `AppTab.color`, 내 정보 `AppTab.me`(내 스케치북 `shelf`도 이 칸). 옛 3칸 캡슐(`menu-capsule`)은 지웠다.
3. **아이콘**: 패키지 없이 SVG 경로를 그리는 `EselIcon` + 생성기 `scripts/gen-flutter-icons.py`. 자세한 내용은 [ICONS.md](ICONS.md).
4. **색상 변경 화면** `lib/features/today/presentation/screens/color_screen.dart`: 후보 3색 물감 접시(고르면 `todayController.pick`), 물감이 왼쪽부터 짜여 나오는 520ms 움직임, 포인트 색 미리보기, 나머지 9색은 그 색 방(갤러리 피드)으로. 오늘 캔버스를 올린 뒤에는 바꾸지 않는다. 마이페이지의 "오늘의 색 고르기"도 이 탭으로 온다.
5. **로그인 세로 피드** `lib/features/intro/presentation/widgets/login_feed.dart`: 사진 세 줄이 40·40·48초 속도로 위아래로 흐르고, 제호 120 · 한 줄 소개 · Apple · Google · 이메일. "먼저 둘러보기"를 누르면 예전 오늘의 표지 맛보기(P12)가 나온다. 움직임은 한 바퀴 뒤 멈추고 오른쪽 위 버튼으로 멈춤/다시. 움직임 줄이기면 처음부터 멈춤.
6. **갤러리 피드** `stand_screen.dart`: 제목 + 칩(오늘의 색 · 전체 · 구독) + 2줄 모자이크(칸 높이 시안 비율). 영상 칸은 아래 "한 일 3"에서 뺐다. 첫 여섯 칸은 40ms씩 늦게 떠오른다. 부채·잠금·미리보기 3장 규칙은 그대로.

검증: `flutter analyze` 문제 없음, `flutter test` 305개 통과. 위젯 캡처로 로그인·홈·갤러리·색상 변경·내 정보 화면을 확인했다(테스트 환경이라 Material 아이콘 글꼴과 갤러리 사진은 비어 보였다).

## 한 일 3: 에뮬레이터에서 써 보고 고친 것 (12-03 사용자 피드백)

- 밝은 사진 위 "잉크색 제목"이 암실의 밝은 ink로 바뀌어 안 보이던 문제: 사진 위 먹색 글자는 `EselTheme.photoInk`(#292A27)로 고정.
- 로그인 화면: 상태 표시줄 위 어둡게, 제호 뒤 사진 가림, 소개 문장 고딕체.
- 남의 스케치북 화면 탭바 글자의 노란 이중 밑줄(기본 글자 스타일 없음): 탭바를 투명 Material로 감싸고 그 화면을 Scaffold로.
- 색상 변경 탭의 "다른 색 방 구경하기" 삭제(갤러리 피드 물감 부채와 같은 일). 후보 접시 그림자 삭제.
- 갤러리 물감 부채: 구독 원 삭제(위쪽 칩과 중복), 추천 원은 색상 변경 탭으로 이동.
- 갤러리 영상 칸(확대 흉내) 삭제. 진짜 움직이는 WebP는 보류(다운로드 허락 전).
- 바탕 한 단계 밝힘: canvas #121211 → #1E1E1C, surface #282826, raised #32322F, 선 #333331·#444442, 글라스 rgba(40,40,38,0.72). `tokens.json`·`DESIGN.md`·`tokens.g.dart` 함께.

## 한 일 4: 12-07 사용자 피드백

- 탭바 자동 숨김: 세로로 내리면 탭바가 아래로 빠지고(240ms), 올리면 탭바 점과 같은 스프링(420ms)으로 다시 올라온다. 맨 위에서는 늘 보인다. 가로 스크롤(칩)은 무시. `app.dart`의 `_onUserScroll`·`_floatingTabBar`.
- 갤러리 피드 칸을 누르면 남의 스케치북 대신 세로 넘김 보기(쇼츠 버튼 배치) `stand/presentation/screens/gallery_shorts_screen.dart`: 한 장이 화면을 채우고 위아래로 갤러리의 다음 캔버스. 오른쪽 세로 줄 좋아요·한 줄·스크랩·같은 색, 왼쪽 아래 이름·구독·캡션·색. 이름을 누르면 스케치북, 거기서 뒤로 가면 보던 장으로 돌아온다. 숫자는 그리지 않는다(P18).
- 탭바 크기 줄임: "글씨가 너무 크다"는 피드백으로 Dribbble에서 "tab bar"·"floating tab bar"를 인기순으로 찾아 폰 화면이 함께 나온 시안(Hybrid Tab Bar, Floating Tab Bar 등)을 393 폭으로 환산했다. 높이 74→60, 아이콘 24→20, 글자 12/600→10/500(지금 칸 600), 옷 등록 원 50→42, 점 6→5. 출처 표는 `DESIGN.md` "하단 탭바". motion.dev의 탭 예시는 웹 글자 탭이라 크기가 아니라 움직임 참고로만 봤다.
- 쇼츠 보기 크기 줄임: Dribbble "short video app" 인기 시안(Riff · Migambi Global, Sekilas · dpopstudio)을 393 폭으로 환산(오른쪽 아이콘 약 25, 글자 약 10, 간격 약 60). 아이콘 30→26, 글자 12/600→11/500, 버튼 칸 64×66→56×56, 같은 색 원 46→38, 이름 30→24, 아바타 34→28, 구독 알약 높이 32→28·글자 13→12, 캡션 15→14, 색 줄 13→12.
- 탭 메뉴를 버튼 하나로 접어 펼치는 방식도 해 봤으나 사용자가 원래 5칸 탭바로 되돌리기로 함(12-07).

## 남은 일

1. **실기기 확인**: 에뮬레이터(Android 14)에서는 사용자와 조원 두 명이 12-07 실제 화면을 확인했다. 실기기, 특히 iOS는 아직이다. PR 인계는 [PR_HANDOFF.md](PR_HANDOFF.md).
2. **로그인 피드의 Apple·Google 버튼**: 지금은 모두 로그인 시트를 연다. 서버 계약에 소셜 로그인이 생기면 버튼에서 바로 로그인하게 한다.
3. **나머지 Material 아이콘**: 대응표([ICONS.md](ICONS.md))대로 `EselIcon`으로 바꾼다.
4. **자세히 보기·옷 등록 화면**: 캔버스 시안(Detail, Register)에 맞춘 재배치는 아직.
5. `npm run check:harness`(Node 필요)와 `npm run dev:docs`로 생성 파일이 손으로 넣은 값과 같은지 확인.

화면 기준은 캔버스 "Esel 암실 화면 시안"과 그 사본 [screens/](screens/README.md).
