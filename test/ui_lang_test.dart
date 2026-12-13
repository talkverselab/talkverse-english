import 'dart:convert';
import 'dart:io';

import 'package:english_universe/core/l10n.dart';
import 'package:english_universe/core/ui_lang.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => UiLang.debugSet('ko', const {}));

  test('화면 언어 — 한국어면 그대로, 묶음에 있으면 옮기고 없으면 한국어, 틀은 옮긴 뒤 값을 채움', () {
    expect(tr('저장'), '저장');
    UiLang.debugSet('ja', UiLang.parse('{"s":{"저장":"保存","{0}편":"{0}話","빈 값":""}}'));
    expect(tr('저장'), '保存');
    expect(tr(' 저장 '), ' 保存 ');
    expect(tr('없는 문구'), '없는 문구');
    expect(tr('빈 값'), '빈 값');
    expect(tr('Hello'), 'Hello');
    expect(trf('{0}편', [3]), '3話');
  });

  test('화면 언어 목록 29개 — 한국어 + 28개, 가르치는 말(영어)은 없음 · 묶음 파일은 목록의 언어 + 숨은 영어(통합 앱이 영어 기기일 때 메뉴만)이고 자리표가 원문과 같음', () {
    expect(UiLang.langs.length, 29);
    expect(UiLang.langs.where((l) => UiLang.isRtl(l.$1)).map((l) => l.$1).toList(), ['ar', 'fa']);
    expect(UiLang.langs.first.$1, 'ko');
    expect(UiLang.langs.any((l) => l.$1 == 'en'), isFalse);
    final ph = RegExp(r'\{\d+\}');
    List<String> phs(String s) => ph.allMatches(s).map((m) => m[0]!).toList()..sort();
    final dir = Directory('assets/data/i18n');
    for (final f in dir.existsSync() ? dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json')) : <File>[]) {
      final code = f.uri.pathSegments.last.replaceAll('.json', '');
      expect(code == 'en' || UiLang.langs.any((l) => l.$1 == code), isTrue, reason: code);
      for (final e in ((jsonDecode(f.readAsStringSync()) as Map)['s'] as Map).entries) {
        expect(phs(e.value as String), phs(e.key as String), reason: '$code ${e.key}');
      }
    }
  });

  test('낱말 뜻은 화면 문구와 한국어가 같아도 낱말 칸을 먼저 본다', () {
    UiLang.debugSet('ja', const {'나': 'マイページ', '친구': '友だち'}, const {'나': '私'});
    expect(UiLang.tr('나'), 'マイページ');
    expect(UiLang.trWord('나'), '私');
    expect(UiLang.trWord('친구'), '友だち');
    expect(UiLang.parse('{"s":{"가":"a"},"c":{"나":"b"}}', 'c'), {'나': 'b'});
  });
}
