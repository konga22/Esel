import 'package:esel/features/feed/presentation/screens/feed_screen.dart';
import 'package:esel/core/design/tokens.g.dart';
import 'package:esel/features/stand/domain/models/stand_shelf.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:esel/app/app.dart';
import 'package:esel/app/bootstrap/app_bootstrap.dart';
import 'package:esel/features/auth/data/sources/mock_account_store.dart';
import 'package:esel/app/dependencies/service_locator.dart';
import 'package:esel/core/config/app_config.dart';
import 'package:esel/core/ui/esel_glass.dart';
import 'package:esel/features/drafts/data/local_library.dart';

void main() {
  late Directory directory;
  setUpAll(() async {
    AppConfig.current = const AppConfig(apiMode: ApiMode.mock);
    directory = Directory.systemTemp.createTempSync('esel-capsule-test-');
    await AppBootstrap.setup(
      localLibrary: LocalLibrary(directory),
      accountVault: InMemoryMockAccountVault(),
    );
    await ServiceLocator().authController.signupWithEmail(
      'capsule@esel.local',
      'eseldemo2026',
      'capsule',
    );
  });
  tearDownAll(() => directory.deleteSync(recursive: true));

  // 테스트 글꼴은 실제 글꼴보다 글자 폭이 넓어 393 폭에서는 피드 윗줄이 넘친다.
  // 캡슐만 보는 테스트라 넘치지 않는 큰 휴대폰 폭(창이 넓다고 판단하지 않는 600 미만)을 쓴다.
  void usePhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(480, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  const labels = ['홈', '갤러리 피드', '옷 등록', '색상 변경', '내 정보'];

  Finder backdropIn(Finder bar) =>
      find.descendant(of: bar, matching: find.byType(BackdropFilter));

  double dotCenter(WidgetTester tester) =>
      tester.getCenter(find.byKey(const Key('tab-dot'))).dx;

  double tabCenter(WidgetTester tester, String label) =>
      tester.getCenter(find.byKey(ValueKey('tab-${labels.indexOf(label)}'))).dx;

  testWidgets('5칸 탭바: 좌우 14, 높이 60 글라스, 모든 칸 48 이상', (tester) async {
    usePhone(tester);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const EselApp());
    await tester.pumpAndSettle();

    final bar = find.byKey(const Key('tab-bar'));
    expect(bar, findsOneWidget);
    expect(tester.getSize(bar), const Size(480 - 28, 60));
    expect(tester.getTopLeft(bar).dx, 14);
    expect(tester.widget<EselGlass>(bar).solid, isFalse);
    expect(backdropIn(bar), findsOneWidget);
    for (final label in labels) {
      final size = tester.getSize(find.bySemanticsLabel(label));
      expect(size.width, greaterThanOrEqualTo(48), reason: label);
      expect(size.height, greaterThanOrEqualTo(48), reason: label);
    }
    semantics.dispose();
  });

  testWidgets('오늘의 색 점은 지금 칸 아래로 옮겨 가고, 내 스케치북도 내 정보 칸', (tester) async {
    usePhone(tester);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const EselApp());
    await tester.pumpAndSettle();

    expect(dotCenter(tester), closeTo(tabCenter(tester, '홈'), 1));
    for (final label in ['갤러리 피드', '색상 변경', '내 정보', '홈']) {
      await tester.tap(find.byKey(ValueKey('tab-${labels.indexOf(label)}')));
      await tester.pumpAndSettle();
      expect(dotCenter(tester), closeTo(tabCenter(tester, label), 1), reason: label);
    }
    semantics.dispose();
  });

  testWidgets('색상 변경 탭에서 후보를 고르면 오늘의 색이 바뀐다', (tester) async {
    usePhone(tester);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const EselApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('tab-3')));
    await tester.pumpAndSettle();

    final today = ServiceLocator().todayController;
    final other = today.candidates.firstWhere((c) => c != today.myColor);
    await tester.tap(find.byKey(ValueKey('color-candidate-${other.name}')));
    await tester.pumpAndSettle();
    expect(today.myColor, other);

    // 다른 색 방 둘러보기는 갤러리 피드 부채가 맡아, 이 화면에는 없다.
    expect(find.text('다른 색 방 구경하기'), findsNothing);
    semantics.dispose();
  });

  testWidgets('feed color link opens the color tab instead of recommended', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(const EselApp());
    await tester.pumpAndSettle();
    tester
        .widget<FeedScreen>(find.byType(FeedScreen))
        .onOpenStand(EselPaint.camel);
    await tester.pumpAndSettle();
    expect(ServiceLocator().standController.tab, PaletteTab.colors);
    expect(ServiceLocator().standController.selected, EselPaint.camel);
  });
}
