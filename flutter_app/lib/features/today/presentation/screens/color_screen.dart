import 'package:flutter/material.dart';

import '../../../../core/design/theme.dart';
import '../../../../core/design/tokens.g.dart';
import '../../../../core/design/typography.dart';
import '../../../../core/ui/esel_paint_asset.dart';
import '../../../../core/ui/esel_pressable.dart';
import '../../../../core/ui/esel_tab_bar.dart';

/// 색상 변경 탭(2026-12-03 암실 시안 "Color"). 오늘의 후보 3색을 물감 접시로 보여 주고,
/// 고르면 그 색이 오늘 앱의 포인트 색(탭바 점·영상 진행선)이 된다. 다른 색 방 둘러보기는
/// 갤러리 피드의 물감 부채가 맡는다(같은 일을 두 곳에 두지 않음).
/// 오늘 캔버스를 올린 뒤에는 색을 바꾸지 않는다(호 색이 정해졌기 때문).
class ColorScreen extends StatelessWidget {
  const ColorScreen({
    super.key,
    required this.candidates,
    required this.selected,
    required this.locked,
    required this.onChoose,
  });

  final List<EselPaint> candidates;
  final EselPaint selected;
  final bool locked;
  final ValueChanged<EselPaint> onChoose;

  static const Color dish = Color(0xD1F2F1EB);
  static const Duration swatch = Duration(milliseconds: 400);
  static const Curve easeInOut = Cubic(0.77, 0, 0.175, 1);

  @override
  Widget build(BuildContext context) {
    final mark = EselTheme.markOf(selected);
    final calm = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: EselColors.paper,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, EselTabBar.topOf(context) + 24),
          children: [
            Text('색상 변경', style: EselTypography.heading(fontSize: 30)),
            const SizedBox(height: 6),
            Text(
              locked ? '오늘 캔버스를 올려서 내일 다시 고를 수 있어요.' : '고른 색이 오늘 앱의 포인트 색이 돼요.',
              style: EselTypography.body(color: EselColors.sub),
            ),
            const SizedBox(height: 28),
            Text('오늘의 후보 3색', style: EselTypography.label(fontSize: 15)),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final (i, paint) in candidates.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: _CandidateCard(
                      paint: paint,
                      on: paint == selected,
                      enabled: !locked,
                      delay: Duration(milliseconds: 60 * i),
                      calm: calm,
                      onTap: () => onChoose(paint),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: EselColors.photo,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: calm ? Duration.zero : swatch,
                    curve: easeInOut,
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(color: mark, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '탭바 점과 영상 진행선 색',
                      style: EselTypography.body(fontSize: 14, color: EselColors.sub),
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: calm ? Duration.zero : swatch,
                    curve: easeInOut,
                    width: 56,
                    height: 3,
                    decoration: BoxDecoration(
                      color: mark,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 후보 한 색: 면 카드 안 종이빛 물감 접시(76). 처음 보일 때 물감이 왼쪽부터 짜여 나온다(520ms).
class _CandidateCard extends StatelessWidget {
  const _CandidateCard({
    required this.paint,
    required this.on,
    required this.enabled,
    required this.delay,
    required this.calm,
    required this.onTap,
  });

  final EselPaint paint;
  final bool on;
  final bool enabled;
  final Duration delay;
  final bool calm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = EselPaints.of(paint).nameKo;
    return Semantics(
      selected: on,
      child: EselPressable(
        key: ValueKey('color-candidate-${paint.name}'),
        semanticsLabel: name,
        enabled: enabled,
        onTap: onTap,
        child: AnimatedContainer(
          duration: calm ? Duration.zero : const Duration(milliseconds: 200),
          height: 132,
          decoration: BoxDecoration(
            color: on ? EselTheme.surfaceRaised : EselColors.photo,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: on ? EselColors.ink : const Color(0x1AF2F1EB),
              width: on ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: ColorScreen.dish,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0x8CFFFFFF)),
                      ),
                      child: _Squeeze(
                        delay: delay,
                        calm: calm,
                        child: EselPaintAsset(paint: paint, width: 60),
                      ),
                    ),
                    if (on)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: EselColors.ink,
                            shape: BoxShape.circle,
                            border: Border.all(color: EselColors.photo, width: 3),
                          ),
                          child: const Icon(Icons.check, size: 14, color: EselColors.paper),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(name, style: EselTypography.label(fontSize: 15)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 물감을 짜듯 왼쪽에서 오른쪽으로 드러낸다. 움직임 줄이기면 바로 보인다.
class _Squeeze extends StatefulWidget {
  const _Squeeze({required this.child, required this.delay, required this.calm});
  final Widget child;
  final Duration delay;
  final bool calm;

  @override
  State<_Squeeze> createState() => _SqueezeState();
}

class _SqueezeState extends State<_Squeeze> with SingleTickerProviderStateMixin {
  static const int _ms = 520;
  late final int _total = _ms + widget.delay.inMilliseconds;
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _total),
    value: widget.calm ? 1 : 0,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Interval(widget.delay.inMilliseconds / _total, 1, curve: const Cubic(0.23, 1, 0.32, 1)),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.calm) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (context, child) => ClipRect(clipper: _LeftReveal(_t.value), child: child),
    child: widget.child,
  );
}

class _LeftReveal extends CustomClipper<Rect> {
  const _LeftReveal(this.t);
  final double t;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * t, size.height);

  @override
  bool shouldReclip(_LeftReveal old) => old.t != t;
}
