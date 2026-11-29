import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../design/tokens.g.dart';
import '../time/service_date.dart';

/// 04 모션 보드의 "제안" 모션을 앱에 옮긴 것(2026-11-29, 교수님 UI/UX 피드백).
/// 값은 `harness.json.motion`과 보드 카드 그대로다. 자주 쓰는 동작은 짧고 조용하게,
/// 하루 한 번인 순간에만 힘을 준다. 모든 위젯은 "동작 줄이기"에서 보드의 "줄이면" 값을 따른다.

bool _calm(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;

/// 11 하트: 채울 때만 scale 0.85 → 1, 200ms ease-out. 해제는 즉시.
/// 물감 튀김·더블탭 큰 하트는 하지 않는다(보드 "하지 않음"). 스크랩 채움에도 같은 규칙.
class EselFillPop extends StatefulWidget {
  final bool filled;
  final Widget child;

  const EselFillPop({super.key, required this.filled, required this.child});

  @override
  State<EselFillPop> createState() => _EselFillPopState();
}

class _EselFillPopState extends State<EselFillPop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: EselMotion.heart,
    value: 1,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 0.85,
    end: 1,
  ).animate(CurvedAnimation(parent: _c, curve: EselMotion.easeOut));

  @override
  void didUpdateWidget(EselFillPop old) {
    super.didUpdateWidget(old);
    if (!old.filled && widget.filled) {
      if (_calm(context)) {
        _c.value = 1;
      } else {
        HapticFeedback.lightImpact();
        _c.forward(from: 0);
      }
    } else if (old.filled && !widget.filled) {
      _c.value = 1;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}

/// 모션 무드보드 B9: 누르는 동안 이 부분만 [scale]배로 눌린다(160ms ease-out).
/// 탭은 가로채지 않는다(바깥 버튼이 받음). 줄이면 움직이지 않는다.
class EselPressDepth extends StatefulWidget {
  final double scale;
  final Widget child;

  const EselPressDepth({super.key, this.scale = 0.92, required this.child});

  @override
  State<EselPressDepth> createState() => _EselPressDepthState();
}

class _EselPressDepthState extends State<EselPressDepth> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: AnimatedScale(
      scale: _down && !_calm(context) ? widget.scale : 1,
      duration: EselMotion.press,
      curve: EselMotion.easeOut,
      child: widget.child,
    ),
  );
}

/// 모션 무드보드 B3 저장 채움: 위에서 아래로 채운다(220ms ease-out). 해제는 즉시 비움.
/// 채우면 글라스 알림 "저장함에 넣었어요"가 아래에서 올라와(360ms drawer) 1.6초 뒤 내려간다.
class EselBookmarkFill extends StatefulWidget {
  final bool filled;
  final Color color;
  final double size;
  final bool showToast;

  const EselBookmarkFill({
    super.key,
    required this.filled,
    required this.color,
    this.size = 23,
    this.showToast = true,
  });

  @override
  State<EselBookmarkFill> createState() => _EselBookmarkFillState();
}

class _EselBookmarkFillState extends State<EselBookmarkFill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: widget.filled ? 1 : 0,
  );

  @override
  void didUpdateWidget(EselBookmarkFill old) {
    super.didUpdateWidget(old);
    if (!old.filled && widget.filled) {
      if (_calm(context)) {
        _c.value = 1;
      } else {
        HapticFeedback.lightImpact();
        _c.forward(from: 0);
      }
      // 빌드 중에는 오버레이를 바꿀 수 없어 다음 프레임에 띄운다.
      if (widget.showToast) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) showEselToast(context, '저장함에 넣었어요');
        });
      }
    } else if (old.filled && !widget.filled) {
      _c.value = 0;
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
    final outline = Icon(
      Icons.bookmark_border,
      size: widget.size,
      color: widget.color,
    );
    return AnimatedBuilder(
      animation: t,
      builder: (context, _) => Stack(
        alignment: Alignment.center,
        children: [
          outline,
          ClipRect(
            clipper: _RevealFromTop(t.value),
            child: Icon(Icons.bookmark, size: widget.size, color: widget.color),
          ),
        ],
      ),
    );
  }
}

class _RevealFromTop extends CustomClipper<Rect> {
  final double progress;
  const _RevealFromTop(this.progress);

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width, size.height * progress.clamp(0.0, 1.0));

  @override
  bool shouldReclip(_RevealFromTop old) => old.progress != progress;
}

/// 글라스 알림: 화면 아래에서 올라와(360ms drawer) [visibleFor] 뒤 내려간다. 같은 알림이
/// 겹치면 앞의 것을 바로 거둔다. 스크린 리더에는 바로 읽힌다.
OverlayEntry? _toastEntry;

void showEselToast(
  BuildContext context,
  String message, {
  Duration visibleFor = const Duration(milliseconds: 1600),
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  _toastEntry?.remove();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => _EselToast(
      message: message,
      visibleFor: visibleFor,
      onDone: () {
        if (_toastEntry == entry) _toastEntry = null;
        if (entry.mounted) entry.remove();
      },
    ),
  );
  _toastEntry = entry;
  overlay.insert(entry);
  SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    Directionality.maybeOf(context) ?? TextDirection.ltr,
  );
}

class _EselToast extends StatefulWidget {
  final String message;
  final Duration visibleFor;
  final VoidCallback onDone;

  const _EselToast({
    required this.message,
    required this.visibleFor,
    required this.onDone,
  });

  @override
  State<_EselToast> createState() => _EselToastState();
}

class _EselToastState extends State<_EselToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: EselMotion.sheet,
  );

  @override
  void initState() {
    super.initState();
    _c.forward();
    Future<void>.delayed(EselMotion.sheet + widget.visibleFor, () async {
      if (!mounted) return;
      await _c.reverse();
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final calm = media.disableAnimations;
    final t = CurvedAnimation(parent: _c, curve: EselMotion.drawer);
    // 캡슐(아래 34, 높이 60) 바로 위에 뜬다.
    final bottom =
        (media.padding.bottom > 34 ? media.padding.bottom : 34.0) + 72;
    return Positioned(
      left: 0,
      right: 0,
      bottom: bottom,
      child: IgnorePointer(
        child: Center(
          child: AnimatedBuilder(
            animation: t,
            builder: (context, child) => Opacity(
              opacity: t.value,
              child: Transform.translate(
                offset: Offset(0, calm ? 0 : 60 * (1 - t.value)),
                child: child,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  key: const Key('esel-toast'),
                  // 글자 폭만큼의 알약(모션 무드보드 B3). alignment를 주면 화면 폭으로 늘어난다.
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: const Color(0x94F9F9FB),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0x99FFFFFF)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x24000000),
                        blurRadius: 28,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      widget.message,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: EselColors.ink,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 06 오늘의 색 짜내기: 그날 처음 볼 때 한 번, 물감이 왼쪽부터 짜여 나온다.
/// clip inset(0 100% 0 0) → 0, 520ms ease-out, [index] × 60ms 간격. 줄이면 200ms 페이드.
/// 같은 날 두 번째부터는 바로 보인다([date]별로 앱 실행 중 한 번).
class EselPaintSqueeze extends StatefulWidget {
  final Widget child;
  final int index;
  final ServiceDate? date;

  const EselPaintSqueeze({
    super.key,
    required this.child,
    this.index = 0,
    this.date,
  });

  static final Set<String> _seen = {};

  /// 테스트용: 오늘 이미 본 기록을 지운다.
  @visibleForTesting
  static void resetSeen() => _seen.clear();

  @override
  State<EselPaintSqueeze> createState() => _EselPaintSqueezeState();
}

class _EselPaintSqueezeState extends State<EselPaintSqueeze>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  bool _started = false;
  bool _fadeOnly = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final key = '${widget.date?.key ?? 'any'}#${widget.index}';
    if (EselPaintSqueeze._seen.contains(key)) {
      _c.value = 1;
      return;
    }
    EselPaintSqueeze._seen.add(key);
    _fadeOnly = _calm(context);
    final delay = Duration(milliseconds: _fadeOnly ? 0 : widget.index * 60);
    _c.duration = _fadeOnly
        ? const Duration(milliseconds: 200)
        : EselMotion.dailySqueeze;
    if (delay == Duration.zero) {
      _c.forward();
    } else {
      Future<void>.delayed(delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_fadeOnly) {
      return FadeTransition(opacity: _c, child: widget.child);
    }
    final t = CurvedAnimation(parent: _c, curve: EselMotion.easeOut);
    return AnimatedBuilder(
      animation: t,
      child: widget.child,
      builder: (context, child) =>
          ClipRect(clipper: _RevealFromLeft(t.value), child: child),
    );
  }
}

class _RevealFromLeft extends CustomClipper<Rect> {
  final double progress;
  const _RevealFromLeft(this.progress);

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * progress.clamp(0.0, 1.0), size.height);

  @override
  bool shouldReclip(_RevealFromLeft old) => old.progress != progress;
}

/// 07 올리기 · 첫 캔버스(하루 한 번): 0.96배 도장 두 번(160ms × 2) → 호수가 위로 넘어감(240ms).
/// 합 600ms 이내. [EselStamp]는 도장을, [EselIssueRoll]은 호수 넘김을 맡고 같은 시계를 쓴다.
/// 줄이면 도장 없이 숫자만 바뀐다.
class EselPublishMoment extends StatefulWidget {
  final Widget Function(BuildContext context, Animation<double> clock) builder;

  const EselPublishMoment({super.key, required this.builder});

  /// 도장 두 번이 끝나는 지점(320 / 560ms)과 호수 넘김이 끝나는 지점(560 / 560ms).
  static const Duration total = Duration(milliseconds: 560);
  static const double stampEnd = 320 / 560;

  @override
  State<EselPublishMoment> createState() => _EselPublishMomentState();
}

class _EselPublishMomentState extends State<EselPublishMoment>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: EselPublishMoment.total,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (_calm(context)) {
      _c.value = 1;
      return;
    }
    // 화면이 자리 잡은 뒤 찍는다.
    Future<void>.delayed(const Duration(milliseconds: 180), () {
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _c);
}

/// [EselPublishMoment]의 도장: 0~320ms 동안 1 → 0.96 → 1 → 0.96 → 1.
class EselStamp extends StatelessWidget {
  final Animation<double> clock;
  final Widget child;

  const EselStamp({super.key, required this.clock, required this.child});

  static double scaleAt(double t) {
    final s = t / EselPublishMoment.stampEnd;
    if (s >= 1 || s <= 0) return 1;
    // 160ms마다 한 번: 앞 절반은 눌림, 뒤 절반은 돌아옴.
    final phase = (s * 2) % 1;
    final dip = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
    return 1 - 0.04 * Curves.easeOut.transform(dip);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: clock,
    child: child,
    builder: (context, child) =>
        Transform.scale(scale: scaleAt(clock.value), child: child),
  );
}

/// [EselPublishMoment]의 호수 넘김: 320~560ms 동안 [from]이 위로 빠지고 [to]가 올라온다.
class EselIssueRoll extends StatelessWidget {
  final Animation<double> clock;
  final String from;
  final String to;
  final TextStyle? style;

  /// 굴러가지 않고 뒤에 붙는 글(예: " · 첫 캔버스 · 날짜"). 다 넘어가면 한 줄 글로 합친다.
  final String suffix;

  const EselIssueRoll({
    super.key,
    required this.clock,
    required this.from,
    required this.to,
    this.style,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: clock,
    builder: (context, _) {
      final raw =
          ((clock.value - EselPublishMoment.stampEnd) /
                  (1 - EselPublishMoment.stampEnd))
              .clamp(0.0, 1.0);
      final t = EselMotion.easeOut.transform(raw);
      if (t >= 1) return Text('$to$suffix', style: style);
      return Semantics(
        label: '$to$suffix',
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRect(
              child: Stack(
                children: [
                  Opacity(opacity: 0, child: Text(to, style: style)),
                  FractionalTranslation(
                    translation: Offset(0, -t),
                    child: Text(from, style: style),
                  ),
                  FractionalTranslation(
                    translation: Offset(0, 1 - t),
                    child: Text(to, style: style),
                  ),
                ],
              ),
            ),
            if (suffix.isNotEmpty) Text(suffix, style: style),
          ],
        ),
      );
    },
  );
}

/// 09 같은 색 열림: 오늘의 캔버스를 올린 직후 하루 한 번. 올리기가 성공하면 [markPublished]로
/// 알리고, 팔레트가 그날 처음 열린 후보 색 방을 그릴 때 [takeUnlock]으로 한 번 가져간다.
abstract final class EselMoments {
  static String? _pendingUnlock;
  static final Set<String> _played = {};

  static void markPublished(ServiceDate day) {
    if (!_played.contains(day.key)) _pendingUnlock = day.key;
  }

  static bool takeUnlock(ServiceDate day) {
    if (_pendingUnlock != day.key || _played.contains(day.key)) return false;
    _played.add(day.key);
    _pendingUnlock = null;
    return true;
  }

  @visibleForTesting
  static void reset() {
    _pendingUnlock = null;
    _played.clear();
  }
}

/// 같은 색 열림의 색 칠하기: 자물쇠가 빠지며(아래로 + 사라짐) 물감이 왼쪽부터 칠해진다. 400ms.
/// 줄이면 칠하기 없이 페이드.
class EselUnlockPaint extends StatefulWidget {
  final bool play;
  final Widget paint;
  final Widget lock;

  const EselUnlockPaint({
    super.key,
    required this.play,
    required this.paint,
    required this.lock,
  });

  @override
  State<EselUnlockPaint> createState() => _EselUnlockPaintState();
}

class _EselUnlockPaintState extends State<EselUnlockPaint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: EselMotion.sameColorChip,
    value: 1,
  );
  bool _calmMode = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calmMode = _calm(context);
  }

  @override
  void initState() {
    super.initState();
    if (widget.play) {
      _c.value = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _c.forward();
      });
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
      builder: (context, _) {
        final v = t.value;
        if (v >= 1) return widget.paint;
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            if (_calmMode)
              Opacity(opacity: v, child: widget.paint)
            else
              ClipRect(clipper: _RevealFromLeft(v), child: widget.paint),
            IgnorePointer(
              child: Opacity(
                opacity: (1 - v * 1.6).clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, _calmMode ? 0 : 14 * v),
                  child: widget.lock,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 같은 색 열림의 칸: 흐린 칸이 사진으로 바뀌며 12px 위로. 300ms, [index] × 40ms 간격.
class EselTileRise extends StatefulWidget {
  final bool play;
  final int index;
  final Widget child;

  const EselTileRise({
    super.key,
    required this.play,
    required this.index,
    required this.child,
  });

  @override
  State<EselTileRise> createState() => _EselTileRiseState();
}

class _EselTileRiseState extends State<EselTileRise>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: EselMotion.sameColorTile,
    value: widget.play ? 0 : 1,
  );
  bool _calmMode = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _calmMode = _calm(context);
  }

  @override
  void initState() {
    super.initState();
    if (widget.play) {
      Future<void>.delayed(Duration(milliseconds: widget.index * 40), () {
        if (mounted) _c.forward();
      });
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
      builder: (context, child) => Opacity(
        opacity: t.value,
        child: Transform.translate(
          offset: Offset(0, _calmMode ? 0 : 12 * (1 - t.value)),
          child: child,
        ),
      ),
    );
  }
}

/// 모션 무드보드 B7: 고른 물감이 오른쪽으로 4px, -3° 기울어진다(240ms ease-out). 줄이면 그대로.
class EselPaintTilt extends StatelessWidget {
  final bool tilted;
  final Widget child;

  const EselPaintTilt({super.key, required this.tilted, required this.child});

  @override
  Widget build(BuildContext context) {
    final calm = _calm(context);
    final on = tilted && !calm;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: on ? 1 : 0),
      duration: const Duration(milliseconds: 240),
      curve: EselMotion.easeOut,
      child: child,
      builder: (context, t, child) => Transform.translate(
        offset: Offset(4 * t, 0),
        child: Transform.rotate(angle: -0.0523599 * t, child: child),
      ),
    );
  }
}

/// 모션 06의 뒤따름: 물감이 짜인 뒤 [index] × 60 + 240ms에 옆 글자가 나타난다
/// (opacity 0 → 1, 왼쪽 6px에서 제자리, 260ms). 그날 처음 한 번만. 줄이면 바로 보인다.
class EselFollowIn extends StatefulWidget {
  final Widget child;
  final int index;
  final ServiceDate? date;

  const EselFollowIn({
    super.key,
    required this.child,
    this.index = 0,
    this.date,
  });

  static final Set<String> _seen = {};

  @visibleForTesting
  static void resetSeen() => _seen.clear();

  @override
  State<EselFollowIn> createState() => _EselFollowInState();
}

class _EselFollowInState extends State<EselFollowIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final key = '${widget.date?.key ?? 'any'}#${widget.index}';
    if (_calm(context) || EselFollowIn._seen.contains(key)) {
      _c.value = 1;
      return;
    }
    EselFollowIn._seen.add(key);
    Future<void>.delayed(Duration(milliseconds: widget.index * 60 + 240), () {
      if (mounted) _c.forward();
    });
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
      builder: (context, child) => Opacity(
        opacity: t.value,
        child: Transform.translate(
          offset: Offset(-6 * (1 - t.value), 0),
          child: child,
        ),
      ),
    );
  }
}

/// 모션 무드보드 B7 체크: 원이 Ink로 채워지고(200ms) 60ms 뒤 체크 선이 그려진다(240ms).
/// 해제는 바로 빈 원. 줄이면 선을 그리지 않고 한 번에 보인다.
class EselCheckMark extends StatelessWidget {
  final bool checked;
  final double size;

  const EselCheckMark({super.key, required this.checked, this.size = 26});

  @override
  Widget build(BuildContext context) {
    final calm = _calm(context);
    return AnimatedContainer(
      duration: calm || !checked
          ? Duration.zero
          : const Duration(milliseconds: 200),
      curve: EselMotion.easeOut,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: checked ? EselColors.ink : const Color(0x00292A27),
        border: checked
            ? null
            : Border.all(color: EselColors.hairline, width: 1.5),
      ),
      child: checked
          ? TweenAnimationBuilder<double>(
              key: const ValueKey('check-on'),
              tween: Tween(begin: calm ? 1 : 0, end: 1),
              duration: calm
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              curve: const Interval(0.2, 1, curve: EselMotion.easeOut),
              builder: (context, t, _) =>
                  CustomPaint(painter: _CheckPainter(t)),
            )
          : null,
    );
  }
}

class _CheckPainter extends CustomPainter {
  final double progress;
  const _CheckPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final path = Path()
      ..moveTo(6.5 * s, 12.5 * s)
      ..lineTo(10.5 * s, 16.5 * s)
      ..lineTo(17.5 * s, 8.5 * s);
    final paint = Paint()
      ..color = EselColors.paper
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.progress != progress;
}

/// 모션 무드보드 N2 첫 캔버스 · 물감 한 획: 축하 문구 아래로 오늘의 색 물감이 왼쪽부터
/// 그어진다(clip 520ms ease-out, 120ms 뒤). 평생 한 번인 화면이라 열릴 때마다 한 번.
/// 줄이면 200ms 페이드.
class EselPaintStroke extends StatefulWidget {
  final Widget paint;

  const EselPaintStroke({super.key, required this.paint});

  @override
  State<EselPaintStroke> createState() => _EselPaintStrokeState();
}

class _EselPaintStrokeState extends State<EselPaintStroke>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  bool _started = false;
  bool _fade = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _fade = _calm(context);
    _c.duration = _fade
        ? const Duration(milliseconds: 200)
        : EselMotion.dailySqueeze;
    Future<void>.delayed(Duration(milliseconds: _fade ? 0 : 120), () {
      if (mounted) _c.forward();
    });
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
      child: widget.paint,
      builder: (context, child) => _fade
          ? Opacity(opacity: t.value, child: child)
          : ClipRect(clipper: _RevealFromLeft(t.value), child: child),
    );
  }
}
