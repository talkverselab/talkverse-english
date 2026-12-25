import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:english_universe/core/l10n.dart';
import 'package:english_universe/core/ui_lang.dart';
import 'package:english_universe/screens/word_freq_screen.dart';
import 'package:english_universe/screens/word_quiz_screen.dart';
import 'package:english_universe/toeic/toeic_words.dart';
import 'package:flutter_test/flutter_test.dart';

/// 낱말 뜻이 엉뚱하게 나오지 않게(uk 12-26 WORDCHECK2) — 화면에 나올 뜻 = 그 언어의 낱말 뜻 번역.
void main() {
  tearDown(() => UiLang.debugSet('ko', const {}));

  test('첫 뜻: 괄호 안의 구분 기호에서는 나누지 않는다', () {
    expect(glossParts('(산·나무를) 오르다'), ['(산·나무를) 오르다']);
    expect(glossParts('뒤로/되돌아'), ['뒤로', '되돌아']);
    expect(firstGloss('그물/(세금 등을 뺀) 순-'), '그물');
  });

  testWidgets('모든 화면 언어: 학습 낱말·토익 단어의 뜻은 낱말 뜻 번역이 있고, 화면 문구 번역이 앞서지 않는다', (t) async {
    final words = [...(await t.runAsync(WordList.load))!.where((w) => w.level != 'X'), ...(await t.runAsync(ToeicWords.load))!];
    final byWord = {for (final w in (await t.runAsync(WordList.load))!.reversed) w.word.toLowerCase(): w};
    final chips = <EnWord>{};
    for (final dir in ['assets/data/dialogues', 'assets/data/toeic/dialogues']) {
      for (final f in Directory(dir).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
        for (final turn in (jsonDecode(f.readAsStringSync()) as Map)['turns'] as List? ?? const []) {
          for (final l in (turn as Map)['lemmas'] as List? ?? const []) {
            final w = byWord['${(l as List)[1]}'.toLowerCase()];
            if (w != null) chips.add(w);
          }
        }
      }
    }
    expect(chips.length, greaterThan(500));
    final uiKeys = ((jsonDecode(File('data/i18n/ui_src.json').readAsStringSync()) as Map)['s'] as List).toSet();
    for (final (code, _, _) in UiLang.langs.where((l) => l.$1 != 'ko')) {
      final tr0 = (jsonDecode(File('data/i18n/content_tr/$code/words.json').readAsStringSync()) as Map).cast<String, String>();
      final ui = UiLang.parse(File('assets/data/i18n/$code.json').readAsStringSync());
      // 앱이 읽는 꼴 그대로: 글자 열쇠 + 화면 문구와 겹치면 c 칸(pack_content.py)
      final other = <String, String>{
        for (final f in Directory('data/i18n/content_tr/$code').listSync().whereType<File>().where((f) => f.path.endsWith('.json')))
          ...(jsonDecode(f.readAsStringSync()) as Map).cast<String, String>(),
      };
      UiLang.debugSet(code, {...other, ...tr0, ...ui}, {for (final e in tr0.entries) if (uiKeys.contains(e.key)) e.key: e.value});
      for (final w in words) {
        expect(tr0[w.ko], isNotNull, reason: '$code ${w.word} ${w.ko}');
        expect(trWord(w.ko), tr0[w.ko], reason: '$code ${w.word}');
      }
      for (final w in chips) {
        expect(trWord(w.ko), isNot(matches(RegExp('[가-힣]'))), reason: '회화 칩 $code ${w.word} ${w.ko}');
      }
    }
  });

  testWidgets('퀴즈 보기: 뜻이 겹치는 낱말은 한 문제에 같이 나오지 않는다', (t) async {
    final words = (await t.runAsync(ToeicWords.load))!;
    for (final q in buildRound(words, size: 200, rng: Random(3))) {
      final seen = <String>{};
      for (final o in q.options) {
        for (final p in glossParts(o.ko).map((x) => x.replaceFirst(RegExp(r'^(n|v|a|adv) '), '')).toSet()) {
          expect(seen.add(p), isTrue, reason: '${q.answer.word}: ${q.options.map((o) => o.ko)}');
        }
      }
    }
  });
}
