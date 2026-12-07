import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:esel/core/time/service_date.dart';
import 'package:esel/features/issue/data/demo_issue_catalog.dart';
import 'package:esel/features/issue/domain/models/public_issue.dart';
import 'package:esel/features/reactions/presentation/controllers/reactions_controller.dart';
import 'package:esel/features/stand/presentation/screens/gallery_shorts_screen.dart';

/// PR #51 리뷰: 쇼츠 보기에서 내 캔버스에도 '구독' 버튼이 떠서, 누르면 서버는 오류,
/// 목업은 나를 구독한 상태가 됐다. 스케치북(isOwner)처럼 내 장에서는 버튼을 숨긴다.
void main() {
  final issues = DemoIssueCatalog.issuesOn(const ServiceDate(2026, 10, 17));
  final mine = issues.first;
  final others = issues.firstWhere((i) => i.ownerId != mine.ownerId);

  Widget shorts(List<PublicIssue> list, {String? viewerId}) {
    final reactions = ReactionsController()..bindUser(viewerId ?? 'guest', null);
    return MaterialApp(
      home: GalleryShortsScreen(
        issues: list,
        initialIndex: 0,
        reactionsController: reactions,
        viewerId: viewerId,
        bottomInset: 24,
        onBack: () {},
        onOpenAuthor: (_) {},
        onOpenIssue: (_) {},
        onOpenColor: (_) {},
      ),
    );
  }

  testWidgets('내 캔버스 장에는 구독 버튼이 없다', (tester) async {
    await tester.pumpWidget(shorts([mine], viewerId: mine.ownerId));
    await tester.pump();
    expect(find.byKey(const Key('shorts-author')), findsOneWidget);
    expect(find.byKey(const Key('shorts-subscribe')), findsNothing);
  });

  testWidgets('남의 캔버스 장에는 구독 버튼이 있다', (tester) async {
    await tester.pumpWidget(shorts([others], viewerId: mine.ownerId));
    await tester.pump();
    expect(find.byKey(const Key('shorts-subscribe')), findsOneWidget);
  });

  testWidgets('로그인 정보가 없으면 남으로 보고 구독 버튼을 둔다', (tester) async {
    await tester.pumpWidget(shorts([mine]));
    await tester.pump();
    expect(find.byKey(const Key('shorts-subscribe')), findsOneWidget);
  });
}
