import 'dart:math' as math;
import 'package:esel/features/stand/domain/rules/same_color_rule.dart';
import 'package:esel/core/errors/failures.dart';
import 'package:esel/core/network/http_client.dart';
import 'package:esel/features/feed/data/sources/feed_remote_source.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:esel/core/ui/esel_glass.dart';
import 'package:esel/core/ui/esel_pressable.dart';
import 'package:esel/features/feed/data/sources/feed_mock_source.dart';
import 'package:esel/features/feed/presentation/controllers/feed_controller.dart';
import 'package:esel/features/intro/presentation/screens/intro_screen.dart';
import 'package:esel/features/today/domain/rules/daily_candidates.dart';

class UnavailableHttp implements AppHttpClient {
  @override
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParams,
  }) async => throw const NetworkFailure('테스트 서버에 연결할 수 없어요.');
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class SingleCoverSource extends FeedMockSource {
  @override
  Future<FeedPage> today({
    required SameColorViewer viewer,
    required bool signedIn,
    FeedTab tab = FeedTab.all,
    Set<String> subscribedOwnerIds = const {},
  }) async {
    final page = await super.today(
      viewer: viewer,
      signedIn: signedIn,
      tab: tab,
      subscribedOwnerIds: subscribedOwnerIds,
    );
    return FeedPage(
      date: page.date,
      appIssueNumber: page.appIssueNumber,
      issues: [page.issues.first],
    );
  }
}

void main() {
  group('DEV-04 IntroScreen Tests (P12, P16)', () {
    // 디자인 기준 화면 393×852.
    void usePhone(WidgetTester tester) {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Finder inBar(String text) => find.descendant(
      of: find.byKey(const Key('login-bar')),
      matching: find.text(text),
    );
    Finder barButton(String text) =>
        find.ancestor(of: inBar(text), matching: find.byType(EselPressable));

    testWidgets('표지가 한 장뿐이어도 마지막까지 내리면 로그인 바를 사용할 수 있다', (tester) async {
      usePhone(tester);
      var logins = 0;
      final feed = FeedController(SingleCoverSource());
      addTearDown(feed.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: IntroScreen(
            feedController: feed,
            today: DailyCandidates.demoDate,
            onOpenLogin: () => logins++,
            onStartJoin: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -2400));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
      await tester.tap(inBar('로그인'));
      expect(logins, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'unavailable remote feed still exposes working login and join buttons',
      (tester) async {
        usePhone(tester);
        var logins = 0, joins = 0;
        final feed = FeedController(FeedRemoteSource(UnavailableHttp()));
        addTearDown(feed.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: IntroScreen(
              feedController: feed,
              today: DailyCandidates.demoDate,
              onOpenLogin: () => logins++,
              onStartJoin: () => joins++,
            ),
          ),
        );
        await tester.pumpAndSettle();
        // 서버에 닿지 못하면 오류 안내(몰래 시연 자료로 바꾸지 않는다).
        expect(feed.errorMessage, isNotNull);
        expect(feed.page, isNull);
        expect(find.byType(CircularProgressIndicator), findsNothing);
        await tester.tap(inBar('로그인'));
        await tester.tap(inBar('스케치북 만들기'));
        expect(logins, 1);
        expect(joins, 1);
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets('첫 화면에서 멈춰 있으면 0.8초 뒤 글라스 로그인 바가 보이고 눌린다', (tester) async {
      usePhone(tester);
      var logins = 0;
      var joins = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: IntroScreen(
            feedController: FeedController(FeedMockSource()),
            today: DailyCandidates.demoDate,
            onOpenLogin: () => logins++,
            onStartJoin: () => joins++,
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Esel'), findsOneWidget);
      expect(find.text('dana'), findsOneWidget);
      // 표지 오른쪽 위 "로그인" 칩은 디자인에 없다. 로그인은 아래 로그인 바에서만.
      expect(find.text('로그인'), findsOneWidget);
      expect(inBar('로그인'), findsOneWidget);

      // 0.8초가 지나기 전에는 아직 눌리지 않는다.
      await tester.pump(const Duration(milliseconds: 700));
      await tester.tap(inBar('로그인'), warnIfMissed: false);
      expect(logins, 0);

      // 스크롤하지 않아도 멈춰 있으면 0.8초 뒤 바운스하며 올라온다(시안, 2026-12-02).
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      // 디자인 "로그인 바": 좌우 16, 아래 34, 높이 66, 사진 위 Glass.
      final bar = find.byKey(const Key('login-bar'));
      expect(bar, findsOneWidget);
      expect(tester.widget<EselGlass>(bar).solid, isFalse);
      expect(
        find.descendant(of: bar, matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
      expect(
        tester.getRect(bar),
        const Rect.fromLTRB(16, 852 - 34 - 66, 393 - 16, 852 - 34),
      );

      // 로그인 : 스케치북 만들기 = 1 : 1.35, 버튼 높이 50.
      final login = tester.getSize(barButton('로그인'));
      final join = tester.getSize(barButton('스케치북 만들기'));
      expect(login.height, 50);
      expect(join.height, 50);
      expect(join.width / login.width, closeTo(1.35, 0.001));

      await tester.tap(inBar('로그인'));
      await tester.tap(inBar('스케치북 만들기'));
      expect(logins, 1);
      expect(joins, 1);
    });

    testWidgets('내리는 동안에는 로그인 바가 내려가고, 멈추면 0.8초 뒤 다시 올라온다', (tester) async {
      usePhone(tester);
      var logins = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: IntroScreen(
            feedController: FeedController(FeedMockSource()),
            today: DailyCandidates.demoDate,
            onOpenLogin: () => logins++,
            onStartJoin: () {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
      final restTop = 852.0 - 34 - 66;
      expect(tester.getRect(find.byKey(const Key('login-bar'))).top, restTop);

      // 손가락으로 끌고 있는 동안: 바가 아래로 빠지고 눌리지 않는다.
      final gesture = await tester.startGesture(const Offset(200, 400));
      await gesture.moveBy(const Offset(0, -120));
      await tester.pump();
      await gesture.moveBy(const Offset(0, -120));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.getRect(find.byKey(const Key('login-bar'))).top,
        greaterThan(restTop),
      );
      await gesture.up();
      await tester.pumpAndSettle();

      // 멈춘 직후에는 아직 내려가 있다.
      await tester.tap(inBar('로그인'), warnIfMissed: false);
      expect(logins, 0);

      // 0.8초 뒤 제자리로 올라온다.
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(const Key('login-bar'))).top, restTop);
      await tester.tap(inBar('로그인'));
      expect(logins, 1);
    });

    testWidgets('바운스: 올라올 때 제자리를 살짝 넘었다가 돌아온다', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: IntroScreen(
            feedController: FeedController(FeedMockSource()),
            today: DailyCandidates.demoDate,
            onOpenLogin: () {},
            onStartJoin: () {},
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      final restTop = 852.0 - 34 - 66;
      var highest = double.infinity;
      for (var t = 0; t < 14; t++) {
        await tester.pump(const Duration(milliseconds: 40));
        highest = math.min(
          highest,
          tester.getRect(find.byKey(const Key('login-bar'))).top,
        );
      }
      expect(highest, lessThan(restTop - 1), reason: '제자리보다 위로 넘침');
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(const Key('login-bar'))).top, restTop);
    });

    testWidgets('내렸다가 표지로 돌아와 멈추면 로그인 바가 다시 있다', (tester) async {
      usePhone(tester);
      var logins = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: IntroScreen(
            feedController: FeedController(FeedMockSource()),
            today: DailyCandidates.demoDate,
            onOpenLogin: () => logins++,
            onStartJoin: () {},
          ),
        ),
      );
      await tester.pump();

      await tester.drag(find.byType(ListView), const Offset(0, -700));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, 700));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();

      expect(
        tester.getRect(find.byKey(const Key('login-bar'))).top,
        852 - 34 - 66,
      );
      await tester.tap(inBar('로그인'));
      expect(logins, 1);
    });

    testWidgets('맛보기 끝은 안내 글만(중복 버튼 없음), 남은 쪽 수는 데이터에서', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(
        MaterialApp(
          home: IntroScreen(
            feedController: FeedController(FeedMockSource()),
            today: DailyCandidates.demoDate,
            onOpenLogin: () {},
            onStartJoin: () {},
          ),
        ),
      );
      await tester.pump();
      await tester.drag(find.byType(ListView), const Offset(0, -2400));
      await tester.pumpAndSettle();

      // 예시 인물 27명 중 표지 + 안쪽 2쪽을 뺀 24쪽.
      expect(find.text('오늘의 캔버스는 아직\n스물네 쪽이 더 남았어요.'), findsOneWidget);
      expect(find.text('로그인하면 끝까지 읽고, 스케치북도 만들 수 있어요.'), findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
      expect(find.byType(ElevatedButton), findsNothing);
      expect(find.text('스케치북 만들기'), findsOneWidget, reason: '로그인 바의 것 하나');
    });
  });
}
