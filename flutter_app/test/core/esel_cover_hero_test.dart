import 'package:esel/core/time/service_date.dart';
import 'package:esel/core/ui/esel_cover_hero.dart';
import 'package:esel/features/issue/data/demo_issue_catalog.dart';
import 'package:esel/features/issue/domain/models/public_issue.dart';
import 'package:esel/features/issue/presentation/widgets/issue_bottom_sheet.dart';
import 'package:esel/features/reactions/presentation/controllers/reactions_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 시안(12-02): 표지 → 자세히 보기 전환(모션 무드보드). 표지에서 연 경우만 사진이 날아간다.
void main() {
  final issue = DemoIssueCatalog.issuesOn(
    const ServiceDate(2026, 10, 17),
  ).first;

  test('표지에서 누른 표시는 그 캔버스에 한 번만 쓰인다', () {
    EselCoverHero.arm(issue.id);
    expect(EselCoverHero.take('other'), isFalse, reason: '다른 캔버스');
    EselCoverHero.arm(issue.id);
    expect(EselCoverHero.take(issue.id), isTrue);
    expect(EselCoverHero.take(issue.id), isFalse, reason: '한 번 쓰면 지운다');
  });

  Widget app(ReactionsController rc, {required bool fromCover}) => MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: Column(
          children: [
            SizedBox(
              height: 300,
              width: double.infinity,
              child: Hero(
                tag: EselCoverHero.tagFor(issue.id),
                flightShuttleBuilder: EselCoverHero.shuttle,
                child: const ColoredBox(
                  key: Key('cover-photo'),
                  color: Colors.blue,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                if (fromCover) EselCoverHero.arm(issue.id);
                _open(context, issue, rc);
              },
              child: const Text('자세히 보기'),
            ),
          ],
        ),
      ),
    ),
  );

  testWidgets('표지에서 열면 사진이 시트 첫 사진 자리로 날아가고 글은 뒤따라 나타난다', (tester) async {
    final rc = ReactionsController();
    addTearDown(rc.dispose);
    await tester.pumpWidget(app(rc, fromCover: true));
    await tester.tap(find.text('자세히 보기'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    // 날아가는 동안 표지 사진(파란 칸)이 화면 위 층에서 원래 자리를 떠나 움직인다.
    // 원래 자리의 사진은 숨겨 두므로 화면 밖 것까지 세면 2장이다.
    const cover = Key('cover-photo');
    const start = Rect.fromLTWH(0, 0, 800, 300);
    expect(find.byKey(cover, skipOffstage: false), findsNWidgets(2));
    expect(tester.getRect(find.byKey(cover)), isNot(start));
    // 140ms 전에는 글이 아직 보이지 않는다.
    final rise = find.byType(EselCoverHeroRise);
    expect(rise, findsOneWidget);
    final early = tester.widget<FadeTransition>(
      find.descendant(of: rise, matching: find.byType(FadeTransition)).first,
    );
    expect(early.opacity.value, 0);

    await tester.pumpAndSettle();
    final sheet = tester.widget<IssueBottomSheet>(
      find.byType(IssueBottomSheet),
    );
    expect(sheet.heroTag, EselCoverHero.tagFor(issue.id));
    expect(find.byType(BottomSheet), findsNothing, reason: '원래 시트가 아닌 전환');
    final done = tester.widget<FadeTransition>(
      find.descendant(of: rise, matching: find.byType(FadeTransition)).first,
    );
    expect(done.opacity.value, 1);

    // 닫으면(260ms) 사진은 표지 자리로 돌아간다.
    Navigator.of(tester.element(find.byType(IssueBottomSheet))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    // 돌아올 때는 표지 자리를 비워 두고 날아가는 사진 한 장만 그린다.
    expect(find.byKey(cover, skipOffstage: false), findsOneWidget);
    expect(tester.getRect(find.byKey(cover)), isNot(start));
    await tester.pumpAndSettle();
    expect(find.byType(IssueBottomSheet), findsNothing);
    expect(tester.getRect(find.byKey(cover)), start);
  });

  testWidgets('표지가 아닌 곳에서 열면 원래 시트로 열린다', (tester) async {
    final rc = ReactionsController();
    addTearDown(rc.dispose);
    await tester.pumpWidget(app(rc, fromCover: false));
    await tester.tap(find.text('자세히 보기'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(
      tester.widget<IssueBottomSheet>(find.byType(IssueBottomSheet)).heroTag,
      isNull,
    );
    expect(find.byType(EselCoverHeroRise), findsNothing);
  });

  testWidgets('동작 줄이기에서는 표지에서 열어도 원래 시트로 열린다', (tester) async {
    final rc = ReactionsController();
    addTearDown(rc.dispose);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(app(rc, fromCover: true));
    await tester.tap(find.text('자세히 보기'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
  });
}

void _open(BuildContext context, PublicIssue issue, ReactionsController rc) {
  IssueBottomSheet.show(
    context,
    issue: issue,
    isOwner: false,
    readerMasthead: 'viewer',
    reactionsController: rc,
    onOpenAuthorShelf: () {},
    onShare: () {},
    onReport: () {},
  );
}
