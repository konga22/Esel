import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'tokens.g.dart';
import 'typography.dart';

/// 2026-12-03 암실(darkroom) 테마. docs/design-system/DESIGN.md 기준.
/// 토큰 이름은 그대로: paper = 바탕(#1E1E1C), ink = 글자(#F2F1EB).
abstract final class EselTheme {
  /// 한 단계 올라온 면(시트·입력칸·카드).
  static const Color surface = Color(0xFF282826);

  /// 시트 안에서 한 번 더 구분할 때.
  static const Color surfaceRaised = Color(0xFF32322F);

  /// 오늘의 색 표시(탭바 점·영상 진행선). 예시 사용자 selin의 카멜.
  static const Color todayMark = Color(0xFFC1945F);

  /// 밝은 사진 위에 찍는 먹색 글자(표지 제호·이름). 테마와 상관없이 늘 어둡다.
  /// 암실에서 ink가 밝은 색이 되어, 사진 위 "잉크색 제목"은 이 값을 쓴다.
  static const Color photoInk = Color(0xFF292A27);

  /// 어두운 바탕에서 쓰는 물감 표시 색(tokens.json paint.markDark). 너무 어두운 세 색만 밝힌다.
  static Color markOf(EselPaint paint) => switch (paint) {
    EselPaint.burgundy => const Color(0xFF924E59),
    EselPaint.charcoal => const Color(0xFF626265),
    EselPaint.cobalt => const Color(0xFF405EB9),
    _ => EselPaints.of(paint).color,
  };

  static const SystemUiOverlayStyle overlay = SystemUiOverlayStyle(
    statusBarColor: Color(0x00000000),
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: EselColors.paper,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  /// 이전 이름을 쓰는 곳이 있어 남겨 둔다. 이제 암실 테마를 돌려준다.
  static ThemeData get lightTheme => darkroom;

  static ThemeData get darkroom {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: EselTypography.bodyFamily,
      fontFamilyFallback: EselTypography.sansFallback,
      scaffoldBackgroundColor: EselColors.paper,
      canvasColor: EselColors.paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: EselColors.paper,
        foregroundColor: EselColors.ink,
        systemOverlayStyle: overlay,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      ),
      dialogTheme: const DialogThemeData(backgroundColor: surface),
      colorScheme: const ColorScheme.dark(
        surface: EselColors.paper,
        onSurface: EselColors.ink,
        surfaceContainerHighest: surfaceRaised,
        primary: EselColors.ink,
        onPrimary: EselColors.paper,
        secondaryContainer: EselColors.ink,
        onSecondaryContainer: EselColors.paper,
        outline: EselColors.line,
        outlineVariant: EselColors.hairline,
        error: EselColors.error,
      ),
      dividerTheme: const DividerThemeData(
        color: EselColors.hairline,
        thickness: 1.0,
        space: 1.0,
      ),
      textTheme: TextTheme(
        bodyMedium: EselTypography.body(),
        labelLarge: EselTypography.label(),
      ),
    );
  }
}
