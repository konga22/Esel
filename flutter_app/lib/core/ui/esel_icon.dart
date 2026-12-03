import 'package:flutter/widgets.dart';

/// 아이콘 도형 하나. [d]는 SVG path 문자열(24 격자).
class EselIconShape {
  const EselIconShape(
    this.d, {
    this.fill = false,
    this.stroke = 0,
    this.evenOdd = false,
    this.knockout = false,
  });

  final String d;
  final bool fill;

  /// 선 굵기(24 격자 기준). 0이면 선 없음.
  final double stroke;
  final bool evenOdd;

  /// 앞에 그린 도형에서 이 선만큼 지운다(체크 원 채움의 체크 표시).
  final bool knockout;
}

class EselIconData {
  const EselIconData(this.shapes);
  final List<EselIconShape> shapes;
}

/// docs/design-system/icons의 Esel 아이콘. 색은 [color] 또는 주변 IconTheme을 따른다.
/// 장식이 아니면 [semanticLabel]을 준다(버튼 라벨이 따로 있으면 비워 둔다).
class EselIcon extends StatelessWidget {
  const EselIcon(this.icon, {super.key, this.size = 24, this.color, this.semanticLabel});

  final EselIconData icon;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? const Color(0xFFF2F1EB);
    final painted = SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _EselIconPainter(icon, c)),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: painted);
    return Semantics(label: semanticLabel, image: true, child: painted);
  }
}

class _EselIconPainter extends CustomPainter {
  _EselIconPainter(this.icon, this.color);

  final EselIconData icon;
  final Color color;

  static final Map<String, Path> _cache = {};

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    canvas.save();
    canvas.scale(scale);
    final knocks = icon.shapes.any((s) => s.knockout);
    if (knocks) canvas.saveLayer(const Rect.fromLTWH(0, 0, 24, 24), Paint());
    for (final s in icon.shapes) {
      final path = _cache.putIfAbsent(s.d, () => parseSvgPath(s.d));
      path.fillType = s.evenOdd ? PathFillType.evenOdd : PathFillType.nonZero;
      if (s.knockout) {
        canvas.drawPath(
          path,
          Paint()
            ..blendMode = BlendMode.clear
            ..style = PaintingStyle.stroke
            ..strokeWidth = s.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
        continue;
      }
      if (s.fill) canvas.drawPath(path, Paint()..color = color);
      if (s.stroke > 0) {
        canvas.drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = s.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }
    if (knocks) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_EselIconPainter old) => old.icon != icon || old.color != color;
}

/// SVG path 문자열을 Flutter Path로. 아이콘에 쓰는 명령(M L H V C S Q T A Z, 대소문자)을 모두 읽는다.
Path parseSvgPath(String d) {
  final tokens = RegExp(r'[MmLlHhVvCcSsQqTtAaZz]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?')
      .allMatches(d)
      .map((m) => m.group(0)!)
      .toList();
  final path = Path();
  var i = 0;
  var cmd = 'M';
  var x = 0.0, y = 0.0, sx = 0.0, sy = 0.0;
  // 앞 곡선의 조절점(S·T 반사용).
  double? cx2, cy2, qx, qy;

  bool isCmd(String t) => RegExp(r'^[A-Za-z]$').hasMatch(t);
  double n() => double.parse(tokens[i++]);
  // 호 플래그는 "11"처럼 붙어 나올 수 있다.
  bool flag() {
    final t = tokens[i];
    if (t.length > 1 && (t[0] == '0' || t[0] == '1') && !t.contains('.')) {
      tokens[i] = t.substring(1);
      return t[0] == '1';
    }
    i++;
    return t == '1';
  }

  while (i < tokens.length) {
    if (isCmd(tokens[i])) cmd = tokens[i++];
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? x : 0.0, oy = rel ? y : 0.0;
    var keepCubic = false, keepQuad = false;
    switch (cmd.toUpperCase()) {
      case 'M':
        x = ox + n();
        y = oy + n();
        path.moveTo(x, y);
        sx = x;
        sy = y;
        cmd = rel ? 'l' : 'L';
      case 'L':
        x = ox + n();
        y = oy + n();
        path.lineTo(x, y);
      case 'H':
        x = ox + n();
        path.lineTo(x, y);
      case 'V':
        y = oy + n();
        path.lineTo(x, y);
      case 'C':
        final x1 = ox + n(), y1 = oy + n();
        cx2 = ox + n();
        cy2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, cx2, cy2, x, y);
        keepCubic = true;
      case 'S':
        final x1 = cx2 == null ? x : 2 * x - cx2;
        final y1 = cy2 == null ? y : 2 * y - cy2;
        cx2 = ox + n();
        cy2 = oy + n();
        x = ox + n();
        y = oy + n();
        path.cubicTo(x1, y1, cx2, cy2, x, y);
        keepCubic = true;
      case 'Q':
        qx = ox + n();
        qy = oy + n();
        x = ox + n();
        y = oy + n();
        path.quadraticBezierTo(qx, qy, x, y);
        keepQuad = true;
      case 'T':
        qx = qx == null ? x : 2 * x - qx;
        qy = qy == null ? y : 2 * y - qy;
        x = ox + n();
        y = oy + n();
        path.quadraticBezierTo(qx, qy, x, y);
        keepQuad = true;
      case 'A':
        final rx = n(), ry = n(), rot = n();
        final large = flag(), sweep = flag();
        x = ox + n();
        y = oy + n();
        path.arcToPoint(
          Offset(x, y),
          radius: Radius.elliptical(rx, ry),
          rotation: rot,
          largeArc: large,
          clockwise: sweep,
        );
      case 'Z':
        path.close();
        x = sx;
        y = sy;
      default:
        i++;
    }
    if (!keepCubic) cx2 = cy2 = null;
    if (!keepQuad) qx = qy = null;
  }
  return path;
}
