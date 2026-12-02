import 'package:esel/core/config/app_config.dart';
import 'package:esel/core/errors/failures.dart';
import 'package:esel/core/mock/test_account.dart';
import 'package:esel/core/network/http_client.dart';
import 'package:esel/core/storage/session_storage.dart';
import 'package:esel/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:esel/features/auth/data/sources/auth_mock_source.dart';
import 'package:esel/features/auth/data/sources/auth_remote_source.dart';
import 'package:esel/features/auth/presentation/controllers/auth_controller.dart';
import 'package:esel/features/auth/presentation/screens/login_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 시안(12-02): 시연(mock) 모드의 "테스트 계정으로 바로 들어가기".
void main() {
  AuthRepositoryImpl repo(ApiMode mode, AuthMockSource mock) {
    final config = AppConfig(apiMode: mode);
    AppConfig.current = config;
    final storage = InMemorySessionStorage();
    return AuthRepositoryImpl(
      config: config,
      storage: storage,
      mockSource: mock,
      remoteSource: AuthRemoteSource(
        StandardHttpClient(config: config, storage: storage),
      ),
    );
  }

  test('처음 누르면 사인이 있는 테스트 계정을 만들고, 다시 눌러도 같은 계정이다', () async {
    final mock = AuthMockSource();
    final first = await repo(ApiMode.mock, mock).loginAsTester();
    expect(first.email, MockTestAccount.email);
    expect(first.masthead, MockTestAccount.masthead, reason: '첫 캔버스를 건너뛴다');

    final again = await repo(ApiMode.mock, mock).loginAsTester();
    expect(again.userId, first.userId);
  });

  test('같은 이메일·비밀번호로 이메일 로그인도 된다', () async {
    final mock = AuthMockSource();
    await mock.loginAsTester();
    final session = await mock.loginWithEmail(
      MockTestAccount.email,
      MockTestAccount.password,
    );
    expect(session.masthead, MockTestAccount.masthead);
  });

  test('사인 없이 만들어 둔 같은 이메일이 있으면 사인을 채운다', () async {
    final mock = AuthMockSource();
    await mock.accounts.createWithPassword(
      email: MockTestAccount.email,
      password: MockTestAccount.password,
    );
    final session = await mock.loginAsTester();
    expect(session.masthead, MockTestAccount.masthead);
  });

  test('서버 모드에서는 거절한다', () async {
    expect(
      () => repo(ApiMode.server, AuthMockSource()).loginAsTester(),
      throwsA(isA<AuthFailure>()),
    );
  });

  testWidgets('로그인 시트의 테스트 계정 버튼을 누르면 바로 로그인되고 시트가 닫힌다', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = AuthController(repo(ApiMode.mock, AuthMockSource()));
    var success = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => LoginSheet.show(
                context,
                authController: controller,
                onLoginSuccess: () => success++,
              ),
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('login-tester')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(success, 1);
    expect(find.byType(LoginSheet), findsNothing);
    expect(controller.currentSession?.masthead, MockTestAccount.masthead);
  });
}
