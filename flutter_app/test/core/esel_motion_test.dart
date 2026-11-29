import 'package:esel/core/time/service_date.dart';
import 'package:esel/core/ui/esel_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 04 모션 보드 · 모션 무드보드의 값(시간·크기)과 "동작 줄이기" 대체를 확인한다.
void main() {
  Widget host(Widget child, {bool calm = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: calm),
      child: Scaffold(body: Center(child: child)),
    ),
  );

  double scaleOf(WidgetTester tester, Finder f) => tester
      .widget<ScaleTransition>(
        find.ancestor(of: f, matching: find.byType(ScaleTransition)).first,
      )
      .scale
      .value;

  group('11 하트 채움', () {
    testWidgets('채울 때만 0.85에서 1로, 200ms에 끝난다', (tester) async {
      Widget heart(bool on) =>
          host(EselFillPop(filled: on, child: const Icon(Icons.favorite)));
      await tester.pumpWidget(heart(false));
      final icon = find.byIcon(Icons.favorite);
      expect(scaleOf(tester, icon), 1);
      await tester.pumpWidget(heart(true));
      await tester.pump();
      expect(scaleOf(tester, icon), closeTo(0.85, 0.01));
      await tester.pump(const Duration(milliseconds: 200));
      expect(scaleOf(tester, icon), 1);
      // 해제는 즉시.
      await tester.pumpWidget(heart(false));
      await tester.pump();
      expect(scaleOf(tester, icon), 1);
    });
  });

  group('06 오늘의 색 짜내기', () {
    setUp(EselPaintSqueeze.resetSeen);

    testWidgets('왼쪽부터 520ms에 짜이고, 같은 날 두 번째는 바로 보인다', (tester) async {
      const day = ServiceDate(2026, 11, 29);
      Widget squeeze() => host(
        const EselPaintSqueeze(
          index: 0,
          date: day,
          child: SizedBox(key: Key('paint'), width: 120, height: 60),
        ),
      );
      await tester.pumpWidget(squeeze());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final clip = tester.widget<ClipRect>(
        find.ancestor(
          of: find.byKey(const Key('paint')),
          matching: find.byType(ClipRect),
        ),
      );
      final r = clip.clipper!.getClip(const Size(120, 60));
      expect(r.width, inExclusiveRange(0, 120));
      await tester.pump(const Duration(milliseconds: 520));
      final done = tester
          .widget<ClipRect>(
            find.ancestor(
              of: find.byKey(const Key('paint')),
              matching: find.byType(ClipRect),
            ),
          )
          .clipper!
          .getClip(const Size(120, 60));
      expect(done.width, 120);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(squeeze());
      await tester.pump();
      final again = tester
          .widget<ClipRect>(
            find.ancestor(
              of: find.byKey(const Key('paint')),
              matching: find.byType(ClipRect),
            ),
          )
          .clipper!
          .getClip(const Size(120, 60));
      expect(again.width, 120);
    });

    testWidgets('동작 줄이기에서는 잘라 내지 않고 200ms 페이드', (tester) async {
      await tester.pumpWidget(
        host(
          const EselPaintSqueeze(
            date: ServiceDate(2026, 11, 30),
            child: SizedBox(key: Key('paint'), width: 120, height: 60),
          ),
          calm: true,
        ),
      );
      await tester.pump();
      expect(
        find.ancestor(
          of: find.byKey(const Key('paint')),
          matching: find.byType(ClipRect),
        ),
        findsNothing,
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester
            .widget<FadeTransition>(
              find
                  .ancestor(
                    of: find.byKey(const Key('paint')),
                    matching: find.byType(FadeTransition),
                  )
                  .first,
            )
            .opacity
            .value,
        1,
      );
    });
  });

  group('07 올리기 도장', () {
    test('도장은 0.96까지 두 번 눌리고 320ms 뒤에는 1이다', () {
      final samples = [
        for (var ms = 0; ms <= 560; ms += 10) EselStamp.scaleAt(ms / 560),
      ];
      expect(samples.reduce((a, b) => a < b ? a : b), closeTo(0.96, 0.002));
      // 160ms 지점은 한 번 돌아온 자리.
      expect(EselStamp.scaleAt(160 / 560), closeTo(1, 0.001));
      expect(EselStamp.scaleAt(400 / 560), 1);
      expect(EselPublishMoment.total.inMilliseconds, lessThanOrEqualTo(600));
    });

    testWidgets('호수가 Nº 000에서 Nº 001로 넘어간다', (tester) async {
      await tester.pumpWidget(
        host(
          EselPublishMoment(
            builder: (context, clock) =>
                EselIssueRoll(clock: clock, from: 'Nº 000', to: 'Nº 001'),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Nº 000'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 180));
      await tester.pumpAndSettle();
      expect(find.text('Nº 001'), findsOneWidget);
      expect(find.text('Nº 000'), findsNothing);
    });

    testWidgets('동작 줄이기에서는 도장 없이 숫자만 바로 바뀐다', (tester) async {
      await tester.pumpWidget(
        host(
          EselPublishMoment(
            builder: (context, clock) =>
                EselIssueRoll(clock: clock, from: 'Nº 000', to: 'Nº 001'),
          ),
          calm: true,
        ),
      );
      await tester.pump();
      expect(find.text('Nº 001'), findsOneWidget);
    });
  });

  group('09 같은 색 열림', () {
    setUp(EselMoments.reset);

    test('올린 날 한 번만 가져간다', () {
      const day = ServiceDate(2026, 11, 29);
      expect(EselMoments.takeUnlock(day), isFalse);
      EselMoments.markPublished(day);
      expect(EselMoments.takeUnlock(const ServiceDate(2026, 11, 30)), isFalse);
      expect(EselMoments.takeUnlock(day), isTrue);
      expect(EselMoments.takeUnlock(day), isFalse);
      EselMoments.markPublished(day);
      expect(EselMoments.takeUnlock(day), isFalse, reason: '하루 한 번');
    });

    testWidgets('칸은 12px 아래에서 올라오며 나타난다(300ms)', (tester) async {
      await tester.pumpWidget(
        host(
          const EselTileRise(
            play: true,
            index: 0,
            child: SizedBox(key: Key('tile'), width: 40, height: 40),
          ),
        ),
      );
      Opacity op() => tester.widget<Opacity>(
        find
            .ancestor(
              of: find.byKey(const Key('tile')),
              matching: find.byType(Opacity),
            )
            .first,
      );
      expect(op().opacity, 0);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 300));
      expect(op().opacity, 1);
    });
  });

  group('모션 무드보드 버튼', () {
    testWidgets('B3 저장: 채우면 알림이 뜨고 1.6초 뒤 사라진다', (tester) async {
      Widget bm(bool on) =>
          host(EselBookmarkFill(filled: on, color: Colors.black));
      await tester.pumpWidget(bm(false));
      await tester.pumpWidget(bm(true));
      await tester.pump();
      expect(find.text('저장함에 넣었어요'), findsOneWidget);
      // 화면 폭으로 늘어나지 않는 작은 알약.
      expect(
        tester.getSize(find.byKey(const Key('esel-toast'))).width,
        lessThan(300),
      );
      await tester.pump(const Duration(milliseconds: 360 + 1600));
      await tester.pumpAndSettle();
      expect(find.text('저장함에 넣었어요'), findsNothing);
    });

    testWidgets('B7 체크: 고르면 체크 선이 그려지고 해제는 바로 빈 원', (tester) async {
      Widget mark(bool on) => host(EselCheckMark(checked: on));
      await tester.pumpWidget(mark(false));
      expect(
        find.descendant(
          of: find.byType(EselCheckMark),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
      await tester.pumpWidget(mark(true));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(EselCheckMark),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );
      await tester.pumpWidget(mark(false));
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(EselCheckMark),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
    });

    testWidgets('B9 캡슐 +: 누르는 동안 0.92', (tester) async {
      await tester.pumpWidget(
        host(
          const EselPressDepth(
            child: SizedBox(key: Key('plus'), width: 48, height: 48),
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('plus'))),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        0.92,
      );
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    });
  });
}
