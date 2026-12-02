import 'package:flutter/material.dart';

import '../design/tokens.g.dart';

/// 시안(12-02, 모션 무드보드 "표지 → 자세히 보기"): 표지에서 자세히 보기를 열면 표지 사진이
/// 자세히 보기의 첫 사진 자리로 줄며 옮겨 가고(360ms drawer), 글은 140ms 뒤 8px 아래에서
/// 올라오며 나타난다. 돌아올 때는 260ms.
///
/// 자세히 보기는 표지 말고도 여러 곳(남의 스케치북·저장함·알림)에서 열린다. 표지에서 연 경우만
/// 사진이 날아가도록, 표지가 누른 순간 [arm]으로 표시하고 시트를 열 때 [take]로 확인한다.
class EselCoverHero {
  EselCoverHero._();

  static const Duration open = EselMotion.sheet; // 360ms
  static const Duration close = Duration(milliseconds: 260);

  /// 글이 따라 나타나기 시작하는 때(140ms / 360ms).
  static const double textStart = 140 / 360;

  static Object tagFor(String issueId) => _CoverHeroTag(issueId);

  static String? _armed;
  static DateTime? _armedAt;

  /// 표지에서 자세히 보기를 누른 순간 부른다.
  static void arm(String issueId) {
    _armed = issueId;
    _armedAt = DateTime.now();
  }

  /// 방금(1초 안) 표지에서 이 캔버스를 눌렀는지. 한 번 확인하면 지운다.
  static bool take(String issueId) {
    final armedAt = _armedAt;
    final ok =
        _armed == issueId &&
        armedAt != null &&
        DateTime.now().difference(armedAt) < const Duration(seconds: 1);
    _armed = null;
    _armedAt = null;
    return ok;
  }

  /// 날아가는 동안에는 표지 쪽 사진을 그린다. 표지 사진은 어떤 크기에서도 꽉 채워 그려지므로
  /// 화면 전체 크기에서 3:4 사진 칸 크기로 자연스럽게 줄어든다.
  static Widget shuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final cover = direction == HeroFlightDirection.push
        ? fromHeroContext.widget as Hero
        : toHeroContext.widget as Hero;
    return ClipRect(child: cover.child);
  }
}

class _CoverHeroTag {
  final String issueId;
  const _CoverHeroTag(this.issueId);

  @override
  bool operator ==(Object other) =>
      other is _CoverHeroTag && other.issueId == issueId;

  @override
  int get hashCode => Object.hash(_CoverHeroTag, issueId);

  @override
  String toString() => 'cover-hero-$issueId';
}

/// 자세히 보기 시트의 글(사진 말고 나머지)이 [EselCoverHero.textStart] 뒤 8px 아래에서
/// 올라오며 나타난다. 날아가는 사진은 화면 위 층에서 그려지므로 이 흐려짐의 영향을 받지 않는다.
class EselCoverHeroRise extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;

  const EselCoverHeroRise({
    super.key,
    required this.animation,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: const Interval(EselCoverHero.textStart, 1, curve: Curves.easeOut),
      reverseCurve: const Interval(0.4, 1, curve: Curves.easeIn),
    );
    return FadeTransition(
      opacity: curved,
      child: AnimatedBuilder(
        animation: curved,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, 8 * (1 - curved.value)),
          child: child,
        ),
        child: child,
      ),
    );
  }
}
