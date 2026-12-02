import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/design/tokens.g.dart';
import '../../../../core/design/typography.dart';
import '../../../../core/ui/esel_glass.dart';
import '../../../../core/ui/esel_motion.dart';
import '../../../../core/ui/esel_paint_asset.dart';
import '../../../issue/domain/models/public_issue.dart';
import '../../../issue/presentation/canvas_photo.dart';
import '../../../feed/presentation/widgets/feed_pages.dart'
    show PageActions, TodayCover;
import '../../domain/rules/same_color_rule.dart';
import '../controllers/stand_controller.dart';

/// 팔레트(C4·C8), 10-18 시안 R5-4: 작은 사진 격자가 화면을 채우고 위에는 아무것도 없다.
/// 캡슐 위 둥근 버튼이 지금 보는 것(추천 물감 세 점 · 구독 얼굴 · 색 물감)을 보여 주고,
/// 누르면 엄지 둘레로 부채가 펼쳐진다: 반지름 80 추천·구독, 142 내 후보 3색(올리기 전 자물쇠),
/// 202 많이 고른 색 5개. "모든 색"은 목록 시트. 칸은 사진과 얼굴 연출만(사인 뒤로만 사인).
class StandScreen extends StatefulWidget {
  final StandController controller;
  final SameColorViewer viewer;
  final String? viewerId;
  final void Function(PublicIssue) onSelectCover;
  final VoidCallback onMakeTodayIssue;

  /// 검색 머리 오른쪽 책갈피: 내 스케치북의 저장함으로. 없으면 버튼을 두지 않는다.
  final VoidCallback? onOpenSaved;

  /// 시안(12-02): 피드 보기의 표지마다 좋아요·스크랩·구독·자세히 보기·사인 누르기.
  /// 앱이 반응 컨트롤러로 만들어 넘긴다. 없으면 모두 [onSelectCover].
  final PageActions Function(PublicIssue)? coverActions;

  /// [coverActions]의 상태(좋아요 등)가 바뀌면 피드를 다시 그리게 알려 주는 것.
  final Listenable? actionsListenable;

  const StandScreen({
    super.key,
    required this.controller,
    required this.viewer,
    this.viewerId,
    required this.onSelectCover,
    required this.onMakeTodayIssue,
    this.onOpenSaved,
    this.coverActions,
    this.actionsListenable,
  });
  @override
  State<StandScreen> createState() => _StandScreenState();
}

class _StandScreenState extends State<StandScreen> {
  StandController get c => widget.controller;
  bool _fan = false;

  /// 시안(12-02): 검색 머리의 피드 버튼. 켜면 추천·구독 칸을 홈처럼 한 장씩 내려 보는 피드로,
  /// 다시 누르면 원래 사진 격자로 돌아간다. 같은 색 잠금(P01)은 그대로라 받은 칸만 보인다.
  bool _feedView = false;

  /// 검색 머리에 쓴 글. 지금 받은 칸 중 사인이나 색 이름이 맞는 것만 남긴다(기기 안에서만).
  final TextEditingController _search = TextEditingController();
  String get _query => _search.text.trim().toLowerCase();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(PublicIssue issue) {
    final q = _query;
    if (q.isEmpty) return true;
    final info = EselPaints.of(issue.color);
    return issue.masthead.toLowerCase().contains(q) ||
        info.nameKo.contains(q) ||
        info.nameEn.toLowerCase().contains(q);
  }

  /// 인스타 탐색 탭의 검색 바처럼 격자 위에 한 줄: 검색 칸 + 저장함 책갈피.
  Widget _searchHead() => Padding(
    key: const Key('palette-search-head'),
    padding: const EdgeInsets.fromLTRB(16, 6, 8, 8),
    child: Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 44,
            child: TextField(
              key: const Key('palette-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              style: EselTypography.body(fontSize: 15),
              decoration: InputDecoration(
                hintText: '사인이나 색 이름 검색',
                hintStyle: EselTypography.body(
                  fontSize: 15,
                  color: EselColors.muted,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 22,
                  color: EselColors.muted,
                ),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: '검색어 지우기',
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => setState(_search.clear),
                      ),
                filled: true,
                fillColor: EselColors.photo,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(EselRadius.pill),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
        Semantics(
          button: true,
          toggled: _feedView,
          label: _feedView ? '사진 격자로 돌아가기' : '피드로 보기',
          excludeSemantics: true,
          child: InkResponse(
            key: const Key('palette-feed-toggle'),
            onTap: () => setState(() => _feedView = !_feedView),
            radius: 24,
            child: SizedBox(
              width: 48,
              height: 48,
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: Tween(begin: 0.8, end: 1.0).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: EselMotion.easeOut,
                    ),
                  ),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: Icon(
                  _feedView ? Icons.view_agenda : Icons.view_agenda_outlined,
                  key: ValueKey(_feedView),
                  size: 26,
                  color: EselColors.ink,
                ),
              ),
            ),
          ),
        ),
        if (widget.onOpenSaved != null)
          Semantics(
            button: true,
            label: '저장함',
            excludeSemantics: true,
            child: InkResponse(
              key: const Key('palette-saved'),
              onTap: widget.onOpenSaved,
              radius: 24,
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  Icons.bookmark_border,
                  size: 26,
                  color: EselColors.ink,
                ),
              ),
            ),
          ),
      ],
    ),
  );

  @override
  void initState() {
    super.initState();
    c.configure(viewer: widget.viewer, viewerId: widget.viewerId);
  }

  @override
  void didUpdateWidget(StandScreen old) {
    super.didUpdateWidget(old);
    c.configure(viewer: widget.viewer, viewerId: widget.viewerId);
  }

  /// 내 후보 3색: 고른 색이 먼저.
  List<EselPaint> get _candidates => [
    if (widget.viewer.candidates.contains(c.preferredColor)) c.preferredColor!,
    ...widget.viewer.candidates.where((v) => v != c.preferredColor),
  ];

  /// 나머지 색. 서버 색 순서(오늘 많이 고른 순)가 연결되기 전에는 고정 물감 순서다.
  List<EselPaint> get _others => EselPaints.order
      .where((v) => !widget.viewer.candidates.contains(v))
      .toList();

  bool _locked(EselPaint color) =>
      SameColorRule.isLockedToday(color, widget.viewer);

  String get _viewLabel => switch (c.tab) {
    PaletteTab.recommended => '추천',
    PaletteTab.subscriptions => '구독',
    PaletteTab.colors =>
      c.selected == null ? '색상' : EselPaints.of(c.selected!).nameKo,
  };

  void _show(PaletteTab tab) {
    setState(() => _fan = false);
    c.selectTab(tab);
  }

  void _showColor(EselPaint color) {
    setState(() => _fan = false);
    c.tab = PaletteTab.colors;
    c.select(color);
  }

  Future<void> _allColors() async {
    setState(() => _fan = false);
    final others = _others;
    final picked = await showModalBottomSheet<EselPaint>(
      context: context,
      useSafeArea: true,
      builder: (context) => ListView(
        children: [
          const ListTile(title: Text('모든 색')),
          for (final color in [..._candidates, ...others]) ...[
            if (color == others.first)
              const Divider(key: Key('palette-candidate-divider')),
            ListTile(
              leading: EselPaintAsset(paint: color, width: 36),
              title: Text(EselPaints.of(color).nameKo),
              trailing: _locked(color) ? const Icon(Icons.lock_outline) : null,
              onTap: () => Navigator.pop(context, color),
            ),
          ],
        ],
      ),
    );
    if (picked != null && mounted) _showColor(picked);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (context, _) {
      // 캡슐과 같은 계산: 화면 아래 34(홈 인디케이터가 더 높으면 그 위), 높이 60.
      final capsuleBottom = math.max(
        34.0,
        MediaQuery.paddingOf(context).bottom,
      );
      final room = c.tab == PaletteTab.colors && c.selected != null;
      _checkUnlock(room);
      return Scaffold(
        backgroundColor: EselColors.paper,
        // 부채 중심은 화면 전체가 아니라 이 화면이 실제로 받은 크기로 잡는다. 앱 위쪽에 오류 안내
        // 줄이 끼면 이 화면만 짧아지고, 둥근 버튼은 이 화면 아래를 기준으로 놓이기 때문이다.
        body: LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              Positioned.fill(
                child: Column(
                  children: [
                    // 색 방은 물감 머리, 추천·구독은 검색 머리(11-29). 사진 격자가 화면 맨 위에
                    // 바로 붙지 않고 머리 아래에서 시작해 경계가 생긴다.
                    SafeArea(
                      bottom: false,
                      child: room ? _roomHead() : _searchHead(),
                    ),
                    Expanded(child: _content(room)),
                  ],
                ),
              ),
              if (_fan) ..._fanLayer(context, box.biggest, capsuleBottom),
              if (!_fan)
                Positioned(
                  right: 86,
                  bottom: capsuleBottom + 85,
                  child: EselGlass(
                    borderRadius: 15,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    height: 30,
                    child: Center(
                      child: Text(
                        _viewLabel,
                        style: EselTypography.label(fontSize: 13),
                      ),
                    ),
                  ),
                ),
              Positioned(
                right: 16,
                bottom: capsuleBottom + 70,
                child: _fanButton(),
              ),
            ],
          ),
        ),
      );
    },
  );

  /// 04 모션 09 같은 색 열림을 보여 줄 색 방. 오늘 올린 직후 처음 연 후보 색 방에서 한 번.
  EselPaint? _unlockColor;

  void _checkUnlock(bool room) {
    if (_unlockColor != null || !room) return;
    final color = c.selected!;
    final shelf = c.shelf;
    if (shelf == null || shelf.isPreview || shelf.color != color) return;
    if (!widget.viewer.hasPublishedToday ||
        !widget.viewer.candidates.contains(color)) {
      return;
    }
    if (EselMoments.takeUnlock(widget.viewer.today)) _unlockColor = color;
  }

  bool get _unlocking =>
      _unlockColor != null &&
      c.tab == PaletteTab.colors &&
      c.selected == _unlockColor;

  Widget _roomHead() {
    final color = c.selected!;
    final shelf = c.shelf;
    return SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 18, 0),
        child: Row(
          children: [
            // 같은 색 열림: 자물쇠가 빠지며 물감이 칠해진다(400ms).
            EselUnlockPaint(
              key: ValueKey('room-paint-${color.name}-$_unlocking'),
              play: _unlocking,
              paint: EselPaintAsset(paint: color, width: 48),
              lock: const Icon(Icons.lock, size: 18, color: EselColors.ink),
            ),
            const SizedBox(width: 6),
            Text(
              EselPaints.of(color).nameKo,
              style: EselTypography.heading(fontSize: 30),
            ),
            const SizedBox(width: 8),
            if (shelf != null && shelf.countKnown)
              Flexible(
                child: Text(
                  '같은 색 ${shelf.total}명${shelf.isPreview ? ' · 먼저 ${shelf.items.length}장' : ''}',
                  overflow: TextOverflow.ellipsis,
                  style: EselTypography.body(
                    fontSize: 13,
                    color: EselColors.muted,
                  ),
                ),
              ),
            if (_locked(color)) ...[
              const Spacer(),
              const Icon(Icons.lock_outline, size: 16, color: EselColors.muted),
            ],
          ],
        ),
      ),
    );
  }

  Widget _content(bool room) {
    if (c.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (c.errorMessage case final error?) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error),
            TextButton(onPressed: c.load, child: const Text('다시 불러오기')),
          ],
        ),
      );
    }
    // 검색은 추천·구독 격자에만. 같은 색 잠금(P01)으로 받지 않은 칸은 검색해도 나오지 않는다.
    final searching = !room && _query.isNotEmpty;
    final tiles = searching ? c.tiles.where(_matches).toList() : c.tiles;
    final feed = !room && _feedView && c.shelf?.isPreview != true;
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      switchInCurve: EselMotion.easeOut,
      child: feed
          ? _feedList(tiles, searching)
          : KeyedSubtree(
              key: const ValueKey('palette-grid'),
              child: _gridList(room, tiles, searching),
            ),
    );
  }

  /// 시안(12-02 두 번째): 팔레트 피드는 **홈 첫 화면의 표지처럼** 한 장이 화면을 채운다.
  /// 사진 위에 사인(이탤릭)·구독·물감과 색 이름·한 줄·반응 줄. 반응 숫자는 없다(P18).
  /// 12-02 세 번째: 릴스·쇼츠처럼 **한 장씩 넘긴다**. 한 장이 이 영역을 꽉 채우고, 내리거나
  /// 올리면 다음·이전 장에 딱 멈춘다(세로 PageView). 글자 묶음은 둥근 부채 버튼 위로 올린다.
  Widget _feedList(List<PublicIssue> tiles, bool searching) => LayoutBuilder(
    key: const ValueKey('palette-feed'),
    builder: (context, box) {
      if (tiles.isEmpty) {
        return ListView(
          children: [
            Padding(
              key: searching ? const Key('palette-search-empty') : null,
              padding: const EdgeInsets.all(24),
              child: Text(
                searching
                    ? '‘${_search.text.trim()}’에 맞는 캔버스가 없어요. 다른 사인이나 색 이름으로 찾아보세요.'
                    : '지금 볼 수 있는 캔버스가 없어요. 구독하거나 다른 색을 둘러보세요.',
              ),
            ),
          ],
        );
      }
      // 한 페이지 = 이 영역 높이. 더 크게 잡으면 페이지 안에서 표지가 넘친다.
      final height = box.maxHeight;
      return AnimatedBuilder(
        animation: widget.actionsListenable ?? const AlwaysStoppedAnimation(0),
        builder: (context, _) => PageView.builder(
          key: const Key('palette-feed-pages'),
          scrollDirection: Axis.vertical,
          itemCount: tiles.length,
          itemBuilder: (context, index) {
            final issue = tiles[index];
            return KeyedSubtree(
              key: ValueKey('palette-feed-${issue.id}'),
              child: TodayCover(
                issue: issue,
                sameColorCount: 0,
                height: height,
                chromeTop: 10,
                leading: Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(issue.issueLabel),
                ),
                meta: issue.timeLabel,
                actions: _coverActions(issue),
                meltBottom: false,
                // 표지가 영역 끝까지 내려온 만큼(전에는 영역 - 52) 글자 묶음을 올려,
                // "자세히 보기"가 "추천" 표시·둥근 부채 버튼에 가리지 않게 한다.
                contentBottom: 172,
                semanticsTitle: '${issue.masthead}의 캔버스',
              ),
            );
          },
        ),
      );
    },
  );

  /// 반응은 앱이 넘겨준 것([StandScreen.coverActions])을 쓰고, 물감 줄은 이 팔레트의 색 방을 연다.
  /// 넘겨준 것이 없으면 사진·사인 모두 격자처럼 그 스케치북으로.
  PageActions _coverActions(PublicIssue issue) {
    final given = widget.coverActions?.call(issue);
    void open() => widget.onSelectCover(issue);
    return PageActions(
      liked: given?.liked ?? false,
      scrapped: given?.scrapped ?? false,
      subscribed: given?.subscribed ?? false,
      onLike: given?.onLike ?? open,
      onScrap: given?.onScrap ?? open,
      onSubscribe: given?.onSubscribe ?? open,
      onOpenSpread: given?.onOpenSpread ?? open,
      onOpenAuthor: given?.onOpenAuthor ?? open,
      onOpenStand: () => _showColor(issue.color),
    );
  }

  Widget _gridList(bool room, List<PublicIssue> tiles, bool searching) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 180),
      children: [
        if (room && _unlocking)
          Padding(
            key: const Key('palette-unlocked-note'),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              '올려서 같은 색 사진이 모두 펼쳐졌어요.',
              style: EselTypography.body(fontSize: 13, color: EselColors.muted),
            ),
          ),
        if (tiles.isEmpty)
          Padding(
            key: searching ? const Key('palette-search-empty') : null,
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Text(
              searching
                  ? '‘${_search.text.trim()}’에 맞는 캔버스가 없어요. 다른 사인이나 색 이름으로 찾아보세요.'
                  : c.tab == PaletteTab.subscriptions
                  ? '구독한 스케치북이 없어요. 스케치북에서 구독을 누르면 여기에 모여요.'
                  : '지금 볼 수 있는 캔버스가 없어요. 구독하거나 다른 색을 둘러보세요.',
            ),
          ),
        if (c.shelf?.isPreview == true) ...[
          _previewRow(tiles.take(3).toList()),
          _blurred(c.selected!, c.shelf!.hiddenCount),
        ] else
          for (var start = 0; start < tiles.length; start += 5)
            _block(tiles.skip(start).take(5).toList(), start ~/ 5),
      ],
    );
  }

  Widget _tile(PublicIssue issue) => InkWell(
    key: ValueKey('palette-cover-${issue.id}'),
    onTap: () => widget.onSelectCover(issue),
    child: Semantics(
      label: '${issue.masthead}의 스케치북 보기',
      child: CanvasPhoto(issue: issue, thumbnail: true),
    ),
  );

  Widget _previewRow(List<PublicIssue> items) => LayoutBuilder(
    builder: (context, box) {
      final w = (box.maxWidth - 4) / 3;
      return SizedBox(
        height: w * 4 / 3,
        child: Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Expanded(
                child: i < items.length
                    ? _tile(items[i])
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    },
  );

  /// 먼저 3장 뒤의 나머지: 사진·이름 없이 그 색 단색 칸(P01).
  Widget _blurred(EselPaint color, int hidden) => LayoutBuilder(
    builder: (context, box) {
      final w = (box.maxWidth - 4) / 3, h = w * 4 / 3;
      final tint = EselPaints.of(color).color;
      Widget cell(int i, double height) => Container(
        height: height,
        color: tint.withValues(alpha: 0.32 + (i * 5 % 4) * 0.08),
      );
      return Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: cell(0, h * 2 + 2)),
                const SizedBox(width: 2),
                Expanded(
                  child: Column(
                    children: [
                      cell(1, h),
                      const SizedBox(height: 2),
                      cell(3, h),
                    ],
                  ),
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: Column(
                    children: [
                      cell(2, h),
                      const SizedBox(height: 2),
                      cell(4, h),
                    ],
                  ),
                ),
              ],
            ),
            Positioned.fill(
              child: Align(
                alignment: const Alignment(0, -0.4),
                child: Container(
                  width: 300,
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xF2F9F9FB),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: EselColors.hairline),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_outline, size: 20),
                      const SizedBox(height: 4),
                      Text(
                        '올리면 함께 펼쳐집니다',
                        style: EselTypography.heading(fontSize: 22),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${EselPaints.of(color).nameKo} $hidden장이 더 있어요.\n자정이 지나면 모두 펼쳐져요.',
                        textAlign: TextAlign.center,
                        style: EselTypography.body(
                          fontSize: 13,
                          color: EselColors.muted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton.icon(
                        onPressed: widget.onMakeTodayIssue,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('오늘의 캔버스 만들기'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  Widget _block(List<PublicIssue> items, int block) => LayoutBuilder(
    builder: (context, box) {
      final w = (box.maxWidth - 4) / 3, h = w * 4 / 3;
      Widget tile(int index, double height) => SizedBox(
        height: height,
        child: index >= items.length
            ? const SizedBox.shrink()
            // 같은 색 열림: 흐린 칸이 사진으로 12px 위로(300ms, 40ms 간격).
            : EselTileRise(
                key: ValueKey('rise-${items[index].id}-$_unlocking'),
                play: _unlocking,
                index: block * 5 + index,
                child: _tile(items[index]),
              ),
      );
      final columns = [
        Expanded(
          child: Column(
            children: [tile(0, h), const SizedBox(height: 2), tile(2, h)],
          ),
        ),
        Expanded(
          child: Column(
            children: [tile(1, h), const SizedBox(height: 2), tile(3, h)],
          ),
        ),
        Expanded(child: tile(4, h * 2 + 2)),
      ];
      return Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (block.isOdd) columns[2] else columns[0],
            const SizedBox(width: 2),
            columns[1],
            const SizedBox(width: 2),
            if (block.isOdd) columns[0] else columns[2],
          ],
        ),
      );
    },
  );

  /// 지금 보는 것: 추천은 물감 세 점, 구독은 구독한 사람 얼굴, 색은 그 색 물감.
  Widget _viewFace() => switch (c.tab) {
    PaletteTab.colors when c.selected != null => EselPaintAsset(
      paint: c.selected!,
      width: 46,
    ),
    PaletteTab.subscriptions => _faces(22),
    _ => _dabs(false),
  };

  Widget _dabs(bool small) {
    final w = small ? 22.0 : 28.0;
    return SizedBox(
      width: small ? 38 : 46,
      height: small ? 24 : 34,
      child: Stack(
        children: [
          for (final (i, paint) in const [
            EselPaint.powder,
            EselPaint.coral,
            EselPaint.sage,
          ].indexed)
            Positioned(
              left: [0.0, w / 2, w / 4.6][i],
              top: [0.0, w / 3, w / 1.55][i],
              child: Transform.rotate(
                angle: -0.21,
                child: EselPaintAsset(paint: paint, width: w),
              ),
            ),
        ],
      ),
    );
  }

  /// 구독한 사람 얼굴 셋. 아직 불러오지 않았으면 사람 아이콘.
  Widget _faces(double size) {
    final people = c.tab == PaletteTab.subscriptions
        ? c.tiles.take(3).toList()
        : const <PublicIssue>[];
    if (people.isEmpty) {
      return Icon(Icons.people_outline, size: size + 4, color: EselColors.ink);
    }
    return SizedBox(
      width: size + (people.length - 1) * (size - 8),
      height: size,
      child: Stack(
        children: [
          for (final (i, issue) in people.indexed)
            Positioned(
              left: i * (size - 8),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: ClipOval(
                  child: CanvasPhoto(issue: issue, thumbnail: true),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _fanButton() => Semantics(
    button: true,
    label: _fan ? '닫기' : '볼 것 고르기 · 지금 $_viewLabel',
    child: GestureDetector(
      key: const ValueKey('palette-fan'),
      onTap: () => setState(() => _fan = !_fan),
      child: _fan
          ? Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: EselColors.ink,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x3D000000),
                    offset: Offset(0, 10),
                    blurRadius: 28,
                  ),
                ],
              ),
              child: const Icon(Icons.close, color: EselColors.paper),
            )
          : EselGlass(
              width: 60,
              height: 60,
              borderRadius: 30,
              child: Center(child: _viewFace()),
            ),
    ),
  );

  List<Widget> _fanLayer(
    BuildContext context,
    Size size,
    double capsuleBottom,
  ) {
    // 둥근 버튼(오른쪽 16, 아래 capsuleBottom + 70, 지름 60)의 가운데.
    final center = Offset(size.width - 46, size.height - capsuleBottom - 100);
    final calm = MediaQuery.disableAnimationsOf(context);
    Offset at(double r, double deg) => Offset(
      center.dx + r * math.cos(deg * math.pi / 180),
      center.dy + r * math.sin(deg * math.pi / 180),
    );
    List<(EselPaint, Offset)> spread(
      List<EselPaint> list,
      double r,
      double a0,
      double a1,
    ) => [
      for (final (i, v) in list.indexed)
        (v, at(r, a0 + (a1 - a0) * i / math.max(1, list.length - 1))),
    ];
    Widget item({
      required Key key,
      required Offset p,
      required String label,
      required Widget child,
      required VoidCallback onTap,
      bool selected = false,
      bool lock = false,
    }) => Positioned(
      left: p.dx - 29,
      top: p.dy - 29,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: calm ? 1 : 0.9, end: 1),
        duration: calm ? Duration.zero : const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        builder: (context, v, child) => Opacity(
          opacity: calm ? 1 : ((v - 0.9) * 10).clamp(0.0, 1.0),
          child: Transform.scale(scale: v, child: child),
        ),
        child: Semantics(
          button: true,
          selected: selected,
          label: label,
          child: GestureDetector(
            key: key,
            onTap: onTap,
            child: SizedBox(
              width: 58,
              height: 58,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  EselGlass(
                    width: 58,
                    height: 58,
                    borderRadius: 29,
                    border: selected
                        ? Border.all(color: EselColors.ink, width: 2)
                        : null,
                    child: Center(child: child),
                  ),
                  if (lock)
                    Positioned(
                      right: -1,
                      bottom: -1,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: const BoxDecoration(
                          color: EselColors.ink,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock,
                          size: 9,
                          color: EselColors.paper,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    Widget pick(PaletteTab tab, String label, double deg) => item(
      key: ValueKey('palette-fan-${tab.name}'),
      p: at(80, deg),
      label: label,
      selected: c.tab == tab,
      onTap: () => _show(tab),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tab == PaletteTab.subscriptions) _faces(18) else _dabs(true),
          Text(label, style: EselTypography.label(fontSize: 10.5)),
        ],
      ),
    );

    final colors = [
      ...spread(_candidates, 142, 192, 258),
      ...spread(_others.take(5).toList(), 202, 182, 268),
    ];
    return [
      Positioned.fill(
        child: GestureDetector(
          key: const ValueKey('palette-fan-dim'),
          onTap: () => setState(() => _fan = false),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(
                  center.dx / size.width * 2 - 1,
                  center.dy / size.height * 2 - 1,
                ),
                radius: 290 / size.shortestSide,
                colors: const [Color(0x80141412), Color(0x24141412)],
              ),
            ),
          ),
        ),
      ),
      pick(PaletteTab.recommended, '추천', 200),
      pick(PaletteTab.subscriptions, '구독', 250),
      for (final (color, p) in colors)
        item(
          key: ValueKey('palette-fan-color-${color.name}'),
          p: p,
          label:
              '${EselPaints.of(color).nameKo}${_locked(color) ? ' · 올리기 전이라 세 장만 먼저 보여요' : ''}',
          selected: c.tab == PaletteTab.colors && c.selected == color,
          lock: _locked(color),
          onTap: () => _showColor(color),
          child: EselPaintAsset(paint: color, width: 44),
        ),
      // 보이는 알약은 36 높이 그대로, 누르는 영역은 위아래로 6씩 늘려 48(하네스 최소 기준).
      Positioned(
        left: 16,
        bottom: capsuleBottom + 74,
        child: Semantics(
          button: true,
          label: '모든 색',
          excludeSemantics: true,
          child: GestureDetector(
            key: const ValueKey('palette-all-colors'),
            behavior: HitTestBehavior.opaque,
            onTap: _allColors,
            child: SizedBox(
              height: 48,
              child: Center(
                child: EselGlass(
                  borderRadius: 18,
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Center(
                    child: Text(
                      '모든 색',
                      style: EselTypography.label(fontSize: 13),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ];
  }
}
