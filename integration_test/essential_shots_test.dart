// 12-14 토크버스 필수 회화 확인 컷 — 회화 탭 맨 위 「⭐ 토크버스 필수 회화」 줄과 「★ 필수」 뱃지 목록(한국어 화면).
// 실행: python3 tools/pane_shots.py <UDID> <출력폴더> integration_test/essential_shots_test.dart
import 'package:english_universe/core/ui_lang.dart';
import 'package:english_universe/embed.dart';
import 'package:english_universe/screens/dialogue_screen.dart';
import 'package:english_universe/screens/sync_screen.dart';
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
    await wait(t, 3000);
  }

  NavigatorState nav(WidgetTester t) => t.state<NavigatorState>(find.byType(Navigator).first);

  testWidgets('essential shots', timeout: const Timeout(Duration(minutes: 10)), (t) async {
    await embedInit(standalone: true);
    await t.pumpWidget(embedApp());
    await wait(t, 3000);
    if (find.byType(SyncScreen).evaluate().isNotEmpty) {
      await t.tap(find.byKey(const Key('sync-later')));
      await wait(t, 1500);
    }
    if (find.byKey(const ValueKey('ui-lang-ko')).evaluate().isNotEmpty) {
      await t.tap(find.byKey(const ValueKey('ui-lang-ko')));
      await wait(t, 500);
      await t.tap(find.byKey(const ValueKey('ui-lang-ok')));
      await wait(t, 3000);
    }
    await UiLang.set('ko');
    await wait(t, 2000);
    nav(t).push(MaterialPageRoute<void>(builder: (_) => const DialogueHomeScreen()));
    await wait(t, 4000);
    final row = find.byKey(const Key('essential-row'));
    if (row.evaluate().isNotEmpty) await t.ensureVisible(row);
    // ignore: avoid_print
    print('ESSENTIAL_ROW:${row.evaluate().length}');
    await shot(t, '01_dialogue_essential_row');
    nav(t).push(MaterialPageRoute<void>(builder: (_) => const EssentialListScreen()));
    await wait(t, 2500);
    await shot(t, '02_essential_list');
  });
}
