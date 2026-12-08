// 심사 준비 화면 찍기(uk 12-08) — 실제 앱을 켜서 화면마다 `SHOT:<이름>` 을 찍는다.
// 실행: python3 tools/pane_shots.py <아이폰 UDID> <출력폴더> integration_test/screens_tour_test.dart
// 한 단계가 안 되면 `SKIP:` 을 남기고 다음으로 간다(찍기 도구라 실패로 멈추지 않는다).
import 'package:english_universe/core/ui_lang.dart';
import 'package:english_universe/embed.dart';
import 'package:english_universe/screens/about_screen.dart';
import 'package:english_universe/screens/curriculum_screen.dart';
import 'package:english_universe/screens/custom_script_screen.dart';
import 'package:english_universe/screens/dialogue_screen.dart';
import 'package:english_universe/screens/l0_course_screen.dart';
import 'package:english_universe/screens/paywall_screen.dart';
import 'package:english_universe/screens/roots_screen.dart';
import 'package:english_universe/screens/sense_course_screen.dart';
import 'package:english_universe/screens/sound_chart_screen.dart';
import 'package:english_universe/screens/sync_screen.dart';
import 'package:english_universe/screens/word_freq_screen.dart';
import 'package:english_universe/screens/word_quiz_screen.dart';
import 'package:english_universe/services/dialogue_service.dart';
import 'package:english_universe/widgets/word_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 1800);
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

  // 화면을 하나 올리면 아래 화면의 NavigationBar 는 찾기에서 빠진다 — 뿌리 Navigator 를 직접 잡는다
  NavigatorState nav(WidgetTester t) => t.state<NavigatorState>(find.byType(Navigator).first);

  Future<void> open(WidgetTester t, String name, Widget w, {int ms = 2500}) async {
    await step(name, () async {
      nav(t).push(MaterialPageRoute<void>(builder: (_) => w));
      await wait(t, ms);
      await shot(t, name);
    });
    await step('$name-back', () async {
      while (nav(t).canPop()) {
        nav(t).pop();
        await wait(t, 500);
      }
    });
  }

  Future<void> tab(WidgetTester t, String label, String name) async {
    await step(name, () async {
      await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
      await wait(t, 1200);
      await shot(t, name);
    });
  }

  testWidgets('screens tour', timeout: const Timeout(Duration(minutes: 25)), (t) async {
    await embedInit(standalone: true);
    await t.pumpWidget(embedApp());
    await wait(t, 3000);
    // 첫 실행: 내려받기 → 화면 언어 고르기 → 홈
    await step('00_first_download', () async {
      if (find.byType(SyncScreen).evaluate().isNotEmpty) {
        await shot(t, '00_first_download_device');
        await t.tap(find.descendant(of: find.byType(SyncScreen), matching: find.byType(OutlinedButton)));
        await wait(t, 1500);
      } else {
        // ignore: avoid_print
        print('SKIP:00_first_download 내려받기 화면이 뜨지 않음(이미 받은 기기)');
      }
    });
    await shot(t, '01_ui_lang_select_ko');
    await step('pick-ko', () async {
      await t.tap(find.byKey(const ValueKey('ui-lang-ko')));
      await wait(t, 500);
      await t.tap(find.byKey(const ValueKey('ui-lang-ok')));
      await wait(t, 3000);
    });

    await DialogueService.instance.ensureLoaded();
    final all = DialogueService.instance.all;
    final oldEp = all.firstWhere((d) => d.id == 'r1_love_a1', orElse: () => all.first);
    final oldFree = all.where((d) => d.free && !d.id.startsWith('l')).firstOrNull ?? oldEp;
    final newEp = all.where((d) => d.free && d.id.startsWith('l1_')).firstOrNull ?? all.last;
    final locked = all.where((d) => !d.free).firstOrNull ?? all.last;

    Future<void> tour(String lang, {bool full = true}) async {
      await tab(t, lang == 'ko' ? '배우기' : 'Learn', '02_learn_tab_$lang');
      if (full) {
        await tab(t, '복습', '03_review_tab_$lang');
        await tab(t, '탐색', '04_explore_tab_$lang');
        await tab(t, '프로필', '05_profile_tab_$lang');
        await tab(t, '배우기', '02b_learn_back_$lang');
        await open(t, '06_l0_course_$lang', const L0CourseScreen());
        await open(t, '07_l0_day1_$lang', const L0DayScreen(day: 1));
      }
      await open(t, '08_dialogue_home_$lang', const DialogueHomeScreen());
      if (full) await open(t, '09_dialogue_list_$lang', DialogueListScreen(region: oldFree.region, island: oldFree.island));
      await open(t, '10_episode_old_${oldFree.id}_$lang', DialogueScreen(dialogue: oldFree), ms: 4000);
      if (full && oldEp.id != oldFree.id) await open(t, '10b_episode_old_art_${oldEp.id}_$lang', DialogueScreen(dialogue: oldEp), ms: 4000);
      await open(t, '11_episode_new_${newEp.id}_$lang', DialogueScreen(dialogue: newEp), ms: 4000);
      await open(t, '12_words_$lang', const WordFreqScreen(), ms: 4000);
      if (full) {
        await step('13_word_sheet', () async {
          nav(t).push(MaterialPageRoute<void>(builder: (_) => const WordFreqScreen()));
          await wait(t, 4000);
          await t.tap(find.byType(WordTile).first);
          await wait(t, 2000);
          await shot(t, '13_word_sheet_$lang');
        });
        await step('13-back', () async {
          while (nav(t).canPop()) {
            nav(t).pop();
            await wait(t, 500);
          }
        });
        await step('14_flashcards', () async {
          await t.scrollUntilVisible(find.text('단어 플래시카드').first, 300, scrollable: find.byType(Scrollable).first);
          await t.tap(find.text('단어 플래시카드').first);
          await wait(t, 3000);
          await shot(t, '14_flashcards_$lang');
        });
        await step('14-back', () async {
          while (nav(t).canPop()) {
            nav(t).pop();
            await wait(t, 500);
          }
        });
        await open(t, '15_sound_chart_$lang', const SoundChartScreen());
        await open(t, '16_sense_course_$lang', const SenseCourseScreen(), ms: 4000);
        await open(t, '17_roots_$lang', const RootsScreen(), ms: 4000);
        await open(t, '18_curriculum_$lang', const CurriculumScreen(), ms: 4000);
        await open(t, '19_word_quiz_$lang', const WordQuizScreen(), ms: 4000);
        await open(t, '20_custom_script_$lang', const CustomScriptScreen());
        await open(t, '21_about_$lang', const AboutScreen());
      }
      // 이용권은 앱에서 여는 그대로 시트로
      await step('22_paywall', () async {
        PaywallScreen.show(nav(t).overlay!.context).ignore();
        await wait(t, 4000);
        await shot(t, '22_paywall_$lang');
        await t.drag(find.byType(PaywallScreen), const Offset(0, -500));
        await wait(t, 800);
        await shot(t, '22b_paywall_lower_$lang');
      });
      await step('22-back', () async {
        while (nav(t).canPop()) {
          nav(t).pop();
          await wait(t, 500);
        }
      });
      await open(t, '23_locked_episode_${locked.id}_$lang', DialogueScreen(dialogue: locked), ms: 3000);
    }

    await tour('ko');
    // 영어 화면: 통합 앱이 영어 기기일 때와 같은 묶음(UiLang 'en')
    await UiLang.set('en');
    await wait(t, 3000);
    await tour('en', full: false);
    // 영어 화면에서 설명이 한국어로만 남는 곳을 보려고 몇 장 더
    await tab(t, UiLang.tr('프로필'), '24_profile_tab_en');
    await tab(t, UiLang.tr('탐색'), '25_explore_tab_en');
    await open(t, '26_l0_day1_en', const L0DayScreen(day: 1));
    await open(t, '27_sound_chart_en', const SoundChartScreen());
    await open(t, '28_sense_course_en', const SenseCourseScreen(), ms: 4000);
    await open(t, '29_roots_en', const RootsScreen(), ms: 4000);
    await open(t, '30_curriculum_en', const CurriculumScreen(), ms: 4000);
    // 이용권 두 길: 프로필 → 이용권 / 잠긴 편 → 이용권 보기
    await step('31_paywall_from_profile', () async {
      await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(UiLang.tr('프로필'))));
      await wait(t, 1200);
      await t.tap(find.text(UiLang.tr('이용권')).first);
      await wait(t, 4000);
      await shot(t, '31_paywall_from_profile_en');
      await t.drag(find.byType(PaywallScreen), const Offset(0, -500));
      await wait(t, 800);
      await shot(t, '31b_paywall_from_profile_lower_en');
    });
    await step('31-back', () async {
      while (nav(t).canPop()) {
        nav(t).pop();
        await wait(t, 500);
      }
    });
    await step('32_paywall_from_locked', () async {
      nav(t).push(MaterialPageRoute<void>(builder: (_) => DialogueScreen(dialogue: locked)));
      await wait(t, 3000);
      await t.tap(find.byKey(const Key('unlock')));
      await wait(t, 4000);
      await shot(t, '32_paywall_from_locked_en');
      await t.drag(find.byType(PaywallScreen), const Offset(0, -500));
      await wait(t, 800);
      await shot(t, '32b_paywall_from_locked_lower_en');
    });
    await step('32-back', () async {
      while (nav(t).canPop()) {
        nav(t).pop();
        await wait(t, 500);
      }
    });
    // 확인 컷: 뜻풀이가 번역되는 화면 언어(일본어)로 — 낱말 「나」·요일, 회화 뜻·메모
    await UiLang.set('ja');
    await wait(t, 12000);
    final words = await WordList.load();
    for (final w in ['i', 'friday']) {
      await step('33_word_$w', () async {
        showWordSheet(nav(t).overlay!.context, words.firstWhere((x) => x.word == w)).ignore();
        await wait(t, 2500);
        await shot(t, '33_word_${w}_ja');
      });
      await step('33-back', () async {
        while (nav(t).canPop()) {
          nav(t).pop();
          await wait(t, 500);
        }
      });
    }
    await open(t, '34_dialogue_home_ja', const DialogueHomeScreen());
    await open(t, '35_episode_${oldFree.id}_ja', DialogueScreen(dialogue: oldFree), ms: 4000);
    await open(t, '36_episode_${newEp.id}_ja', DialogueScreen(dialogue: newEp), ms: 4000);
    await open(t, '37_l0_day1_ja', const L0DayScreen(day: 1));
  });
}
