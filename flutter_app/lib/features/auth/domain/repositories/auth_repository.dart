import '../models/auth_session.dart';

abstract class AuthRepository {
  Future<AuthSession?> getCurrentSession();
  Future<AuthSession> loginWithEmail(String email, String password);
  Future<AuthSession> signupWithEmail(
    String email,
    String password,
    String masthead,
  );
  Future<AuthSession> loginWithGoogle();
  Future<AuthSession> loginWithApple();

  /// 시안(12-02): 시연(mock) 모드의 테스트 계정으로 바로 로그인. 서버 모드에서는 거절한다.
  Future<AuthSession> loginAsTester();
  Future<AuthSession> createProfile(String masthead);

  /// 사인 중복 확인(P14). mock은 예시 인물과 이 기기의 계정만 본다.
  Future<bool> isMastheadAvailable(String masthead);
  Future<void> logout();
  Future<void> deleteAccount();
}
