/// 시연(mock) 모드 전용 테스트 계정(시안 12-02).
///
/// 화면을 고칠 때마다 이메일로 새 계정을 만들지 않도록, 로그인 시트의
/// "테스트 계정으로 바로 들어가기"가 이 계정을 기기 안에 만들고(처음 한 번) 바로 로그인한다.
/// 사인이 이미 있어 첫 캔버스를 건너뛰고 홈으로 간다.
///
/// - 서버 모드에서는 쓰지 않는다(버튼도 보이지 않는다). 실제 계정·비밀번호가 아니다.
/// - 같은 이메일·비밀번호로 "이메일로 계속하기"에서도 로그인할 수 있다.
abstract final class MockTestAccount {
  static const String email = 'tester@esel.test';
  static const String password = 'esel-test-0000';
  static const String masthead = 'tester';
}
