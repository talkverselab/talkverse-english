import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../services/script_sync.dart';
import 'embed_env.dart';

/// 화면 언어(설명 언어) — 출시국에서 쓰는 말 가운데 고른다(2026-12-03, 베트남어앱 `ui_lang.dart` 를 옮김).
/// 처음 열 때 고르고 「나 → 화면 언어」에서 바꾼다. 원문은 한국어이고 번역 묶음 `assets/data/i18n/<코드>.json` 의
/// `s` 가 「한국어 문장 → 그 언어 문장」 표다. 묶음은 서버 원고(ScriptSync)로도 받아 새 빌드 없이 고칠 수 있다.
/// 묶음에 없는 문장은 한국어 그대로 나온다. 이 앱이 가르치는 말(영어)은 목록에 없다.
/// 화면 문구는 모두 `tr()`·`trf()`(l10n.dart)를 거친다 — 새 문구를 쓰면 `tools/i18n/extract_ui.py` 부터 다시.
class UiLang {
  UiLang._();

  /// (코드, 그 언어로 쓴 이름, 한국어 이름)
  static const langs = <(String, String, String)>[
    ('ko', '한국어', '한국어'),
    ('ja', '日本語', '일본어'),
    ('zh-Hant', '繁體中文', '중국어 번체'),
    ('vi', 'Tiếng Việt', '베트남어'),
    ('th', 'ไทย', '태국어'),
    ('id', 'Bahasa Indonesia', '인도네시아어'),
    ('ms', 'Bahasa Melayu', '말레이어'),
    ('fil', 'Filipino', '필리핀어'),
    ('my', 'မြန်မာ', '미얀마어'),
    ('km', 'ខ្មែរ', '크메르어'),
    ('lo', 'ລາວ', '라오어'),
    ('hi', 'हिन्दी', '힌디어'),
    ('uz', 'Oʻzbekcha', '우즈베크어'),
    ('kk', 'Қазақша', '카자흐어'),
    ('mn', 'Монгол', '몽골어'),
    ('es', 'Español', '스페인어'),
    ('pt', 'Português', '포르투갈어'),
    ('de', 'Deutsch', '독일어'),
    ('fr', 'Français', '프랑스어'),
    ('it', 'Italiano', '이탈리아어'),
    ('nl', 'Nederlands', '네덜란드어'),
    // 사용자 12-13 추가 8개(한국어앱 ui-lang-8 과 같은 차례)
    ('zh-Hans', '简体中文', '중국어 간체'),
    ('ru', 'Русский', '러시아어'),
    ('tr', 'Türkçe', '튀르키예어'),
    ('pl', 'Polski', '폴란드어'),
    ('hu', 'Magyar', '헝가리어'),
    ('el', 'Ελληνικά', '그리스어'),
    ('ar', 'العربية', '아랍어'),
    ('fa', 'فارسی', '페르시아어'),
  ];

  /// 오른쪽에서 왼쪽으로 쓰는 말(아랍어·페르시아어) — 앱 틀(embed.dart)이 화면 전체를 RTL 로 그린다.
  static bool isRtl(String c) => c == 'ar' || c == 'fa';
  static bool get rtl => isRtl(code);

  static String code = 'ko';
  static bool chosen = false;

  /// 단독 앱을 처음 열 때 고르기 화면을 먼저 보일지 — `embedInit(standalone: true)` 가 켠다(통합 앱·테스트에서는 끔).
  static bool askFirst = false;

  /// 바뀌면 앱 전체를 다시 그린다(embed.dart 가 듣는다).
  static final ValueNotifier<String> notifier = ValueNotifier<String>('ko');

  /// 뜻풀이 묶음을 새로 받아 읽을 때마다 오른다 — 이미 떠 있는 화면(홈)이 듣고 다시 그린다.
  /// 대사·낱말 밑 한국어 뜻풀이 줄을 보일지 — 영어 화면에서는 숨긴다(uk 3차 리뷰 ②: 영어 화면에 한국어 줄이 남지 않게). 다른 화면 언어는 번역된 뜻풀이.
  static bool get gloss => code != 'en';

  static final ValueNotifier<int> contentRev = ValueNotifier<int>(0);

  static const _key = '${storePrefix}ui_lang';
  static Map<String, String> _s = const {};
  static Map<String, String> _w = const {}; // 화면 문구와 열쇠가 겹치는 낱말 뜻(묶음의 "c" 칸)
  static final _hangul = RegExp('[가-힣ㄱ-ㅎ]');

  static String nameOf(String c) => c == 'en' ? 'English' : langs.firstWhere((l) => l.$1 == c, orElse: () => langs.first).$2;

  /// 영어 화면 문구 — 고르기 목록에는 없다(가르치는 말). 통합 앱 안에서 고른 적이 없고 기기 언어가 영어면 메뉴만 영어로
  /// 따라간다(심사자가 영어 화면으로 들어와도 읽을 수 있게, uk 2026-12-08). 뜻풀이는 영어로 옮기지 않아 한국어 그대로.
  static bool _followEnglish() => embedded && PlatformDispatcher.instance.locale.languageCode == 'en';

  static Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    var c = p.getString(_key);
    if (c == 'zh') c = 'zh-Hans'; // 옛 「中文」(간체) 값 → 간체(12-13)
    chosen = c != null;
    if (c != null && langs.any((l) => l.$1 == c)) {
      code = c;
      await _load();
    } else if (c == null && _followEnglish()) {
      code = 'en';
      await _load();
    }
    notifier.value = code;
  }

  /// 단독 앱 첫 실행: 고르기 전에 뜨는 내려받기 화면을 기기 언어로 보인다(고른 것으로 저장하지는 않는다).
  /// 기기가 영어면 영어 화면 문구, 목록에 있는 말이면 그 말, 아니면 한국어.
  static Future<void> previewDevice() async {
    if (chosen) return;
    final c = PlatformDispatcher.instance.locale.languageCode == 'en' ? 'en' : guess();
    if (c == code) return;
    code = c;
    await _load(fetch: false);
    notifier.value = code;
  }

  /// 기기 언어에서 짐작한 첫 제안(목록에 없는 말이면 한국어).
  static String guess() {
    final l = PlatformDispatcher.instance.locale;
    // 중국어: 간체(글자 표시 Hans, 또는 표시가 없고 본토·싱가포르·말레이시아) / 그 밖은 번체(대만·홍콩·마카오)
    if (l.languageCode == 'zh') {
      return l.scriptCode == 'Hans' || (l.scriptCode == null && const {'CN', 'SG', 'MY'}.contains(l.countryCode)) ? 'zh-Hans' : 'zh-Hant';
    }
    if (l.languageCode == 'tl') return 'fil';
    return langs.any((x) => x.$1 == l.languageCode) ? l.languageCode : 'ko';
  }

  static Future<void> set(String c) async {
    code = c;
    chosen = true;
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, c);
    await _load();
    notifier.value = c;
  }

  static Future<void> _load({bool fetch = true}) async {
    _s = const {};
    _w = const {};
    if (code == 'ko') return;
    final s = <String, String>{};
    var w = const <String, String>{};
    // 화면 문구 묶음(앱 안 + 서버 원고) → 학습 자료 뜻풀이 묶음(기기에 받아 둔 것, 고른 언어 것만)
    try {
      s.addAll(parse(await ScriptSync.instance.load('i18n/$code.json')));
    } catch (_) {/* 묶음이 없으면 한국어 그대로 */}
    try {
      final f = await _contentFile(code);
      if (f.existsSync()) {
        final text = await f.readAsString();
        w = parse(text, 'c');
        final ui = Map<String, String>.of(s);
        s..addAll(parse(text))..addAll({for (final e in ui.entries) if (w.containsKey(e.key)) e.key: e.value});
      }
    } catch (_) {}
    _s = s;
    _w = w;
    // 영어 화면도 받는다 — 회화 제목·줄거리만 영어로(대사 뜻·메모·낱말 뜻은 한국어 그대로).
    if (fetch && !Platform.environment.containsKey('FLUTTER_TEST')) _fetchContent(code).ignore();
  }

  /// 학습 자료 뜻풀이 묶음(문장 뜻·낱말 뜻) — 크므로 고른 언어 것만, 서버 자리 `script/en/i18n_content/<코드>.json` 에서 받는다
  /// (`tools/i18n/pack_content.py --upload`). 서버 파일이 바뀌면(ETag) 다시 받아 다음 화면부터 쓴다. 형식은 화면 문구 묶음과 같다.
  static Future<File> _contentFile(String c) async => File('${await dataDir()}/i18n_content_$c.json');

  static Future<void> _fetchContent(String c) async {
    try {
      final p = await SharedPreferences.getInstance();
      final tagKey = '${storePrefix}i18n_content_etag_$c';
      final f = await _contentFile(c);
      final r = await http.get(
        Uri.parse('https://auth.talkverse.uk/art/script/en/i18n_content/$c.json'),
        headers: {if (f.existsSync() && p.getString(tagKey) != null) 'If-None-Match': p.getString(tagKey)!},
      ).timeout(const Duration(seconds: 40));
      if (r.statusCode != 200) return;
      parse(utf8.decode(r.bodyBytes)); // 깨진 것은 쓰지 않는다
      await f.writeAsBytes(r.bodyBytes, flush: true);
      final tag = r.headers['etag'];
      if (tag != null) await p.setString(tagKey, tag);
      if (c == code) {
        await _load(fetch: false);
        contentRev.value++; // 떠 있는 홈이 새 뜻풀이로 다시 그리게
      }
    } catch (_) {/* 없거나 끊기면 다음에 */}
  }

  @visibleForTesting
  static Map<String, String> parse(String text, [String part = 's']) => {
        for (final e in ((json.decode(text) as Map<String, dynamic>)[part] as Map<String, dynamic>? ?? const {}).entries)
          if (e.value is String && (e.value as String).isNotEmpty) e.key: e.value as String,
      };

  @visibleForTesting
  static void debugSet(String c, Map<String, String> s, [Map<String, String> w = const {}]) {
    code = c;
    _s = s;
    _w = w;
  }

  /// 한국어 문장을 고른 화면 언어로. 표에 없으면 그대로.
  static String tr(String ko) {
    if (code == 'ko' || ko.isEmpty || !_hangul.hasMatch(ko)) return ko;
    final hit = _s[ko];
    if (hit != null) return hit;
    final t = ko.trim();
    final h2 = t.length != ko.length ? _s[t] : null;
    return h2 == null ? ko : ko.replaceFirst(t, h2);
  }

  /// 낱말 뜻 — 화면 문구와 한국어가 같은 낱말(「나」·「강」 등)은 낱말 뜻 칸을 먼저 본다.
  static String trWord(String ko) => code == 'ko' ? ko : (_w[ko] ?? _w[ko.trim()] ?? tr(ko));
}
