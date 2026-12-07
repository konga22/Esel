enum AppTab {
  feed, // 피드 (C1)
  stand, // 팔레트 (C4)
  publish, // 오늘의 캔버스 만들기 (C6)
  color, // 색상 변경 (2026-12-03 5칸 탭바)
  shelf, // 스케치북 (C5)
  me, // 스케치북 (M1)
}

enum ActiveScreen {
  collections, // 일·주·월 표지 전시
  challenges, // 주간 참여 · 내 비교 기록
  main, // 메인 탭 화면
  intro, // 비로그인 첫 화면 (J1)
  onboarding, // 첫 캔버스 흐름 (J3~J7)
  records, // 색 달력 (R1~R5)
  friends, // 나의 친구 (F1~F3)
  twin, // 트윈 (T1~T10)
  settings, // 나의 설정 (S1~S6)
  authorShelf, // 타인 스케치북 (C5)
  galleryShorts, // 갤러리 피드 세로 넘김 보기(2026-12-07)
}
