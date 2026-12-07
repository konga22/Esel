import 'package:flutter/material.dart';

import '../../../../core/design/theme.dart';
import '../../../../core/design/tokens.g.dart';
import '../../../../core/design/typography.dart';
import '../../../../core/ui/esel_paint_asset.dart';
import '../../../../core/ui/esel_pressable.dart';
import '../../../issue/domain/models/public_issue.dart';
import '../../../issue/presentation/canvas_photo.dart';
import '../../../reactions/presentation/controllers/reactions_controller.dart';

/// 갤러리 피드에서 칸을 누르면 여는 세로 넘김 보기(2026-12-07 사용자 피드백: 쇼츠 버튼 배치).
/// 한 장이 화면을 채우고, 위아래로 넘기면 갤러리의 다음·이전 캔버스.
/// 오른쪽 세로 줄에 좋아요 · 한 줄 · 스크랩 · 같은 색, 왼쪽 아래에 이름 · 구독 · 캡션.
/// 이름을 누르면 그 사람의 스케치북으로 간다. 반응 숫자는 그리지 않는다(P18).
/// 크기(12-07): Dribbble 짧은 영상 앱 시안(Riff · Sekilas)을 393 폭으로 환산해 맞췄다.
/// 오른쪽 아이콘 약 26, 글자 11, 버튼 간격 약 56.
class GalleryShortsScreen extends StatefulWidget {
  const GalleryShortsScreen({
    super.key,
    required this.issues,
    required this.initialIndex,
    required this.reactionsController,
    required this.bottomInset,
    required this.onBack,
    required this.onOpenAuthor,
    required this.onOpenIssue,
    required this.onOpenColor,
    this.viewerId,
    this.onPageChanged,
  });

  final List<PublicIssue> issues;
  final int initialIndex;
  final ReactionsController reactionsController;

  /// 아래 글자·버튼이 화면 아래에서 떨어질 거리. 탭바가 보이면 그 위, 숨으면 아래로 내려간다.
  final double bottomInset;
  final VoidCallback onBack;
  final ValueChanged<String> onOpenAuthor;
  final ValueChanged<PublicIssue> onOpenIssue;
  final ValueChanged<EselPaint> onOpenColor;
  final ValueChanged<int>? onPageChanged;

  /// 지금 로그인한 사람의 계정 id. 이 사람의 캔버스 장에서는 구독 버튼을 그리지 않는다
  /// (스케치북의 `isOwner`와 같은 규칙. 서버는 자기 구독을 막는다).
  final String? viewerId;

  @override
  State<GalleryShortsScreen> createState() => _GalleryShortsScreenState();
}

class _GalleryShortsScreenState extends State<GalleryShortsScreen> {
  late final PageController _pages = PageController(initialPage: widget.initialIndex);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      key: const Key('gallery-shorts'),
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: widget.reactionsController,
            builder: (context, _) => PageView.builder(
              controller: _pages,
              scrollDirection: Axis.vertical,
              itemCount: widget.issues.length,
              onPageChanged: widget.onPageChanged,
              itemBuilder: (context, i) => _ShortsPage(
                issue: widget.issues[i],
                reactions: widget.reactionsController,
                viewerId: widget.viewerId,
                bottomInset: widget.bottomInset,
                onOpenAuthor: widget.onOpenAuthor,
                onOpenIssue: widget.onOpenIssue,
                onOpenColor: widget.onOpenColor,
              ),
            ),
          ),
          Positioned(
            left: 4,
            top: top + 4,
            child: EselPressable(
              key: const Key('shorts-back'),
              semanticsLabel: '갤러리 피드로 돌아가기',
              onTap: widget.onBack,
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(Icons.arrow_back, color: Colors.white, size: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShortsPage extends StatelessWidget {
  const _ShortsPage({
    required this.issue,
    required this.reactions,
    required this.viewerId,
    required this.bottomInset,
    required this.onOpenAuthor,
    required this.onOpenIssue,
    required this.onOpenColor,
  });

  final PublicIssue issue;
  final ReactionsController reactions;
  final String? viewerId;
  final double bottomInset;
  final ValueChanged<String> onOpenAuthor;
  final ValueChanged<PublicIssue> onOpenIssue;
  final ValueChanged<EselPaint> onOpenColor;

  static const Duration move = Duration(milliseconds: 320);
  static const Curve ease = Cubic(0.23, 1, 0.32, 1);

  @override
  Widget build(BuildContext context) {
    final info = EselPaints.of(issue.color);
    final liked = reactions.isLiked(issue.id);
    final scrapped = reactions.isScrapped(issue.id);
    final subscribed = reactions.isSubscribed(issue.ownerId);
    final calm = MediaQuery.disableAnimationsOf(context);
    final duration = calm ? Duration.zero : move;
    const white = Colors.white;

    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: () => onOpenIssue(issue),
          child: ColoredBox(
            color: EselColors.photo,
            child: CanvasPhoto(issue: issue),
          ),
        ),
        const _Shade(top: true, height: 160, alpha: 0.45),
        const _Shade(top: false, height: 420, alpha: 0.7),
        // 오른쪽 세로 버튼 줄(쇼츠 배치).
        AnimatedPositioned(
          duration: duration,
          curve: ease,
          right: 8,
          bottom: bottomInset,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Action(
                key: const Key('shorts-like'),
                icon: liked ? Icons.favorite : Icons.favorite_border,
                label: '좋아요',
                selected: liked,
                onTap: () => reactions.toggleLike(issue.id),
              ),
              _Action(
                key: const Key('shorts-line'),
                icon: Icons.chat_bubble_outline,
                label: '한 줄',
                onTap: () => onOpenIssue(issue),
              ),
              _Action(
                key: const Key('shorts-scrap'),
                icon: scrapped ? Icons.bookmark : Icons.bookmark_border,
                label: '스크랩',
                selected: scrapped,
                onTap: () => reactions.toggleScrap(issue.id),
              ),
              const SizedBox(height: 4),
              EselPressable(
                key: const Key('shorts-color'),
                semanticsLabel: '${info.nameKo} 같은 색 보기',
                onTap: () => onOpenColor(issue.color),
                child: SizedBox(
                  width: 56,
                  child: Column(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xD1F2F1EB),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0x8CFFFFFF)),
                        ),
                        child: EselPaintAsset(paint: issue.color, width: 28),
                      ),
                      const SizedBox(height: 3),
                      ExcludeSemantics(
                        child: Text(
                          '같은 색',
                          style: EselTypography.label(
                            fontSize: 11,
                            color: white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // 왼쪽 아래 이름 · 구독 · 캡션 · 색.
        AnimatedPositioned(
          duration: duration,
          curve: ease,
          left: 16,
          right: 72,
          bottom: bottomInset,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: EselPressable(
                      key: const Key('shorts-author'),
                      semanticsLabel: '${issue.masthead}의 스케치북',
                      onTap: () => onOpenAuthor(issue.ownerId),
                      child: SizedBox(
                        height: 48,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: EselTheme.surfaceRaised,
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0x66FFFFFF)),
                              ),
                              child: Text(
                                issue.masthead.isEmpty ? 'E' : issue.masthead[0].toUpperCase(),
                                style: EselTypography.name(fontSize: 15, color: white),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                issue.masthead,
                                maxLines: 1,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                                style: EselTypography.name(fontSize: 24, color: white)
                                    .copyWith(height: 1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // 내 캔버스면 구독 버튼을 두지 않는다(스케치북 isOwner와 같은 규칙).
                  if (issue.ownerId != viewerId) ...[
                    const SizedBox(width: 8),
                    _SubscribeChip(
                      subscribed: subscribed,
                      onTap: () => reactions.toggleSubscription(issue.ownerId),
                    ),
                  ],
                ],
              ),
              if (issue.caption.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  issue.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: EselTypography.body(fontSize: 14, color: white),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  EselPaintAsset(paint: issue.color, width: 32),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      '${info.nameKo} · ${issue.timeLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: EselTypography.label(
                        fontSize: 12,
                        color: const Color(0xD9FFFFFF),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 오른쪽 줄 버튼 하나: 아이콘 26 + 아래 이름 11. 누름 칸 56×56.
class _Action extends StatelessWidget {
  const _Action({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool? selected;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: EselPressable(
      semanticsLabel: label,
      onTap: onTap,
      child: SizedBox(
        width: 56,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 26,
              color: Colors.white,
              shadows: const [Shadow(color: Color(0x66000000), blurRadius: 8)],
            ),
            const SizedBox(height: 2),
            ExcludeSemantics(
              child: Text(
                label,
                style: EselTypography.label(
                  fontSize: 11,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SubscribeChip extends StatelessWidget {
  const _SubscribeChip({required this.subscribed, required this.onTap});
  final bool subscribed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => EselPressable(
    key: const Key('shorts-subscribe'),
    semanticsLabel: subscribed ? '구독 중' : '구독',
    onTap: onTap,
    child: SizedBox(
      height: 48,
      child: Center(
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: subscribed ? Colors.transparent : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white, width: 1.2),
          ),
          child: Text(
            subscribed ? '구독 중' : '구독',
            style: EselTypography.label(
              fontSize: 12,
              color: subscribed ? Colors.white : EselTheme.photoInk,
            ),
          ),
        ),
      ),
    ),
  );
}

class _Shade extends StatelessWidget {
  const _Shade({required this.top, required this.height, required this.alpha});
  final bool top;
  final double height;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    final dark = Colors.black.withValues(alpha: alpha);
    return Align(
      alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
      child: IgnorePointer(
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: top ? [dark, Colors.transparent] : [Colors.transparent, dark],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
