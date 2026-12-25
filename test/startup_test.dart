import 'package:english_universe/core/embed_env.dart';
import 'package:english_universe/core/ui_lang.dart';
import 'package:english_universe/embed.dart';
import 'package:english_universe/screens/main_screen.dart';
import 'package:english_universe/screens/sync_screen.dart';
import 'package:english_universe/screens/ui_lang_select_screen.dart';
import 'package:english_universe/services/script_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 켤 때 서버 확인을 기다리지 않고 시작 화면부터 그린다(2026-12-25, 전에는 25초까지 로고에 멈춤).
void main() {
  tearDown(() {
    embedded = false;
    UiLang.debugSet('ko', const {});
    UiLang.chosen = false;
    UiLang.askFirst = false;
  });

  testWidgets('단독 앱 첫 실행: 시작 일이 끝나기 전에는 시작 화면, 끝나면 내려받기 또는 언어 고르기', (t) async {
    SharedPreferences.setMockInitialValues({});
    UiLang.askFirst = true;
    for (final (need, next) in [(false, UiLangSelectScreen), (true, SyncScreen)]) {
      final st = ValueNotifier<bool?>(null);
      await t.pumpWidget(EnglishUniverseApp(key: UniqueKey(), startup: st));
      expect(find.byType(StartingScreen), findsOneWidget);
      expect(find.byType(next), findsNothing);
      st.value = need;
      await t.pump();
      expect(find.byType(StartingScreen), findsNothing);
      expect(find.byType(next), findsOneWidget);
    }
  });

  testWidgets('통합 앱(embedded): 서버가 답하지 않아도 embedInit 은 바로 끝나고, 시작 화면 → 5초 안에 홈', (t) async {
    SharedPreferences.setMockInitialValues({});
    var inited = false;
    embedInit().then((_) => inited = true); // 가짜 시계 — 그림 목록(기기 폴더·서버)은 끝나지 않는다
    for (var i = 0; i < 20 && !inited; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump();
    }
    expect(inited, isTrue, reason: 'embedInit 이 서버를 기다린다');
    expect(embedded, isTrue);
    await t.pumpWidget(embedApp());
    expect(find.byType(StartingScreen), findsOneWidget);
    await t.pump(const Duration(seconds: 6));
    await t.pump();
    expect(find.byType(StartingScreen), findsNothing);
    expect(find.byType(UiLangSelectScreen), findsNothing); // 통합 앱은 언어를 묻지 않는다
    expect(find.byType(MainScreen), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });

  test('서버 원고는 3초까지만 기다린다', () => expect(ScriptSync.startupWait, const Duration(seconds: 3)));
}
