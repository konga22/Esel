import 'dart:math' as math;
import 'dart:ui' show Color;

import '../../../../core/design/tokens.g.dart';

/// 오늘의 후보 색 중 하나를 추천한 결과.
class ColorRecommendation {
  /// 추천하는 후보 색.
  final EselPaint color;

  /// 이 추천에 가장 크게 기여한, 내가 많이 본 색.
  final EselPaint basedOn;

  const ColorRecommendation({required this.color, required this.basedOn});

  /// 많이 본 색이 바로 이 후보인가(아니면 "가까운 색"으로 추천).
  bool get direct => color == basedOn;

  /// 카드에 붙이는 짧은 안내.
  String get note => direct ? '자주 본 색' : '자주 본 색과 가까워요';
}

/// 시안(12-02): 많이 본 피드의 색으로 **오늘 후보 3색 중** 하나를 추천하는 알고리즘.
///
/// 1. 입력: [ColorTaste.weights] — 색별로 머문 시간·열어 본 횟수를 초로 바꿔, 오래된 날일수록
///    가볍게 한 값.
/// 2. 이웃 색 나누기: 많이 본 색 하나가 비슷한 색에도 점수를 나눠 준다. 두 물감의 거리는
///    CIELAB 색 공간의 ΔE(사람 눈에 비슷하게 보이는 정도)로 재고, 비슷함 =
///    exp(-(ΔE/[sigma])²). 같은 색은 1, 카멜과 크림처럼 가까운 색은 0.5 안팎, 코발트와 버터처럼
///    먼 색은 거의 0이다. 그래서 오늘 후보에 내가 많이 본 색이 없어도 가장 가까운 후보가 뽑힌다.
/// 3. 후보 점수 = Σ(내 색 무게 × 비슷함). 가장 높은 후보를 고르되,
///    - 모은 시간이 [minEvidenceSeconds]초보다 적으면(아직 잘 모름) 추천하지 않는다.
///    - 1등이 2등보다 [margin]배 이상 높지 않으면(비슷비슷하면) 추천하지 않는다.
///
/// 후보 3색 자체는 바꾸지 않는다(날짜로만 정해진다). 추천은 그중 하나를 먼저 골라 두고
/// 안내를 붙일 뿐, 고르는 것은 사용자다.
abstract final class ColorRecommender {
  static const double minEvidenceSeconds = 4;
  static const double sigma = 38;
  static const double margin = 1.08;

  static ColorRecommendation? recommend(
    List<EselPaint> candidates,
    Map<EselPaint, double> weights,
  ) {
    if (candidates.isEmpty) return null;
    final total = weights.values.fold<double>(0, (a, b) => a + b);
    if (total < minEvidenceSeconds) return null;

    double score(EselPaint candidate) => weights.entries.fold(
      0,
      (sum, e) => sum + e.value * similarity(e.key, candidate),
    );

    final ranked = [for (final c in candidates) (color: c, score: score(c))]
      ..sort((a, b) => b.score.compareTo(a.score));
    final best = ranked.first;
    if (best.score <= 0) return null;
    if (ranked.length > 1) {
      final second = ranked[1].score;
      if (second > 0 && best.score < second * margin) return null;
    }

    var basedOn = best.color;
    var top = -1.0;
    for (final MapEntry(key: color, value: weight) in weights.entries) {
      final share = weight * similarity(color, best.color);
      if (share > top) {
        top = share;
        basedOn = color;
      }
    }
    return ColorRecommendation(color: best.color, basedOn: basedOn);
  }

  /// 두 물감이 비슷한 정도(0~1).
  static double similarity(EselPaint a, EselPaint b) {
    if (a == b) return 1;
    final d = deltaE(a, b) / sigma;
    return math.exp(-d * d);
  }

  /// CIE76 ΔE: 두 물감 색의 CIELAB 거리.
  static double deltaE(EselPaint a, EselPaint b) {
    final la = _lab(EselPaints.of(a).color);
    final lb = _lab(EselPaints.of(b).color);
    return math.sqrt(
      math.pow(la.$1 - lb.$1, 2) +
          math.pow(la.$2 - lb.$2, 2) +
          math.pow(la.$3 - lb.$3, 2),
    );
  }

  /// sRGB → XYZ(D65) → CIELAB.
  static (double, double, double) _lab(Color color) {
    double lin(double c) => c <= 0.04045
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
    final r = lin(color.r), g = lin(color.g), b = lin(color.b);
    final x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047;
    final y = (0.2126 * r + 0.7152 * g + 0.0722 * b) / 1.0;
    final z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883;
    double f(double t) =>
        t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
    final fx = f(x), fy = f(y), fz = f(z);
    return (116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz));
  }
}
