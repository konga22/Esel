import 'package:flutter/widgets.dart';

import '../../../core/design/tokens.g.dart';
import '../domain/taste/color_taste.dart';

/// 시안(12-02): 피드의 한 장이 화면에 얼마나 머물렀는지 [ColorTaste]에 알린다.
///
/// 감싼 장이 스크롤 화면 안에 **절반 넘게** 보이기 시작하면 시계를 켜고, 절반 아래로 나가거나
/// 화면이 사라지면 끈다. 새 패키지 없이 스크롤 위치가 바뀔 때마다 자기 위치를 잰다.
class ColorViewRecorder extends StatefulWidget {
  final EselPaint color;
  final Widget child;
  final ColorTaste? taste;

  const ColorViewRecorder({
    super.key,
    required this.color,
    required this.child,
    this.taste,
  });

  @override
  State<ColorViewRecorder> createState() => _ColorViewRecorderState();
}

class _ColorViewRecorderState extends State<ColorViewRecorder> {
  ScrollPosition? _position;
  bool _visible = false;

  ColorTaste get _taste => widget.taste ?? ColorTaste.instance;

  bool _checkScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _position?.removeListener(_scheduleCheck);
      _position = position?..addListener(_scheduleCheck);
    }
    _scheduleCheck();
  }

  /// 스크롤 위치가 바뀐 순간에는 아직 배치가 끝나지 않았다. 그 프레임이 그려진 뒤에 잰다.
  void _scheduleCheck() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      _check();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void didUpdateWidget(ColorViewRecorder old) {
    super.didUpdateWidget(old);
    if (old.color != widget.color && _visible) {
      _taste.endView(this);
      _visible = false;
      _scheduleCheck();
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_scheduleCheck);
    if (_visible) _taste.endView(this);
    super.dispose();
  }

  void _check() {
    if (!mounted) return;
    final visible = _visibleFraction() >= 0.5;
    if (visible == _visible) return;
    _visible = visible;
    if (visible) {
      _taste.startView(this, widget.color);
    } else {
      _taste.endView(this);
    }
  }

  double _visibleFraction() {
    final box = context.findRenderObject();
    final viewport = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return 0;
    if (viewport is! RenderBox || !viewport.hasSize) return 0;
    final top = box.localToGlobal(Offset.zero).dy;
    final bottom = top + box.size.height;
    final vTop = viewport.localToGlobal(Offset.zero).dy;
    final vBottom = vTop + viewport.size.height;
    final shown = (bottom.clamp(vTop, vBottom) - top.clamp(vTop, vBottom));
    final base = box.size.height < viewport.size.height
        ? box.size.height
        : viewport.size.height;
    return base <= 0 ? 0 : shown / base;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
