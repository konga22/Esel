# Esel 아이콘

2026-12-03 교수님 피드백 3단계(아이콘 통일). 사용자 확인 전 초안. 디자인 시스템 규칙은 [DESIGN.md](DESIGN.md)의 Iconography.

지금 Flutter 앱은 Material 아이콘 55종을 섞어 쓴다. 같은 "뒤로"에 iOS형 화살표(`arrow_back_ios_new`), 꺾쇠(`chevron_left`), Material 화살표(`arrow_back`)가 함께 있고, 채움·둥근·외곽선 스타일이 섞여 있다. 이를 한 사람이 같은 규칙으로 그린 Esel 세트 59개(기본 50 + 선택 상태 채움 9)로 바꾼다.

## 규칙

- 24 × 24 격자, 선 굵기 1.75, 끝과 꺾임 둥글게, 색은 `currentColor`(앱에서는 `ink` 또는 `muted`).
- 채움(`-fill`)은 선택되거나 눌린 상태에서만: 탭바 지금 칸, 누른 좋아요·저장, 잠김 작은 표시.
- 크기: 탭바 24, 본문과 머리 줄 22, 작은 표시(자물쇠 배지) 13~16. 누르는 영역은 아이콘 크기와 상관없이 48.
- 방향은 하나로: 뒤로는 `esel-back`(꺾쇠) 하나만 쓴다. 버튼 글자 뒤에 화살표를 붙이지 않는다.
- 색은 물감으로 보여 준다. 색을 나타내는 아이콘(색 점, 색 원)을 만들지 않고 물감 PNG를 쓴다.
- Apple 로그인 버튼의 Apple 로고는 이 세트가 아니라 Apple 공식 로고를 쓴다(Apple 가이드라인).
- 반짝이·마법봉·로봇 같은 AI 장식 아이콘은 없다.
- Flaticon 등 외부 아이콘을 섞지 않는다. 필요한 아이콘이 없으면 같은 규칙으로 이 폴더에 더한다.

## 파일

- `icons/esel-*.svg`: 아이콘 하나에 파일 하나.
- `icons.json`: 이름, 묶음, 한국어 이름, 대신하는 Material 아이콘.
- 생성기: `scripts/gen-design-icons.py`. 경로를 고치거나 아이콘을 더한 뒤 저장소 루트에서 `python scripts/gen-design-icons.py docs/design-system/icons <확인용 sheet.html 경로>`로 다시 만든다.

## Flutter에 넣는 방법 (2026-12-03 결정: 패키지 없이 직접 그림)

새 패키지(`flutter_svg`) 승인 없이 가려고 SVG 경로를 Flutter `Path`로 그린다.

- `scripts/gen-flutter-icons.py`가 이 폴더의 SVG를 읽어 `flutter_app/lib/core/ui/esel_icons.g.dart`(생성 파일)를 만든다. circle·rect는 path로 바꾸고, `check-circle-fill`의 마스크는 지우기(knockout) 선으로 바꾼다. SVG를 고치면 `python scripts/gen-flutter-icons.py`를 다시 돌린다.
- `flutter_app/lib/core/ui/esel_icon.dart`의 `EselIcon(EselIcons.home)`이 그린다. 색은 `color` 또는 주변 `IconTheme`, 크기 기본 24. 경로 해석기(`parseSvgPath`)는 M L H V C S Q T A Z를 모두 읽는다(`test/core/esel_icon_test.dart`).
- 지금 쓰는 곳: 5칸 탭바, 로그인 피드 멈춤 버튼, 갤러리 영상 칸 표시. 나머지 화면의 Material 아이콘은 아래 대응표대로 차례로 바꾼다.

## 대응표

| 그림 | 이름 | 묶음 | 쓰는 곳 | 대신하는 Material 아이콘 |
|---|---|---|---|---|
| ![](icons/esel-home.svg) | `esel-home` | 탭바 | 홈 | `Icons.home_outlined` |
| ![](icons/esel-home-fill.svg) | `esel-home-fill` | 탭바 | 홈 (선택) | 새로 추가 |
| ![](icons/esel-gallery.svg) | `esel-gallery` | 탭바 | 갤러리 피드 | `Icons.grid_view_outlined` |
| ![](icons/esel-gallery-fill.svg) | `esel-gallery-fill` | 탭바 | 갤러리 피드 (선택) | 새로 추가 |
| ![](icons/esel-register.svg) | `esel-register` | 탭바 | 옷 등록 | `Icons.add` (탭바) |
| ![](icons/esel-palette.svg) | `esel-palette` | 탭바 | 색상 변경 | 새로 추가 |
| ![](icons/esel-palette-fill.svg) | `esel-palette-fill` | 탭바 | 색상 변경 (선택) | 새로 추가 |
| ![](icons/esel-me.svg) | `esel-me` | 탭바 | 내 정보 | `Icons.person_outline` |
| ![](icons/esel-me-fill.svg) | `esel-me-fill` | 탭바 | 내 정보 (선택) | 새로 추가 |
| ![](icons/esel-heart.svg) | `esel-heart` | 반응 | 좋아요 | `Icons.favorite_border` |
| ![](icons/esel-heart-fill.svg) | `esel-heart-fill` | 반응 | 좋아요 (누름) | `Icons.favorite` |
| ![](icons/esel-save.svg) | `esel-save` | 반응 | 저장 | `Icons.bookmark_border` |
| ![](icons/esel-save-fill.svg) | `esel-save-fill` | 반응 | 저장 (누름) | `Icons.bookmark` |
| ![](icons/esel-comment.svg) | `esel-comment` | 반응 | 한 줄 | `Icons.chat_bubble_outline` |
| ![](icons/esel-share.svg) | `esel-share` | 반응 | 공유 | `Icons.ios_share`, `Icons.share_outlined` |
| ![](icons/esel-people.svg) | `esel-people` | 반응 | 구독 · 친구 | `Icons.people_outline` |
| ![](icons/esel-person-add.svg) | `esel-person-add` | 반응 | 친구 추가 | `Icons.person_add_outlined` |
| ![](icons/esel-back.svg) | `esel-back` | 방향 | 뒤로 | `Icons.arrow_back_ios_new`, `Icons.chevron_left`, `Icons.arrow_back` |
| ![](icons/esel-forward.svg) | `esel-forward` | 방향 | 다음 · 들어가기 | `Icons.chevron_right`, `Icons.arrow_forward_ios`, `Icons.arrow_forward` |
| ![](icons/esel-up.svg) | `esel-up` | 방향 | 펼치기 · 위 | `Icons.keyboard_arrow_up` |
| ![](icons/esel-down.svg) | `esel-down` | 방향 | 접기 · 아래 | 새로 추가 |
| ![](icons/esel-to-top.svg) | `esel-to-top` | 방향 | 맨 위로 | `Icons.arrow_upward` |
| ![](icons/esel-close.svg) | `esel-close` | 방향 | 닫기 | `Icons.close` |
| ![](icons/esel-expand.svg) | `esel-expand` | 방향 | 크게 보기 | `Icons.fullscreen` |
| ![](icons/esel-plus.svg) | `esel-plus` | 동작 | 더하기 | `Icons.add` |
| ![](icons/esel-check.svg) | `esel-check` | 동작 | 확인 | `Icons.check` |
| ![](icons/esel-check-circle.svg) | `esel-check-circle` | 동작 | 완료 | 새로 추가 |
| ![](icons/esel-check-circle-fill.svg) | `esel-check-circle-fill` | 동작 | 완료 (채움) | `Icons.check_circle_rounded` |
| ![](icons/esel-radio.svg) | `esel-radio` | 동작 | 고르기 | `Icons.radio_button_unchecked` |
| ![](icons/esel-radio-on.svg) | `esel-radio-on` | 동작 | 고름 | `Icons.radio_button_checked` |
| ![](icons/esel-search.svg) | `esel-search` | 동작 | 찾기 | 새로 추가 |
| ![](icons/esel-more.svg) | `esel-more` | 동작 | 더보기 | `Icons.more_horiz` |
| ![](icons/esel-menu.svg) | `esel-menu` | 동작 | 메뉴 | `Icons.menu` |
| ![](icons/esel-edit.svg) | `esel-edit` | 동작 | 고치기 | `Icons.edit_outlined` |
| ![](icons/esel-trash.svg) | `esel-trash` | 동작 | 지우기 | `Icons.delete_outline` |
| ![](icons/esel-copy.svg) | `esel-copy` | 동작 | 복사 | `Icons.copy` |
| ![](icons/esel-link.svg) | `esel-link` | 동작 | 링크 | `Icons.link_rounded` |
| ![](icons/esel-undo.svg) | `esel-undo` | 동작 | 되돌리기 | `Icons.undo` |
| ![](icons/esel-refresh.svg) | `esel-refresh` | 동작 | 다시 불러오기 | `Icons.refresh` |
| ![](icons/esel-sliders.svg) | `esel-sliders` | 동작 | 조정 | `Icons.tune` |
| ![](icons/esel-tap.svg) | `esel-tap` | 동작 | 눌러서 조정 | `Icons.touch_app_outlined` |
| ![](icons/esel-camera.svg) | `esel-camera` | 사진 | 사진 찍기 | `Icons.camera_alt_outlined` |
| ![](icons/esel-camera-plus.svg) | `esel-camera-plus` | 사진 | 사진 더하기 | `Icons.add_a_photo_outlined` |
| ![](icons/esel-photo.svg) | `esel-photo` | 사진 | 사진 고르기 | `Icons.photo_library_outlined`, `Icons.photo_outlined` |
| ![](icons/esel-play.svg) | `esel-play` | 사진 | 재생 | 새로 추가 |
| ![](icons/esel-pause.svg) | `esel-pause` | 사진 | 멈춤 | 새로 추가 |
| ![](icons/esel-hanger.svg) | `esel-hanger` | 사진 | 착용 정보 | `Icons.checkroom` |
| ![](icons/esel-calendar.svg) | `esel-calendar` | 사진 | 색 달력 | `Icons.calendar_today_outlined` |
| ![](icons/esel-lock.svg) | `esel-lock` | 상태 | 잠김 | `Icons.lock_outline` |
| ![](icons/esel-lock-fill.svg) | `esel-lock-fill` | 상태 | 잠김 (작은 표시) | `Icons.lock` |
| ![](icons/esel-eye.svg) | `esel-eye` | 상태 | 보이기 | `Icons.visibility` |
| ![](icons/esel-eye-off.svg) | `esel-eye-off` | 상태 | 숨기기 | `Icons.visibility_off` |
| ![](icons/esel-info.svg) | `esel-info` | 상태 | 안내 | `Icons.info_outline` |
| ![](icons/esel-bell.svg) | `esel-bell` | 상태 | 알림 | `Icons.notifications_outlined` |
| ![](icons/esel-shield.svg) | `esel-shield` | 상태 | 개인정보 | `Icons.shield_outlined` |
| ![](icons/esel-flag.svg) | `esel-flag` | 상태 | 신고 | `Icons.flag_outlined` |
| ![](icons/esel-block.svg) | `esel-block` | 상태 | 차단 | `Icons.block_outlined` |
| ![](icons/esel-mail.svg) | `esel-mail` | 상태 | 이메일 | `Icons.mail_outline` |
| ![](icons/esel-device.svg) | `esel-device` | 상태 | 이 기기 | `Icons.phone_android` |
