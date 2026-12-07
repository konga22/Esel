import '../features/stand/domain/models/stand_shelf.dart';
import '../features/drafts/domain/cover_draft.dart';
import '../features/drafts/presentation/draft_library_screen.dart';
import '../features/drafts/presentation/cover_editor_screen.dart';
import '../features/settings/presentation/device_preferences.dart';
import '../features/settings/presentation/screens/device_settings_screen.dart';
import '../core/errors/failures.dart';
import '../features/challenges/domain/challenge.dart';
import '../features/challenges/presentation/challenge_screen.dart';
import '../features/collections/presentation/collection_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import '../core/design/theme.dart';
import '../core/design/tokens.g.dart';
import '../core/ui/esel_tab_bar.dart';
import '../features/today/presentation/screens/color_screen.dart';
import '../core/ui/esel_phone_frame.dart';
import '../features/drafts/data/local_library.dart';
import '../features/issue/domain/models/public_issue.dart';
import '../features/auth/presentation/screens/login_sheet.dart';
import '../features/feed/presentation/screens/feed_screen.dart';
import '../features/friends/presentation/screens/friends_screen.dart';
import '../features/intro/presentation/screens/intro_screen.dart';
import '../features/issue/presentation/widgets/issue_bottom_sheet.dart';
import '../features/magazine/domain/rules/privacy_rule.dart';
import '../features/magazine/presentation/screens/my_page_screen.dart';
import '../features/magazine/presentation/screens/shelf_screen.dart';
import '../features/feed/presentation/widgets/feed_pages.dart';
import '../features/issue/data/demo_issue_catalog.dart';
import '../features/stand/domain/rules/same_color_rule.dart';
import '../features/moderation/presentation/widgets/moderation_sheet.dart';
import '../features/moderation/domain/report.dart';
import '../features/moderation/presentation/widgets/report_sheet.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/publishing/presentation/screens/publish_screen.dart';
import '../features/records/presentation/screens/monthly_record_screen.dart';
import '../features/sharing/presentation/widgets/share_sheet.dart';
import '../features/stand/presentation/screens/stand_screen.dart';
import '../features/stand/presentation/screens/gallery_shorts_screen.dart';
import '../features/twin/presentation/screens/twin_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import 'dependencies/service_locator.dart';
import 'routing/app_routes.dart';
import '../features/media/domain/models/face_box.dart';
import '../features/media/presentation/face_avatar.dart';
import '../core/design/typography.dart';

class EselApp extends StatefulWidget {
  const EselApp({super.key});

  @override
  State<EselApp> createState() => _EselAppState();
}

class _EselAppState extends State<EselApp> with WidgetsBindingObserver {
  final _sl = ServiceLocator();

  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  AppTab _currentTab = AppTab.feed;
  ActiveScreen _activeScreen = ActiveScreen.main;
  String? _authorShelfOwnerId;

  /// 갤러리 피드에서 연 세로 넘김 보기의 캔버스들과 지금 장.
  List<PublicIssue>? _shortsIssues;
  int _shortsIndex = 0;

  /// 내리면 탭바가 아래로 숨고, 올리면 다시 나온다(2026-12-07).
  bool _barHidden = false;

  /// 마이페이지 격자에서 누른 캔버스. 세로 목록(AppTab.shelf)이 그 장까지 내려 준다.
  String? _shelfFocusId;

  /// 마이페이지 ≡ → 프로필 편집이면 설정을 프로필 화면으로 바로 연다.
  bool _settingsProfile = false;

  /// 마이페이지에서 보던 탭. 전체 색 달력에 다녀와도 색 달력 탭으로 돌아온다.
  MyPageTab _myTab = MyPageTab.canvases;
  StyleChallenge? _pendingChallenge;
  String? _previousIssueId;
  String? _contentOwnerId;

  // 사용자의 오늘 상태는 TodayController 한 곳에서 계산한다(P01·P04).
  bool get _hasPublishedToday => _sl.todayController.hasPublishedToday;
  int get _issueCount => _sl.todayController.issueCount;

  @override
  void initState() {
    super.initState();
    _sl.authController.addListener(_onAuthChanged);
    _sl.todayController.addListener(_onTodayChanged);
    _sl.reactionsController.addListener(_onTodayChanged);
    _sl.localLibrary?.addListener(_onTodayChanged);
    // 마이페이지 친구 숫자가 친구 목록을 따라가게 한다(DEV-16).
    _sl.friendsController.addListener(_onTodayChanged);
    WidgetsBinding.instance.addObserver(this);
    _sl.todayController.watchMidnight();
    _onAuthChanged();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sl.todayController.stopWatchingMidnight();
    _sl.authController.removeListener(_onAuthChanged);
    _sl.todayController.removeListener(_onTodayChanged);
    _sl.reactionsController.removeListener(_onTodayChanged);
    _sl.localLibrary?.removeListener(_onTodayChanged);
    _sl.friendsController.removeListener(_onTodayChanged);
    super.dispose();
  }

  /// 앱을 다시 열면 서비스 날짜와 오늘 올리기 여부를 다시 계산한다(P04). 백그라운드에서는
  /// 자정 타이머가 늦을 수 있다.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _sl.todayController.refresh();
    _sl.todayController.watchMidnight();
  }

  void _onTodayChanged() {
    if (mounted) setState(() {});
  }

  void _onAuthChanged() {
    final session = _sl.authController.currentSession;
    _sl.reactionsController.bindUser(session?.userId, _sl.localLibrary);
    if (_contentOwnerId != session?.userId) {
      final previousOwner = _contentOwnerId;
      _contentOwnerId = session?.userId;
      _pendingChallenge = null;
      _previousIssueId = null;
      _sl.magazineController.clear();
      _sl.profileBioController?.clear();
      _sl.scrapsController?.clear();
      // 친구 목록은 계정마다 다르다. 이전 계정 목록과 늦게 온 응답을 버리고,
      // 로그인했으면 마이페이지 친구 숫자를 위해 새 계정 목록을 읽는다.
      _sl.friendsController.configure(session?.userId);
      if (session != null) _sl.friendsController.load();
      // 차단 목록은 계정마다 다르다. 설정에서 열 때 새 계정 목록을 읽는다.
      _sl.blocksController.configure(session?.userId);
      if (previousOwner != null) {
        _navigatorKey.currentState?.popUntil((route) => route.isFirst);
      }
      if (_activeScreen != ActiveScreen.onboarding) {
        _activeScreen = ActiveScreen.main;
      }
    }

    _sl.todayController.bindUser(
      ownerId: session?.userId,
      isMinor: session?.isMinor ?? false,
      hasProfile: session?.masthead.isNotEmpty ?? false,
    );

    // 사인 없는 계정은 첫 캔버스부터(P14). 첫 캔버스를 올리는 중이면 그 단계를 그대로 둔다.
    if (_needsProfile && _activeScreen != ActiveScreen.onboarding) {
      _sl.onboardingController.reset();
      _activeScreen = ActiveScreen.onboarding;
    }
    if (mounted) setState(() {});
  }

  void _openLoginSheet({BuildContext? ctx, String? destination}) {
    if (destination != null) {
      _sl.authController.setPendingDestination(destination);
    }
    final targetContext = ctx ?? _navigatorKey.currentContext ?? context;
    LoginSheet.show(
      targetContext,
      authController: _sl.authController,
      onStartJoin: () {
        _sl.authController.setPendingDestination(null);
        _startFounding();
      },
      onLoginSuccess: () {
        final pending = _sl.authController.pendingDestination;
        if (pending == 'publish') {
          setState(() => _currentTab = AppTab.publish);
        } else if (pending == 'me') {
          setState(() => _currentTab = AppTab.me);
        }
      },
    );
  }

  /// 사인이 없는 계정은 앱을 쓰기 전에 첫 캔버스한다. 사인을 이메일에서 지어내지 않는다(P14).
  bool get _needsProfile {
    final session = _sl.authController.currentSession;
    return session != null && session.masthead.isEmpty;
  }

  bool get _isFounding =>
      _needsProfile || _activeScreen == ActiveScreen.onboarding;

  Future<void> _startFounding() async {
    if (_sl.config.isServer && !_sl.authController.isAuthenticated) {
      final context = _navigatorKey.currentContext;
      if (context == null) return;
      await LoginSheet.show(
        context,
        authController: _sl.authController,
        emailSignUp: true,
        onLoginSuccess: () {},
      );
      if (!_sl.authController.isAuthenticated) return;
    }
    _sl.onboardingController.reset();
    setState(() => _activeScreen = ActiveScreen.onboarding);
  }

  /// 첫 캔버스를 멈춘다. 사인 없는 계정이면 로그아웃해서 첫 화면으로 돌아간다.
  Future<void> _cancelFounding() async {
    if (_needsProfile) await _sl.authController.logout();
    _sl.onboardingController.reset();
    if (mounted) setState(() => _activeScreen = ActiveScreen.main);
  }

  /// 첫 캔버스 올리기(P13). 계정이 없으면 계정부터 만들고, 그 계정에 사인을 정한 뒤 첫 캔버스(Nº 001)를
  /// 실제로 올린다(P04). 이미 첫 캔버스한 계정으로 들어왔으면 그 잡지를 덮어쓰지 않는다.
  Future<void> _found(BuildContext context) async {
    final auth = _sl.authController;
    final onboarding = _sl.onboardingController;
    final messenger = ScaffoldMessenger.of(context);
    if (!auth.isAuthenticated) {
      await LoginSheet.show(
        context,
        authController: auth,
        title: '계정을 만들고 첫 캔버스해요',
        lead: '첫 캔버스는 이 계정의 스케치북에 꽂혀요.',
        emailSignUp: true,
        onLoginSuccess: () {},
      );
      if (!auth.isAuthenticated) return;
    }
    if (!_needsProfile) {
      messenger.showSnackBar(
        const SnackBar(content: Text('이미 첫 캔버스한 잡지가 있는 계정이에요. 그 잡지로 들어가요.')),
      );
      _finishFounding(AppTab.feed);
      return;
    }
    final draft = onboarding.draft;
    if (!await auth.createProfile(draft.masthead)) {
      messenger.showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? '사인을 저장하지 못했어요.')),
      );
      return;
    }
    try {
      final cover = draft
          .toCover(id: _sl.localLibrary!.newId(), now: _sl.clock.now())
          .copyWith(ownerId: auth.currentSession!.userId);
      await _sl.localLibrary!.save(cover);
      final issue = await _sl.todayController.publish(cover);
      final others = await _sl.standController
          .sameColorCount(_sl.todayController.today, issue.color)
          .catchError((Object _) => 0);
      onboarding.markFounded(issue, sameColorCount: others + 1);
    } on Failure catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
      _finishFounding(AppTab.me);
    } on FormatException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
      _finishFounding(AppTab.me);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('첫 캔버스를 기기에 저장하지 못했어요. 스케치북에서 오늘의 캔버스를 다시 만들어 주세요.'),
        ),
      );
      _finishFounding(AppTab.me);
    }
  }

  void _finishFounding(AppTab tab) {
    _sl.onboardingController.reset();
    if (!mounted) return;
    setState(() {
      _activeScreen = ActiveScreen.main;
      _currentTab = tab;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Esel',
      debugShowCheckedModeBanner: false,
      theme: EselTheme.darkroom,
      builder: (context, child) => DevicePreferences(
        library: _sl.localLibrary!,
        child: EselPhoneFrame(
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _sl.reactionsController,
              _sl.todayController,
              _sl.localLibrary!,
            ]),
            builder: (context, _) => Column(
              children: [
                if (_sl.reactionsController.saveError case final error?)
                  Material(
                    color: EselColors.paper,
                    child: SafeArea(
                      bottom: false,
                      child: ListTile(
                        title: Text(error),
                        trailing: TextButton(
                          onPressed: _sl.reactionsController.retrySave,
                          child: const Text('재시도'),
                        ),
                      ),
                    ),
                  ),
                if (_sl.todayController.error case final error?
                    when _sl.todayController.isRemote &&
                        _sl.todayController.hasTodayData)
                  Material(
                    color: EselColors.paper,
                    child: SafeArea(
                      bottom: false,
                      child: ListTile(
                        key: const Key('today-refresh-error'),
                        title: Text(error),
                        trailing: TextButton(
                          onPressed: _sl.todayController.loading
                              ? null
                              : () => _sl.todayController.reload(),
                          child: const Text('다시 시도'),
                        ),
                      ),
                    ),
                  ),
                if (_sl.todayController.hasTodayData &&
                    (_sl.todayController.loading ||
                        _sl.reactionsController.loading))
                  const LinearProgressIndicator(
                    minHeight: 2,
                    semanticsLabel: '요청을 처리하고 있어요.',
                  ),
                if (_sl.localLibrary!.loadError case final error?)
                  Material(
                    color: EselColors.paper,
                    child: SafeArea(
                      bottom: false,
                      child: ListTile(
                        title: Text(error),
                        trailing: TextButton(
                          onPressed: _sl.localLibrary!.directory == null
                              ? null
                              : _sl.localLibrary!.loadForStartup,
                          child: const Text('다시 읽기'),
                        ),
                      ),
                    ),
                  ),
                Expanded(child: child!),
              ],
            ),
          ),
        ),
      ),
      home: PopScope(
        canPop:
            !_isFounding &&
            ((_activeScreen == ActiveScreen.main &&
                    _currentTab == AppTab.feed) ||
                _currentTab == AppTab.publish),
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          if (_isFounding) {
            if (_sl.onboardingController.currentStep.index > 0) {
              _sl.onboardingController.prevStep();
            } else {
              _cancelFounding();
            }
            return;
          }
          if (_currentTab == AppTab.publish) return;
          setState(() {
            if (_activeScreen == ActiveScreen.authorShelf &&
                _shortsIssues != null) {
              _activeScreen = ActiveScreen.galleryShorts;
            } else if (_activeScreen != ActiveScreen.main) {
              _activeScreen = ActiveScreen.main;
              _shortsIssues = null;
            } else {
              _currentTab = _currentTab == AppTab.shelf
                  ? AppTab.me
                  : AppTab.feed;
            }
          });
        },
        child: Builder(builder: (ctx) => _buildRootContent(ctx)),
      ),
    );
  }

  Widget _buildRootContent(BuildContext context) {
    final auth = _sl.authController;
    final today = _sl.todayController;
    if (auth.isAuthenticated && today.isRemote && !today.hasTodayData) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Esel', style: EselTypography.heading(fontSize: 40)),
                if (today.loading)
                  const CircularProgressIndicator()
                else ...[
                  Text(today.error ?? '오늘의 색을 확인하지 못했어요.'),
                  TextButton(
                    onPressed: () => today.reload(),
                    child: const Text('다시 시도'),
                  ),
                  TextButton(onPressed: auth.logout, child: const Text('로그아웃')),
                ],
              ],
            ),
          ),
        ),
      );
    }

    // 1. 첫 캔버스(J3~J7): "스케치북 만들기"로 시작했거나, 로그인했지만 사인이 없는 계정(P13·P14)
    if (_isFounding) {
      final today = _sl.todayController;
      return OnboardingScreen(
        controller: _sl.onboardingController,
        candidates: today.candidates,
        today: today.today,
        library: _sl.localLibrary!,
        onCancel: _cancelFounding,
        onFound: () => _found(context),
        onOpenFeed: () => _finishFounding(AppTab.feed),
        onOpenMyMagazine: () => _finishFounding(AppTab.me),
      );
    }

    // 2. 비로그인 첫 화면(J1)
    if (!auth.isAuthenticated) {
      return IntroScreen(
        feedController: _sl.feedController,
        today: _sl.todayController.today,
        onOpenLogin: () => _openLoginSheet(ctx: context),
        onStartJoin: _startFounding,
        startWithLoginFeed: true,
      );
    }

    if (_activeScreen == ActiveScreen.collections) {
      return CollectionScreen(
        key: ValueKey(auth.currentSession!.userId),
        ownerId: auth.currentSession!.userId,
        source: _sl.collectionSource,
        library: _sl.localLibrary!,
        viewer: _sl.todayController.viewer,
        clock: _sl.clock,
        onBack: () => setState(() => _activeScreen = ActiveScreen.main),
      );
    }
    if (_activeScreen == ActiveScreen.challenges) {
      return ChallengeScreen(
        key: ValueKey(auth.currentSession!.userId),
        ownerId: auth.currentSession!.userId,
        library: _sl.localLibrary!,
        source: _sl.challengeSource,
        clock: _sl.clock,
        viewer: _sl.todayController.viewer,
        onBack: () => setState(() => _activeScreen = ActiveScreen.main),
        onBegin: (challenge, previousId) async {
          _sl.todayController.refresh();
          final issue = _sl.todayController.todayIssue;
          if (issue != null) {
            await _sl.challengeSource.attach(
              auth.currentSession!.userId,
              issue.id,
              challenge,
              _sl.clock.today,
              previousId: previousId,
            );
          } else {
            if (_sl.todayController.hasPublishedToday) {
              throw const FormatException(
                '오늘의 캔버스가 삭제되어 참여에 연결할 수 없어요. 다음 올리기일에 참여해 주세요.',
              );
            }
            setState(() {
              _pendingChallenge = challenge;
              _previousIssueId = previousId;
              _activeScreen = ActiveScreen.main;
              _currentTab = AppTab.publish;
            });
          }
        },
      );
    }

    // 3. 서브스크린: 색 달력 (R1~R5)
    if (_activeScreen == ActiveScreen.records) {
      return MonthlyRecordScreen(
        source: _sl.recordsSource,
        onOpenIssue: (id) async {
          try {
            final issue = await _sl.reactionsController.ownIssue(id);
            if (context.mounted) _openIssue(context, issue);
          } on Failure catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(e.message)));
            }
          }
        },
        onBack: () => setState(() => _activeScreen = ActiveScreen.main),
      );
    }

    // 4. 서브스크린: 나의 친구 (F1~F3)
    if (_activeScreen == ActiveScreen.friends) {
      return FriendsScreen(
        controller: _sl.friendsController,
        selfMasthead: _sl.authController.currentSession?.masthead,
        onBack: () => setState(() => _activeScreen = ActiveScreen.main),
        // 트윈은 아직 서버에 연결하지 않아 서버 모드에서는 줄을 숨긴다(DEV-17 전).
        onOpenTwin: _sl.config.isMock
            ? () => setState(() => _activeScreen = ActiveScreen.twin)
            : null,
      );
    }

    // 5. 서브스크린: 트윈 (T1~T10)
    if (_activeScreen == ActiveScreen.twin) {
      // 트윈은 친구 화면 맨 위 줄에서 연다(10-18). 뒤로 가면 친구 화면.
      return TwinScreen(
        controller: _sl.twinController,
        onBack: () => setState(() => _activeScreen = ActiveScreen.friends),
      );
    }

    // 6. 서브스크린: 설정 (S1~S6)
    if (_activeScreen == ActiveScreen.settings) {
      return SettingsScreen(
        key: ValueKey('settings-$_settingsProfile'),
        authController: _sl.authController,
        openProfile: _settingsProfile,
        notificationSettings: _sl.notificationSettingsSource,
        profileBio: _sl.profileBioController,
        blocks: _sl.blocksController,
        demoBlocks: _sl.config.isMock,
        deviceActions: {
          '기기 접근성 설정': () => Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) => DeviceSettingsScreen(library: _sl.localLibrary!),
            ),
          ),
          '기기 초안 · 초안 달력': () => Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) => DraftLibraryScreen(
                library: _sl.localLibrary!,
                ownerId: auth.currentSession!.userId,
                clock: _sl.clock,
                onEdit: (draft) => _editDeviceDraft(context, draft),
              ),
            ),
          ),
        },
        deleteAccount: _deleteAccount,
        onBack: () => setState(() => _activeScreen = ActiveScreen.main),
        onLogoutComplete: () {
          setState(() {
            _activeScreen = ActiveScreen.intro;
            _currentTab = AppTab.feed;
          });
        },
        onDeleteComplete: () {
          setState(() {
            _activeScreen = ActiveScreen.intro;
            _currentTab = AppTab.feed;
          });
        },
      );
    }

    // 7. 서브스크린: 다른 사람의 스케치북(C5). 누른 사람의 잡지를 연다.
    final authorShelf = _authorShelfOwnerId;
    if (_activeScreen == ActiveScreen.authorShelf && authorShelf != null) {
      return Scaffold(
        backgroundColor: EselColors.paper,
        body: Stack(
        children: [
          ShelfScreen(
            ownerId: authorShelf,
            controller: _sl.magazineController,
            reactionsController: _sl.reactionsController,
            viewer: _sl.todayController.viewer,
            viewerId: auth.currentSession?.userId,
            onSelectIssue: (issue, _) => _openIssue(context, issue),
            onBack: () => setState(() {
              _barHidden = false;
              _activeScreen = _shortsIssues != null
                  ? ActiveScreen.galleryShorts
                  : ActiveScreen.main;
            }),
          ).withAutoHide(_onUserScroll),
          _floatingTabBar(context),
        ],
        ),
      );
    }

    // 7-1. 서브스크린: 갤러리 피드 세로 넘김 보기(쇼츠 버튼 배치).
    final shorts = _shortsIssues;
    if (_activeScreen == ActiveScreen.galleryShorts && shorts != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            GalleryShortsScreen(
              issues: shorts,
              initialIndex: _shortsIndex,
              reactionsController: _sl.reactionsController,
              viewerId: _sl.authController.currentSession?.userId,
              bottomInset: _barHidden
                  ? EselTabBar.bottomOf(context)
                  : EselTabBar.topOf(context) + 12,
              onPageChanged: (i) => _shortsIndex = i,
              onBack: _closeShorts,
              onOpenAuthor: _openAuthorShelf,
              onOpenIssue: (issue) => _openIssue(context, issue),
              onOpenColor: (color) {
                _sl.standController.selectTab(PaletteTab.colors);
                _sl.standController.select(color);
                _closeShorts();
              },
            ).withAutoHide(_onUserScroll),
            _floatingTabBar(context),
          ],
        ),
      );
    }

    // 8. 메인 탭 화면 + 하단 글라스 캡슐 메뉴 바
    return Scaffold(
      backgroundColor: EselTokens.paper,
      body: Stack(
        children: [
          _buildActiveTabScreen(context).withAutoHide(_onUserScroll),
          // 2026-12-03 5칸 탭바: 좌우 14, 화면 아래 26(홈 인디케이터가 더 높으면 그 위).
          // 옷 등록(만들기)은 전체 화면 편집기라 탭바를 숨긴다.
          if (_currentTab != AppTab.publish) _floatingTabBar(context),
        ],
      ),
    );
  }

  /// 탈퇴: 계정 기록을 지운 뒤 이 기기의 내 호·사진·내보낸 이미지까지 지운다.
  /// 화면 문구("모든 호와 데이터가 영구히 삭제")가 사실이 되게 한다.
  Future<void> _deleteAccount() async {
    final userId = _sl.authController.currentSession?.userId;
    await _sl.authController.deleteAccount();
    if (userId != null) {
      await _sl.localLibrary?.deleteOwnerData(userId);
      _sl.reactionsController.forgetOwner(userId);
    }
  }

  /// 갤러리 피드 칸을 누르면: 지금 갤러리에 보이는 캔버스를 세로로 넘겨 보는 화면.
  /// 미리보기(잠긴 색 방)면 보이는 석 장만 넘긴다.
  void _openShorts(PublicIssue issue) {
    final c = _sl.standController;
    var list = List<PublicIssue>.of(c.tiles);
    if (c.shelf?.isPreview == true) list = list.take(3).toList();
    var index = list.indexWhere((e) => e.id == issue.id);
    if (index < 0) {
      list = [issue];
      index = 0;
    }
    setState(() {
      _shortsIssues = list;
      _shortsIndex = index;
      _barHidden = false;
      _activeScreen = ActiveScreen.galleryShorts;
    });
  }

  void _closeShorts() => setState(() {
    _shortsIssues = null;
    _barHidden = false;
    _activeScreen = ActiveScreen.main;
    _currentTab = AppTab.stand;
  });

  /// 세로로 내리면(손가락을 위로) 탭바를 숨기고, 올리면 다시 보인다. 맨 위에서는 늘 보인다.
  bool _onUserScroll(UserScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    var hide = switch (n.direction) {
      ScrollDirection.reverse => true,
      ScrollDirection.forward => false,
      ScrollDirection.idle => _barHidden,
    };
    if (n.metrics.pixels <= n.metrics.minScrollExtent) hide = false;
    if (hide != _barHidden) setState(() => _barHidden = hide);
    return false;
  }

  /// 떠 있는 탭바. 숨을 때는 아래로 빠르게 빠지고, 나올 때는 탭바 점과 같은 스프링으로 올라온다.
  Widget _floatingTabBar(BuildContext context) {
    final calm = MediaQuery.disableAnimationsOf(context);
    final hidden = _barHidden;
    return Positioned(
      left: EselTabBar.side,
      right: EselTabBar.side,
      bottom: EselTabBar.bottomOf(context),
      child: IgnorePointer(
        ignoring: hidden,
        child: AnimatedSlide(
          offset: hidden ? const Offset(0, 1.6) : Offset.zero,
          duration: calm
              ? Duration.zero
              : Duration(milliseconds: hidden ? 240 : 420),
          curve: hidden ? const Cubic(0.4, 0, 1, 1) : EselTabBar.springTab,
          child: AnimatedOpacity(
            opacity: hidden ? 0 : 1,
            duration: calm
                ? Duration.zero
                : Duration(milliseconds: hidden ? 200 : 260),
            child: _buildTabBar(),
          ),
        ),
      ),
    );
  }

  /// 다른 사람의 스케치북으로. 내 이름을 누르면 내 스케치북으로 간다.
  void _openAuthorShelf(String ownerId) {
    setState(() {
      _barHidden = false;
      if (ownerId == _sl.authController.currentSession?.userId) {
        _activeScreen = ActiveScreen.main;
        _shortsIssues = null;
        _currentTab = AppTab.shelf;
      } else {
        _authorShelfOwnerId = ownerId;
        _activeScreen = ActiveScreen.authorShelf;
      }
    });
  }

  /// 자세히 보기(C3). 반응 숫자는 올린 본인에게만 보인다(P18).
  void _openIssue(BuildContext context, PublicIssue issue) {
    final session = _sl.authController.currentSession;
    // 내 캔버스이거나 로그인 전이면 신고·차단할 수 없어 ··· 버튼을 숨긴다(서버도 나 자신은 차단 404).
    final canModerate =
        session != null &&
        issue.ownerId != session.userId &&
        issue.masthead != session.masthead;
    IssueBottomSheet.show(
      context,
      issue: issue,
      isOwner: PrivacyRule.shouldExposeReactionCounts(
        viewerUserId: session?.userId,
        ownerUserId: issue.ownerId,
      ),
      readerMasthead: session?.masthead ?? '',
      reactionsController: _sl.reactionsController,
      onOpenAuthorShelf: () => _openAuthorShelf(issue.ownerId),
      onShare: () => _shareIssue(context, issue),
      onReport: canModerate
          ? () => ModerationSheet.show(
              context,
              authorMasthead: issue.masthead,
              onReport: () => _reportIssue(context, issue),
              onBlock: () => _blockAuthor(context, issue),
            )
          : null,
    );
  }

  /// 캔버스 신고(DEV-20). 사유를 고르는 시트를 열고, 서버가 접수한 뒤에만 시트 안에서 안내한다.
  /// 처리 주체·기준은 아직 정해지지 않아 "검토 후 조치" 같은 약속은 하지 않는다.
  /// 신고 뒤에도 보던 캔버스(자세히 보기)에 머문다.
  Future<void> _reportIssue(BuildContext context, PublicIssue issue) async {
    final source = _sl.reportsSource;
    await ReportSheet.show(
      context,
      authorMasthead: issue.masthead,
      successMessage: source.demo ? '시연 모드라 신고는 이 기기에만 담았어요.' : '신고를 접수했어요.',
      onSubmit: (reason, details) async {
        try {
          await source.reportIssue(issue.id, reason, details: details);
          return null;
        } catch (failure) {
          return reportFailureMessage(failure);
        }
      },
    );
  }

  /// 캔버스를 올린 사람 차단(DEV-20). 확인을 받고, 서버가 답한 뒤에만 차단됐다고 안내한다.
  /// 성공하면 열린 시트를 닫고 그 사람의 스케치북을 보고 있었다면 홈으로 돌아간다.
  /// 홈·팔레트는 [BlocksController.onChanged]가 다시 읽는다.
  Future<void> _blockAuthor(BuildContext context, PublicIssue issue) async {
    final masthead = issue.masthead;
    final demo = _sl.config.isMock;
    // 시트가 닫혀도 안내를 띄울 수 있게 기다리기 전에 잡아 둔다.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('$masthead 님을 차단할까요?'),
        content: Text(
          demo
              ? '시연 모드에서는 차단한 사람 목록에만 담고 홈·팔레트는 그대로예요.'
              : '$masthead 님의 캔버스와 한 줄이 내 홈·팔레트·스케치북에 보이지 않아요. 설정 > 차단한 사람에서 언제든 풀 수 있어요.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('취소'),
          ),
          TextButton(
            key: const Key('block-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('차단'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final error = await _sl.blocksController.block(masthead);
    if (!mounted) return;
    if (error == null) {
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
      if (_activeScreen == ActiveScreen.authorShelf &&
          _authorShelfOwnerId == issue.ownerId) {
        setState(() => _activeScreen = ActiveScreen.main);
      }
    }
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error ?? '$masthead 님을 차단했어요.')));
  }

  void _editDeviceDraft(BuildContext context, CoverDraft draft) {
    final account = _sl.authController.currentSession;
    if (account == null ||
        draft.ownerId != account.userId ||
        draft.issueNumber != 0) {
      return;
    }
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (editorContext) => CoverEditorScreen(
          localDemo: _sl.config.isMock,
          library: _sl.localLibrary!,
          initial: draft,
          candidates: _sl.todayController.candidates,
          onClose: () => Navigator.pop(editorContext),
          onPublish: (value) async {
            await _sl.todayController.publish(value);
            _sl.feedController.load();
            _sl.magazineController.clear();
            if (editorContext.mounted) Navigator.pop(editorContext);
          },
        ),
      ),
    );
  }

  void _shareIssue(BuildContext context, PublicIssue issue) => ShareSheet.show(
    context,
    issueId: issue.id,
    masthead: issue.masthead,
    issueNumber: issue.issueLabel,
  );
  Widget _buildActiveTabScreen(BuildContext context) {
    final session = _sl.authController.currentSession!;
    final today = _sl.todayController;

    switch (_currentTab) {
      case AppTab.feed:
        return FeedScreen(
          feedController: _sl.feedController,
          reactionsController: _sl.reactionsController,
          viewer: today.viewer,
          onOpenAuthorShelf: _openAuthorShelf,
          onOpenIssue: (issue) => _openIssue(context, issue),
          onOpenStand: (color) {
            _sl.standController.selectTab(PaletteTab.colors);
            _sl.standController.select(color);
            setState(() => _currentTab = AppTab.stand);
          },
          onMakeTodayIssue: () => setState(() => _currentTab = AppTab.publish),
          // 주제·전시는 아직 이 기기 안의 기능이라 목업 모드에서만 카드를 낸다.
          challenge: _sl.config.isMock
              ? FeedFeature(
                  eyebrow: '이번 주 주제',
                  title: StyleChallenge.forWeek(today.viewer.today).first.topic,
                  sub: '서울 월~일 · 오늘 후보 색과 함께, 새 옷 없이도',
                  onTap: () =>
                      setState(() => _activeScreen = ActiveScreen.challenges),
                )
              : null,
          collection: _sl.config.isMock
              ? FeedFeature(
                  eyebrow: '이번 주의 전시',
                  title: '고른 이유가 있는 캔버스',
                  sub: '오늘 · 이번 주 · 이달 · 순위나 숫자 없이',
                  onTap: () =>
                      setState(() => _activeScreen = ActiveScreen.collections),
                )
              : null,
        );

      case AppTab.stand:
        _sl.standController.preferredColor = today.myColor;
        _sl.standController.subscriptions =
            _sl.reactionsController.subscribedOwnerIds;
        // 이번 주 주제·전시는 팔레트에서 빠지고 홈 피드 카드로 간다(10-18).
        return StandScreen(
          controller: _sl.standController,
          viewer: today.viewer,
          viewerId: session.userId,
          onMakeTodayIssue: () => setState(() => _currentTab = AppTab.publish),
          onSelectCover: _openShorts,
          onOpenColorChange: () => setState(() => _currentTab = AppTab.color),
        );

      case AppTab.publish:
        if (!_sl.localLibrary!.available) {
          return const Scaffold(
            body: SafeArea(
              child: Center(
                child: Text('기기 보관함을 다시 읽은 뒤 편집해 주세요. 기존 자료는 보존되어 있어요.'),
              ),
            ),
          );
        }
        return PublishScreen(
          localDemo: _sl.config.isMock,
          challengeId: _pendingChallenge?.id,
          previousIssueId: _previousIssueId,
          library: _sl.localLibrary!,
          ownerId: session.userId,
          masthead: session.masthead,
          currentIssueCount: _issueCount,
          hasPublishedToday: _hasPublishedToday,
          candidates: today.candidates,
          publish: today.publish,
          onPublishSuccess: (_) => _closeContentEditor(published: true),
          onClose: _closeContentEditor,
        );

      case AppTab.color:
        return ColorScreen(
          candidates: today.candidates,
          selected: today.myColor,
          locked: today.hasPublishedToday,
          onChoose: (color) => setState(() => today.pick(color)),
        );

      case AppTab.shelf:
        return ShelfScreen(
          key: ValueKey('my-shelf-$_shelfFocusId'),
          focusIssueId: _shelfFocusId,
          ownerId: session.userId,
          masthead: session.masthead,
          isOwner: true,
          onShareIssue: (issue) => _shareIssue(context, issue),
          controller: _sl.magazineController,
          reactionsController: _sl.reactionsController,
          viewer: today.viewer,
          viewerId: session.userId,
          // 내 캔버스 세로 목록에서 누르면 자세히 보기(반응 숫자는 나만, P18).
          onSelectIssue: (issue, _) => _openIssue(context, issue),
          onBack: () => setState(() => _currentTab = AppTab.me),
        );

      case AppTab.me:
        return MyPageScreen(
          ownerId: session.userId,
          masthead: session.masthead,
          controller: _sl.magazineController,
          reactionsController: _sl.reactionsController,
          viewer: today.viewer,
          avatar: _buildMyAvatar(size: 80),
          todayColor: today.myColor,
          publishedToday: today.hasPublishedToday,
          // 전체 친구 수를 알 때만 숫자를 보인다(목록을 끝까지 받았을 때).
          friendCount: _sl.friendsController.knownFriendCount,
          friendsLabel: _sl.config.isMock ? '친구 · 트윈' : '친구',
          // 서버 모드는 내 전체 구독 수를 아직 받지 않는다. 방문한 스케치북으로만 채운 숫자는 숨긴다.
          subscriptionCount: _sl.config.isMock
              ? _sl.reactionsController.subscribedOwnerIds.length
              : null,
          savedBio: _sl.profileBioController?.bio,
          monthRecords: _sl.recordsSource.month,
          initialTab: _myTab,
          onTabChanged: (tab) => _myTab = tab,
          savedIssues: _sl.config.isMock
              ? () => _demoSaved(today.viewer)
              : null,
          scraps: _sl.scrapsController,
          onOpenCanvas: (issue) => setState(() {
            _shelfFocusId = issue.id;
            _currentTab = AppTab.shelf;
          }),
          onOpenSaved: (issue) => _openIssue(context, issue),
          onMakeToday: () => setState(() => _currentTab = AppTab.publish),
          onChooseColor: () => setState(() => _currentTab = AppTab.color),
          onOpenRecords: () =>
              setState(() => _activeScreen = ActiveScreen.records),
          onOpenSubscriptions: () {
            _sl.standController.selectTab(PaletteTab.subscriptions);
            setState(() => _currentTab = AppTab.stand);
          },
          onOpenFriends: () =>
              setState(() => _activeScreen = ActiveScreen.friends),
          onEditProfile: () => setState(() {
            _settingsProfile = true;
            _activeScreen = ActiveScreen.settings;
          }),
          onShare: () => _shareSketchbook(context),
          onOpenSettings: () => setState(() {
            _settingsProfile = false;
            _activeScreen = ActiveScreen.settings;
          }),
        );
    }
  }

  /// 목업 모드 저장함: 최근 2주 예시 캔버스 중 내가 저장했고 지금 볼 수 있는 것(P01).
  /// 서버 모드는 [ServiceLocator.scrapsController]가 GET /me/scraps를 읽는다(DEV-14).
  List<PublicIssue> _demoSaved(SameColorViewer viewer) => [
    for (var back = 0; back < 14; back++)
      for (final issue in DemoIssueCatalog.issuesOn(
        viewer.today.addDays(-back),
        today: viewer.today,
      ))
        if (_sl.reactionsController.isScrapped(issue.id) &&
            SameColorRule.accessFor(
                  color: issue.color,
                  date: issue.date,
                  viewer: viewer,
                ) ==
                SameColorRoomAccess.open)
          issue,
  ];

  /// 내 스케치북 공유. 스케치북 공개 링크가 아직 없어서 가장 최근 캔버스를 공유한다.
  void _shareSketchbook(BuildContext context) {
    final latest = _sl.magazineController.profile?.issues.firstOrNull;
    if (latest == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('캔버스를 올리면 스케치북을 공유할 수 있어요.')),
      );
      return;
    }
    _shareIssue(context, latest);
  }

  void _closeContentEditor({bool published = false}) {
    if (published) {
      _sl.feedController.load();
      _sl.magazineController.clear();
    }
    setState(() {
      _activeScreen = _pendingChallenge == null
          ? ActiveScreen.main
          : ActiveScreen.challenges;
      _currentTab = _pendingChallenge != null || published
          ? AppTab.me
          : AppTab.feed;
      _pendingChallenge = null;
      _previousIssueId = null;
    });
  }

  /// 2026-12-03 5칸 탭바: 홈 · 갤러리 피드 · 옷 등록 · 색상 변경 · 내 정보.
  /// 남의 스케치북처럼 탭 밖 화면에서는 점을 숨긴다.
  Widget _buildTabBar() {
    final index = _activeScreen == ActiveScreen.galleryShorts
        ? 1
        : _activeScreen != ActiveScreen.main
        ? null
        : switch (_currentTab) {
            AppTab.feed => 0,
            AppTab.stand => 1,
            AppTab.publish => 2,
            AppTab.color => 3,
            AppTab.me || AppTab.shelf => 4,
          };
    return EselTabBar(
      activeIndex: index,
      accent: EselTheme.markOf(_sl.todayController.myColor),
      onTap: _onTab,
    );
  }

  static const List<AppTab> _tabOrder = [
    AppTab.feed,
    AppTab.stand,
    AppTab.publish,
    AppTab.color,
    AppTab.me,
  ];

  void _onTab(int index) {
    final tab = _tabOrder[index];
    if ((tab == AppTab.publish || tab == AppTab.me) &&
        !_sl.authController.isAuthenticated) {
      _openLoginSheet(
        ctx: context,
        destination: tab == AppTab.publish ? 'publish' : 'me',
      );
      return;
    }
    setState(() {
      _activeScreen = ActiveScreen.main;
      _shortsIssues = null;
      _barHidden = false;
      _currentTab = tab;
    });
  }

  /// 내 아바타: 최근 호 사진에서 얼굴이 원을 채우게. 호가 없으면 사인 첫 글자.
  Widget _buildMyAvatar({double size = 34}) {
    final session = _sl.authController.currentSession;
    final latest = _sl.todayController.issues.firstOrNull;
    final masthead = session?.masthead ?? '';
    if (latest != null && latest.photoPath.isNotEmpty) {
      return FaceAvatar(
        image: localPhotoProvider(latest.photoPath),
        face: FaceBox(latest.faceX, latest.faceY, latest.faceWidth),
        size: size,
      );
    }
    // 아바타는 장식이다. 이름은 버튼 라벨("스케치북")로 읽힌다.
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: EselColors.photo,
          shape: BoxShape.circle,
        ),
        child: Text(
          masthead.isEmpty ? 'E' : masthead[0].toUpperCase(),
          style: EselTypography.name(fontSize: size * 0.59),
        ),
      ),
    );
  }
}

extension on Widget {
  /// 이 화면의 세로 스크롤을 탭바 숨김에 알린다.
  Widget withAutoHide(bool Function(UserScrollNotification) onScroll) =>
      NotificationListener<UserScrollNotification>(onNotification: onScroll, child: this);
}
