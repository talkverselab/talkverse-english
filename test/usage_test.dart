import 'dart:convert';
import 'dart:io';

import 'package:english_universe/services/curriculum_plan.dart';
import 'package:english_universe/services/entitlement.dart';
import 'package:english_universe/services/purchase.dart';
import 'package:english_universe/services/usage.dart';
import 'package:flutter_test/flutter_test.dart';

/// 열람 기록 화면 목록(tool/usage_catalog.json)의 무료·유료가 앱 잠금과 같은지.
void main() {
  test('화면 목록 tier = 앱 잠금(회화는 free 가 붙은 편만 무료, 언어감각 S5 까지 무료) · 빠진 화면 없음', () {
    Purchase.debugReset();
    CurriculumPlan.instance.freeSenseLevels = (jsonDecode(File('assets/curriculum_en.json').readAsStringSync()) as Map)['freeSenseLevels'] as int;
    final pages = {for (final p in (jsonDecode(File('tool/usage_catalog.json').readAsStringSync())['pages'] as List).cast<Map>()) p['page'] as String: p['tier'] as String};
    var n = 0;
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final d = jsonDecode(f.readAsStringSync()) as Map;
      expect(pages[d['id']], d['free'] == true ? 'free' : 'pro', reason: '${d['id']}');
      n++;
    }
    final levels = (jsonDecode(File('assets/data/grammar/sense_course.json').readAsStringSync())['levels'] as List).cast<Map>();
    for (var i = 0; i < levels.length; i++) {
      for (final l in (levels[i]['lessons'] as List).cast<Map>()) {
        expect(pages['sense/${l['id']}'], Entitlement.senseOpen(i) ? 'free' : 'pro', reason: '${l['id']}');
        n++;
      }
    }
    final l0 = ((jsonDecode(File('assets/data/sentences/en_l0_sentences.json').readAsStringSync())['sets'] as List).first['sentences'] as List).length;
    for (var d = 1; d <= (l0 / 20).ceil(); d++) {
      expect(pages['l0/day$d'], 'free');
      n++;
    }
    expect(pages.length, n);
    CurriculumPlan.instance.debugReset();
  });

  test('결제 화면 두 줄', () => expect((Usage.storeRefundLine, Usage.storeRecordLine), ('환불은 구입한 스토어의 정책에 따릅니다.', '환불 심사 때 이용 기록이 스토어에 제공될 수 있습니다.')));
}
