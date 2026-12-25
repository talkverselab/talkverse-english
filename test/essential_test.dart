import 'dart:convert';
import 'dart:io';

import 'package:english_universe/services/dialogue_service.dart';
import 'package:english_universe/services/learner_prefs.dart';
import 'package:flutter_test/flutter_test.dart';

/// 토크버스 필수 회화(12-14): 편 파일의 `series` 만 보고 맨 위 줄에 올린다 — 서버 원고에서 빼면 내려간다(편 id 를 코드에 두지 않음).
void main() {
  Map<String, dynamic> ep(String id, {String? series}) => {
        'id': id, 'region': 'R1', 'island': 'life', 'title': '시험', 'series': ?series,
        'turns': [{'num': 1, 'speaker': 'A', 'en': 'Hi.', 'ko': '안녕.'}],
      };

  test('series 가 있으면 필수, 빼면 보통 편', () {
    expect(Dialogue.fromJson(ep('zz_tag', series: '토크버스 필수 회화')).essential, isTrue);
    expect(Dialogue.fromJson(ep('zz_tag')).essential, isFalse);
    final svc = DialogueService.instance;
    svc.debugAdd(Dialogue.fromJson(ep('zz_b', series: '토크버스 필수 회화')));
    svc.debugAdd(Dialogue.fromJson(ep('zz_a', series: '토크버스 필수 회화')));
    svc.debugAdd(Dialogue.fromJson(ep('zz_c')));
    expect(svc.essentials().map((d) => d.id), ['zz_a', 'zz_b']);
    svc.debugAdd(Dialogue.fromJson(ep('zz_b'))); // 서버 원고에서 series 를 뺀 판
    expect(svc.essentials().map((d) => d.id), ['zz_a']);
  });

  test('앱에 든 필수 회화 10편: tv_01~10, 무료, 줄 14~16', () {
    final files = Directory('assets/data/dialogues/R1').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'/tv_\d+\.json$').hasMatch(f.path)).toList();
    expect(files.length, 10);
    for (final f in files) {
      final d = Dialogue.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>);
      expect(d.essential, isTrue, reason: d.id);
      expect(d.free, isTrue, reason: d.id);
      expect(d.turns.length, inInclusiveRange(14, 16), reason: d.id);
    }
  });

  test('연애 회화 상대: 남자 학습자는 speakers, 여자 학습자는 speakers_f', () {
    final d = Dialogue.fromJson(jsonDecode(File('assets/data/dialogues/R2/love/l2_chat_20.json').readAsStringSync()) as Map<String, dynamic>);
    addTearDown(() => LearnerPrefs.gender.value = 'male');
    LearnerPrefs.gender.value = 'male';
    expect(d.speakerName('B'), 'Audrey');
    LearnerPrefs.gender.value = 'female';
    expect(d.speakerName('B'), 'Dylan');
    expect(Dialogue.fromJson(ep('zz_n')..['speakers'] = {'B': 'Maya'}).speakerName('B'), 'Maya'); // 칸이 없으면 그대로
  });
}
