# 버튼·애니메이션 시안 (2026-11-29) — 검토용, 미확정

> **상태: 시안.** 팀이 보고 고르기 위한 디자인 시도다. **확정된 결정이 아니고 main에 합치지 않았다.**
> 브랜치 `design/motion-trial-1129`에만 있고 PR도 없다. 이 문서를 받은 AI는 아래 "AI 작업 규칙"부터 지킨다.
> **다른 PC에서 이어 작업한다면 먼저 [MOTION_TRIAL_HANDOFF.md](MOTION_TRIAL_HANDOFF.md)(실행·테스트 계정·12-02 반영 내용·남은 것)를 읽는다.**

## 0. AI 작업 규칙 (먼저 읽기)

1. 저장소 공통 규칙대로 `AGENTS.md` → `docs/ESEL_HARNESS.md` → `harness.json`을 먼저 읽는다. 이 문서는 그 위에 얹은 **시안 설명**이다.
2. **사람이 명시적으로 지시하기 전에는 이 시안을 고치거나 넓히거나 main에 합치지 않는다.** "확인해 줘", "정리해 줘"는 읽고 보고하라는 뜻이다.
3. 이 시안은 하네스 §2의 결정 하나를 **시험 삼아** 바꾼다(아래 §3-3 팔레트 검색 머리, 10-18 R5-4 "위에는 아무것도 없다"). 팀이 채택하기 전까지 하네스·`harness.json`·캔버스·웹 목업은 일부러 고치지 않았다. 채택되면 그때 함께 고친다.
4. PR 생성·머지·자동 머지는 사람이 요청할 때만 한다.

## 1. 한눈에

- **왜:** 교수님 피드백(11월) — "기능을 다 끝내기보다 UI/UX와 버튼 반응이 다른 앱과 달리 아주 예뻐야 한다." 기능 개발은 잠시 미루고 버튼·애니메이션을 먼저 시도했다.
- **무엇을 기준으로:** 사용자 소유 Claude 아티팩트 **"Esel 모션 무드보드"**(카드 B1–B9, M05–M10, N1–N2, 각 카드에 계기·값·시간·Flutter 구현 힌트)와 캔버스 **04 모션 보드**의 "제안" 모션(`harness.json.motion.proposed`). 시간·곡선은 `harness.json.motion`과 `flutter_app/lib/core/design/tokens.g.dart`의 `EselMotion` 값을 그대로 썼다.
- **기준 코드:** `konga22/Esel` main `f67b5e5`(2026-11-26, PR #45) 위.
- **새 패키지:** 없음(Flutter 기본 위젯만). 서버·API·`api-contract.json` 변경 없음.
- **검증:** `flutter analyze` 문제 0, `flutter test` 386개 통과, 서버 모드 APK·웹 릴리스 빌드 성공, `npm run test:rules` 60개 통과, `npm run check:harness` 통과(깨끗한 복사본 기준). Android 에뮬레이터(Pixel 9, mock 모드)에서 직접 눌러 확인. 실기기·iOS는 미확인.

## 2. 바뀐 파일 지도

| 파일 | 종류 | 내용 |
|---|---|---|
| `flutter_app/lib/core/ui/esel_motion.dart` | 새 파일 | 모션 위젯 모음: `EselFillPop`, `EselBookmarkFill`+`showEselToast`, `EselPressDepth`, `EselPaintSqueeze`, `EselFollowIn`, `EselPaintTilt`, `EselCheckMark`, `EselPublishMoment`/`EselStamp`/`EselIssueRoll`, `EselPaintStroke`, `EselMoments`(같은 색 열림 신호), `EselUnlockPaint`, `EselTileRise` |
| `flutter_app/lib/core/ui/esel_color_pick.dart` | 새 파일 | `EselColorPickCard`: 06 짜내기 + B7 체크를 합친 색 카드(큰/작은 두 크기) |
| `flutter_app/lib/core/ui/esel_button.dart` | 수정 | 모든 기본 버튼: 켜짐/꺼짐 색 200ms, 문구가 바뀌면 위로 굴러 바뀜(240ms, 나가는 문구는 빨리 흐려짐) |
| `flutter_app/lib/features/feed/presentation/widgets/feed_pages.dart` | 수정 | 표지·안쪽 지면의 하트(`EselFillPop`)·스크랩(`EselBookmarkFill`), 구독 알약 늘어남 |
| `flutter_app/lib/features/issue/presentation/widgets/issue_bottom_sheet.dart` | 수정 | 자세히 보기 하트·스크랩. 하트가 1.15배로 커진 채 머물던 것을 0.85→1로 |
| `flutter_app/lib/features/magazine/presentation/screens/shelf_screen.dart` | 수정 | 남의 스케치북 목록의 하트·저장 |
| `flutter_app/lib/features/onboarding/presentation/screens/onboarding_screen.dart` | 수정 | J3 색 카드 → `EselColorPickCard(large)`, J7 도장·호수 넘김·물감 한 획 |
| `flutter_app/lib/features/stand/presentation/screens/stand_screen.dart` | 수정 | 팔레트 검색 머리(검색 칸 + 저장함 책갈피), 같은 색 열림, 위쪽 검은 그림자 제거 |
| `flutter_app/lib/app/app.dart` | 수정 | 캡슐 + 눌림, 올리기 성공 시 `EselMoments.markPublished`, 팔레트 책갈피 → 저장함 탭, "오늘의 색" 시트를 색 카드로 |
| `flutter_app/test/core/esel_motion_test.dart` | 새 파일 | 모션 값·동작 줄이기 테스트 |
| `flutter_app/test/core/esel_color_pick_test.dart` | 새 파일 | 합친 색 카드 테스트 |
| `flutter_app/test/features/stand/stand_test.dart` | 수정 | 검색 머리·검색 걸러 내기·P01 유지 테스트 추가 |
| `flutter_app/test/features/onboarding/join_test.dart` | 수정 | 버튼 문구 굴림(240ms)을 기다린 뒤 누르도록 |
| `flutter_app/test/features/issue/owner_numbers_test.dart` | 수정 | 검색 칸이 생겨 스크롤 영역이 둘이 되어, 사진 격자를 지정해 스크롤 |

## 3. 바뀐 것 상세

표기: **[카드]** = 모션 무드보드 카드 id, **[04-n]** = 캔버스 04 모션 보드 n번. "줄이면" = 기기의 "동작 줄이기"(`MediaQuery.disableAnimations`)일 때.

### 3-1. 버튼 반응 (하루 수십 번, 짧고 조용하게)

| 이름 | 출처 | 어디 | 동작 | 줄이면 | 위젯 |
|---|---|---|---|---|---|
| 하트 채움 | [B2][04-11] | 표지·안쪽 지면·자세히 보기·남의 스케치북 | 채울 때만 scale 0.85→1, 200ms ease-out, 가벼운 진동. 해제는 즉시. 물감 튀김·더블탭 큰 하트는 **하지 않음**(보드 "안 함") | 움직임 없음 | `EselFillPop` |
| 저장 채움 + 알림 | [B3] | 표지·안쪽 지면 | 위에서 아래로 채움 220ms. 다음 프레임에 캡슐 위 글라스 알약 "저장함에 넣었어요"가 360ms drawer로 올라와 1.6초 뒤 내려감. 해제는 즉시 비움 | 채움·알림 페이드만 | `EselBookmarkFill`, `showEselToast` |
| 구독 늘어남 | [B4] | 표지 사인 옆 | 흰 테두리→흰 채움, 폭이 "구독 중"에 맞게 늘어남 240ms in-out, 글자는 120ms로 겹쳐 바뀜 | 즉시 바뀜 | `_SubscribePill`(feed_pages.dart) |
| 캡슐 + 눌림 | [B9] | 하단 캡슐 가운데 | 누르는 동안 Ink 원만 0.92, 160ms. 캡슐은 제자리 | 움직임 없음 | `EselPressDepth` |
| 버튼 문구 굴림 | [B7][B8] | 모든 `EselButton` | 문구가 바뀌면 새 문구가 아래에서 올라오고 이전 문구는 위로 빠지며 흐려짐 240ms. 켜짐/꺼짐 색 200ms | 즉시 바뀜 | `EselButton` |

### 3-2. 첫 캔버스·오늘의 색 (하루 한 번, 힘을 준다)

| 이름 | 출처 | 어디 | 동작 | 줄이면 | 위젯 |
|---|---|---|---|---|---|
| 색 카드 (짜내기 + 체크 합침) | [M06]+[B7] | J3 첫 캔버스의 색(큰 카드), 내 스케치북 "오늘의 색" 시트(작은 카드 + "○○로 정하기" 버튼) | **나타날 때**(그날 처음 한 번): 물감이 왼쪽부터 짜여 나옴 520ms, 카드마다 60ms 간격, 색 이름이 240ms 뒤 옆에서 뒤따라 나타남 260ms. **고를 때:** 체크 원이 채워지고 체크 선이 그려짐, 물감이 4px·-3° 기울어짐 240ms, **고른 물감만 한 번 더 짜여 나옴**(35%→100%, 360ms, 선택 진동). 해제는 즉시 빈 원 | 짜내기는 200ms 페이드, 다시 짜내기·기울기 없음 | `EselColorPickCard`, `EselPaintSqueeze`, `EselFollowIn`, `EselPaintTilt`, `EselCheckMark` |
| 올리기 도장 | [M07][04-07] | J7 첫 캔버스 완성 화면 | 화면이 열리고 180ms 뒤 표지가 0.96배로 두 번 찍힘(160ms×2), 이어서 호수가 Nº 000→Nº 001로 위로 넘어감 240ms. 합 560ms(보드 상한 600ms 이내), 중간 진동 | 도장 없이 숫자만 | `EselPublishMoment`, `EselStamp`, `EselIssueRoll` |
| 첫 캔버스 물감 한 획 | [N2] | J7 축하 문구 아래 | 오늘의 색 물감이 120ms 뒤 왼쪽부터 그어짐 520ms(불투명도 0.8). "○○ · 같은 색 N명과 함께" 줄은 540ms 뒤 나타남. 폭죽 없음 | 200ms 페이드 | `EselPaintStroke` |

"그날 처음 한 번"은 앱 실행 중 메모리(날짜·순서 키)로 판단한다. 앱을 다시 켜면 다시 재생된다.

### 3-3. 팔레트

| 이름 | 출처 | 동작 | 위젯·코드 |
|---|---|---|---|
| 같은 색 열림 | [M09][04-09] | 오늘의 캔버스를 올린 직후(`EselMoments.markPublished`, 올리기 세 경로: 첫 캔버스·만들기·콘텐츠 편집기) 그날 처음 연 **후보 색 방**에서 한 번: 머리의 물감이 자물쇠가 아래로 빠지며 왼쪽부터 칠해짐 400ms, 사진 칸이 12px 아래에서 올라오며 나타남 300ms·40ms 간격, "올려서 같은 색 사진이 모두 펼쳐졌어요." 안내. 줄이면 칠하기 없이 페이드 | `EselMoments`, `EselUnlockPaint`, `EselTileRise`, `StandScreen._checkUnlock` |
| **검색 머리 (결정 변경 시험)** | 교수님 피드백 2번 + 인스타 탐색 탭 참고 | 추천·구독 보기 맨 위에 고정 한 줄: 검색 칸 "사인이나 색 이름 검색" + 오른쪽 책갈피(저장함). 사진 격자가 화면 꼭대기에 붙지 않고 그 아래에서 시작해 경계가 생김(위쪽 검은 그라데이션 제거). 검색은 **지금 받은 칸 안에서만** 사인·색 한글 이름·영어 이름을 즉시 걸러 냄(서버 검색 아님). 맞는 칸이 없으면 안내, ×로 지우면 전체. 같은 색 잠금(P01)으로 받지 않은 칸은 검색해도 나오지 않음. 색 방에서는 원래 물감 머리를 그대로 둠. 책갈피는 내 스케치북 저장함 탭으로 | `StandScreen._searchHead`, `_matches`, `onOpenSaved` |

검색 머리는 하네스 §2 **10-18 사용자 결정(R5-4) "돋보기 격자가 화면을 채우고 위에는 아무것도 없다"를 바꾸는 시험**이다. 채택 여부는 팀 결정이다.

## 4. 알려진 문제 (고치지 않음)

1. **저장 알림·진동이 사용자가 누르지 않아도 나올 수 있다.** `EselBookmarkFill`·`EselFillPop`은 값이 false→true로 바뀌면 반응한다. 그런데 `ReactionsController.seedIssue`(남의 스케치북·마이페이지·자세히 보기 서버 응답)나 `bindUser`가 상태를 다시 맞추면, 뒤에 살아 있는 피드 카드도 바뀌어 "저장함에 넣었어요"가 뜨거나 진동이 울릴 수 있다. mock 모드에서는 거의 안 나타나고 서버 모드에서 생길 수 있다. 고치는 방향: 알림·진동을 "방금 그 버튼을 누른 경우"에만(누를 때 표시해 두고 몇 초 안의 변화만 인정).
2. **같은 색 열림 신호가 계정 전환 때 초기화되지 않는다.** A 계정이 올린 뒤 같은 기기에서 B 계정(B도 오늘 올림)으로 바꾸면 B 화면에서 열림 애니메이션이 한 번 나올 수 있다. 잠금 규칙은 그대로이고 화면 효과만이다. 고치는 방향: 로그인 계정이 바뀌면 `EselMoments.reset`.
3. "오늘의 색" 시트는 오늘 아직 올리지 않은 계정에서만 열 수 있어, 에뮬레이터 데모 계정(가입 때 바로 올림)으로는 같은 날 직접 확인하지 못했다. 위젯 테스트로만 확인.

## 5. 이번에 하지 않은 것

- 모션 무드보드의 M05 표지→자세히 보기, M08 팔레트 사진 확대, M10 당겨서 다음 호, N1 사진 불러오기, B5 자르기 세그먼트, B6 부채 개선, B8 사인 입력은 미적용.
- 모션 무드보드의 화면 배치 안(UI 무드보드 U1–U5 A/B/C)은 팀 선택 사항이라 손대지 않았다.
- 하네스(§3 모션 표, `harness.json.motion.applied`), 캔버스 04 모션 보드, 웹 목업(`.codex/temp/prototype/20261011-app-mockup`), `docs/design` 캡처는 갱신하지 않았다(채택 후 갱신).
- 교수님 피드백 1·3·4번(첫 화면 로그인, 색 판단 기준, 사인 뒤로 사람-글자 앞)은 이 시안 범위가 아니다.

## 6. 직접 보는 방법

```powershell
git fetch origin
git switch design/motion-trial-1129
cd flutter_app
flutter run -d <장치ID> --dart-define=ESEL_API_MODE=mock
```

- 첫 화면을 내려 "스케치북 만들기" → J3 색 카드(짜내기·체크·다시 짜내기·버튼 문구 굴림) → 사진·사인·얼굴 → "첫 캔버스 올리기"(mock 계정 만들기 창에서 Google로 계속하기는 기기 안 시연 계정) → J7 도장·물감 한 획.
- J7 → 홈에서 하트·저장(알림)·구독, 캡슐 + 꾹 누르기.
- 캡슐 첫 칸 → 팔레트: 검색 머리에 사인이나 색 이름 입력, 책갈피 → 저장함. 둥근 버튼 부채 → 오늘 올린 색 방 → 같은 색 열림.
- 동작 줄이기 대체를 보려면 기기 접근성의 "애니메이션 제거"를 켠다.

## 7. 팀이 정할 것

1. 위 모션들 중 채택할 것과 뺄 것(카드 단위).
2. 팔레트 검색 머리 채택 여부 — 채택하면 하네스 §2에 날짜와 함께 R5-4 변경을 기록하고, 서버 검색(`GET /users/:masthead` 등)까지 넓힐지 정한다.
3. 채택한 것은 하네스 §3 모션 표·`harness.json.motion.applied`·04 모션 보드·웹 목업에 반영하고, §4 알려진 문제 1·2를 고친 뒤 PR로 합친다.

## 8. 12-02 추가 시안 (사용자 요청, 미확정 · main에 합치지 않음)

| 무엇 | 동작 | 코드 |
|---|---|---|
| 지면 경계선 없애기 | 표지 맨 아래 14px, 안쪽 지면 사진 위·아래 8px만 종이색으로 녹아들어(12-02 피드백: 28px는 너무 흐려 줄임), 내릴 때 사진과 종이 사이 칼선이 보이지 않는다. 팔레트 피드도 같다 | `PaperMelt`(feed_pages.dart) |
| 로그인 바: 멈추면 0.8초 뒤 바운스 | 비로그인 첫 화면에서 내리는 동안에는 바가 220ms에 내려가 사진을 가리지 않고, 손을 떼고 멈춘 지 0.8초 뒤 560ms easeOutBack으로 살짝 넘쳤다가 제자리로 올라온다. 첫 화면도 0.8초 뒤. 동작 줄이기에서는 제자리에서 나타나기만. 하네스 `loginBarAtPx: 640`과 다르다 | `IntroScreen._onScrollNotification` |
| 테스트 계정으로 바로 들어가기 | 시연(mock) 모드 로그인 시트 맨 위 버튼. 사인이 있는 기기 안 테스트 계정(`MockTestAccount`)을 처음 한 번 만들고 바로 홈으로. 서버 모드에서는 버튼이 없고 저장소도 거절한다 | `core/mock/test_account.dart`, `AuthMockSource.loginAsTester` |
| 팔레트 피드 보기 | 검색 머리의 피드 아이콘을 누르면 추천·구독 칸을 **홈 첫 화면 표지처럼**(한 장이 영역 - 52를 채우는 사진, 위 줄 호수·시각, 이탤릭 사인 + 구독, 물감·색 이름, 한 줄, 좋아요·한 줄·스크랩·자세히 보기) 내려 보고, 다시 누르면 격자로. 제호 Esel은 그리지 않는다(앱 표지 제호는 첫 장만). 글자 묶음은 둥근 부채 버튼 위(아래 여백 120). 물감 줄을 누르면 그 색 방. 반응 숫자 없음(P18), 같은 색 잠금(P01)으로 받지 않은 칸은 그대로 안 보임 | `StandScreen._feedList`, `TodayCover(meltBottom·contentBottom)` |
| 많이 본 피드로 색 추천 | 피드·팔레트 피드의 한 장이 절반 넘게 보인 시간(한 번에 20초까지, 0.6초 미만은 무시)과 열어 본 횟수(6초로 침)를 색별로 기기 안에 쌓고(반감기 3일, 14일 보관, 색과 초만 저장·서버 전송 없음), CIELAB ΔE로 비슷한 색에도 점수를 나눠 **오늘 후보 3색 중** 하나를 고른다. 모은 시간이 4초 미만이거나 1·2등 차이가 8% 미만이면 추천하지 않는다. 첫 캔버스 색 고르기에서는 추천 색을 먼저 골라 두고 "자주 본 색"/"자주 본 색과 가까워요"를 붙이며, "오늘의 색" 시트에는 안내만 붙인다. 후보 3색 자체는 바꾸지 않는다 | `ColorTaste`, `ColorRecommender`, `ColorViewRecorder` |

검증: `flutter analyze` 0, `flutter test` 406개 통과, 에뮬레이터(mock)에서 첫 화면 바 숨김·재등장, 테스트 계정 로그인, 팔레트 피드 전환을 눌러 확인. 색 추천 안내는 위젯 테스트로만 확인(에뮬레이터에서 기록이 쌓인 뒤 화면은 미확인).
