# 이어서 작업하기 — `design/motion-trial-1129` 인수인계 (2026-12-02)

> 다른 PC(집)에서 이 브랜치를 받아 Claude·다른 AI와 이어 작업할 때 **가장 먼저** 읽는 문서다.
> 시안 내용 자체는 [MOTION_TRIAL_20261129.md](MOTION_TRIAL_20261129.md)(11-29 시안 + §8 12-02 추가)에 있다.

## 0. AI에게: 이 순서로 읽고, 이것만 지킨다

1. 저장소 공통 규칙: `AGENTS.md` → `docs/ESEL_HARNESS.md` → `harness.json`.
2. 이 문서 → [MOTION_TRIAL_20261129.md](MOTION_TRIAL_20261129.md) §0 "AI 작업 규칙"과 §8.
3. 지킬 것
   - 이 브랜치는 **시안**이다. **PR을 만들거나 main에 합치지 않는다.** 커밋·푸시도 사람이 그때그때 시킬 때만.
   - 하네스·`harness.json`·캔버스·웹 목업은 고치지 않는다(팀이 채택하면 그때). 시안 기록은 MOTION_TRIAL 문서에만.
   - `flutter_app/pubspec.lock`·`flutter_app/analysis_options.yaml`은 로컬 Flutter 버전 때문에 바뀌어 보일 수 있다. **커밋하지 않는다.**
   - `dart format`을 폴더째 돌리면 관계없는 파일 줄바꿈까지 바뀐다. **고친 파일만** 포맷한다.
   - 사용자에게는 한국어로, 어려운 말 없이 답한다.

## 1. 지금 상태 한눈에

- 브랜치: `design/motion-trial-1129` (GitHub `konga22/Esel`, PR 없음).
- 커밋: 11-29 첫 시안 1개 + 12-02 사용자 피드백 반영 1개.
- 검증(12-02, Windows · Flutter 3.47.5 · Android 에뮬레이터 Pixel, mock 모드): `flutter analyze` 0, `flutter test` 406개 통과. 아래 §3의 1~4는 에뮬레이터에서 직접 눌러 확인, 5는 위젯 테스트로만 확인.
- 실기기·iOS는 확인하지 않았다.

## 2. 집에서 실행하기

```powershell
git fetch origin
git switch design/motion-trial-1129      # 처음이면: git switch -c design/motion-trial-1129 --track origin/design/motion-trial-1129
cd flutter_app
flutter pub get
flutter run -d <장치ID> --dart-define=ESEL_API_MODE=mock
```

- 장치 ID는 `flutter devices`로 본다. 에뮬레이터가 꺼져 있으면 `emulator -list-avds` → `emulator -avd <이름>`.
- **로그인**: 첫 화면에서 0.8초 기다리면 올라오는 바의 "로그인" → 맨 위 **"테스트 계정으로 바로 들어가기"**. 사인이 있는 기기 안 테스트 계정이라 첫 캔버스를 건너뛰고 홈으로 간다. 이메일·비밀번호는 `flutter_app/lib/core/mock/test_account.dart`. mock 모드에서만 보인다.
- **에뮬레이터 카메라는 진짜 사진을 못 찍는다.** 촬영 화면의 "앨범에서 고르기"를 쓰도록 예시 사진을 앨범에 넣는다(저장소 루트에서, 에뮬레이터 안에만 넣고 밖으로 내보내지 않는다):

```powershell
adb shell mkdir -p /sdcard/Pictures/EselDemo
adb push assets/models/cobalt-01.jpg /sdcard/Pictures/EselDemo/
adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Pictures/EselDemo/cobalt-01.jpg
```

  그날 후보 색에 맞는 사진(`assets/models/<색>-01.jpg`)을 몇 장 같은 방법으로 넣는다. Git Bash에서 돌리면 경로가 바뀌므로 앞에 `MSYS_NO_PATHCONV=1`을 붙인다.

## 3. 12-02에 반영한 사용자 피드백 (왜·어디)

| # | 사용자 요청 | 한 것 | 코드 |
|---|---|---|---|
| 1 | 첫 화면에서 스크롤해야 로그인 바가 나오는 게 불편 | 내리는 동안에는 바가 내려가고, **멈춘 지 0.8초 뒤 바운스**(560ms easeOutBack)로 올라온다. 첫 화면도 0.8초 뒤 | `features/intro/presentation/screens/intro_screen.dart` |
| 2 | 피드를 내릴 때 사진과 종이 사이 경계선을 없애 달라 → 그다음 "너무 흐리다, 더 또렷하게" | 사진 끝을 종이색으로 **8px만** 녹인다(표지 맨 아래 14px). 숫자 하나 `PaperMelt.edge`로 조절 | `features/feed/presentation/widgets/feed_pages.dart` |
| 3 | 매번 이메일로 계정 만들기 번거롭다 | mock 로그인 시트에 테스트 계정 버튼. 서버 모드에서는 버튼도 없고 저장소도 거절 | `core/mock/test_account.dart`, `auth_mock_source.dart`(`loginAsTester`), `login_sheet.dart` |
| 4 | 팔레트 맨 위 버튼으로 홈처럼 피드를 내려 보고, 다시 누르면 원래대로. 아이콘은 피드 아이콘 → 그다음 "인스타처럼 말고 **첫 홈 화면처럼**" | 검색 머리의 피드 아이콘(`view_agenda`) 토글. 켜면 추천·구독 칸이 **홈 첫 화면 표지(`TodayCover`)** 로 한 장씩. 반응·자세히 보기는 홈과 같고, 물감 줄은 그 색 방. Esel 큰 제호는 그리지 않음(규칙상 첫 장만) | `features/stand/presentation/screens/stand_screen.dart`(`_feedList`), `app/app.dart`(`coverActions`) |
| 5 | 많이 본 피드를 바탕으로 색 추천 알고리즘 | 한 장이 절반 넘게 보인 시간(한 번 20초까지)·열어 본 것(6초)을 **색과 초만** 기기 안에 저장(반감기 3일, 14일 보관, 서버 전송 없음). CIELAB ΔE로 비슷한 색에도 점수를 나눠 **오늘 후보 3색 중** 하나를 추천. 기록이 4초 미만이거나 1·2등 차이 8% 미만이면 추천 안 함. 첫 캔버스 색 고르기에서 미리 골라 두고 "자주 본 색"/"자주 본 색과 가까워요" 안내, "오늘의 색" 시트는 안내만 | `features/today/domain/taste/color_taste.dart`, `features/today/domain/rules/color_recommendation.dart`, `features/today/presentation/color_view_recorder.dart`, `core/ui/esel_color_pick.dart`(`note`), `main.dart`(저장소 연결) |

테스트: `test/features/intro/intro_test.dart`, `test/features/auth/tester_login_test.dart`, `test/features/stand/stand_test.dart`(피드 토글), `test/features/today/color_taste_test.dart`, `test/core/esel_color_pick_test.dart`.

## 4. 하네스·결정과 다른 점 (팀 결정 필요)

- 로그인 바: 하네스 `authPolicy.loginBarAtPx: 640`(640px 내리면) → 시안은 "멈춘 지 0.8초 뒤".
- 팔레트: 10-18 R5-4 "위에는 아무것도 없다" → 11-29 검색 머리 + 12-02 피드 토글·표지 피드.
- 하네스 "표지는 피드의 첫 장만" → 팔레트 피드는 모든 장이 표지 모양(제호 Esel은 빼서 앱 표지와 구분).
- 색 추천은 후보 3색 집합을 바꾸지 않는다(날짜로만 정해지는 규칙 유지). 화면 표시는 개인 안내일 뿐 공개 숫자·순위가 아니다(P18).

## 5. 확인 못 한 것·알려진 문제

- 색 추천 안내(§3-5)는 에뮬레이터에서 기록이 쌓인 뒤 화면을 아직 못 봤다. 보려면: 피드를 몇 장 천천히 본 뒤 로그아웃 → "스케치북 만들기"로 첫 캔버스 색 고르기 화면.
- 팔레트 표지 피드는 홈처럼 자유 스크롤이라, 한 장이 화면 중간에 걸쳐 있으면 오른쪽 아래 둥근 부채 버튼이 "자세히 보기"를 잠깐 가린다. 한 장씩 딱 멈추게(페이지 넘김) 할지는 사용자에게 물어볼 것.
- "○○로 찍기" 버튼을 화면 읽기 기능이 두 번 읽는다(11-29 버튼 문구 굴림이 이전 문구를 남김). 고치지 않음.
- 11-29 문서 §4의 알려진 문제 1·2(서버 모드 저장 알림·계정 전환 시 열림 신호)는 그대로다.

## 6. 같은 시기 멈춰 둔 다른 작업 (참고)

**발표용 공유 링크 웹 화면(DEV-18)** — 사용자 지시로 보류 중. 이 브랜치와 무관하다. 합의된 내용만 적는다.
- 서버 담당 합의: 주소 `GET /api/share-links/:token/page`(읽기 전용 HTML), `ShareLinkDto`에 `webPath` 추가(기존 `path` 유지, 앱은 `API_BASE_URL` 앞부분만 붙임), 권한은 기존 `ShareService.open` 재사용, 볼 수 없는 표지·트윈 링크는 404 HTML "볼 수 없는 표지예요", `Cache-Control: private, no-store`, 인라인 스크립트 없음, 숫자·내부 ID 없음. **서버 담당이 직접 구현**(약속 변경 PR → 구현 담당 리뷰 → 구현 PR → 리뷰).
- 구현 담당(사용자) 몫: 두 PR 리뷰 + 앱에서 `webPath`로 링크를 만들어 기기 공유 메뉴(`share_plus`)로 여는 연결 + `features.json` DEV-18 `openDecisions` 갱신, `harness.json` `notImplemented`의 real-auth·friend-sync 정리, "실제 로그인은 아직 없다" → "이메일 로그인은 있다".
- PM 결정: 표지 공유만 먼저(트윈 뒤로), 웹은 기존 잡지 표지 모양(발표 전 PM이 캡처 승인), 비로그인 오늘 표지 404 유지 → 발표 전날 시연 계정으로 실제 발행한 표지를 다음 날 공유해 시연.
- 리뷰 때 확인할 것: 서버의 helmet 기본 CSP에 `upgrade-insecure-requests`가 있어 에뮬레이터 `http://10.0.2.2:3000`에서 페이지 안 사진이 https로 바뀌어 깨질 수 있다. `/page`에서만 그 지시를 빼자고 제안했다.
