import '../../../../core/time/service_date.dart';
import '../canvas_photo.dart';
import 'package:flutter/material.dart';
import '../../../../core/design/tokens.g.dart';
import '../../../../core/design/typography.dart';
import '../../../../core/ui/esel_paint_asset.dart';
import '../../../../core/ui/esel_cover_hero.dart';
import '../../../../core/ui/esel_motion.dart';
import '../../../../core/ui/esel_pressable.dart';
import '../../../reactions/presentation/controllers/reactions_controller.dart';
import '../../domain/models/public_issue.dart';
import '../../../../core/errors/failures.dart';

class IssueBottomSheet extends StatefulWidget {
  final PublicIssue issue;
  final bool isOwner;

  /// 한 줄을 남기는 사람(로그인한 나)의 사인.
  final String readerMasthead;
  final ReactionsController reactionsController;
  final VoidCallback onOpenAuthorShelf;
  final VoidCallback onShare;
  final VoidCallback onReport;

  /// 표지에서 열었을 때만 있다(시안 12-02). 첫 사진이 표지 사진을 이어받는 Hero 태그.
  final Object? heroTag;

  const IssueBottomSheet({
    super.key,
    required this.issue,
    required this.isOwner,
    required this.readerMasthead,
    required this.reactionsController,
    required this.onOpenAuthorShelf,
    required this.onShare,
    required this.onReport,
    this.heroTag,
  });

  static Future<void> show(
    BuildContext context, {
    required PublicIssue issue,
    required bool isOwner,
    required String readerMasthead,
    required ReactionsController reactionsController,
    required VoidCallback onOpenAuthorShelf,
    required VoidCallback onShare,
    required VoidCallback onReport,
  }) {
    IssueBottomSheet sheet({Object? heroTag}) => IssueBottomSheet(
      issue: issue,
      isOwner: isOwner,
      readerMasthead: readerMasthead,
      reactionsController: reactionsController,
      onOpenAuthorShelf: onOpenAuthorShelf,
      onShare: onShare,
      onReport: onReport,
      heroTag: heroTag,
    );

    // 표지에서 연 경우: 표지 사진이 첫 사진 자리로 날아간다(모션 무드보드 "표지 → 자세히 보기").
    // 동작 줄이기에서는 원래 시트(아래에서 올라옴)를 쓴다.
    final fromCover = EselCoverHero.take(issue.id);
    if (fromCover && !MediaQuery.disableAnimationsOf(context)) {
      return Navigator.of(context).push<void>(
        PageRouteBuilder<void>(
          opaque: false,
          barrierDismissible: true,
          barrierColor: Colors.black54,
          barrierLabel: MaterialLocalizations.of(
            context,
          ).modalBarrierDismissLabel,
          transitionDuration: EselCoverHero.open,
          reverseTransitionDuration: EselCoverHero.close,
          pageBuilder: (context, animation, _) => Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: 0.92,
              child: sheet(heroTag: EselCoverHero.tagFor(issue.id)),
            ),
          ),
          // 시트 바탕(종이)은 처음 120ms에 나타나고, 글은 시트 안에서 140ms 뒤 따라 올라온다.
          transitionsBuilder: (context, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: const Interval(0, 1 / 3, curve: Curves.easeOut),
              reverseCurve: const Interval(0.5, 1, curve: Curves.easeIn),
            ),
            child: child,
          ),
        ),
      );
    }
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          FractionallySizedBox(heightFactor: 0.92, child: sheet()),
    );
  }

  @override
  State<IssueBottomSheet> createState() => _IssueBottomSheetState();
}

class _IssueBottomSheetState extends State<IssueBottomSheet> {
  late PublicIssue _issue;
  bool _loading = false, _submitting = false;
  String? _error, _selectedGarment;
  final _garmentKeys = <String, GlobalKey>{};
  @override
  void initState() {
    super.initState();
    _issue = widget.issue;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final issue = await widget.reactionsController.loadDetails(
        widget.issue,
        owner: widget.isOwner,
      );
      if (mounted) setState(() => _issue = issue);
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is Failure
              ? e.message
              : '상세 내용을 불러오지 못했어요. 다시 시도해 주세요.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  final _lineTextController = TextEditingController();

  @override
  void dispose() {
    _lineTextController.dispose();
    super.dispose();
  }

  Future<void> _submitReaderLine() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final success = await widget.reactionsController.submitReaderLine(
        issueId: _issue.id,
        text: _lineTextController.text,
        authorMasthead: widget.readerMasthead,
      );
      if (mounted && success) {
        _lineTextController.clear();
        FocusScope.of(context).unfocus();
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.reactionsController,
      builder: (context, _) {
        final rc = widget.reactionsController;
        final isLiked = rc.isLiked(_issue.id);
        final isScrapped = rc.isScrapped(_issue.id);
        final readerLines = rc.getReaderLines(_issue.id);

        // 표지에서 열 때는 사진이 바로 날아와 앉을 자리가 있어야 하므로, 받아 둔 내용으로 먼저 그린다.
        if (_loading && widget.heroTag == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (_error != null) {
          return Material(
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!),
                  TextButton(onPressed: _load, child: const Text('다시 시도')),
                ],
              ),
            ),
          );
        }
        return Material(
          color: EselTokens.paper,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(EselTokens.radius24),
          ),
          child: _rise(
            Column(
              children: [
                _buildTopHandle(context),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: EselTokens.space24,
                    ),
                    children: [
                      _buildSpreadHeader(),
                      const SizedBox(height: EselTokens.space20),
                      _buildTwoPhotos(),
                      for (final item in _issue.garments)
                        Material(
                          key: _garmentKeys.putIfAbsent(
                            item.id,
                            () => GlobalKey(),
                          ),
                          color: _selectedGarment == item.id
                              ? EselColors.photo
                              : Colors.transparent,
                          child: ListTile(
                            leading: item.todayColor
                                ? EselPaintAsset(paint: _issue.color, width: 32)
                                : const Icon(Icons.checkroom),
                            title: Text(item.label),
                            subtitle: Text(
                              [
                                item.kind,
                                item.note,
                              ].where((v) => v.isNotEmpty).join(' · '),
                            ),
                            selected: _selectedGarment == item.id,
                            onTap: () =>
                                setState(() => _selectedGarment = item.id),
                          ),
                        ),
                      const SizedBox(height: EselTokens.space20),
                      _buildCaptionAndActions(isLiked, isScrapped),
                      const SizedBox(height: EselTokens.space20),
                      if (widget.isOwner) _buildOwnerStatsCard(rc),
                      const SizedBox(height: EselTokens.space24),
                      _buildReaderLinesSection(readerLines),
                      if (rc.hasMoreLines(_issue.id))
                        TextButton(
                          onPressed: rc.loading
                              ? null
                              : () => rc.moreLines(_issue.id),
                          child: const Text('한 줄 더 보기'),
                        ),
                      const SizedBox(height: EselTokens.space40),
                    ],
                  ),
                ),
                if (rc.saveError != null)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(rc.saveError!),
                  ),
                _buildInputBar(),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 표지에서 열었을 때만: 글이 140ms 뒤 8px 아래에서 올라오며 나타난다.
  Widget _rise(Widget child) {
    final animation = ModalRoute.of(context)?.animation;
    if (widget.heroTag == null || animation == null) return child;
    return EselCoverHeroRise(animation: animation, child: child);
  }

  double _handleDrag = 0;

  Widget _buildTopHandle(BuildContext context) {
    final handle = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: EselTokens.borderDefault,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
    if (widget.heroTag == null) return handle;
    // 원래 시트처럼 손잡이를 아래로 끌어 닫는다(표지에서 연 시트는 일반 화면 전환이라 직접 붙인다).
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: (_) => _handleDrag = 0,
      onVerticalDragUpdate: (d) => _handleDrag += d.delta.dy,
      onVerticalDragEnd: (d) {
        if (_handleDrag > 60 || (d.primaryVelocity ?? 0) > 400) {
          Navigator.of(context).maybePop();
        }
      },
      child: SizedBox(width: double.infinity, child: handle),
    );
  }

  Widget _buildSpreadHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        EselPressable(
          onTap: () {
            Navigator.of(context).pop();
            widget.onOpenAuthorShelf();
          },
          child: Row(
            children: [
              Text(
                _issue.masthead,
                style: EselTypography.headlineSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: EselTokens.ink,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: EselTokens.inkSubtle,
              ),
            ],
          ),
        ),
        Row(
          children: [
            EselPaintAsset(paint: _issue.color, width: 24),
            const SizedBox(width: 8),
            Text(_issue.issueLabel, style: EselTypography.monoSmall),
            const SizedBox(width: 12),
            EselPressable(
              onTap: widget.onReport,
              child: const SizedBox(
                width: 36,
                height: 36,
                child: Icon(
                  Icons.more_horiz,
                  size: 22,
                  color: EselTokens.inkMuted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 자세히 보기 사진 2장: 표지 사진과 같은 사진의 디테일(디자인 C3).
  Widget _buildTwoPhotos() => AspectRatio(
    aspectRatio: 3 / 4,
    child: _photoHero(
      CanvasPhoto(
        issue: _issue,
        tags: true,
        selected: _selectedGarment,
        onTag: (id) {
          setState(() => _selectedGarment = id);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final context = _garmentKeys[id]?.currentContext;
            if (context != null) {
              Scrollable.ensureVisible(context, alignment: .4);
            }
          });
        },
      ),
    ),
  );

  /// 표지에서 열었을 때만 표지 사진이 이 자리로 날아와 앉는다.
  Widget _photoHero(Widget photo) => widget.heroTag == null
      ? photo
      : Hero(
          tag: widget.heroTag!,
          flightShuttleBuilder: EselCoverHero.shuttle,
          child: photo,
        );

  Widget _buildCaptionAndActions(bool isLiked, bool isScrapped) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          // 12-02: 첫 줄(16px × 1.5 = 24)을 오른쪽 44px 아이콘 줄 가운데에 맞춘다.
          // 전에는 문구가 아이콘보다 위에 붙어 잘린 듯 어긋나 보였다.
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              _issue.caption,
              style: EselTypography.bodyLarge.copyWith(height: 1.5),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Row(
          children: [
            EselPressable(
              onTap: () => widget.reactionsController.toggleLike(_issue.id),
              // 04 모션 11: 채울 때만 0.85 → 1, 200ms. 커진 채로 두지 않는다.
              child: EselFillPop(
                filled: isLiked,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    isLiked ? Icons.favorite : Icons.favorite_border,
                    color: isLiked ? EselTokens.semanticRed : EselTokens.ink,
                    size: 24,
                  ),
                ),
              ),
            ),
            EselPressable(
              onTap: () => widget.reactionsController.toggleScrap(_issue.id),
              child: SizedBox(
                width: 44,
                height: 44,
                child: EselFillPop(
                  filled: isScrapped,
                  child: Icon(
                    isScrapped ? Icons.bookmark : Icons.bookmark_border,
                    color: isScrapped ? EselTokens.ink : EselTokens.ink,
                    size: 24,
                  ),
                ),
              ),
            ),
            EselPressable(
              onTap: widget.onShare,
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.share_outlined,
                  color: EselTokens.ink,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOwnerStatsCard(ReactionsController rc) {
    final stats = rc.getOwnerStats(_issue.id);
    return Container(
      padding: const EdgeInsets.all(EselTokens.space16),
      decoration: BoxDecoration(
        color: EselTokens.paperWarm,
        borderRadius: BorderRadius.circular(EselTokens.radius16),
        border: Border.all(color: EselTokens.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lock_outline,
                size: 14,
                color: EselTokens.inkMuted,
              ),
              const SizedBox(width: 6),
              Text(
                stats.privacyNotice,
                style: EselTypography.caption.copyWith(
                  color: EselTokens.inkMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('좋아요', stats.likeCount.toString()),
              _buildStatItem('스크랩', stats.scrapCount.toString()),
              _buildStatItem('한 줄', stats.readerLineCount.toString()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: EselTypography.monoLarge.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: EselTypography.caption.copyWith(color: EselTokens.inkMuted),
        ),
      ],
    );
  }

  Widget _buildReaderLinesSection(List<dynamic> readerLines) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isOwner
              ? '한 줄 (${widget.reactionsController.getOwnerStats(_issue.id).readerLineCount})'
              : '한 줄',
          key: const Key('reader-lines-heading'),
          style: EselTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        if (readerLines.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              '첫 한 줄을 남겨보세요.',
              style: EselTypography.bodySmall.copyWith(
                color: EselTokens.inkSubtle,
              ),
            ),
          )
        else
          ...readerLines.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: EselTokens.paperWarm,
                  borderRadius: BorderRadius.circular(EselTokens.radius12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          line.authorMasthead,
                          style: EselTypography.caption.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ServiceDate.of(line.createdAt).shortLabel,
                          style: EselTypography.caption.copyWith(
                            color: EselTokens.inkSubtle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(line.text, style: EselTypography.bodyMedium),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.only(
        left: EselTokens.space20,
        right: EselTokens.space20,
        top: 10,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: EselTokens.paper,
        border: Border(top: BorderSide(color: EselTokens.borderDefault)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _lineTextController,
              enabled: !_submitting,
              maxLength: 60,
              decoration: InputDecoration(
                hintText: '이 호에 한 줄 남기기...',
                counterText: '',
                filled: true,
                fillColor: EselTokens.paperWarm,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(EselTokens.radiusPill),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          EselPressable(
            semanticsLabel: '한 줄 남기기',
            enabled: !_submitting,
            onTap: _submitReaderLine,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: EselTokens.ink,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_upward,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
