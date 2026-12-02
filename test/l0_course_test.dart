import 'dart:io';

import 'package:english_universe/screens/l0_course_screen.dart';
import 'package:english_universe/services/l0_audio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 토크버스 커리큘럼 L0 — 하루 20문장, 2일차부터 누적 복습, 달성률·칭찬.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final all = L0Data.parse(File(L0Data.asset).readAsStringSync());

  test('220문장 = 11일, 하루 20문장, 누적 복습은 그 전날까지 전부 · id 겹침 없음 · 뜻 빠짐 없음', () {
    expect(all.length, 220);
    expect(all.map((x) => x.id).toSet().length, all.length);
    expect(all.every((x) => x.en.isNotEmpty && x.ko.isNotEmpty), isTrue);
    expect(L0Data.dayCount(all), 11);
    expect(L0Data.newOf(all, 1).length, 20);
    expect(L0Data.reviewOf(all, 1), isEmpty);
    expect(L0Data.reviewOf(all, 2).length, 20);
    expect(L0Data.reviewOf(all, 11).length, 200);
  });

  test('달성률과 칭찬 — 10% 고지마다, 얼마 만에 오든', () async {
    final prev = L0Data.reviewOf(all, 2);
    expect(L0Data.rate({prev[0].id, prev[1].id}, prev), 10);
    expect(L0Data.message(2), contains('10%가 나와도 괜찮아요'));
    expect(L0Cheer.rate(0, 9), isNull);
    expect(L0Cheer.rate(10, 15), isNull);
    expect(L0Cheer.rate(10, 24), contains('20% 달성'));
    expect(L0Cheer.gap(30, 1), contains('다시 돌아왔어요'));
    SharedPreferences.setMockInitialValues({});
    final d = DateTime(2026, 12, 2);
    expect(await L0Cheer.record(10, now: d), hasLength(2));
    expect((await L0Cheer.record(12, now: d.add(const Duration(days: 1)))).single, contains('2일째 매일'));
    expect(await L0Cheer.streak(), 2);
  });

  test('녹음 찾기 — 음성 목록에서 l0_ 줄만, 문장 글자로(따옴표·공백·대소문자 무시)', () {
    final m = L0Audio.parse('{"base":"https://x/art/","items":[{"episode":"l0_day1","turn":1,"voice":"f","key":"audio/en/l0_day1/01_f.mp4?v=1","text":"I’m good,  thanks."},{"episode":"r0_a","turn":1,"key":"k","text":"How are you?"}]}');
    expect(m[L0Audio.norm("I'm good, thanks.")], 'https://x/art/audio/en/l0_day1/01_f.mp4?v=1');
    expect(m.containsKey(L0Audio.norm('How are you?')), isFalse);
  });

  testWidgets('누적 복습 — 플래시카드에서 아는 문장만 체크하고 달성률 보기', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(MaterialApp(home: L0ReviewScreen(day: 2, items: all.take(2).toList())));
    expect(find.byKey(const ValueKey('l0-q-ko')), findsOneWidget);
    expect(find.byKey(const ValueKey('l0-q-en')), findsNothing);
    await t.tap(find.byKey(const ValueKey('l0-flashcard')));
    await t.pump();
    expect(find.byKey(const ValueKey('l0-q-en')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('l0-know')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('l0-next')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('l0-next')));
    await t.pumpAndSettle();
    expect(find.text('2문장 중 1문장을 알아요'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.textContaining('50% 달성'), findsOneWidget);
    expect((await L0Progress.known()).length, 1);
    expect(await L0Progress.reviewed(), {'2'});
    expect(t.takeException(), isNull);
  });

  for (final w in [320.0, 900.0]) {
    testWidgets('하루 화면 폭 $w — 2일차는 누적 복습 상자가 맨 위, 넘침 없음', (t) async {
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = Size(w, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const MaterialApp(home: L0DayScreen(day: 2)));
      await t.runAsync(() => L0Data.load());
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('l0-review-box')), findsOneWidget);
      expect(find.text(all[20].en), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
