import 'dart:io';

import 'package:flutter/material.dart';

import 'core/app_flavor.dart';
import 'core/display_feature_inset.dart';
import 'core/embed_env.dart';
import 'core/l10n.dart';
import 'core/review_build.dart';
import 'core/theme.dart';
import 'core/ui_lang.dart';
import 'screens/main_screen.dart';
import 'screens/sync_screen.dart';
import 'screens/ui_lang_select_screen.dart';
import 'services/achievement_service.dart';
import 'services/content_sync.dart';
import 'services/data_version.dart';
import 'services/learner_prefs.dart';
import 'services/script_sync.dart';
import 'services/tts_service.dart';
import 'services/curriculum_plan.dart';
import 'services/entitlement.dart';
import 'services/purchase.dart';
import 'services/usage.dart';
import 'toeic/toeic_home.dart';
import 'widgets/stress_text.dart';

export 'core/embed_env.dart' show embedded;

/// 통합 앱(Talkverse) 연결점 — 2026-11-09 `~/talkverse/talkverse-app/EMBED_GUIDE.md`(일본어앱 d0da8b6 와 같은 틀).
/// 단독 앱 `main()` 도 이 두 함수를 쓴다: `await embedInit(standalone: true)` → `runApp(embedApp(...))`.
/// 통합 앱: `await embedInit()` → 이 언어 화면을 열 때 `embedApp(onSwitchLanguage: …)`. 통합 앱에서는 영어(english) 화면만 쓴다.

bool _inited = false;
bool _syncFirst = false;

/// 「다른 언어 배우기」 — 통합 앱이 넘긴 콜백(없으면 메뉴를 안 보인다).
VoidCallback? switchLanguage;

/// 초기화 전부(화면 방향·runApp 제외). 여러 번 불러도 한 번만 한다.
Future<void> embedInit({bool standalone = false}) async {
  if (_inited) return;
  _inited = true;
  embedded = !standalone;
  WidgetsFlutterBinding.ensureInitialized();
  // 준비 작업 하나가 실패해도 시작 화면에 멈추지 않고 기본값으로 연다(외부 리뷰 12-13)
  Future<void> safe(String what, Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      debugPrint('embedInit: $what failed $e');
    }
  }
  await safe('learner', LearnerPrefs.load);
  await safe('stress', StressPrefs.load);
  await safe('accent', AccentPrefs.load);
  await safe('achievement', AchievementService.instance.load);
  AppPauseAudio.install();
  // 이용권(PAYWALL_SPEC): 기기 저장 읽기 + 스토어 상품·복원 조회는 뒤에서(시작을 막지 않음). 통합 앱은 공용 결제가 스트림을 듣는다.
  if (Entitlement.sells) {
    Purchase.ownStream = standalone;
    Purchase.configure();
    Usage.init().ignore(); // 화면 열람 기록(USAGE_LOG) — 실패해도 앱에는 영향 없음
    CurriculumPlan.instance.ensureLoaded(); // 잠금 값(단계 free·freeSenseLevels)
  }
  await safe('dataVersion', DataVersion.applyIfChanged); // 데이터 업데이트 번호(version.json db)가 바뀌면 기기 캐시 갱신
  // 회화 원고는 켤 때마다 무조건 서버 판을 확인해 받는다 — 그림·음성 내려받기와 따로(일본어앱 빌드 114와 같음, 2026-11-18).
  // 느린 망에서는 startupWait 까지만 기다리고 앱을 연다(받기는 뒤에서 이어지고, 끝나면 회화 목록을 다시 읽는다).
  try {
    await ScriptSync.instance.refresh().timeout(ScriptSync.startupWait);
  } catch (_) {}
  // 화면 언어(번역 묶음은 서버 원고에서도 오므로 원고 확인 뒤에 읽는다). 단독 앱은 처음 열 때 고르기 화면부터.
  await safe('uiLang', UiLang.init);
  UiLang.askFirst = standalone;
  if (standalone && !Platform.environment.containsKey('FLUTTER_TEST')) await safe('preview', UiLang.previewDevice);
  // 그림(장면 컷·단어 그림) 기기 내려받기: 버전이 다르면 로딩 화면에서 받고 시작(2026-11-04)
  final v = WidgetsBinding.instance.platformDispatcher.views.first;
  final wide = v.physicalSize.shortestSide / v.devicePixelRatio >= 600;
  // 그림 목록 확인은 10초까지만 기다린다(못 받으면 내려받기 화면 없이 연다 — 받기는 다음 실행에)
  try {
    _syncFirst = await ContentSync.instance.init(large: wide).timeout(const Duration(seconds: 10));
  } catch (e) {
    debugPrint('embedInit: ContentSync $e');
    _syncFirst = false;
  }
}

/// runApp 에 넘기는 위젯. [onSwitchLanguage] 가 있으면 프로필 맨 위에 「다른 언어 배우기」.
/// [onOrientation] = 단독 앱이 화면 방향을 다시 계산할 때(통합 앱은 넘기지 않는다).
Widget embedApp({VoidCallback? onSwitchLanguage, void Function(double shortest)? onOrientation}) {
  switchLanguage = onSwitchLanguage;
  return EnglishUniverseApp(syncFirst: _syncFirst, onOrientation: onOrientation);
}

class EnglishUniverseApp extends StatefulWidget {
  final bool syncFirst;
  final void Function(double shortest)? onOrientation;
  const EnglishUniverseApp({super.key, this.syncFirst = false, this.onOrientation});

  @override
  State<EnglishUniverseApp> createState() => _EnglishUniverseAppState();
}

class _EnglishUniverseAppState extends State<EnglishUniverseApp> {
  bool get syncFirst => widget.syncFirst;
  void Function(double shortest)? get onOrientation => widget.onOrientation;
  bool _synced = false; // 그림 받기 화면은 한 번만(화면 언어를 바꿔 앱을 다시 그려도 다시 받지 않는다)

  @override
  void initState() {
    super.initState();
    UiLang.notifier.addListener(_relang);
  }

  @override
  void dispose() {
    UiLang.notifier.removeListener(_relang);
    super.dispose();
  }

  void _relang() => setState(() {});

  /// 앱내앱(2026-11-08): 빌드된 앱(--dart-define=APP)에 따라 첫 화면이 다르다. 통합 앱에서는 english.
  static Widget get _home => switch (embedded ? AppFlavor.english : AppFlavor.current) {
        AppFlavor.english => const MainScreen(),
        AppFlavor.toeic || AppFlavor.toeicSpeaking || AppFlavor.opic => const ToeicHome(),
      };

  @override
  Widget build(BuildContext context) {
    // 첫 실행 순서(공통 2026-12-08): 내려받기 → 화면 언어 고르기 → 홈. 고르면 앱이 다시 그려지며(key) 홈으로 간다.
    Widget first() => UiLang.askFirst && !UiLang.chosen ? UiLangSelectScreen(onDone: () => setState(() {})) : _home;
    final home = syncFirst && !_synced ? SyncScreen(next: Builder(builder: (_) { _synced = true; return first(); })) : first();
    return MaterialApp(
      key: ValueKey('app-${UiLang.code}-${UiLang.chosen}'), // 화면 언어가 바뀌면 처음부터 다시 그린다
      title: tr(AppFlavor.current.nameKo),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.light,
      home: home,
      // 아이폰 Dynamic Type·갤럭시 글자 크기 설정이 커도 타일이 깨지지 않게 1.2배까지만
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        if (onOrientation != null) WidgetsBinding.instance.addPostFrameCallback((_) => onOrientation!(mq.size.shortestSide));
        final body = MediaQuery(
          data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.2)),
          // 두 화면 기기(듀오)·좌우 시스템 여백 — 모든 화면 공통 여백(외부 리뷰 12-13, ja·vi 와 같은 틀)
          // 아랍어·페르시아어 화면은 오른쪽에서 왼쪽으로(12-13) — 대화상자·메뉴도 이 아래라 함께 바뀐다
          child: Directionality(
            textDirection: UiLang.rtl ? TextDirection.rtl : TextDirection.ltr,
            child: DisplayFeatureInset(child: child ?? const SizedBox.shrink()),
          ),
        );
        // 리뷰 전용 빌드(이용권 없이 전부 열림)는 늘 띠로 알린다
        return kReviewOpen ? Banner(message: '리뷰용', location: BannerLocation.topEnd, color: const Color(0xFFD32F2F), child: body) : body;
      },
    );
  }
}
