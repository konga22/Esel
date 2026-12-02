import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../design/tokens.g.dart';
import '../design/typography.dart';
import '../time/service_date.dart';
import 'esel_motion.dart';
import 'esel_paint_asset.dart';
import 'esel_pressable.dart';

/// 모션 무드보드 06 "오늘의 색 짜내기" + B7 "색 고르기 카드 · 체크"를 한 카드로 합친 것(11-29).
///
/// - 처음 나타날 때(그날 처음 한 번): 물감이 왼쪽부터 짜여 나오고(520ms, [index] × 60ms 간격)
///   색 이름이 옆에서 뒤따라 나타난다(06).
/// - 고를 때: 체크 원이 채워지며 체크 선이 그려지고, 물감이 4px · -3° 기울면서(B7)
///   **고른 물감만 한 번 더 짜여 나온다**(06을 짧게 다시, 360ms). 두 동작이 한 손짓으로 읽히게 한다.
/// - 해제는 즉시 빈 원. "동작 줄이기"에서는 페이드만.
///
/// 색은 물감에만 쓰고 이름은 물감 바로 옆에 둔다(P17). 누르는 영역은 48 이상.
class EselColorPickCard extends StatelessWidget {
  final EselPaint paint;
  final bool selected;
  final VoidCallback? onTap;
  final int index;
  final ServiceDate? date;

  /// 첫 캔버스(J3)의 큰 카드(높이 92, 물감 120). 아니면 시트용 작은 카드(높이 64, 물감 86).
  final bool large;

  /// 시안(12-02): 색 추천 안내(예: "자주 본 색"). 색 이름 아래 작은 글자로 붙는다.
  final String? note;

  const EselColorPickCard({
    super.key,
    required this.paint,
    required this.selected,
    required this.onTap,
    this.index = 0,
    this.date,
    this.large = false,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final info = EselPaints.of(paint);
    final paintWidth = large ? 120.0 : 86.0;
    final enabled = onTap != null;
    final label = _names(info);
    final names = note == null
        ? label
        : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label,
              if (large) const SizedBox(height: 2),
              Row(
                key: const Key('color-pick-note'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    size: 12,
                    color: EselColors.sub,
                  ),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      note!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EselTypography.body(
                        fontSize: large ? 12 : 11,
                        color: EselColors.sub,
                      ).copyWith(height: 1.2),
                    ),
                  ),
                ],
              ),
            ],
          );
    return _card(info, paintWidth, enabled, names);
  }

  Widget _names(EselPaintInfo info) {
    return large
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(info.nameKo, style: EselTypography.label(fontSize: 18)),
              Text(
                info.nameEn,
                style: EselTypography.name(
                  fontSize: 16,
                  color: EselColors.muted,
                ),
              ),
            ],
          )
        : Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: info.nameKo,
                  style: EselTypography.label(fontSize: 15),
                ),
                const TextSpan(text: '  '),
                TextSpan(
                  text: info.nameEn,
                  style: EselTypography.name(
                    fontSize: 15,
                    color: EselColors.muted,
                  ),
                ),
              ],
            ),
          );
  }

  Widget _card(
    EselPaintInfo info,
    double paintWidth,
    bool enabled,
    Widget names,
  ) {
    return Semantics(
      selected: selected,
      child: EselPressable(
        semanticsLabel: note == null ? info.nameKo : '${info.nameKo}, $note',
        onTap: onTap,
        enabled: enabled,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: EselMotion.easeOut,
          height: large ? 92 : 64,
          padding: EdgeInsets.fromLTRB(large ? 18 : 6, 0, large ? 18 : 14, 0),
          decoration: BoxDecoration(
            color: selected ? Colors.white : const Color(0x00FFFFFF),
            borderRadius: BorderRadius.circular(
              large ? EselRadius.colorPick : 18,
            ),
            border: Border.all(
              color: selected ? EselColors.ink : EselColors.hairline,
              width: selected ? 1.5 : 1,
            ),
            boxShadow: selected && large
                ? const [
                    BoxShadow(
                      color: Color(0x14292A27),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: ExcludeSemantics(
            child: Opacity(
              opacity: enabled ? 1 : 0.5,
              child: Row(
                children: [
                  EselPaintTilt(
                    tilted: selected,
                    child: _Resqueeze(
                      active: selected,
                      child: EselPaintSqueeze(
                        index: index,
                        date: date,
                        child: EselPaintAsset(paint: paint, width: paintWidth),
                      ),
                    ),
                  ),
                  SizedBox(width: large ? 16 : 10),
                  Expanded(
                    child: EselFollowIn(index: index, date: date, child: names),
                  ),
                  EselCheckMark(checked: selected),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 고르는 순간 물감을 한 번 더 짜낸다: 오른쪽 끝이 35% 자리로 물러났다가 끝까지 나온다.
/// 처음 그릴 때와 해제할 때는 움직이지 않는다. 줄이면 그대로.
class _Resqueeze extends StatefulWidget {
  final bool active;
  final Widget child;

  const _Resqueeze({required this.active, required this.child});

  @override
  State<_Resqueeze> createState() => _ResqueezeState();
}

class _ResqueezeState extends State<_Resqueeze>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
    value: 1,
  );

  @override
  void didUpdateWidget(_Resqueeze old) {
    super.didUpdateWidget(old);
    final calm = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (!old.active && widget.active && !calm) {
      HapticFeedback.selectionClick();
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = CurvedAnimation(parent: _c, curve: EselMotion.easeOut);
    return AnimatedBuilder(
      animation: t,
      child: widget.child,
      builder: (context, child) {
        if (t.value >= 1) return child!;
        return ClipRect(
          clipper: _FromLeft(0.35 + 0.65 * t.value),
          child: child,
        );
      },
    );
  }
}

class _FromLeft extends CustomClipper<Rect> {
  final double progress;
  const _FromLeft(this.progress);

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * progress.clamp(0.0, 1.0), size.height);

  @override
  bool shouldReclip(_FromLeft old) => old.progress != progress;
}
