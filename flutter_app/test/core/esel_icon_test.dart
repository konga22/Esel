import 'package:esel/core/ui/esel_icon.dart';
import 'package:esel/core/ui/esel_icons.g.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('호·상대 좌표·반사 곡선을 읽는다', () {
    final circle = parseSvgPath('M2.6 12a9.4 9.4 0 1 0 18.8 0a9.4 9.4 0 1 0 -18.8 0z');
    final b = circle.getBounds();
    expect(b.left, closeTo(2.6, 0.05));
    expect(b.right, closeTo(21.4, 0.05));
    expect(b.top, closeTo(2.6, 0.05));
    expect(b.bottom, closeTo(21.4, 0.05));

    final home = parseSvgPath('M4 10.5 12 4l8 6.5V19a1 1 0 0 1-1 1h-4.5v-5.5h-5V20H5a1 1 0 0 1-1-1z');
    expect(home.getBounds(), const Rect.fromLTRB(4, 4, 20, 20));
  });

  testWidgets('아이콘은 24 격자 안에 그려지고 크기를 따른다', (tester) async {
    for (final shape in [
      ...EselIcons.home.shapes,
      ...EselIcons.gallery.shapes,
      ...EselIcons.register.shapes,
      ...EselIcons.palette.shapes,
      ...EselIcons.me.shapes,
      ...EselIcons.checkCircleFill.shapes,
    ]) {
      final b = parseSvgPath(shape.d).getBounds();
      expect(b.left, greaterThanOrEqualTo(0));
      expect(b.top, greaterThanOrEqualTo(0));
      expect(b.right, lessThanOrEqualTo(24));
      expect(b.bottom, lessThanOrEqualTo(24));
    }
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: EselIcon(EselIcons.home, size: 28, semanticLabel: '홈')),
      ),
    );
    expect(tester.getSize(find.byType(EselIcon)), const Size(28, 28));
    expect(find.bySemanticsLabel('홈'), findsOneWidget);
  });
}
