import 'package:flutter/material.dart';

import '../../../../core/design/tokens.g.dart';
import '../../../../core/design/typography.dart';
import '../../../../core/ui/esel_icon.dart';
import '../../../../core/ui/esel_icons.g.dart';
import '../../../../core/ui/esel_pressable.dart';

/// 로그인 첫 화면(2026-12-03 암실 시안 "Main"): 사진 세 줄이 서로 다른 속도로 위아래로 흐르고,
/// 아래에 제호 · 한 줄 소개 · Apple · Google · 이메일 버튼.
///
/// 움직임은 한 바퀴(약 40초) 돈 뒤 멈춘다. 오른쪽 위 버튼으로 언제든 멈추거나 다시 움직인다.
/// 움직임 줄이기 설정이면 처음부터 멈춰 있다.
class LoginFeed extends StatefulWidget {
  const LoginFeed({
    super.key,
    required this.onApple,
    required this.onGoogle,
    required this.onEmail,
    required this.onBrowse,
  });

  final VoidCallback onApple;
  final VoidCallback onGoogle;
  final VoidCallback onEmail;

  /// 로그인 없이 오늘의 표지 맛보기(P12)로.
  final VoidCallback onBrowse;

  /// 줄마다: 사진 · 방향(위로 true) · 한 바퀴 시간(초).
  static const List<(List<String>, bool, int)> rows = [
    (['assets/models/camel-01.jpg', 'assets/models/cobalt-01.jpg', 'assets/models/sage-01.jpg', 'assets/models/burgundy-01.jpg'], true, 40),
    (['assets/models/lilac-01.jpg', 'assets/models/olive-01.jpg', 'assets/models/coral-01.jpg', 'assets/models/charcoal-01.jpg'], false, 40),
    (['assets/models/cream-01.jpg', 'assets/models/terracotta-01.jpg', 'assets/models/powder-01.jpg', 'assets/models/butter-01.jpg'], true, 48),
  ];

  @override
  State<LoginFeed> createState() => _LoginFeedState();
}

class _LoginFeedState extends State<LoginFeed> with TickerProviderStateMixin {
  // 세 줄이 같은 시계(가장 긴 48초)를 나눠 쓴다. 짧은 줄은 48초 안에 한 바퀴보다 조금 더 돈다.
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 48),
  );
  late final AnimationController _rise = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  bool _started = false;

  bool get _playing => _clock.isAnimating;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _rise.value = 1;
    } else {
      _rise.forward();
      _clock.forward();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _rise.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      if (_playing) {
        _clock.stop();
      } else {
        if (_clock.isCompleted) _clock.value = 0;
        _clock.forward();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color: EselColors.paper,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 600 + top,
            child: ExcludeSemantics(
              child: Row(
                children: [
                  for (final (i, row) in LoginFeed.rows.indexed) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      child: RepaintBoundary(
                        child: _Track(clock: _clock, photos: row.$1, up: row.$2, seconds: row.$3),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // 상태 표시줄 글자가 사진에 묻히지 않게 위쪽만 살짝 어둡게.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: top + 56,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x99000000), Color(0x00000000)],
                  ),
                ),
              ),
            ),
          ),
          // 제호·버튼 뒤는 사진이 비치지 않게. 화면 아래를 기준으로 잡아 키가 큰 폰에서도 같다.
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 620,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x001E1E1C), Color(0xEB1E1E1C), EselColors.paper],
                    stops: [0, 0.36, 0.5],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: top + 8,
            right: 16,
            child: AnimatedBuilder(
              animation: _clock,
              builder: (context, _) => EselPressable(
                key: const Key('login-feed-pause'),
                semanticsLabel: _playing ? '사진 줄 멈추기' : '사진 줄 다시 움직이기',
                onTap: _toggle,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xB8282826),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0x14FFFFFF)),
                  ),
                  child: Center(
                    child: EselIcon(_playing ? EselIcons.pause : EselIcons.play, size: 20),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 24 + bottom,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeTransition(
                  opacity: CurvedAnimation(parent: _rise, curve: const Cubic(0.23, 1, 0.32, 1)),
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.2), end: Offset.zero).animate(
                      CurvedAnimation(parent: _rise, curve: const Cubic(0.23, 1, 0.32, 1)),
                    ),
                    child: Text(
                      'Esel',
                      textAlign: TextAlign.center,
                      style: EselTypography.masthead(fontSize: 120).copyWith(
                        height: 0.86,
                        letterSpacing: -6,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '오늘 입은 색이 한 장의 표지가 돼요.',
                  textAlign: TextAlign.center,
                  style: EselTypography.body(fontSize: 16, color: EselColors.sub),
                ),
                const SizedBox(height: 20),
                _button(
                  'Apple로 계속하기',
                  filled: true,
                  onTap: widget.onApple,
                  icon: const Icon(Icons.apple, size: 20, color: EselColors.paper),
                ),
                const SizedBox(height: 12),
                _button('Google로 계속하기', filled: false, onTap: widget.onGoogle),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _link('이메일로 로그인', onTap: widget.onEmail, strong: true),
                    const SizedBox(width: 20),
                    _link('먼저 둘러보기', onTap: widget.onBrowse),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _button(String label, {required bool filled, required VoidCallback onTap, Widget? icon}) =>
      EselPressable(
        semanticsLabel: label,
        onTap: onTap,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            color: filled ? EselColors.ink : null,
            borderRadius: BorderRadius.circular(12),
            border: filled ? null : Border.all(color: const Color(0x2EF2F1EB), width: 1.5),
          ),
          child: ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[icon, const SizedBox(width: 8)],
                Text(
                  label,
                  style: EselTypography.label(
                    fontSize: 15,
                    color: filled ? EselColors.paper : EselColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _link(String label, {required VoidCallback onTap, bool strong = false}) => EselPressable(
    semanticsLabel: label,
    onTap: onTap,
    child: SizedBox(
      height: 48,
      child: Center(
        child: ExcludeSemantics(
          child: Text(
            label,
            style: EselTypography.label(
              fontSize: 15,
              color: strong ? EselColors.ink : EselColors.muted,
            ).copyWith(
              decoration: strong ? TextDecoration.underline : null,
              decorationColor: EselColors.ink,
            ),
          ),
        ),
      ),
    ),
  );
}

/// 사진 한 줄. 사진을 두 번 이어 붙이고 절반 높이만큼 미끄러뜨려 끊김 없이 돈다.
class _Track extends StatelessWidget {
  const _Track({required this.clock, required this.photos, required this.up, required this.seconds});

  final Animation<double> clock;
  final List<String> photos;
  final bool up;
  final int seconds;

  static const double photoHeight = 210;
  static const double gap = 4;

  @override
  Widget build(BuildContext context) {
    final loop = photos.length * (photoHeight + gap);
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        maxHeight: loop * 2,
        child: AnimatedBuilder(
          animation: clock,
          builder: (context, child) {
            // 48초 시계를 이 줄의 한 바퀴 시간으로 나눠 위치를 잡는다.
            final turns = (clock.value * 48 / seconds) % 1;
            final dy = up ? -loop * turns : -loop * (1 - turns);
            return Transform.translate(offset: Offset(0, dy), child: child);
          },
          child: Column(
            children: [
              for (final name in [...photos, ...photos])
                Padding(
                  padding: const EdgeInsets.only(bottom: gap),
                  child: Image.asset(
                    name,
                    height: photoHeight,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    // 보이는 크기에 맞춰 풀어 메모리와 그리는 양을 줄인다.
                    cacheHeight: (photoHeight * MediaQuery.devicePixelRatioOf(context)).round(),
                    errorBuilder: (_, _, _) => const SizedBox(
                      height: photoHeight,
                      child: ColoredBox(color: EselColors.photo),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
