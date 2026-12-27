import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../core/app_flavor.dart';
import '../core/l10n.dart';
import '../usage_log.dart';
import 'account.dart';
import 'l0_audio.dart';
import 'tts_service.dart';

/// 화면 열람 기록(~/talkverse/_shared/talkverse_usage/USAGE_LOG.md) — 독일어앱 71076b4 를 옮김(2026-12-01).
/// 학습 화면 한 단위를 열 때 한 줄. 화면 ID 는 `tools/usage_catalog_en.py` 가 내보내는 목록(tool/usage_catalog.json)과 글자까지 같아야 한다.
///   회화 편 = 편 id(r1_culture_a1) · 언어감각 = sense/<회 id> · 자주 쓰는 문장 = l0/day<일차>
/// 로그인한 사람만 기록한다(usage_log 방침) — 로그인 전에 연 화면은 쌓지도 보내지도 않는다. 로그아웃·탈퇴하면 못 보낸 기록을 지운다.
class Usage {
  Usage._();

  static const lang = 'en';

  /// 이용권 사는 화면에 쓰는 한 줄 — 30% 문구는 쓰지 않는다(앱 안 결제 환불은 스토어가 정함, 사용자 확정 2026-11-28).
  static String get storeRefundLine => tr('환불은 구입한 스토어의 정책에 따릅니다.');

  /// 로그인한 사람의 이용 기록을 모으므로 함께 보이는 한 줄(USAGE_LOG §7, 사용자 확정 2026-11-28).
  static String get storeRecordLine => tr('환불 심사 때 이용 기록이 스토어에 제공될 수 있습니다.');

  static bool get records => AppFlavor.current == AppFlavor.english;
  static bool _on = false;

  /// 앱 시작 때 한 번. 영어앱만 기록한다(토익 등은 화면 목록이 서버에 없다).
  static Future<void> init() async {
    if (_on || !records) return;
    _on = true;
    WidgetsBinding.instance.addObserver(_Flush());
    int? build;
    try {
      build = int.tryParse((await PackageInfo.fromPlatform()).buildNumber);
    } catch (_) {}
    UsageLog.init(lang: lang, token: Account.accessToken, appBuild: build);
  }

  static void dialogue(String id) => _view(id);
  static void sense(String lessonId) => _view('sense/$lessonId');
  static void l0Day(int day) => _view('l0/day$day');
  static void _view(String page) {
    if (_on) UsageLog.view(page);
  }
}

/// 「프로필」 열람률 — 유료 화면 중 연 수 / 전체. 못 받으면 null(표시하지 않는다).
class UsageSummary {
  final int viewed, total;
  const UsageSummary(this.viewed, this.total);
  int get pct => total == 0 ? 0 : (viewed * 100 / total).floor();

  static Future<UsageSummary?> fetch({http.Client? client}) async {
    if (!Usage.records) return null;
    try {
      final at = await Account.accessToken();
      if (at == null) return null;
      final uri = Uri.parse('${Account.base}/v1/usage/summary?lang=${Usage.lang}'), headers = {'Authorization': 'Bearer $at'};
      final r = await (client?.get(uri, headers: headers) ?? http.get(uri, headers: headers)).timeout(const Duration(seconds: 8));
      return r.statusCode == 200 ? parse(jsonDecode(r.body) as Map<String, dynamic>) : null;
    } catch (_) {
      return null;
    }
  }

  /// 유료(pro) 칸만 센다 — 영어앱에는 시험(exam) 화면이 없다.
  static UsageSummary parse(Map<String, dynamic> j) {
    var v = 0, t = 0;
    for (final m in (j['tiers'] as List? ?? const []).cast<Map>()) {
      if (m['tier'] != 'pro') continue;
      v += (m['viewed'] as num?)?.toInt() ?? 0;
      t += (m['total'] as num?)?.toInt() ?? 0;
    }
    return UsageSummary(v, t);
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
