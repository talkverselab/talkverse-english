import 'dart:convert';
import 'dart:io';

import 'package:english_universe/exam/exam_data.dart';
import 'package:english_universe/exam/exam_menu.dart';
import 'package:english_universe/exam/exam_quiz_screen.dart';
import 'package:english_universe/exam/exam_speak_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Json _j(String f) => jsonDecode(File('assets/data/exam/$f.json').readAsStringSync()) as Json;
ExamBook _book(String e) => ExamBook.parse(e, _j('formats'), _j(e));

Future<void> _show(WidgetTester t, Widget w, {Size size = const Size(360, 760)}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(home: w));
  await t.pump();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('시험 자료: 유형마다 문제가 있고 이어 풀기 세트의 문항이 모두 있다', () {
    for (final e in ['toeic', 'toeic_speaking', 'opic']) {
      final b = _book(e);
      expect(b.parts.length, (((_j('formats')['exams'] as Json)[e] as Json)['parts'] as List).length, reason: e);
      expect(b.mocks.length, maps(_j(e)['mocks']).length);
      for (final s in b.sets) {
        for (final q in maps(s['qs'])) {
          final o = q['options'] as List?;
          if (o != null) expect(q['answer'] as int, inInclusiveRange(0, o.length - 1));
        }
      }
    }
    for (final m in _book('toeic_speaking').mocks) {
      final n = (m['items'] as List).fold<int>(0, (a, i) => a + maps(_book('toeic_speaking').setById(i as String)['qs']).length);
      expect(n, 11);
    }
  });

  test('답안 틀: 칸과 조사', () {
    final slots = [
      {'id': 'a', 'options': [{'ko': '친구', 'en': 'my friend'}, {'ko': '가족', 'en': 'my family'}]},
      {'id': 'n'},
    ];
    expect(AnswerFill.fill('{a}[과/와] 갔습니다', slots, {}, 'ko'), '친구와 갔습니다');
    expect(AnswerFill.fill('{a}[과/와] 갔습니다', slots, {'a': '가족'}, 'ko'), '가족과 갔습니다');
    expect(AnswerFill.fill('with {a}, {n}', slots, {'a': '가족', 'n': 'Mina'}, 'en'), 'with my family, Mina');
    expect(AnswerFill.fill('{n}', slots, {}, 'en'), '___');
    for (final s in _book('opic').sets) {
      for (final q in maps(s['qs'])) {
        for (final l in [...maps(q['basic']), ...maps(q['up'])]) {
          for (final k in ['en', 'ko']) {
            expect(AnswerFill.fill(l[k] as String, maps(s['slots']), {}, k), isNot(matches(r'[{}\[\]]')));
          }
        }
      }
    }
  });

  testWidgets('고르는 문제: 모든 세트가 좁은 화면·넓은 화면에서 넘치지 않고, 다 풀면 결과와 기록', (t) async {
    final b = _book('toeic');
    for (final size in [const Size(360, 9000), const Size(1000, 9000)]) {
      for (final s in b.sets) {
        await _show(t, ExamQuizScreen(key: UniqueKey(), part: b.partOf(s), set: s), size: size);
        final n = maps(s['qs']).length;
        for (var i = 0; i < n; i++) {
          await t.tap(find.byKey(Key('exam-opt-$i-0')));
          await t.pump();
        }
        expect(find.byKey(const Key('exam-result')), findsOneWidget, reason: '${s['id']}');
        expect(t.takeException(), isNull);
      }
    }
    expect((await ExamStore.done()).length, b.sets.length);
    expect(await ExamStore.wrong(), isNotEmpty);
  });

  testWidgets('듣고 고르기: 답하기 전에는 보기 글이 없다', (t) async {
    final b = _book('toeic');
    final s = b.setsOf(b.parts.firstWhere((p) => p.hideOptions)).first;
    final o = (maps(s['qs']).first['options'] as List).first as String;
    await _show(t, ExamQuizScreen(part: b.partOf(s), set: s));
    expect(find.textContaining(o, findRichText: true), findsNothing);
    await t.tap(find.byKey(const Key('exam-opt-0-0')));
    await t.pump();
    expect(find.textContaining(o, findRichText: true), findsWidgets);
  });

  testWidgets('말하기: 준비 → 답변 → 모범 답안, 음성이 없어도 넘어간다', (t) async {
    final b = _book('toeic_speaking');
    final s = b.setById('ts_opinion_1');
    await _show(t, ExamSpeakScreen(book: b, items: [s], title: 'x'), size: const Size(360, 3000));
    await t.tap(find.byKey(const Key('speak-start')));
    await t.pump();
    await t.pump(const Duration(seconds: 60)); // 질문 읽기(시간 끊기)
    expect(find.text('준비하세요'), findsOneWidget);
    for (var i = 0; i < 46; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    expect(find.text('지금 말하세요'), findsOneWidget);
    for (var i = 0; i < 61; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    expect(find.byKey(const Key('ans-basic')), findsOneWidget);
    await t.tap(find.byKey(const Key('ans-up')));
    await t.pump();
    expect(find.text((maps(maps(s['qs']).first['up']).first['en']) as String), findsOneWidget);
    expect((await ExamStore.done()).containsKey('ts_opinion_1'), isTrue);
    expect(t.takeException(), isNull);
  });

  testWidgets('말하기: 모든 항목의 답안 화면이 좁은 화면에 들어간다', (t) async {
    for (final e in ['toeic_speaking', 'opic']) {
      final b = _book(e);
      for (final s in b.sets) {
        await _show(t, ExamSpeakScreen(key: UniqueKey(), book: b, items: [s], title: 'x'), size: const Size(360, 5000));
        await t.tap(find.byKey(const Key('speak-peek')));
        await t.pump();
        expect(find.byType(SpeakAnswer), findsOneWidget);
        expect(t.takeException(), isNull, reason: '${s['id']}');
      }
    }
  });

  testWidgets('실전 세트: 건너뛰기로 끝까지 가면 모든 답안과 기록', (t) async {
    final b = _book('toeic_speaking');
    final m = b.mocks.first;
    await _show(t, ExamSpeakScreen(book: b, items: [for (final i in m['items'] as List) b.setById(i as String)], title: 'x', mockId: m['id'] as String), size: const Size(360, 2400));
    await t.tap(find.byKey(const Key('speak-start')));
    await t.pump();
    var n = 0;
    while (find.byKey(const Key('speak-skip')).evaluate().isNotEmpty && n++ < 60) {
      await t.tap(find.byKey(const Key('speak-skip')));
      await t.pump();
    }
    expect(n, 11 * 3 + 1 - 4); // 듣기·준비·답변 × 11 + 표 읽기 1 − 질문 소리가 없는 지문·장면 4
    expect(find.byType(SpeakAnswer), findsWidgets);
    expect((await ExamStore.done()).containsKey(m['id']), isTrue);
    await t.pump(const Duration(minutes: 2));
  });

  testWidgets('목록: 유형 세트와 이어 풀기', (t) async {
    for (final e in ['toeic', 'toeic_speaking', 'opic']) {
      final b = _book(e);
      for (final p in [...b.parts, if (b.mocks.isNotEmpty) null]) {
        await _show(t, ExamListScreen(key: UniqueKey(), book: b, part: p), size: const Size(360, 2400));
        expect(t.takeException(), isNull);
      }
    }
  });

  test('코드에 시험 유형 이름·시간을 적지 않는다(구성표 formats.json 에만)', () {
    for (final f in Directory('lib/exam').listSync().whereType<File>()) {
      final code = f.readAsLinesSync().where((l) => !l.trimLeft().startsWith('//')).join('\n');
      expect(code, isNot(matches(RegExp(r"'[^'\n]*(Part \d|Q\d|\d+초|11문항)"))), reason: f.path);
    }
  });
}
