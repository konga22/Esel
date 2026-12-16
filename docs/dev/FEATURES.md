# 기능 개발 목록

> 자동 생성 파일이다. [features.json](features.json)을 고치고 `npm run dev:docs`로 다시 만든다. 개발 방법은 [개발 가이드](README.md)에 있다. (기준일 2026-10-19)

| ID | 기능 | 단계 | 목업 화면 | 계약 | 먼저 할 것 | 상태 |
|---|---|---|---|---|---|---|
| [DEV-01](#dev-01) | 디자인 토큰과 기본 UI | 0 기반 | — | P17 | — | doing |
| [DEV-02](#dev-02) | 도메인 규칙 이식 | 0 기반 | — | P01 P02 P03 P04 P06 P07 P08 P09 P10 P14 P18 | — | doing |
| [DEV-03](#dev-03) | API 계약과 모의 어댑터 | 0 기반 | — | P12 P18 | DEV-02 | doing |
| [DEV-04](#dev-04) | 비로그인 첫 표지와 로그인 바 | 1 계정 | J1 J1b | P12 P16 | DEV-01 DEV-03 | doing |
| [DEV-05](#dev-05) | 로그인 | 1 계정 | J2 | P12 | DEV-04 | doing |
| [DEV-07](#dev-07) | 오늘의 색 | 2 창간·발행 | J3 | P03 P05 P17 | DEV-02 DEV-03 | doing |
| [DEV-08](#dev-08) | 사진과 얼굴 연출 | 2 창간·발행 | J4 J6 C6 C6neck C6paint C6face | P11 P15 | DEV-01 | doing |
| [DEV-09](#dev-09) | 오늘 호 발행 | 2 창간·발행 | C6 C8b | P04 P01 | DEV-07 DEV-08 | doing |
| [DEV-06](#dev-06) | 창간 | 2 창간·발행 | J3 J4 J5 J6 J7 | P13 P14 P15 P04 | DEV-05 DEV-07 DEV-08 DEV-09 | doing |
| [DEV-10](#dev-10) | 홈 피드 | 3 읽기 | C1 C2 C7 | P01 P02 P16 P18 | DEV-09 | doing |
| [DEV-11](#dev-11) | 자세히 보기와 한 줄 | 3 읽기 | C3 | P12 P18 | DEV-10 | doing |
| [DEV-12](#dev-12) | 팔레트(탐색)와 같은 색 | 3 읽기 | C4 C4fan C8 C8b C4subs C8list | P01 P02 P18 | DEV-10 | doing |
| [DEV-13](#dev-13) | 스케치북과 구독 | 3 읽기 | C5 C5b | P04 P18 | DEV-10 | doing |
| [DEV-14](#dev-14) | 내 스케치북과 반응 | 4 내 잡지 | M1 M1cal M1saved M1menu A4 | P18 | DEV-09 DEV-11 | doing |
| [DEV-15](#dev-15) | 월간 색 기록과 복원 | 4 내 잡지 | R1 R2 R3 R4 R5 | P06 P07 P03 | DEV-02 DEV-09 | doing |
| [DEV-16](#dev-16) | 친구 | 5 관계 | F1 F2 F3 | P12 | DEV-06 | doing |
| [DEV-17](#dev-17) | 트윈 | 5 관계 | T1 T2 T3 T4 T5 T6 T7 T8 T9 T10 T8private T8solo | P08 P09 P10 | DEV-16 DEV-08 | todo |
| [DEV-18](#dev-18) | 공유 | 5 관계 | A1 A3 A5 A7 | P01 P18 | DEV-11 DEV-17 | todo |
| [DEV-19](#dev-19) | 설정과 계정 | 6 계정 관리 | S1 S2 S3 S3off S4 S5 S5done S6 S6confirm S6done | P14 | DEV-05 DEV-06 | doing |
| [DEV-20](#dev-20) | 신고·차단·삭제 | 7 운영 | — | P01 P02 | DEV-11 DEV-16 | todo |
| [DEV-21](#dev-21) | 주간 드레스코드 | 4 내 잡지 | CH1 C1card C6 | P01 P04 P17 P18 | DEV-09 DEV-12 | doing |
| [DEV-22](#dev-22) | 같은 옷, 다른 코디 | 4 내 잡지 | CH1 C4 C6 M1 | P01 P04 P17 P18 | DEV-21 | doing |
| [DEV-23](#dev-23) | 일·주·월 표지 특집 | 4 내 잡지 | CL1 C1card | P01 P02 P04 P18 | DEV-09 DEV-12 | doing |
| [DEV-24](#dev-24) | 착용 정보 | 2 창간·발행 | C3 C6 C6wear | P19 P18 | DEV-08 DEV-09 | doing |
| [DEV-25](#dev-25) | 화면 단어와 하단 캡슐(바뀌는 칸) | 0 기반 | C1 C4 C5 C6 | P12 P16 | DEV-01 | done |

## DEV-01

**디자인 토큰과 기본 UI** · 0단계 기반 · 상태 `doing`

Flutter 앱이 디자인 보드와 같은 값을 쓰게 한다. 토큰은 생성 파일 flutter_app/lib/core/design/tokens.g.dart에서만 가져오고, 02 컴포넌트 보드의 버튼·칩·세그먼트·입력·글라스 캡슐·시트·알림을 공용 컴포넌트로 만든다.

**지킬 계약** P17 · **먼저 할 것** 없음

**앱(Flutter)**

- tokens.g.dart는 `npm run dev:docs`가 harness.json에서 만든다. 손으로 고치지 않는다
- 공용 컴포넌트는 flutter_app/lib/core/ui/에 두고 02 컴포넌트 보드의 치수(버튼 54px, 칩 38px, 누르는 영역 48px)를 따른다
- legacy_tokens.dart(EselTokens)의 하네스 밖 값(inkSubtle, paperWarm 등)은 새 코드에서 쓰지 않고 정리한다
- Cormorant Garamond·Instrument Sans·DM Mono·Nanum Myeongjo는 flutter_app/assets/fonts에 넣어 pubspec으로 불러온다. 새 글꼴 패키지는 사용자 승인 후 추가

**서버 (초안)**

- 없음

**합격 기준**

- flutter_app/lib/core/ui의 모든 누르는 요소가 48×48 이상
- 색·글꼴·간격 값이 tokens.g.dart 밖에 하드코딩되지 않음(오늘의 색 hex 포함)
- 누름 반응 scale 0.97·160ms, 움직임 줄이기 설정에서 즉시 바뀜
- 투명도 줄이기·고대비에서 글라스가 Paper 단색으로 바뀜

**추가할 테스트**

- `flutter_app/test/core/components_test.dart`
- `flutter_app/test/core/phone_frame_test.dart`
- `flutter_app/test/app/capsule_test.dart`
- `flutter_app/test/app/server_editor_retention_test.dart`
- `flutter_app/test/app/startup_storage_error_test.dart`
- `flutter_app/test/features/drafts/library_recovery_test.dart`
- `flutter_app/test/features/drafts/photo_recovery_test.dart`

## DEV-02

**도메인 규칙 이식** · 0단계 기반 · 상태 `doing`

같은 색 방(P01), 하루 한 호(P04), 색 복원(P06·P07), 트윈(P08~P10), 제호 규칙(P14), 숫자 공개 범위(P18)를 Flutter 앱의 순수 Dart 함수로 옮긴다. 기준 구현은 20260906-minimal-gallery/src/social-state.js와 앱 목업 app.js다.

**지킬 계약** P01, P02, P03, P04, P06, P07, P08, P09, P10, P14, P18 · **먼저 할 것** 없음

**앱(Flutter)**

- flutter_app/lib/features/<기능>/domain/에 화면·네트워크와 무관한 순수 함수로 둔다
- 팔레트는 12색 key(sage…cobalt)를 쓴다. 기준 구현의 sage·butter·blue·rare 4색은 옮기지 않는다
- 기준 구현의 테스트 60개(`npm run test:rules`)를 12색 기준으로 옮기고, 같은 이름의 경우를 모두 통과시킨다

**서버 (초안)**

- 같은 규칙을 서버 서비스 함수로도 구현한다. 클라이언트 판정은 보안 경계가 아니다

**합격 기준**

- sameColorRoom: 오늘 발행 전에는 그날 후보 3색 방 모두 최신 3장, 나머지는 개수만 반환
- 발행 전에 색을 바꿔도 어느 후보 색 방도 열리지 않음(점검 보고서 H2), 후보가 아닌 색 방은 공개
- 내 발행·자정 이후·미성년자는 방 전체 공개, 확정·복원·트윈 게시로는 열리지 않음
- 하루 두 번째 발행은 거절, 개인 호수는 발행으로만 1 증가
- 복원은 이번 달 지난 빈 날짜만, 월 2회, 게시·호수에 영향 없음
- 트윈은 각자 후보 3개 중 겹치는 색 1개, 서로 다른 색 허용, 두 사람 게시 전 비공개, 공동 공개는 양측 동의

**추가할 테스트**

- `flutter_app/test/features/stand/same_color_test.dart`
- `flutter_app/test/features/publishing/publishing_test.dart`
- `flutter_app/test/features/records/restore_test.dart`
- `flutter_app/test/features/twin/twin_test.dart`
- `flutter_app/test/features/onboarding/masthead_test.dart`

**사용자 결정이 필요한 것**

- 같은 색 미리보기 3장을 고르는 기준(현재 최신순 가정)
- 미성년자 판별 방법

## DEV-03

**API 계약과 모의 어댑터** · 0단계 기반 · 상태 `doing`

화면이 서버 완성을 기다리지 않도록, 앱이 쓰는 API를 하나의 인터페이스로 정의하고 메모리 모의 구현과 HTTP 구현을 바꿔 끼울 수 있게 한다.

**지킬 계약** P12, P18 · **먼저 할 것** DEV-02

**앱(Flutter)**

- features/<기능>/domain/models에 기능별 요청·응답 모델을 둔다. 서버 OpenAPI(/api/docs)가 생기면 그 모양에 맞춘다
- features/<기능>/data의 mock 소스는 앱 목업의 예시 데이터와 DEV-02 규칙으로 동작한다
- 서버 소스는 core/network/http_client.dart로 호출한다. 어느 쪽을 쓸지는 --dart-define=ESEL_API_MODE 하나로 바꾼다
- 공개 응답 모델에는 좋아요·구독자·독자 한 줄·스크랩 수 필드를 두지 않는다(소유자용 타입에만)

**서버 (초안)**

- 정본 관계: 경로·권한·오류 코드는 server/api-contract.json, 요청·응답 데이터 모양은 Swagger(/api/docs, 코드의 DTO)

**합격 기준**

- 모의 어댑터만으로 목업의 모든 흐름을 앱에서 끝까지 진행할 수 있음
- 공개 피드·표지 타입에 숫자 필드가 없음(타입 검사로 확인)
- 로그인 없이 쓰기 API를 부르면 401 계열 오류로 끝남

**추가할 테스트**

- `flutter_app/test/data/mock_contract_test.dart`

## DEV-04

**비로그인 첫 표지와 로그인 바** · 1단계 계정 · 상태 `doing`

앱을 처음 열면 오늘의 표지와 안쪽 2쪽까지 읽을 수 있고, 640px 지나면 캡슐 자리에서 로그인 바가 올라온다.

**목업 화면**

[J1 비로그인 첫 표지](screens/j1-intro.jpg) · [J1b 스크롤 후 로그인 바](screens/j1b-login-bar.jpg)

**지킬 계약** P12, P16 · **먼저 할 것** DEV-01, DEV-03

**앱(Flutter)**

- 제호 녹아들기와 작은 로고 값은 generator/scroll.mjs와 같게(위 48px, 아래 18px, 맨 위 360px, 크기 0.14)
- Flutter에서는 Transform·Opacity(AnimatedBuilder)로 transform·opacity만 움직인다(새 패키지는 승인 후)

**서버 (초안)**

- GET /api/today/cover: 비로그인용 오늘의 표지 1장과 안쪽 2쪽(숫자 없음)

**합격 기준**

- 비로그인에서 3번째 안쪽 지면 이후는 받지 않음(서버가 2쪽까지만 응답)
- 반응·구독·스크랩·만들기를 누르면 로그인 시트가 열림
- 작은 로고를 누르면 맨 위로 이동하고 제호로 녹아듦

**추가할 테스트**

- `flutter_app/test/features/intro/intro_test.dart`
- `server/test/contracts/today.e2e-spec.ts`

## DEV-05

**로그인** · 1단계 계정 · 상태 `doing`

로그인 시트에서 계정으로 들어간다. 서버 계획상 이메일 가입·로그인과 refresh token 회전이 먼저이고, Apple·Google은 그 뒤다.

**목업 화면**

[J2 로그인 시트](screens/j2-login-sheet.jpg)

**지킬 계약** P12 · **먼저 할 것** DEV-04

**앱(Flutter)**

- 토큰은 flutter_secure_storage 같은 보안 저장소에 둔다(SharedPreferences 금지). 패키지 추가는 승인 후
- 목업의 "목업이라 실제로 로그인하지 않아요" 문구는 옮기지 않는다
- 서버 모드 이메일 인증·토큰 갱신·로그아웃을 실제 Docker API로 재검증. 소셜 로그인은 기존 미설정 안내 유지

**서버 (초안)**

- POST /api/auth/email/signup
- POST /api/auth/email/login
- POST /api/auth/refresh (회전)
- POST /api/auth/logout
- 비밀번호와 refresh token 원문은 저장하지 않음

**합격 기준**

- 잘못된 비밀번호는 원인과 다시 할 방법을 한 줄로 알림
- refresh token 재사용 시 세션 전체 무효화
- 로그인 후 원래 하려던 동작(예: 좋아요)으로 돌아감

**추가할 테스트**

- `flutter_app/test/features/auth/auth_test.dart`
- `flutter_app/test/features/auth/login_sheet_test.dart`
- `flutter_app/test/features/auth/real_auth_test.dart`
- `flutter_app/test/app/profile_route_test.dart`
- `server/test/contracts/auth.e2e-spec.ts`
- `flutter_app/test/features/server/core_api_test.dart`
- `flutter_app/test/features/server/core_api_widgets_test.dart`
- `flutter_app/test/features/server/core_api_live_test.dart`

**사용자 결정이 필요한 것**

- Apple·Google 로그인 도입 시점
- 이메일 인증 메일 발송 서비스

## DEV-07

**오늘의 색** · 2단계 창간·발행 · 상태 `doing`

서버가 서비스 날짜마다 12색 중 후보 3개를 정하고, 사용자는 하나를 고른다. 발행하면 그날 색은 바꿀 수 없다.

**목업 화면**

[J3 첫 캔버스의 색](screens/j3-color.jpg)

**지킬 계약** P03, P05, P17 · **먼저 할 것** DEV-02, DEV-03

**앱(Flutter)**

- 색은 물감·스와치·띠·칩에만. 버튼이나 화면 바탕을 오늘의 색으로 칠하지 않음
- 서버 모드 ServerTodayScreen → TodayRemoteSource로 날짜·후보 3색·선택·발행 여부 조회와 색 선택 저장. 실패 시 로컬 후보로 전환하지 않음

**서버 (초안)**

- GET /api/today: serviceDate, 후보 3색, 내 선택, 오늘 발행 여부
- PUT /api/today/choice {colorId}: 발행 후 locked_at이 있으면 409
- SERVICE_TIME_ZONE(Asia/Seoul) 기준 자정에 날짜가 바뀜

**합격 기준**

- 후보 밖의 색은 고를 수 없음
- 색 고르기·확정만으로는 같은 색 방이 열리지 않음(P03)
- 발행 후 색 변경은 거절

**추가할 테스트**

- `flutter_app/test/features/today/daily_candidates_test.dart`
- `flutter_app/test/features/today/today_test.dart`
- `flutter_app/test/app/day_boundary_test.dart`
- `server/test/contracts/today.e2e-spec.ts`
- `flutter_app/test/features/server/core_api_test.dart`
- `flutter_app/test/features/server/core_api_widgets_test.dart`
- `flutter_app/test/features/server/core_api_live_test.dart`

**사용자 결정이 필요한 것**

- 후보 3색을 고르는 방식과 희귀 팔레트 확률
- 시간대가 다른 사용자의 날짜 기준

## DEV-08

**사진과 얼굴 연출** · 2단계 창간·발행 · 상태 `doing`

사진을 찍거나 고르고, 얼굴 연출(그대로·물감 한 획·제호 뒤로·목 아래)을 기기 안에서 합성한 뒤 올린다.

**목업 화면**

[J4 촬영](screens/j4-shoot.jpg) · [J6 얼굴 연출 · 자르기와 물감](screens/j6-face.jpg) · [C6 오늘의 캔버스 만들기](screens/c6-make.jpg) · [C6neck 만들기 · 목 아래(물감 꺼짐)](screens/c6neck-make-neck.jpg) · [C6paint 만들기 · 물감 켬과 물감 위치 안내](screens/c6paint-make-paint.jpg) · [C6face 만들기 · 물감 위치 옮기기(얼굴 가운데 누르기)](screens/c6face-make-face.jpg)

**지킬 계약** P11, P15 · **먼저 할 것** DEV-01

**앱(Flutter)**

- 카메라·앨범은 기존 image_picker를 쓴다
- 10-19 업로드 보완: 본문 전송 예산 30초+32KiB/s 기준(최대 15MiB), 선택·합성 디코딩 긴 변 2160 제한. JPEG 비교 완료·출력은 PNG 유지. 상세 docs/flutter/PUBLISH_API_CONNECTION.md
- 물감 합성과 자르기는 기기에서(RepaintBoundary 합성 등). 원본 얼굴 사진을 서버로 보내 가리지 않음
- 얼굴 위치를 못 찾으면 직접 위치를 정하게 하거나 목 아래를 권함
- 10-18 PR #21 리뷰 후속(Flutter·목업 반영): 표지 바로 아래 얼굴 위치 안내. 물감이 켜져 있으면 '물감 위치가 어긋났나요?'와 '물감 위치 옮기기', 목 아래는 자른 자리 안내, 아직 안 정했으면 '얼굴 위치 맞추기'. 누르면 효과를 숨긴 원본 위에 '얼굴 가운데를 눌러 주세요' 표시, 누른 자리로 물감·자르기가 다시 놓임. 첫 캔버스(J6)는 취소를 화면 아래 버튼 하나로. 목업 C6paint·C6face·J6가 기준
- "익명화된다"는 표현을 쓰지 않음

**서버 (초안)**

- POST /api/media: 업로드 준비(저장 키, 허용 형식·15MB 제한)
- POST /api/media/{id}/complete: 형식·크기·해상도 검증 후 READY
- 이미지 파일은 PostgreSQL에 넣지 않음
- 10-18 결정: 사진 파일은 서버 디스크(Docker 영구 볼륨)에 저장. PUT /api/media/{id}/file로 올림(소유자·PENDING·15MB), 완료 단계에서 실제 형식 재검사
- GET /api/media/{id}: 같은 색 잠금·차단·삭제·트윈 공개 상태를 검사한 뒤에만 보냄. 내부 저장 경로는 응답하지 않음. 앱은 로그인 토큰을 붙여 이미지를 받음

**합격 기준**

- 얼굴 위치를 정하지 않으면 발행 버튼 비활성(P11)
- "그대로"에서 제호가 얼굴을 덮지 않음(P15)
- P15: 자르기는 그대로·제호 뒤로·목 아래 중 하나. 물감은 별도 토글, 목 아래 선택 시 자동 해제·비활성화. 제호 뒤로+물감 허용, 제호·얼굴 크기 유지
- 15MB 초과·이미지 아닌 파일은 이유와 함께 거절

**추가할 테스트**

- `flutter_app/test/features/media/face_layout_test.dart`
- `flutter_app/test/features/media/combined_effects_test.dart`
- `flutter_app/test/features/media/publish_photo_renderer_test.dart`
- `flutter_app/test/features/media/media_remote_source_test.dart`
- `flutter_app/test/features/media/media_binary_http_test.dart`
- `flutter_app/test/features/media/remote_media_photo_test.dart`
- `flutter_app/test/features/media/media_live_test.dart`
- `server/test/contracts/media.e2e-spec.ts`

**사용자 결정이 필요한 것**

- 기기 얼굴 감지 방식
- 10-19 사용자 확인: 사인 뒤로 서버 업로드 보류(글자를 빼면 얼굴 노출 가능). 로컬 미리보기·기록 유지. 해제 조건과 진행 상태는 docs/flutter/MEDIA_UPLOAD_HANDOFF.md

## DEV-09

**오늘 호 발행** · 2단계 창간·발행 · 상태 `doing`

오늘 호 만들기에서 표지 문구와 제호 색을 정해 발행한다. 발행은 하루 한 번이고, 성공하면 호수가 1 오르고 같은 색 방이 열린다.

**목업 화면**

[C6 오늘의 캔버스 만들기](screens/c6-make.jpg) · [C8b 팔레트 · 색 방(올린 뒤)](screens/c8b-same-open.jpg)

**지킬 계약** P04, P01 · **먼저 할 것** DEV-07, DEV-08

**앱(Flutter)**

- 발행 도장(0.96배 두 번)과 호수 넘김은 합 600ms 이내, 하루 한 번만
- 발행 직후 같은 색 열림(칩 칠하기 400ms, 표지 300ms·40ms 간격)
- 이미 발행한 날은 만들기 대신 오늘 호 보기
- 10-19 #34 리뷰 결정: 사인 뒤로 업로드 차단 유지. 서버 #33의 faceCrop·paintStroke로 요청·응답 통일. POST 후 응답 실패 시 같은 mediaId가 당일 발행됐는지 재조회 후 성공 복구. #33 main 통합. 기기 초안·사진 보존

**서버 (초안)**

- POST /api/issues {mediaId, caption, faceCrop, paintStroke, garments}: 하나의 트랜잭션에서 issue_count+1과 Issue 생성, 같은 날 두 번째는 409. BELOW_NECK이면 paintStroke는 false로 저장
- user_daily_choices.locked_at 설정

**합격 기준**

- 동시에 두 번 눌러도 호가 하나만 생김(DB unique)
- 실패하면 호수가 오르지 않고 다시 시도할 수 있음
- 발행 후 가판대의 후보 3색 칩 자물쇠가 모두 사라짐

**추가할 테스트**

- `flutter_app/test/features/publishing/publishing_test.dart`
- `flutter_app/test/features/today/today_test.dart`
- `flutter_app/test/features/publishing/remote_publish_test.dart`
- `flutter_app/test/features/publishing/publish_live_test.dart`
- `server/test/contracts/issues.e2e-spec.ts`

## DEV-06

**창간** · 2단계 창간·발행 · 상태 `doing`

처음 쓰는 사람은 색 → 촬영 → 제호 → 얼굴 연출 → 창간호 순서로 내 잡지를 만든다. 창간호 발행은 DEV-09의 발행과 같은 규칙이다.

**목업 화면**

[J3 첫 캔버스의 색](screens/j3-color.jpg) · [J4 촬영](screens/j4-shoot.jpg) · [J5 사인 정하기](screens/j5-name.jpg) · [J6 얼굴 연출 · 자르기와 물감](screens/j6-face.jpg) · [J7 첫 캔버스](screens/j7-first-issue.jpg)

**지킬 계약** P13, P14, P15, P04 · **먼저 할 것** DEV-05, DEV-07, DEV-08, DEV-09

**앱(Flutter)**

- 한 화면에 결정 하나, 각 단계에 뒤로가기
- 제호 입력은 소문자 a–z만 남기고 10자에서 멈춤, 글자 수에 맞춰 제호 크기를 줄임
- "쓸 수 있는 이름이에요"는 서버 중복 검사가 성공했을 때만 보여 줌
- 서버 계정 화면에서 사인 중복 확인·프로필 생성·세션 재조회. 새 API나 임의 닉네임 생성 없음

**서버 (초안)**

- GET /api/mastheads/{name}/availability
- POST /api/profile {masthead} — profiles.masthead unique로 동시 요청 방어

**합격 기준**

- 이미 있는 제호는 오류 문구와 함께 다음 버튼 비활성
- 창간 완료 시 개인 호수 Nº 001, 같은 색 방이 열림
- 중간에 앱을 닫았다 열면 마지막 단계부터 이어감

**추가할 테스트**

- `flutter_app/test/features/onboarding/join_test.dart`
- `server/test/contracts/profile.e2e-spec.ts`
- `flutter_app/test/features/server/core_api_test.dart`
- `flutter_app/test/features/server/core_api_widgets_test.dart`
- `flutter_app/test/features/server/core_api_live_test.dart`

**사용자 결정이 필요한 것**

- 닉네임 금칙어·예약어 목록
- 한글만 쓰는 사용자의 제호

## DEV-10

**홈 피드** · 3단계 읽기 · 상태 `doing`

홈은 구독한 사람과 추천을 섞은 한 피드다(탭 없음, 10-18). 첫 장만 표지이고 나머지는 안쪽 지면, 최신순에 가끔 인기 혼합, 반응 숫자는 보이지 않는다.

**목업 화면**

[C1 홈](screens/c1-feed.jpg) · [C2 홈 · 어두운 사진 표지](screens/c2-feed-dark.jpg) · [C7 홈 안쪽 지면 · 작은 로고](screens/c7-feed-inner.jpg)

**지킬 계약** P01, P02, P16, P18 · **먼저 할 것** DEV-09

**앱(Flutter)**

- 이미 그린 지면은 다시 정렬하지 않고 뒤에만 붙임
- 어두운 사진 표지는 흰 제호와 위·아래 그림자
- 발행 전에는 오늘 후보 3색 표지를 피드에서 빼고 '발행하면 함께 펼쳐집니다' 안내를 한 번 넣음
- 서버 연결(Flutter): 로그인은 GET /feed(구독 탭은 source=SUBSCRIPTION만), 비로그인은 GET /today/cover(표지 + 안쪽 2쪽). 같은 색 인원은 서버가 /palette/colors에 count를 주면 표시, 없으면 색 이름만. 사진은 다음 단계

**서버 (초안)**

- GET /api/feed?cursor=: 구독 + 추천을 섞고, 공개 권한 필터를 먼저 적용한 뒤 인기 혼합
- 응답에 좋아요 수 등 숫자 없음

**합격 기준**

- 발행 전 응답에 오늘 후보 3색 표지가 없음
- 미래 날짜·잘못된 날짜 지면은 오지 않음
- 30초 뒤 인기 혼합이 들어와도 이미 본 지면 순서가 바뀌지 않음

**추가할 테스트**

- `server/test/contracts/feed.e2e-spec.ts`
- `flutter_app/test/features/feed/feed_test.dart`

**사용자 결정이 필요한 것**

- 인기 혼합에 쓰는 내부 신호

## DEV-11

**자세히 보기와 한 줄** · 3단계 읽기 · 상태 `doing`

자세히 보기에서 큰 제목, 사진(착용 태그 점), 착용 정보, 반응, 한 줄이 나온다. 한 줄을 남길 수 있다.

**목업 화면**

[C3 자세히 보기 · 착용 정보](screens/c3-spread.jpg)

**지킬 계약** P12, P18 · **먼저 할 것** DEV-10

**앱(Flutter)**

- 하트는 채울 때만 scale 0.85→1 200ms, 해제는 즉시
- 내 표지에서만 숫자와 '오늘 n명이 읽었어요 · 나에게만 보여요'
- 서버 모드 표지 상세·좋아요/스크랩·cursor 한 줄 연결. 사진 URL은 계약에 없어 준비 중 표시. 공개 숫자는 숨김

**서버 (초안)**

- GET /api/issues/{id}
- POST/DELETE /api/issues/{id}/like
- POST/DELETE /api/issues/{id}/scrap
- GET/POST /api/issues/{id}/lines

**합격 기준**

- 남의 표지 응답에 숫자 필드가 없음
- 잠긴 표지(P01)의 id로 직접 요청하면 404(존재 여부를 알리지 않음)
- 한 줄은 60자 이내, 빈 줄 거절

**추가할 테스트**

- `flutter_app/test/features/issue/owner_numbers_test.dart`
- `server/test/contracts/issues.e2e-spec.ts`
- `flutter_app/test/features/server/core_api_test.dart`
- `flutter_app/test/features/server/core_api_widgets_test.dart`
- `flutter_app/test/features/server/core_api_live_test.dart`

**사용자 결정이 필요한 것**

- 독자 한 줄 신고·삭제 정책

## DEV-12

**팔레트(탐색)와 같은 색** · 3단계 읽기 · 상태 `doing`

팔레트(인스타 돋보기 탭 구조)에서 화면을 채우는 작은 사진 격자를 둘러보고, 캡슐 위 둥근 버튼의 부채로 추천·구독·색을 고른다(10-18 R5-4). 오늘 후보 3색은 올리기 전 자물쇠이고, 색 방에서는 최신 3장과 흐린 칸만 보인다.

**목업 화면**

[C4 팔레트 · 추천(사진만, 둥근 버튼)](screens/c4-stand.jpg) · [C4fan 팔레트 · 부채 펼침](screens/c4fan-stand-fan.jpg) · [C8 팔레트 · 색 방(올리기 전)](screens/c8-same-locked.jpg) · [C8b 팔레트 · 색 방(올린 뒤)](screens/c8b-same-open.jpg) · [C4subs 팔레트 · 구독](screens/c4subs-stand-subs.jpg) · [C8list 팔레트 · 모든 색](screens/c8list-all-colors.jpg)

**지킬 계약** P01, P02, P18 · **먼저 할 것** DEV-10

**앱(Flutter)**

- 10-18 R5-4 Flutter 반영: 위쪽 제목·탭 줄을 없애고 격자가 화면을 채운다. 칸은 사진만(얼굴 연출 그대로, 사인 뒤로를 고른 사람만 사인). 캡슐 위 오른쪽 둥근 버튼(60, 지금 보는 것: 추천 물감 세 점 · 구독 얼굴 · 색 물감)과 옆 이름. 누르면 엄지 둘레 부채: 반지름 80 추천·구독, 142 내 후보 3색(올리기 전 자물쇠), 202 많이 고른 색 5개, 왼쪽 아래 '모든 색' 목록. 색 방은 짧은 머리(물감 · 이름 · 같은 색 인원 · 먼저 3장). 목업 C4·C4fan·C8·C8list가 기준. 바깥 줄 색 순서는 서버 palette.colors 연결 전까지 고정 물감 순서
- Flutter 공통 팔레트: 추천·색상·구독, 3열 모자이크, 타인 스케치북 이동. 로컬은 공개 규칙 적용 후 구성하며 비후보 색은 고정 물감 순서. 서버 연결: 추천·구독은 /palette/recommended·subscriptions(서버가 고른 사람마다 한 장 그대로), 색 방은 /stand?colorId=(잠김·숨긴 개수). 색 순서(/palette/colors)와 사진은 미연결
- 화면 이름은 팔레트. "전체" 없음. 인스타 돋보기 탭 크기의 작은 3열 격자(두 줄마다 세로로 긴 칸 하나)
- 색 순서(부채 바깥·모든 색): 내 후보 3색(발행 전 자물쇠)이 먼저, 나머지는 서버가 준 순서(오늘 많이 고른 순). 숫자는 그리지 않음
- 격자 칸을 누르면 그 사람의 스케치북(DEV-13)으로
- 흐린 책등은 서버가 준 개수로만 그린다(이름·사진을 받지 않음)
- 안내는 '발행하면 함께 펼쳐집니다'와 자정 안내만. 손실 문구·카운트다운 금지

**서버 (초안)**

- GET /api/palette/recommended, GET /api/palette/subscriptions: 사람마다 최신 공개 사진 한 칸(Page<PaletteTileDto>)
- GET /api/palette/colors: 색 순서(내 후보 3색 + 잠김 먼저, 나머지는 오늘 많이 고른 순). 고른 사람 수는 응답에 넣지 않음
- GET /api/stand?date=&color=: {access: open|preview|closed, covers, hiddenCount}
- preview일 때 4번째 이후 표지의 id·이름·이미지 URL을 응답에 넣지 않음

**합격 기준**

- 발행 전 후보 3색 요청에 표지 3장과 hiddenCount만 옴(고른 색을 바꿔도 같음)
- 발행·자정 이후에는 전체
- 후보가 아닌 색·지난 날짜는 발행 전에도 전체

**추가할 테스트**

- `server/test/contracts/stand.e2e-spec.ts`
- `flutter_app/test/features/stand/stand_test.dart`

**사용자 결정이 필요한 것**

- 미리보기 3장 선정 기준

## DEV-13

**스케치북과 구독** · 3단계 읽기 · 상태 `doing`

팔레트 칸이나 사인을 누르면 그 사람의 스케치북이 열린다. 사진이 최신부터 세로로 이어지고 구독할 수 있다.

**목업 화면**

[C5 스케치북](screens/c5-shelf.jpg) · [C5b 스케치북 · 지난 캔버스](screens/c5b-shelf-past.jpg)

**지킬 계약** P04, P18 · **먼저 할 것** DEV-10

**앱(Flutter)**

- 본인·타인과 로컬·서버 모두 ShelfScreen 하나: 프로필·세로 사진·구독·cursor. 실제 사진 URL이 없어 서버 사진 영역은 준비 중 표시
- 호수는 결호 없이 내려감
- 구독자 수는 보여 주지 않음
- 서버 모드 사인 기반 스케치북·cursor 페이지·구독 연결. 서버 공개 필터 응답만 표시
- 추가 조회 실패 시 목록·cursor 유지 후 해당 페이지 재시도. 본인 목록에는 자기 반응 대신 공유

**서버 (초안)**

- GET /api/magazines/{masthead}: 지난 호 목록(공개분)
- POST/DELETE /api/magazines/{masthead}/subscription

**합격 기준**

- 스케치북 응답에 구독자 수가 없음
- 구독하면 팔레트 구독 탭과 홈 피드에 나타남

**추가할 테스트**

- `flutter_app/test/features/magazine/shelf_test.dart`
- `server/test/contracts/magazines.e2e-spec.ts`
- `flutter_app/test/features/server/core_api_test.dart`
- `flutter_app/test/features/server/core_api_widgets_test.dart`
- `flutter_app/test/features/server/core_api_live_test.dart`
- `flutter_app/test/features/server/review_regressions_test.dart`

## DEV-14

**내 스케치북과 반응** · 4단계 내 잡지 · 상태 `doing`

내 스케치북은 마이페이지(10-18 X4-1): 얼굴·사인·소개, 숫자 줄(캔버스 · 구독자(나만) · 구독 · 친구·트윈), 탭 내 캔버스 · 색 달력 · 저장함, ≡에 프로필 편집·공유·설정. 내 캔버스의 반응 수와 목록, 저장한 캔버스는 나만 본다.

**목업 화면**

[M1 내 스케치북 · 내 캔버스](screens/m1-me.jpg) · [M1cal 내 스케치북 · 색 달력 탭](screens/m1cal-me-calendar.jpg) · [M1saved 내 스케치북 · 저장함 탭](screens/m1saved-me-saved.jpg) · [M1menu 내 스케치북 · ≡ 메뉴](screens/m1menu-me-menu.jpg) · [A4 내 캔버스의 반응](screens/a4-reactions.jpg)

**지킬 계약** P18 · **먼저 할 것** DEV-09, DEV-11

**앱(Flutter)**

- 10-18 X4-1 Flutter 반영: MY SKETCHBOOK 머리와 오른쪽 위 ≡(프로필 편집 · 내 스케치북 공유 · 설정과 계정 시트). 얼굴 80 · 세리프 사인 · 소개. 숫자 줄 캔버스 · 구독자(나만, 자물쇠) · 구독(→ 팔레트 구독) · 친구·트윈(→ 친구 화면, 맨 위에 트윈). 탭 내 캔버스 · 색 달력 · 저장함(아이콘 + 글자), 3열 격자, 칸을 누르면 내 사진이 세로로. 이번 주 주제·전시 진입은 빼고 홈 카드로. 29CM처럼 검은 얇은 선. 목업 M1·M1cal·M1saved·M1menu가 기준. 구독자 칸은 서버 me.magazine에 구독자 수가 생길 때까지 앱에서 숨김. 구독 칸도 서버 모드에서는 전체 구독 수를 받기 전까지 숨김(#24 리뷰). 색 달력 탭은 전체 색 달력과 같은 월별 기록(발행 + 색 복원)을 읽음. 내 스케치북 공유는 스케치북 공개 링크 전까지 최근 캔버스 공유
- 저장함(새 기능): 저장을 누른 남의 캔버스 목록, 나에게만. 로컬은 기기 보관(Flutter 반영: 최근 2주 예시 캔버스 중 저장했고 지금 볼 수 있는 것), 서버는 GET /api/me/scraps(cursor). 앱 서버 모드는 저장함 탭을 열 때마다 서버 목록을 읽고 로딩·빈 화면·오류·더 보기를 보임. 서버가 준 캔버스만 그리고(P01) 숫자는 없음(P18). 저장을 취소하면 바로 뺌
- 오늘 발행 전이면 오늘의 색 한 줄과 만들기
- 반응 목록 화면에 '다른 사람에게는 좋아요 수가 표시되지 않아요'
- 서버 모드 내 스케치북과 소유자 전용 반응 수·최근 목록 연결. 공개 DTO에 숫자를 옮기지 않음

**서버 (초안)**

- GET /api/me/magazine
- GET /api/me/issues/{id}/reactions (소유자만)
- GET /api/me/scraps: 내가 저장한 캔버스 목록(cursor, 공개 필터 먼저, 반응 숫자 없음)

**합격 기준**

- 볼 수 있는 남의 issue id로 reactions를 부르면 403, 볼 수 없는(잠긴·삭제된) 호면 404
- 소유자 응답에만 숫자가 있음
- 저장함에는 지금 볼 수 있는 캔버스만 옴(잠긴·삭제·차단은 빠짐), 남의 저장함은 부를 수 없음

**추가할 테스트**

- `server/test/contracts/me.e2e-spec.ts`
- `flutter_app/test/features/server/core_api_test.dart`
- `flutter_app/test/features/server/core_api_widgets_test.dart`
- `flutter_app/test/features/server/core_api_live_test.dart`
- `flutter_app/test/features/server/review_regressions_test.dart`
- `flutter_app/test/features/magazine/my_page_test.dart`

## DEV-15

**월간 색 기록과 복원** · 4단계 내 잡지 · 상태 `doing`

한 달 달력에 사진으로 남긴 날(물감)과 색만 복원한 날(테두리 원)을 구분해 보여 주고, 지난 빈 날의 색을 한 달에 두 번 복원한다.

**목업 화면**

[R1 색 달력](screens/r1-record.jpg) · [R2 날짜 기록](screens/r2-day.jpg) · [R3 놓친 날의 색](screens/r3-restore.jpg) · [R4 한 칸을 채웠어요](screens/r4-restored.jpg) · [R5 복원 후 색 달력](screens/r5-record-restored.jpg)

**지킬 계약** P06, P07, P03 · **먼저 할 것** DEV-02, DEV-09

**앱(Flutter)**

- 복원한 날은 나만 보고, 게시·호수·같은 색 방에 영향이 없음을 화면에 적음
- 서버 모드 월별 색 기록·복원과 남은 횟수 재조회. 과거 후보 조회 API 미정이라 색 선택 후 서버 후보 검증, 업로드/호수/잠금과 분리

**서버 (초안)**

- GET /api/me/records?month=YYYY-MM
- POST /api/me/records/{date}/restore {colorId}: 이번 달 지난 빈 날짜만, 월 2회

**합격 기준**

- 오늘·미래·다른 달·이미 기록된 날 복원은 거절
- 세 번째 복원은 거절
- 복원으로 issue_count가 바뀌지 않음

**추가할 테스트**

- `server/test/contracts/records.e2e-spec.ts`
- `flutter_app/test/features/server/core_api_test.dart`
- `flutter_app/test/features/server/core_api_widgets_test.dart`
- `flutter_app/test/features/server/core_api_live_test.dart`

**사용자 결정이 필요한 것**

- 복원 후보 색(그날의 후보 3색 가정)

## DEV-16

**친구** · 5단계 관계 · 상태 `doing`

친구 목록, 받은 요청 수락·나중에, 아이디(제호)로 찾기. 친구여야 트윈에 초대할 수 있다.

**목업 화면**

[F1 나의 친구](screens/f1-friends.jpg) · [F2 친구 요청](screens/f2-friend-request.jpg) · [F3 친구가 되었어요](screens/f3-friend-added.jpg)

**지킬 계약** P12 · **먼저 할 것** DEV-06

**앱(Flutter)**

- 친구 추가 완료는 화면(F3)으로 보여 주고 트윈 홈으로 이어짐
- 10-18 X4-1 Flutter 반영: 트윈 진입은 마이페이지에서 빠지고 친구 화면 맨 위 줄로. 마이페이지 친구·트윈 숫자를 누르면 친구 화면

**서버 (초안)**

- GET /api/friends
- GET /api/friends/requests
- POST /api/friends/requests {masthead}
- POST /api/friends/requests/{id}/accept
- POST /api/friends/requests/{id}/decline

**합격 기준**

- 없는 아이디는 '찾지 못했어요'와 철자 확인 안내
- 같은 요청 중복 생성 불가

**추가할 테스트**

- `server/test/contracts/friends.e2e-spec.ts`

**사용자 결정이 필요한 것**

- 차단한 사람의 검색 노출

## DEV-17

**트윈** · 5단계 관계 · 상태 `todo`

친구와 같은 날 각자의 색으로 표지를 남긴다. 둘 다 게시해야 서로 열리고, 공동 표지 공개는 두 사람 모두 동의해야 한다.

**목업 화면**

[T1 트윈 시작](screens/t1-twin.jpg) · [T2 트윈 초대](screens/t2-invite.jpg) · [T3 나의 색 고르기](screens/t3-color.jpg) · [T4 나의 표지 준비](screens/t4-ready.jpg) · [T5 상대 게시 기다림](screens/t5-wait.jpg) · [T6 두 표지 공개](screens/t6-reveal.jpg) · [T7 공개 범위](screens/t7-visibility.jpg) · [T8 공동 공개 동의 대기](screens/t8-consent.jpg) · [T9 우리의 한 장](screens/t9-joint.jpg) · [T10 함께 올리기 완료](screens/t10-published.jpg) · [T8private 둘만의 기록으로](screens/t8private.jpg) · [T8solo 내 표지만 공개](screens/t8solo.jpg)

**지킬 계약** P08, P09, P10 · **먼저 할 것** DEV-16, DEV-08

**앱(Flutter)**

- 목업의 '시연' 버튼(수락·게시 도착·동의)은 옮기지 않는다. 실제로는 서버 상태 변화와 알림으로 넘어감
- 트윈 게시는 개인 오늘 호와 따로 세고 같은 색 방을 열지 않음(P09)

**서버 (초안)**

- POST /api/twins {friendId}
- POST /api/twins/{id}/accept
- PUT /api/twins/{id}/choice {colorId}
- POST /api/twins/{id}/posts (명시적 업로드)
- PUT /api/twins/{id}/visibility {private|solo|joint}
- POST /api/twins/{id}/consent
- POST /api/twins/{id}/publish

**합격 기준**

- 한 사람만 게시한 동안 상대 사진 URL이 응답에 없음
- joint 공개는 두 사람 consent 전에는 거절
- 상대 사진을 혼자 공개할 수 없음

**추가할 테스트**

- `server/test/contracts/twins.e2e-spec.ts`
- `flutter_app/test/features/twin/twin_test.dart`

**사용자 결정이 필요한 것**

- 초대 만료 시간
- 트윈 진행 중 탈퇴한 경우

## DEV-18

**공유** · 5단계 관계 · 상태 `todo`

공개된 표지와 공동 공개된 트윈만 링크로 공유한다. 목업의 공유 앱 목록 대신 기기의 공유 메뉴를 연다.

**목업 화면**

[A1 내 캔버스 공유 시트](screens/a1-share-sheet.jpg) · [A3 공유 앱 선택](screens/a3-share-apps.jpg) · [A5 남의 캔버스 공유](screens/a5-share-other.jpg) · [A7 트윈 공유](screens/a7-share-twin.jpg)

**지킬 계약** P01, P18 · **먼저 할 것** DEV-11, DEV-17

**앱(Flutter)**

- share_plus로 기기 공유 메뉴를 연다. 목업의 '메시지·다른 앱' 목록은 옮기지 않음
- 링크 복사 후 상단 알림 '공유 링크를 복사했어요'

**서버 (초안)**

- POST /api/share-links {issueId|twinId}: 공개 권한이 있을 때만 링크 발급
- 링크를 연 사람에게도 같은 권한 검사(잠긴 표지·비공개 트윈은 열리지 않음)
- GET /api/share-links/:token/page: 앱 없는 사람이 브라우저로 여는 읽기 전용 표지 HTML(비로그인 기준 권한 검사, 지난 날짜 공개 표지만). 볼 수 없으면 이유를 구분하지 않는 안내 HTML 404. 사인 뒤로(BEHIND_LOGO) 표지는 웹에서 얼굴이 드러날 수 있어 앱이 사인까지 합성해 올리기 전까지 404(P15). 링크 응답의 webPath에 앱이 서버 주소를 붙여 공유

**합격 기준**

- 발행 전 내 표지·비공개 트윈은 링크 발급 거절
- 링크 응답에 숫자·사용자 내부 ID 없음

**추가할 테스트**

- `server/test/contracts/share.e2e-spec.ts`

**사용자 결정이 필요한 것**

- 트윈 공유 링크의 웹 화면(2026-12-02 서버 담당 결정: 웹 페이지는 표지만 먼저, 트윈은 404)

## DEV-19

**설정과 계정** · 6단계 계정 관리 · 상태 `doing`

프로필(제호·소개), 알림, 계정(이메일·로그아웃·탈퇴)을 관리한다.

**목업 화면**

[S1 나의 설정](screens/s1-settings.jpg) · [S2 프로필 편집](screens/s2-profile.jpg) · [S3 알림 설정](screens/s3-notifications.jpg) · [S3off 알림 꺼짐](screens/s3off-notifications.jpg) · [S4 계정 관리](screens/s4-account.jpg) · [S5 로그아웃 확인](screens/s5-logout.jpg) · [S5done 로그아웃 완료](screens/s5done.jpg) · [S6 탈퇴 전 확인](screens/s6-delete.jpg) · [S6confirm 탈퇴 마지막 확인](screens/s6confirm.jpg) · [S6done 탈퇴 완료](screens/s6done.jpg)

**지킬 계약** P14 · **먼저 할 것** DEV-05, DEV-06

**앱(Flutter)**

- 프로필 이름은 제호 규칙(영문 소문자 2~10자)을 따른다. 피그마 S2의 '2–20자'는 쓰지 않음
- 프로필 저장은 화면 대신 상단 알림
- 알림 설정(2026-11-23): 서버 모드는 GET·PUT /me/notifications로 세 값(전체·새 호·반응)을 읽고 저장. 서버가 답한 뒤에만 스위치가 바뀌고 저장 중에는 막음. 전체를 끄면 하위는 비활성이지만 값은 보존. 불러오기 실패는 다시 시도, 저장 실패는 이전 값 유지. mock 모드는 앱 메모리. 알림 발송은 만들지 않음(미정)
- 프로필 편집(2026-11-23): 서버 모드는 한 줄 소개만 PATCH /me/profile로 저장(80자, 서버와 같은 UTF-16 길이). 사인 변경은 정책 미정이라 잠금(사용자 결정). 서버 조회 응답(/me/magazine)에 소개가 없어 이번 실행에서 저장한 소개만 내 스케치북에 보이고, 앱을 다시 켜면 비어 보임. 서버는 바꾸지 않기로 결정하고 화면에 이 한계를 적음. mock 모드는 소개 칸 잠금 유지
- 목업의 '미리보기 처음으로'·'목업을 처음부터 다시 보기'는 옮기지 않음. 로그아웃·탈퇴 후에는 로그인 화면으로

**서버 (초안)**

- PATCH /api/me/profile {masthead?, bio}
- GET/PUT /api/me/notifications
- DELETE /api/me (탈퇴 확인 체크 후)

**합격 기준**

- 삭제 내용 확인 체크 전에는 다음 단계 비활성
- 탈퇴는 되돌릴 수 없음을 두 번 확인
- 알림을 끄면 하위 알림이 비활성

**추가할 테스트**

- `server/test/contracts/account.e2e-spec.ts`
- `flutter_app/test/features/auth/account_delete_live_test.dart`
- `flutter_app/test/features/settings/account_delete_test.dart`
- `flutter_app/test/app/account_delete_flow_test.dart`

**사용자 결정이 필요한 것**

- 제호 변경 허용 여부와 주기
- 탈퇴 시 공동 트윈의 상대 기록 처리
- 푸시 알림 서비스

## DEV-20

**신고·차단·삭제** · 7단계 운영 · 상태 `todo`

표지·독자 한 줄 신고, 사용자 차단, 내 호 삭제. 목업에는 아직 화면이 없다.

**지킬 계약** P01, P02 · **먼저 할 것** DEV-11, DEV-16

**앱(Flutter)**

- 화면은 02 컴포넌트로 새로 그리고, 먼저 디자인 보드에 추가한 뒤 구현

**서버 (초안)**

- POST /api/issues/:id/reports, POST /api/issues/:id/lines/:lineId/reports: 표지·독자 한 줄 신고
- POST·DELETE /api/users/:masthead/block, GET /api/me/blocks: 차단과 차단 목록(개수 없이 cursor)
- DELETE /api/issues/:id(owner): 내 호 삭제
- 삭제한 호는 공개 응답·공유 링크·이미지 URL에서 모두 사라짐
- 삭제 후 같은 색 방의 잠금 상태 재계산
- 삭제는 행을 지우지 않고 삭제됨 표시. 그날은 다시 올릴 수 없음(10-18 사용자 결정, P04)

**합격 기준**

- 차단한 사람의 표지·한 줄이 피드·가판대·서가에 나오지 않음

**추가할 테스트**

- `server/test/contracts/moderation.e2e-spec.ts`

**사용자 결정이 필요한 것**

- 신고 처리 주체와 기준

## DEV-21

**주간 드레스코드** · 4단계 내 잡지 · 상태 `doing`

2026-10-18: 주간 주제 참여·다른 기기 내 계정의 공개 표지 조회까지. 실제 서버 사용자 목록/동기화 제외.

**목업 화면**

[CH1 이번 주 주제 · 두 참여 유형](screens/ch1-challenges.jpg) · [C1card 홈 · 이번 주 주제 카드](screens/c1card-feed-theme.jpg) · [C6 오늘의 캔버스 만들기](screens/c6-make.jpg)

**지킬 계약** P01, P04, P17, P18 · **먼저 할 것** DEV-09, DEV-12

**앱(Flutter)**

- 10-18 Flutter 반영: 진입은 홈 피드 표지 사이 카드(이번 주 주제, 다섯째 지면 뒤). 마이페이지·팔레트 진입은 뺌. 카드 사진은 피드에 이미 있는 것만(P01). 목업 C1card. 로컬 기능이라 목업 모드에서만 카드를 냄
- 가방·겹쳐 입기·데님·비 오는 날 주간 주제, 기존 발행/참여 재사용
- 계정별 내 기록과 기기 내 공개 참여 목록, 공개 필터 후 그룹화, 잠긴 색은 숨김

**서버 (초안)**

- 미합의 검토안: docs/flutter/LOCAL_CONTENTS.md. 확정 API·migration 구현 안 함

**합격 기준**

- 하루 한 호를 유지하며 오늘 호에 참여 연결
- 마감·중복·오류·재시도·계정 분리·재시작 보존

**추가할 테스트**

- `flutter_app/test/features/challenges/challenge_test.dart`
- `flutter_app/test/features/challenges/challenge_screen_test.dart`
- `flutter_app/test/features/challenges/content_flow_test.dart`

**사용자 결정이 필요한 것**

- 실제 서버 운영 주제·공개 참여 API·동기화는 후속. 로컬 공개 참여와 구분

## DEV-22

**같은 옷, 다른 코디** · 4단계 내 잡지 · 상태 `doing`

2026-10-17 요청: 서버 연결 전 로컬 동작. 기존 발행 흐름 재사용. 서버까지 전체 완료 아님.

**목업 화면**

[CH1 이번 주 주제 · 두 참여 유형](screens/ch1-challenges.jpg) · [C4 팔레트 · 추천(사진만, 둥근 버튼)](screens/c4-stand.jpg) · [C6 오늘의 캔버스 만들기](screens/c6-make.jpg) · [M1 내 스케치북 · 내 캔버스](screens/m1-me.jpg)

**지킬 계약** P01, P04, P17, P18 · **먼저 할 것** DEV-21

**앱(Flutter)**

- features/challenges/domain·data·presentation, 기존 모드 선택과 LocalLibrary 사용
- 본인 참여만 조회, 오늘 호 연결, 서울 기간 재검증, 저장 데이터 하위 호환

**서버 (초안)**

- 미합의 검토안: docs/flutter/LOCAL_CONTENTS.md. 확정 API·migration 구현 안 함

**합격 기준**

- 본인 과거 발행본만 선택, 사진 복제 없음
- 기준 표지 삭제 시 연결 해제하고 현재 호 보존

**추가할 테스트**

- `flutter_app/test/features/challenges/challenge_test.dart`
- `flutter_app/test/features/challenges/challenge_screen_test.dart`
- `flutter_app/test/features/challenges/content_flow_test.dart`

**사용자 결정이 필요한 것**

- 실제 서버 운영 주제·공개 참여 API·동기화는 후속. 로컬 공개 참여와 구분

## DEV-23

**일·주·월 표지 특집** · 4단계 내 잡지 · 상태 `doing`

2026-10-18 사용자 확정: 공개 표지를 직접 선정하고 이유를 적는 로컬 편집. 베스트/공개 순위/연간 특집 제외. 서버 전체 완료 아님.

**목업 화면**

[CL1 전시(오늘 · 이번 주 · 이달)](screens/cl1-collections.jpg) · [C1card 홈 · 이번 주 주제 카드](screens/c1card-feed-theme.jpg)

**지킬 계약** P01, P02, P04, P18 · **먼저 할 것** DEV-09, DEV-12

**앱(Flutter)**

- 10-18 Flutter 반영: 진입은 홈 피드 표지 사이 카드(이번 주의 전시, 열째 지면 뒤). 마이페이지 진입은 뺌. 로컬 기능이라 목업 모드에서만 카드를 냄
- features/collections domain/data/presentation, 서울 기간·이유 검증·계정별 선정 저장
- 공개 필터 후 기간 모음, 이전 JSON 호환, 기존 호 유지·다음 호수 불변

**서버 (초안)**

- 미합의 검토안: docs/flutter/PERIOD_COLLECTIONS.md. 운영자 권한·선정 기준·공개·미디어·동기화 후속

**합격 기준**

- 일·주·월 이동, 미래 기간 차단, 선정 이유 수정·해제·재시작 유지
- 잠긴/삭제/미발행/타 계정의 비공개 표지 정보 누출 없음, 서버 실패 자동 전환 없음

**추가할 테스트**

- `flutter_app/test/features/collections/collections_test.dart`
- `flutter_app/test/features/collections/collection_screen_test.dart`

**사용자 결정이 필요한 것**

- 10-18 방향: 좋아요·댓글 많은 표지를 후보로 투표해 일·주·월 전시 선정(서버 후). 투표 기간·자격, 후보 수, 한 사람 한 달 한 번 규칙의 세부

## DEV-24

**착용 정보** · 2단계 창간·발행 · 상태 `doing`

올릴 때 입은 옷을 목록과 사진 위 태그 점으로 남기고, 보는 사람은 자세히 보기에서 확인한다. 오늘의 색을 담은 옷에는 물감 칩. 한 번 태그한 옷은 내 옷 목록에 쌓여 '같은 옷, 다른 코디'(DEV-22)에서 고를 수 있다.

**목업 화면**

[C3 자세히 보기 · 착용 정보](screens/c3-spread.jpg) · [C6 오늘의 캔버스 만들기](screens/c6-make.jpg) · [C6wear 만들기 · 착용 정보 더하기](screens/c6wear-make-garment.jpg)

**지킬 계약** P19, P18 · **먼저 할 것** DEV-08, DEV-09

**앱(Flutter)**

- Garment·CoverDraft 선택 필드, 기기 내 계정별 옷 목록·재사용·태그 위치·상세 목록 연결 완료. 원격 garments DTO/API는 미합의·미구현
- 오늘의 캔버스 만들기에 '착용 정보 더하기': 옷 종류 칩(코트·니트·셔츠·바지·치마·원피스·신발·가방·액세서리), 이름이나 브랜드(선택), 메모 칩(빈티지·물려받음·직접 만듦·오래 입음), 오늘의 색 옷 표시
- 사진을 눌러 태그 점 위치를 정함(선택). 한 장에 최대 8개
- 자세히 보기에서 태그 점을 누르면 그 옷 줄로, 사진 오른쪽 아래 '착용 n' 알약
- 가격·쇼핑 링크·상품 추천을 그리지 않음(P19)

**서버 (초안)**

- POST /api/issues 요청에 garments[] (kind, name?, note?, todayColor, x?, y?, garmentId?). URL 필드는 받지 않음
- IssuePublicDto에 garments[] (가격·링크 없음)
- GET /api/me/garments: 내 옷 목록(cursor)
- DB: garments(주인·종류·이름·메모), issue_garments(호·옷·위치·오늘의 색) 새 migration

**합격 기준**

- 착용 정보 없이도 올릴 수 있음
- 오늘의 색 표시는 그날 고른 색의 옷에만
- 응답과 화면 어디에도 가격·링크 필드가 없음
- 전에 태그한 옷을 고르면 같은 garmentId로 이어져 같은 옷, 다른 코디에서 보임

**추가할 테스트**

- `flutter_app/test/features/media/garments_test.dart`
- `server/test/contracts/issues.e2e-spec.ts`
- `server/test/contracts/garments.e2e-spec.ts`

**사용자 결정이 필요한 것**

- 옷 종류 목록 확정
- 브랜드 이름 자동완성 여부(외부 데이터 없이)
- 이름 필드에 가격·URL 문자열을 입력할 때 거절할 범위(현재는 안내만 표시)

## DEV-25

**화면 단어와 하단 캡슐(바뀌는 칸)** · 0단계 기반 · 상태 `done`

10-18 사용자 결정대로 화면 단어를 잡지 용어에서 미술 도구 이름으로 바꾸고(하네스 §1 표), 하단 글라스 캡슐을 바뀌는 칸 · 만들기 · 스케치북 3칸으로 바꾼다(첫 칸이 홈에서는 팔레트, 그 밖에서는 홈). 코드·API 이름은 그대로.

**목업 화면**

[C1 홈](screens/c1-feed.jpg) · [C4 팔레트 · 추천(사진만, 둥근 버튼)](screens/c4-stand.jpg) · [C5 스케치북](screens/c5-shelf.jpg) · [C6 오늘의 캔버스 만들기](screens/c6-make.jpg)

**지킬 계약** P12, P16 · **먼저 할 것** DEV-01

**앱(Flutter)**

- Flutter 화면 용어 반영과 문구 검사(#18). 캡슐은 바뀌는 칸 3칸 198×60으로 반영하고 크기·바뀌는 칸·점·48px 터치 테스트. 코드/API 식별자 유지
- 화면에 보이는 문구만 바꾼다: 가판대→팔레트, 내 잡지·서가→스케치북, 오늘 호→오늘의 캔버스, 발행→올리기, 창간→첫 캔버스, 제호→사인, 펼쳐 보기→자세히 보기, 독자 한 줄→한 줄, 특집→전시, 주간 드레스코드→이번 주 주제, 월간 색 기록→색 달력
- 하단 캡슐 3칸(바뀌는 칸·만들기·스케치북), 198×60·칸 62·터치 48. 만들기는 점 없음
- 비로그인 로그인 바 문구도 같은 단어로

**서버 (초안)**

- 없음. 오류 메시지 문구(errors.ts)에 예전 단어가 있으면 같은 대응표로 바꾼다

**합격 기준**

- 앱 화면 어디에도 가판대·서가·제호·창간·발행·펼침면이 보이지 않음(테스트로 문구 검사)
- 캡슐 3칸이 모두 48px 이상
- 캡슐 첫 칸이 홈 피드에서는 팔레트, 팔레트·내 스케치북·팔레트에서 연 남의 스케치북에서는 홈(위젯 테스트)

**추가할 테스트**

- `flutter_app/test/core/user_text_test.dart`
- `flutter_app/test/app/capsule_test.dart`

## 화면 등록부

| 화면 | 이름 | 목업 경로 | 참고 그림 | 피그마 노드 |
|---|---|---|---|---|
| J1 | 비로그인 첫 표지 | `intro` | [그림](screens/j1-intro.jpg) | 122:1180 |
| J1b | 스크롤 후 로그인 바 | `intro` | [그림](screens/j1b-login-bar.jpg) | 126:36 |
| J2 | 로그인 시트 | `intro` | [그림](screens/j2-login-sheet.jpg) | 122:1279 |
| J3 | 첫 캔버스의 색 | `join-color` | [그림](screens/j3-color.jpg) | 122:1323 |
| J4 | 촬영 | `join-shoot` | [그림](screens/j4-shoot.jpg) | 122:1378 |
| J5 | 사인 정하기 | `join-name` | [그림](screens/j5-name.jpg) | 122:1407 |
| J6 | 얼굴 연출 · 자르기와 물감 | `join-face` | [그림](screens/j6-face.jpg) | 122:1440 |
| J7 | 첫 캔버스 | `join-done` | [그림](screens/j7-first-issue.jpg) | 122:1481 |
| C1 | 홈 | `feed` | [그림](screens/c1-feed.jpg) | 122:89 |
| C1card | 홈 · 이번 주 주제 카드 | `feed` | [그림](screens/c1card-feed-theme.jpg) | — |
| C2 | 홈 · 어두운 사진 표지 | `feed` | [그림](screens/c2-feed-dark.jpg) | 122:158 |
| C3 | 자세히 보기 · 착용 정보 | `spread` | [그림](screens/c3-spread.jpg) | 122:228 |
| C4 | 팔레트 · 추천(사진만, 둥근 버튼) | `stand` | [그림](screens/c4-stand.jpg) | 122:309 |
| C4subs | 팔레트 · 구독 | `stand` | [그림](screens/c4subs-stand-subs.jpg) | — |
| C4fan | 팔레트 · 부채 펼침 | `stand` | [그림](screens/c4fan-stand-fan.jpg) | — |
| C5 | 스케치북 | `shelf` | [그림](screens/c5-shelf.jpg) | 122:461 |
| C5b | 스케치북 · 지난 캔버스 | `shelf` | [그림](screens/c5b-shelf-past.jpg) | — |
| C6 | 오늘의 캔버스 만들기 | `make` | [그림](screens/c6-make.jpg) | 122:753 |
| C6neck | 만들기 · 목 아래(물감 꺼짐) | `make` | [그림](screens/c6neck-make-neck.jpg) | — |
| C6paint | 만들기 · 물감 켬과 물감 위치 안내 | `make` | [그림](screens/c6paint-make-paint.jpg) | — |
| C6face | 만들기 · 물감 위치 옮기기(얼굴 가운데 누르기) | `make` | [그림](screens/c6face-make-face.jpg) | — |
| C6wear | 만들기 · 착용 정보 더하기 | `make` | [그림](screens/c6wear-make-garment.jpg) | — |
| C7 | 홈 안쪽 지면 · 작은 로고 | `feed` | [그림](screens/c7-feed-inner.jpg) | 122:811 |
| C8 | 팔레트 · 색 방(올리기 전) | `same` | [그림](screens/c8-same-locked.jpg) | 122:581 |
| C8list | 팔레트 · 모든 색 | `same` | [그림](screens/c8list-all-colors.jpg) | — |
| C8b | 팔레트 · 색 방(올린 뒤) | `same` | [그림](screens/c8b-same-open.jpg) | — |
| M1 | 내 스케치북 · 내 캔버스 | `me` | [그림](screens/m1-me.jpg) | 142:72 |
| M1cal | 내 스케치북 · 색 달력 탭 | `me` | [그림](screens/m1cal-me-calendar.jpg) | — |
| M1saved | 내 스케치북 · 저장함 탭 | `me` | [그림](screens/m1saved-me-saved.jpg) | — |
| M1menu | 내 스케치북 · ≡ 메뉴 | `me` | [그림](screens/m1menu-me-menu.jpg) | — |
| A4 | 내 캔버스의 반응 | `reactions` | [그림](screens/a4-reactions.jpg) | 144:395 |
| R1 | 색 달력 | `record` | [그림](screens/r1-record.jpg) | 142:104 |
| R2 | 날짜 기록 | `day` | [그림](screens/r2-day.jpg) | 142:228 |
| R3 | 놓친 날의 색 | `restore` | [그림](screens/r3-restore.jpg) | 142:245 |
| R4 | 한 칸을 채웠어요 | `restored` | [그림](screens/r4-restored.jpg) | 142:270 |
| R5 | 복원 후 색 달력 | `record` | [그림](screens/r5-record-restored.jpg) | 148:291 |
| F1 | 나의 친구 | `friends` | [그림](screens/f1-friends.jpg) | 148:227 |
| F2 | 친구 요청 | `friend` | [그림](screens/f2-friend-request.jpg) | 148:261 |
| F3 | 친구가 되었어요 | `friend-added` | [그림](screens/f3-friend-added.jpg) | 148:277 |
| T1 | 트윈 시작 | `twin` | [그림](screens/t1-twin.jpg) | 143:93 |
| T2 | 트윈 초대 | `twin-invite` | [그림](screens/t2-invite.jpg) | 143:116 |
| T3 | 나의 색 고르기 | `twin-color` | [그림](screens/t3-color.jpg) | 143:133 |
| T4 | 나의 표지 준비 | `twin-ready` | [그림](screens/t4-ready.jpg) | 143:158 |
| T5 | 상대 게시 기다림 | `twin-wait` | [그림](screens/t5-wait.jpg) | 143:173 |
| T6 | 두 표지 공개 | `twin-reveal` | [그림](screens/t6-reveal.jpg) | 143:190 |
| T7 | 공개 범위 | `twin-vis` | [그림](screens/t7-visibility.jpg) | 143:208 |
| T8 | 공동 공개 동의 대기 | `twin-consent` | [그림](screens/t8-consent.jpg) | 143:238 |
| T9 | 우리의 한 장 | `twin-joint` | [그림](screens/t9-joint.jpg) | 143:256 |
| T10 | 함께 올리기 완료 | `twin-done` | [그림](screens/t10-published.jpg) | 143:272 |
| T8private | 둘만의 기록으로 | `twin-done` | [그림](screens/t8private.jpg) | 143:288 |
| T8solo | 내 표지만 공개 | `twin-done` | [그림](screens/t8solo.jpg) | 143:301 |
| S1 | 나의 설정 | `settings` | [그림](screens/s1-settings.jpg) | 144:128 |
| S2 | 프로필 편집 | `profile` | [그림](screens/s2-profile.jpg) | 144:159 |
| S3 | 알림 설정 | `notifications` | [그림](screens/s3-notifications.jpg) | 144:194 |
| S3off | 알림 꺼짐 | `notifications` | [그림](screens/s3off-notifications.jpg) | 144:213 |
| S4 | 계정 관리 | `account` | [그림](screens/s4-account.jpg) | 144:232 |
| S5 | 로그아웃 확인 | `logout` | [그림](screens/s5-logout.jpg) | 144:257 |
| S5done | 로그아웃 완료 | `goodbye` | [그림](screens/s5done.jpg) | 144:308 |
| S6 | 탈퇴 전 확인 | `delete` | [그림](screens/s6-delete.jpg) | 144:272 |
| S6confirm | 탈퇴 마지막 확인 | `delete-final` | [그림](screens/s6confirm.jpg) | 144:293 |
| S6done | 탈퇴 완료 | `goodbye` | [그림](screens/s6done.jpg) | 144:322 |
| A1 | 내 캔버스 공유 시트 | `me` | [그림](screens/a1-share-sheet.jpg) | 144:336 |
| A3 | 공유 앱 선택 | `me` | [그림](screens/a3-share-apps.jpg) | 144:370 |
| A5 | 남의 캔버스 공유 | `spread` | [그림](screens/a5-share-other.jpg) | 147:245 |
| A7 | 트윈 공유 | `twin-done` | [그림](screens/a7-share-twin.jpg) | 147:272 |
| CH1 | 이번 주 주제 · 두 참여 유형 | `challenges` | [그림](screens/ch1-challenges.jpg) | — |
| CL1 | 전시(오늘 · 이번 주 · 이달) | `collections` | [그림](screens/cl1-collections.jpg) | — |
