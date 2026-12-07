import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design/tokens.g.dart';
import '../design/typography.dart';
import 'esel_glass.dart';
import 'esel_icon.dart';
import 'esel_icons.g.dart';
import 'esel_pressable.dart';

/// 탭바 한 칸.
class EselTabItem {
  const EselTabItem(this.label, this.icon, this.activeIcon);
  final String label;
  final EselIconData icon;
  final EselIconData activeIcon;
}

/// 2026-12-03 암실 탭바(docs/design-system/DESIGN.md "tab-bar"): 홈 · 갤러리 피드 · 옷 등록 ·
/// 색상 변경 · 내 정보. 좌우 14, 높이 60 글라스 알약. 가운데 옷 등록은 종이빛 원 42.
/// 지금 칸은 아이콘·글자가 ink가 되고, 아래 오늘의 색 점(5)이 420ms 스프링으로 옮겨 간다.
/// 크기는 12-07 사용자 피드백("글씨가 너무 크다")으로 Dribbble에서 찾은 요즘 떠 있는 탭바
/// (Hybrid Tab Bar · Floating Tab Bar, 폰 화면 393 기준 환산)에 맞췄다: 높이 약 60, 아이콘 약 20,
/// 글자 약 10, 안 고른 칸은 보통 굵기의 옅은 색이고 지금 칸만 진하게.
class EselTabBar extends StatelessWidget {
  const EselTabBar({
    super.key,
    required this.activeIndex,
    required this.accent,
    required this.onTap,
    this.solid = false,
  });

  static const double height = 60;
  static const double side = 14;
  static const Duration dotDuration = Duration(milliseconds: 420);
  static const Curve springTab = Cubic(0.34, 1.3, 0.64, 1);

  static const List<EselTabItem> items = [
    EselTabItem('홈', EselIcons.home, EselIcons.homeFill),
    EselTabItem('갤러리 피드', EselIcons.gallery, EselIcons.galleryFill),
    EselTabItem('옷 등록', EselIcons.register, EselIcons.register),
    EselTabItem('색상 변경', EselIcons.palette, EselIcons.paletteFill),
    EselTabItem('내 정보', EselIcons.me, EselIcons.meFill),
  ];

  /// 탭바 아래 끝이 화면 아래에서 떨어진 거리: 26(홈 인디케이터가 더 높으면 그 위).
  static double bottomOf(BuildContext context) =>
      math.max(26.0, MediaQuery.paddingOf(context).bottom);

  /// 탭바 위 끝이 화면 아래에서 떨어진 거리. 떠 있는 버튼은 이 위에 둔다.
  static double topOf(BuildContext context) => bottomOf(context) + height;

  /// 지금 칸(0~4). 옷 등록(2)처럼 잠깐 들어가는 화면이거나 탭 밖이면 null.
  final int? activeIndex;

  /// 점 색. 내 오늘의 색(어두운 바탕용 표시 값).
  final Color accent;
  final ValueChanged<int> onTap;

  /// 뒤에 사진이 없는 화면이면 단색.
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final calm = MediaQuery.disableAnimationsOf(context);
    // 탭바는 Scaffold 밖(남의 스케치북 화면의 Stack)에도 놓인다. 기본 글자 스타일이 없으면
    // Flutter가 글자에 노란 이중 밑줄을 그리므로, 투명 Material로 기본 스타일을 준다.
    return Material(
      type: MaterialType.transparency,
      child: _bar(calm),
    );
  }

  Widget _bar(bool calm) {
    return EselGlass(
      key: const Key('tab-bar'),
      height: height,
      borderRadius: height / 2,
      solid: solid,
      child: LayoutBuilder(
        builder: (context, box) {
          final cell = box.maxWidth / items.length;
          final index = activeIndex;
          return Stack(
            children: [
              Row(
                children: [
                  for (final (i, item) in items.indexed)
                    Expanded(child: i == 2 ? _register(item) : _item(i, item)),
                ],
              ),
              AnimatedPositioned(
                key: const Key('tab-dot'),
                duration: calm ? Duration.zero : dotDuration,
                curve: springTab,
                left: cell * (index ?? 0) + cell / 2 - 2.5,
                bottom: 5,
                child: AnimatedOpacity(
                  duration: calm ? Duration.zero : const Duration(milliseconds: 160),
                  opacity: index == null || index == 2 ? 0 : 1,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _item(int i, EselTabItem item) {
    final active = activeIndex == i;
    final color = active ? EselColors.ink : EselColors.muted;
    return Semantics(
      selected: active,
      child: EselPressable(
        key: ValueKey('tab-$i'),
        semanticsLabel: item.label,
        onTap: () => onTap(i),
        child: SizedBox(
          height: height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              EselIcon(active ? item.activeIcon : item.icon, size: 20, color: color),
              const SizedBox(height: 3),
              // 칸 이름은 버튼 라벨로 한 번만 읽는다.
              ExcludeSemantics(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: EselTypography.label(
                    fontSize: 10,
                    color: color,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              // 점 자리(아래 5 + 5).
              const SizedBox(height: 7),
            ],
          ),
        ),
      ),
    );
  }

  Widget _register(EselTabItem item) => EselPressable(
    key: const ValueKey('tab-2'),
    semanticsLabel: item.label,
    onTap: () => onTap(2),
    child: SizedBox(
      height: height,
      child: Center(
        child: Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: EselColors.ink,
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: EselIcon(EselIcons.register, size: 20, color: EselColors.paper),
          ),
        ),
      ),
    ),
  );
}
