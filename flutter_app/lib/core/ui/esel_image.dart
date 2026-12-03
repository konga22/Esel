import 'package:flutter/material.dart';
import '../design/tokens.g.dart';

/// 에셋 이미지를 안전하게 로드하고 실패 시 에러 폴백을 제공하는 공통 위젯
class EselAssetImage extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final Widget? fallback;

  const EselAssetImage(
    this.assetPath, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      errorBuilder: (context, error, stackTrace) {
        return fallback ??
            Container(
              width: width,
              height: height,
              color: EselColors.photo,
              child: const Center(
                child: Icon(
                  Icons.photo_outlined,
                  color: Color(0xFF5E5D58),
                  size: 28,
                ),
              ),
            );
      },
    );
  }
}
