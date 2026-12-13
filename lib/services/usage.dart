import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/l10n.dart';
import '../usage_log.dart';
import 'entitlement.dart';
import 'l0_audio.dart';
import 'tts_service.dart';

/// 화면 열람 기록(~/talkverse/_shared/talkverse_usage/USAGE_LOG.md) — 독일어앱 71076b4 를 옮김(2026-12-01).
/// 학습 화면 한 단위를 열 때 한 줄. 화면 ID 는 `tools/usage_catalog_en.py` 가 내보내는 목록(tool/usage_catalog.json)과 글자까지 같아야 한다.
///   회화 편 = 편 id(r1_culture_a1) · 언어감각 = sense/<회 id> · 자주 쓰는 문장 = l0/day<일차>
/// 영어앱에는 아직 로그인이 없다 — [token] 이 없으면 기기에 모아 두고(최대 2,000건), 로그인이 생겨 [token] 을 넣으면 그때 보낸다.
/// 「내 정보」 열람률도 로그인이 있어야 서버가 답하므로 로그인을 붙일 때 함께 넣는다.
class Usage {
  Usage._();

  static const lang = 'en';
  static Future<String?> Function()? token;

  /// 이용권 사는 화면에 쓰는 한 줄 — 30% 문구는 쓰지 않는다(앱 안 결제 환불은 스토어가 정함, 사용자 확정 2026-11-28).
  /// 영어앱은 로그인이 없어 이용 기록을 보내지 않으므로(usage_log 방침: 로그인한 경우에만) 「이용 기록 제공」 문구는 뺐다(외부 리뷰 12-13).
  static String get storeRefundLine => tr('환불은 구입한 스토어의 정책에 따릅니다.');

  static bool _on = false;

  /// 앱 시작 때 한 번. 이용권을 파는 앱(영어)만 기록한다.
  static Future<void> init() async {
    if (_on || !Entitlement.sells) return;
    _on = true;
    WidgetsBinding.instance.addObserver(_Flush());
    int? build;
    try {
      build = int.tryParse((await PackageInfo.fromPlatform()).buildNumber);
    } catch (_) {}
    UsageLog.init(lang: lang, token: () async => await token?.call(), appBuild: build);
  }

  static void dialogue(String id) => _view(id);
  static void sense(String lessonId) => _view('sense/$lessonId');
  static void l0Day(int day) => _view('l0/day$day');
  static void _view(String page) {
    if (_on) UsageLog.view(page);
  }
}

class _Flush with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) UsageLog.flush();
  }
}

/// 앱이 뒤로 가면 소리(회화 녹음·기기 음성·자주 쓰는 문장 음성)를 멈춘다(외부 리뷰 12-13). 영상은 LessonVideo 가 스스로 멈춘다.
class AppPauseAudio with WidgetsBindingObserver {
  static bool _on = false;
  static void install() {
    if (_on) return;
    _on = true;
    WidgetsBinding.instance.addObserver(AppPauseAudio());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      L0Audio.stop().ignore();
      TtsService.instance.stop().ignore();
    }
  }
}
