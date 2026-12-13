import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// L0 상황 지도(12-13): 묶음이 L0 문장을 빠짐·겹침 없이 나누고, 장소는 지도 표의 id 만 쓴다.
void main() {
  test('묶음 = L0 문장 전부를 한 번씩 · 장소 10곳 모두 쓰임 · 핀 자리 0~1', () {
    final sents = ((jsonDecode(File('assets/data/sentences/en_l0_sentences.json').readAsStringSync())['sets'] as List).first['sentences'] as List).map((e) => e['id'] as String).toList();
    final sets = (jsonDecode(File('assets/data/sentences/en_l0_bundles.json').readAsStringSync())['sets'] as List).cast<Map<String, dynamic>>();
    final places = (jsonDecode(File('assets/data/map_places.json').readAsStringSync())['places'] as List).cast<Map<String, dynamic>>();
    final ids = [for (final b in sets) ...(b['ids'] as List).cast<String>()];
    expect(ids.length, sents.length);
    expect(ids.toSet(), sents.toSet());
    final pids = {for (final p in places) p['id'] as String};
    expect(pids.length, 10);
    expect({for (final b in sets) b['place']}, pids);
    for (final b in sets) {
      expect((b['ids'] as List).length, inInclusiveRange(10, 14), reason: b['id'] as String);
    }
    for (final p in places) {
      expect((p['ix'] as num) > 0 && (p['ix'] as num) < 1 && (p['iy'] as num) > 0 && (p['iy'] as num) < 1, isTrue);
    }
  });
}
