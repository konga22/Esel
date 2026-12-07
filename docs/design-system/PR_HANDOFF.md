# 암실 디자인 PR 인계 문서 (조원·조원의 AI용)

> 브랜치 `kwanhyeak0304` → `main`. 작성 2026-12-07. 이 PR을 리뷰·병합하는 사람과 그 사람의 AI가 **무엇이 왜 바뀌었는지** 이 문서 하나로 알 수 있게 쓴다.
> 병합(merge)은 조원이 한다. 작성자 쪽 AI는 병합하지 않는다.

## 0. AI에게 먼저 (요약 프롬프트)

> 이 PR은 기능 추가가 아니라 **디자인 개편**이다(2026-12-03 교수님 피드백 "전체 디자인이 아쉽다"). 서버·API·DB·같은 색 공개 규칙(P01~P18)은 바꾸지 않았다. 바뀐 것은 Flutter 앱의 색(암실 테마)·하단 탭바(5칸)·아이콘·로그인 첫 화면·갤러리 피드·색상 변경 탭·갤러리 쇼츠 보기다. 조원 두 명이 2026-12-07 에뮬레이터에서 실제 화면을 보고 확인했다. 리뷰할 때는 아래 3장(바뀐 동작)과 5장(조원 코드에 닿은 곳)을 먼저 본다. 기준 문서는 [DESIGN.md](DESIGN.md), 진행 기록은 [FLUTTER_PROGRESS.md](FLUTTER_PROGRESS.md).

## 1. 왜 바꿨나 (사용자 결정, 날짜순)

| 날짜 | 결정 | 근거 |
|---|---|---|
| 12-03 | 기능보다 디자인 완성도·애니메이션 먼저. 무드보드 → 디자인 시스템 → 아이콘 → 화면 적용 순서 | 교수님 피드백 |
| 12-03 | 바탕은 "암실"(따뜻한 먹색), 포인트 색은 그날의 색 하나 | 무드보드 2, [DESIGN.md](DESIGN.md) |
| 12-03 | 하단을 5칸 탭바로: 홈 · 갤러리 피드 · 옷 등록 · 색상 변경 · 내 정보 (10-18의 3칸 캡슐 대체) | 하네스 결정 기록 |
| 12-03 | 색 고르기는 기존 물감 접시·부채 유지 | 사용자 결정 |
| 12-03 | 에뮬레이터에서 써 본 뒤: 바탕 한 단계 밝힘(#121211→#1E1E1C), 사진 위 먹색 글자 고정, 탭바 노란 밑줄 제거, 갤러리 영상 칸(확대 흉내) 삭제, 색상 변경의 "다른 색 방"(부채와 중복) 삭제, 부채의 구독 원 삭제·추천 원은 색상 변경 탭으로 | 사용자 피드백 |
| 12-07 | 탭바: 내리면 숨고 올리면 다시 나옴 | 사용자 피드백 |
| 12-07 | 갤러리 피드 칸을 누르면 유튜브 쇼츠처럼 세로로 넘기는 보기(오른쪽 세로 버튼 줄) | 사용자 피드백 |
| 12-07 | 탭바·쇼츠 버튼 글자가 크다 → Dribbble에서 요즘 시안을 찾아 그 크기로 줄임(출처는 4장) | 사용자 피드백 |
| 12-07 | 탭바를 버튼 하나로 접어 펼치는 방식도 해 봤으나 **되돌림**(5칸 그대로) | 사용자 결정 |
| 12-07 | 조원 두 명이 현재 UI를 실제로 보고 확인 → PR로 올림 | 사용자 결정 |

## 2. 바뀐 파일 지도

**디자인 기준(코드가 따르는 값)**
- `docs/design-system/DESIGN.md` · `tokens.json`: 암실 색, 글자, 크기(탭바 60 등), 모션, 컴포넌트 규칙.
- `docs/design-system/ICONS.md` · `icons/esel-*.svg`(59개) · `icons.json`: 직접 그린 아이콘 세트.
- `docs/design-system/screens/`: 화면 시안(Claude Design 캔버스) 사본.
- `docs/design-system/FLUTTER_PROGRESS.md`: 적용 순서와 세부 값 기록. **세부 수치는 여기가 가장 자세하다.**

**Flutter 공통**
- `lib/core/design/tokens.g.dart`(생성 파일), `theme.dart`, `legacy_tokens.dart`: 암실 색. 토큰 **이름은 그대로**, 값만 바뀜(`paper`=바탕, `ink`=글자). `EselTheme.photoInk`(#292A27)는 밝은 사진 위 먹색 글자용.
- `scripts/dev-harness.mjs`: `harness.json`의 `designSystem.theme == "darkroom"`이면 `tokens.json`의 dark 값으로 `tokens.g.dart`를 만든다.
- `lib/core/ui/esel_tab_bar.dart`: 5칸 탭바(새 파일).
- `lib/core/ui/esel_icon.dart` + `esel_icons.g.dart`: **패키지 없이** SVG path를 그리는 아이콘 위젯(새 패키지 추가 없음). 생성기 `scripts/gen-flutter-icons.py`.
- 하드코딩 밝은 색 교체: `esel_glass.dart`, `esel_image.dart`, `login_sheet.dart`, `face_*`, `issue_bottom_sheet.dart`, `my_page_screen.dart`, `onboarding_screen.dart`, `cover_preview.dart`, `feed_*`.

**화면**
- `lib/app/app.dart`: 탭바 배치, 탭 전환, 탭바 자동 숨김(`_onUserScroll`·`_floatingTabBar`), 쇼츠 보기 열기/닫기(`_openShorts`·`_closeShorts`).
- `lib/app/routing/app_routes.dart`: `AppTab.color`, `ActiveScreen.galleryShorts` 추가.
- `lib/features/intro/presentation/widgets/login_feed.dart`: 로그인 첫 화면(세로로 흐르는 사진 세 줄 + 제호 + 버튼).
- `lib/features/stand/presentation/screens/stand_screen.dart`: 갤러리 피드(제목·칩·2줄 모자이크).
- `lib/features/stand/presentation/screens/gallery_shorts_screen.dart`: 쇼츠 보기(새 파일).
- `lib/features/today/presentation/screens/color_screen.dart`: 색상 변경 탭(새 파일).

## 3. 바뀐 동작 (리뷰 때 눌러 볼 것)

1. **로그인 전 첫 화면**: 사진 세 줄이 위아래로 흐르고(한 바퀴 뒤 멈춤, 오른쪽 위 버튼으로 멈춤/다시), 아래에 Apple · Google · 이메일 · 먼저 둘러보기. Apple·Google은 아직 **로그인 시트를 연다**(소셜 로그인 서버 계약이 없어서). 먼저 둘러보기 → 예전 오늘의 표지 맛보기.
2. **하단 5칸 탭바**: 홈(`AppTab.feed`) · 갤러리 피드(`stand`) · 옷 등록(`publish`) · 색상 변경(`color`, 새 탭) · 내 정보(`me`, 내 스케치북 `shelf`도 이 칸). 지금 칸 아래 오늘의 색 점이 스프링으로 옮겨 감. 옷 등록 화면에서는 탭바 숨김.
3. **탭바 자동 숨김**: 세로로 내리면 아래로 빠지고(240ms), 올리면 다시 나옴(420ms 스프링). 목록 맨 위에서는 항상 보임. 가로 스크롤(칩 줄)은 무시. 숨은 동안은 눌리지 않음(`IgnorePointer`).
4. **갤러리 피드**: 칩(오늘의 색 · 전체 · 구독) + 2줄 모자이크. 오른쪽 아래 물감 부채는 추천(→색상 변경 탭)과 색만 남김.
5. **갤러리 칸을 누르면 쇼츠 보기**(예전에는 그 사람의 스케치북): 사진 한 장이 화면을 채우고 위아래로 지금 갤러리의 다음·이전 캔버스. 오른쪽 세로 줄 좋아요 · 한 줄(자세히 보기) · 스크랩 · 같은 색(그 색 방), 왼쪽 아래 이름 · 구독 · 캡션 · 색(**내 캔버스 장에서는 구독 버튼 없음**, 스케치북 `isOwner`와 같은 규칙). **이름을 누르면 스케치북**, 거기서 뒤로 가면 보던 장으로 돌아옴. 잠긴 색 방(미리보기)이면 보이는 3장만 넘김. 반응 숫자 없음(P18).
6. **색상 변경 탭**: 오늘의 후보 3색 물감 접시. 고르면 그 색이 앱 포인트 색(탭바 점 등). 캔버스를 올린 뒤에는 잠김. 마이페이지의 "오늘의 색 고르기"도 이 탭으로.

## 4. 크기를 정한 근거 (12-07, Dribbble에서 직접 찾음)

폰 화면이 함께 나온 시안은 화면 폭 393으로 환산했다.

| 대상 | 레퍼런스 | 잰 값 | 적용 |
|---|---|---|---|
| 탭바 | [Hybrid Tab Bar + Segmented Control](https://dribbble.com/shots/27143363-Hybrid-Tab-Bar-Segmented-Control), [Floating Tab Bar](https://dribbble.com/shots/25791857-Floating-Tab-Bar), [Floating Capture Tab Bar UI](https://dribbble.com/shots/26038276-Floating-Capture-Tab-Bar-UI) | 높이 약 59~67, 아이콘 17~20, 글자 10~11 | 높이 74→60, 아이콘 24→20, 글자 12/600→10/500(지금 칸 600), 옷 등록 원 50→42 |
| 쇼츠 보기 | [Riff: Short Video App](https://dribbble.com/shots/27879162-Riff-Short-Video-App), [Sekilas - Short Video App](https://dribbble.com/shots/27874556-Sekilas-Short-Video-App) | 오른쪽 아이콘 약 25, 글자 약 10, 간격 약 60 | 아이콘 30→26, 글자 12→11, 칸 64×66→56×56, 이름 30→24 |

누르는 영역은 모두 48 이상을 유지했다(AGENTS.md "조작 영역 최소 48"). 글자 축소는 화면을 채우려는 것이 아니라 사용자 요청과 레퍼런스에 따른 것이다.

## 5. 조원 코드에 닿은 곳 (꼭 확인)

- `main`(ce4c076, #47 신고까지)을 이 브랜치에 **합쳤다. 충돌 없음.** 친구·차단·신고·설정 화면 코드는 고치지 않았다.
- `test/app/account_delete_flow_test.dart`(main에서 온 테스트): 예전 캡슐 칸 이름 `'스케치북'`을 누르던 것을 5칸 탭바 이름 `'내 정보'`로 **라벨만** 바꿨다. 흐름·검사는 그대로.
- 기존 테스트 중 탭바·갤러리 흐름이 바뀐 것: `capsule_test`(5칸 탭바·색상 변경 탭), `stand_test`(제목·칩·부채), `owner_numbers_test`(갤러리 칸 → 쇼츠 → 한 줄로 자세히 보기), `login_entry_test`(먼저 둘러보기), 그 밖에 탭 이름만 바뀐 것.
- 새 Flutter 패키지 없음. `pubspec.yaml` 그대로.

## 5-1. 리뷰 반영 (konga22, 12-07 변경 요청)

- 지적: 쇼츠 보기에서 내 캔버스에도 '구독' 버튼이 떴다. 누르면 실제 서버는 자기 구독을 NOT_FOUND로 막아 오류, 목업은 나를 구독한 상태가 됐다.
- 고침: `GalleryShortsScreen`에 `viewerId`(`app.dart`에서 `_sl.authController.currentSession?.userId`)를 넘기고, `_ShortsPage`에서 `issue.ownerId != viewerId`일 때만 `_SubscribeChip`을 그린다. 로그인 정보가 없으면(null) 남으로 보고 버튼을 둔다.
- 시험: `test/features/stand/gallery_shorts_test.dart` — 내 장은 버튼 없음, 남의 장은 있음, 로그인 정보 없음은 있음. **고치기 전 코드에서 "내 장" 시험이 실패하는 것을 확인했다.**

## 6. 바꾸지 않은 것

- 서버(`server/`), API 계약, DB, 인증 방식.
- 같은 색 공개·트윈·복구 규칙(P01~P11), 반응 숫자 비공개(P18), 얼굴 연출 규칙(P15).
- 코드·API 이름(`AppTab.stand`, `ShelfScreen` 등). 화면 글자만 바뀜.

## 7. 아직 남은 일 (이 PR 범위 밖)

- 실기기(특히 iOS) 확인. 에뮬레이터(Android 14)에서만 봤다.
- Apple·Google 로그인 버튼의 실제 소셜 로그인(서버 계약 필요).
- 나머지 Material 아이콘을 `EselIcon`으로 교체(대응표는 [ICONS.md](ICONS.md)).
- 자세히 보기·옷 등록 화면을 시안대로 재배치.
- `npm run check:harness`·`npm run dev:docs` 실행: 작성자 PC에 Node가 없어 돌리지 못했다. 손으로 넣은 `tokens.g.dart` 값이 생성기 결과와 같은지 CI 또는 Node 있는 PC에서 확인 필요.
- 갤러리의 진짜 움직이는 영상(WebP 등)은 보류.

## 8. 확인 방법

```bash
git fetch origin
git switch kwanhyeak0304
cd flutter_app
flutter pub get
flutter analyze          # 작성자 PC: 문제 없음
flutter test             # 작성자 PC: 382개 통과(main 합친 뒤, 리뷰 반영 시험 3개 포함)
flutter run --release --dart-define=ESEL_API_MODE=mock
```

목업 모드에서 이메일·Apple 버튼으로 들어가 첫 캔버스를 만든 뒤 3장 순서대로 눌러 본다.
