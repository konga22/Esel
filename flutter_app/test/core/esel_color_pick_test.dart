import 'package:esel/core/design/tokens.g.dart';
import 'package:esel/core/time/service_date.dart';
import 'package:esel/core/ui/esel_color_pick.dart';
import 'package:esel/core/ui/esel_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 모션 무드보드 06(짜내기) + B7(체크)을 합친 색 카드.
void main() {
  setUp(() {
    EselPaintSqueeze.resetSeen();
    EselFollowIn.resetSeen();
  });

  Widget host(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('처음 나타날 때 물감이 짜여 나오고 이름이 뒤따른다', (tester) async {
    await tester.pumpWidget(
      host(
        const EselColorPickCard(
          paint: EselPaint.olive,
          selected: false,
          onTap: null,
          date: ServiceDate(2026, 11, 29),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    // 이름은 240ms 뒤부터 나타난다.
    final follow = tester.widget<Opacity>(
      find
          .descendant(
            of: find.byType(EselFollowIn),
            matching: find.byType(Opacity),
          )
          .first,
    );
    expect(follow.opacity, lessThan(1));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Opacity>(
            find
                .descendant(
                  of: find.byType(EselFollowIn),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity,
      1,
    );
  });

  testWidgets('고르면 체크가 그려지고 그 물감만 한 번 더 짜여 나온다', (tester) async {
    var selected = false;
    late StateSetter set;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return EselColorPickCard(
              paint: EselPaint.camel,
              selected: selected,
              onTap: () => setState(() => selected = true),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final clipsBefore = find.byType(ClipRect).evaluate().length;

    await tester.tap(find.byType(EselColorPickCard));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    // 다시 짜내는 동안 물감을 자르는 칸이 하나 더 생긴다.
    expect(find.byType(ClipRect).evaluate().length, greaterThan(clipsBefore));
    await tester.pumpAndSettle();
    expect(find.byType(ClipRect).evaluate().length, clipsBefore);
    expect(
      find.descendant(
        of: find.byType(EselCheckMark),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );
    // 해제는 즉시 빈 원.
    set(() => selected = false);
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(EselCheckMark),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
  });

  testWidgets('누를 수 없으면(이미 올림) 흐리게 보이고 눌리지 않는다', (tester) async {
    await tester.pumpWidget(
      host(
        const EselColorPickCard(
          paint: EselPaint.lilac,
          selected: true,
          onTap: null,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(EselColorPickCard)).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester
          .widgetList<Opacity>(
            find.descendant(
              of: find.byType(EselColorPickCard),
              matching: find.byType(Opacity),
            ),
          )
          .first
          .opacity,
      0.5,
    );
  });

  testWidgets('추천 안내(12-02)가 있으면 색 이름 아래에 붙고 읽기에도 들어간다', (tester) async {
    for (final large in [true, false]) {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: EselColorPickCard(
              paint: EselPaint.terracotta,
              selected: true,
              onTap: () {},
              large: large,
              note: '자주 본 색과 가까워요',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('color-pick-note')), findsOneWidget);
      expect(find.text('자주 본 색과 가까워요'), findsOneWidget);
      expect(find.bySemanticsLabel('테라코타, 자주 본 색과 가까워요'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '넘침 없음');
    }
  });
}
