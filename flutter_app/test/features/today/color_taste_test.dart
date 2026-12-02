import 'package:esel/core/design/tokens.g.dart';
import 'package:esel/features/today/domain/rules/color_recommendation.dart';
import 'package:esel/features/today/domain/taste/color_taste.dart';
import 'package:esel/features/today/presentation/color_view_recorder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 시안(12-02): 많이 본 피드 → 색 기록 → 오늘 후보 중 추천.
void main() {
  group('ColorRecommender', () {
    test('많이 본 색이 후보에 있으면 그 색을 "자주 본 색"으로 추천한다', () {
      final r = ColorRecommender.recommend(
        [EselPaint.cobalt, EselPaint.cream, EselPaint.sage],
        {EselPaint.cobalt: 30, EselPaint.butter: 4},
      );
      expect(r?.color, EselPaint.cobalt);
      expect(r?.direct, isTrue);
      expect(r?.note, '자주 본 색');
    });

    test('많이 본 색이 후보에 없으면 가장 가까운 후보를 "가까워요"로 추천한다', () {
      // 코랄을 많이 봤다 → 후보 중 같은 주황·빨강 계열인 테라코타.
      final r = ColorRecommender.recommend(
        [EselPaint.terracotta, EselPaint.sage, EselPaint.cobalt],
        {EselPaint.coral: 40},
      );
      expect(r?.color, EselPaint.terracotta);
      expect(r?.basedOn, EselPaint.coral);
      expect(r?.note, '자주 본 색과 가까워요');
    });

    test('모은 시간이 적으면 추천하지 않는다', () {
      expect(
        ColorRecommender.recommend(
          [EselPaint.cobalt, EselPaint.cream],
          {EselPaint.cobalt: 3},
        ),
        isNull,
      );
    });

    test('두 후보가 비슷비슷하면 추천하지 않는다', () {
      expect(
        ColorRecommender.recommend(
          [EselPaint.cobalt, EselPaint.butter],
          {EselPaint.cobalt: 20, EselPaint.butter: 20},
        ),
        isNull,
      );
    });

    test('비슷함: 같은 색은 1, 가까운 색이 먼 색보다 크다', () {
      expect(ColorRecommender.similarity(EselPaint.olive, EselPaint.olive), 1);
      expect(
        ColorRecommender.similarity(EselPaint.coral, EselPaint.terracotta),
        greaterThan(
          ColorRecommender.similarity(EselPaint.coral, EselPaint.cobalt),
        ),
      );
    });
  });

  group('ColorTaste', () {
    test('스쳐 간 것은 세지 않고, 한 번 볼 때 20초까지만 센다', () {
      var now = DateTime(2026, 12, 2, 12);
      final taste = ColorTaste(now: () => now);
      taste.startView('a', EselPaint.sage);
      now = now.add(const Duration(milliseconds: 300));
      taste.endView('a');
      expect(taste.weights()[EselPaint.sage], isNull);

      taste.startView('b', EselPaint.sage);
      now = now.add(const Duration(minutes: 5));
      taste.endView('b');
      expect(taste.weights()[EselPaint.sage], ColorTaste.maxViewSeconds);
    });

    test('보고 있는 중인 장도 무게에 들어가고, 열어 보기는 6초로 친다', () {
      var now = DateTime(2026, 12, 2, 12);
      final taste = ColorTaste(now: () => now);
      taste.startView('a', EselPaint.camel);
      now = now.add(const Duration(seconds: 3));
      taste.recordOpen(EselPaint.camel);
      expect(taste.weights()[EselPaint.camel], closeTo(9, 0.01));
    });

    test('오래된 기록은 반감기 3일로 가벼워지고 14일이 지나면 버린다', () {
      var now = DateTime(2026, 12, 2, 12);
      final taste = ColorTaste(now: () => now);
      taste.recordOpen(EselPaint.lilac);
      now = now.add(const Duration(days: 3));
      expect(taste.weights()[EselPaint.lilac], closeTo(3, 0.01));
      now = now.add(const Duration(days: 11));
      taste.recordOpen(EselPaint.cobalt);
      expect(taste.weights().containsKey(EselPaint.lilac), isFalse);
    });

    test('기록은 색과 초만 저장하고, 다시 열면 이어진다', () async {
      final now = DateTime(2026, 12, 2, 12);
      final vault = InMemoryTasteVault();
      final first = ColorTaste(now: () => now);
      await first.attach(vault);
      first.recordOpen(EselPaint.olive);
      await Future<void>.delayed(Duration.zero);
      expect(vault.value, contains('olive'));
      expect(vault.value, isNot(contains('mock_')), reason: '사람 ID 없음');

      final second = ColorTaste(now: () => now);
      await second.attach(vault);
      expect(second.weights()[EselPaint.olive], ColorTaste.openSeconds);
    });

    test('깨진 기록은 버리고 새로 쌓는다', () async {
      final taste = ColorTaste();
      await taste.attach(InMemoryTasteVault()..value = '{not json');
      expect(taste.weights(), isEmpty);
    });
  });

  testWidgets('ColorViewRecorder: 화면에 절반 넘게 보이는 장만 시간을 센다', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var now = DateTime(2026, 12, 2, 12);
    final taste = ColorTaste(now: () => now);
    await tester.pumpWidget(
      MaterialApp(
        home: ListView(
          children: [
            ColorViewRecorder(
              taste: taste,
              color: EselPaint.cobalt,
              child: const SizedBox(height: 700),
            ),
            ColorViewRecorder(
              taste: taste,
              color: EselPaint.butter,
              child: const SizedBox(height: 700),
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    now = now.add(const Duration(seconds: 5));
    var w = taste.weights();
    expect(w[EselPaint.cobalt], closeTo(5, 0.01));
    expect(w[EselPaint.butter], isNull, reason: '100px만 보임');

    // 둘째 장까지 내리면 첫 장은 끝나고 둘째 장이 시작된다.
    await tester.drag(find.byType(ListView), const Offset(0, -650));
    await tester.pumpAndSettle();
    now = now.add(const Duration(seconds: 4));
    w = taste.weights();
    expect(w[EselPaint.cobalt], closeTo(5, 0.01));
    expect(w[EselPaint.butter], closeTo(4, 0.01));
  });
}
