// 영어 앱 화면 네 곳 확인(uk 12-10 EN_SCREEN_CHECK) — 영어 앱은 화면 언어가 영어일 수 없어 일본어 화면으로 찍는다.
// 실행: python3 tools/pane_shots.py <아이폰 UDID> <출력폴더> integration_test/en_check_test.dart
// 컷마다 화면에 남은 한글을 `HANGUL:<컷>:<글>` 로 찍는다(로그에서 grep).
import 'package:english_universe/core/ui_lang.dart';
import 'package:english_universe/embed.dart';
import 'package:english_universe/screens/curriculum_screen.dart';
import 'package:english_universe/screens/roots_screen.dart';
import 'package:english_universe/screens/sense_course_screen.dart';
import 'package:english_universe/screens/sound_chart_screen.dart';
import 'package:english_universe/screens/sync_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  final hangul = RegExp(r'[가-힣]');

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  void scan(WidgetTester t, String name) {
    final seen = <String>{};
    for (final e in find.byType(RichText).evaluate()) {
      final s = (e.widget as RichText).text.toPlainText();
      if (hangul.hasMatch(s) && seen.add(s)) {
        // ignore: avoid_print
        print('HANGUL:$name:${s.replaceAll('\n', ' ')}');
      }
    }
  }

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 1800);
    scan(t, name);
    // ignore: avoid_print
    print('SHOT:$name');
    await wait(t, 2500);
  }

  Future<void> step(String name, Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      // ignore: avoid_print
      print('SKIP:$name $e');
    }
  }

  NavigatorState nav(WidgetTester t) => t.state<NavigatorState>(find.byType(Navigator).first);

  Future<void> back(WidgetTester t) async {
    while (nav(t).canPop()) {
      nav(t).pop();
      await wait(t, 500);
    }
  }

  Future<void> push(WidgetTester t, Widget w, {int ms = 3000}) async {
    nav(t).push(MaterialPageRoute<void>(builder: (_) => w));
    await wait(t, ms);
  }

  testWidgets('en check', timeout: const Timeout(Duration(minutes: 15)), (t) async {
    await embedInit(standalone: true);
    await t.pumpWidget(embedApp());
    await wait(t, 3000);
    await step('download', () async {
      if (find.byType(SyncScreen).evaluate().isNotEmpty) {
        await t.tap(find.descendant(of: find.byType(SyncScreen), matching: find.byType(OutlinedButton)));
        await wait(t, 1500);
      }
    });
    await step('pick-ja', () async {
      if (find.byKey(const ValueKey('ui-lang-ja')).evaluate().isEmpty) return;
      await t.tap(find.byKey(const ValueKey('ui-lang-ja')));
      await wait(t, 500);
      await t.tap(find.byKey(const ValueKey('ui-lang-ok')));
      await wait(t, 3000);
    });
    await UiLang.set('ja');
    await wait(t, 12000); // 서버 뜻풀이 묶음(i18n_content/ja) 받기

    // 1) 언어감각: 목록 + 회차 본문(위 · 아래)
    await step('sense', () async {
      await push(t, const SenseCourseScreen(), ms: 4000);
      await shot(t, '01_sense_list_ja');
      await back(t);
      await push(t, const SenseLessonScreen(index: 0), ms: 5000);
      await shot(t, '02_sense_lesson_ja');
      await t.drag(find.byType(Scrollable).first, const Offset(0, -700));
      await wait(t, 800);
      await shot(t, '03_sense_lesson_lower_ja');
      await back(t);
    });
    // 2) 뿌리 단어: 목록 + 묶음 하나
    await step('roots', () async {
      await push(t, const RootsScreen(), ms: 4000);
      await shot(t, '04_roots_list_ja');
      await t.tap(find.byWidgetPredicate((w) => w.runtimeType.toString() == '_RootCard').first);
      await wait(t, 2000);
      await shot(t, '05_roots_family_ja');
      await back(t);
    });
    // 3) 커리큘럼
    await step('curriculum', () async {
      await push(t, const CurriculumScreen(), ms: 4000);
      await shot(t, '06_curriculum_ja');
      await back(t);
    });
    // 4) 글자·소리: 표 + 한 장
    await step('sound', () async {
      await push(t, const SoundChartScreen(), ms: 3000);
      await shot(t, '07_sound_chart_ja');
      await t.tap(find.text('Aa').first);
      await wait(t, 2000);
      await shot(t, '08_sound_sheet_ja');
      await back(t);
    });
  });
}
