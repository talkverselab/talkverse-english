import 'package:english_universe/core/ui_lang.dart';
import 'package:english_universe/embed.dart';
import 'package:english_universe/screens/ui_lang_select_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() {
    UiLang.debugSet('ko', const {});
    UiLang.chosen = false;
    UiLang.askFirst = false;
  });

  testWidgets('첫 실행: 지금 화면 언어와 같은 말을 골라도 홈으로 넘어간다', (t) async {
    SharedPreferences.setMockInitialValues({});
    UiLang.debugSet('ko', const {});
    UiLang.chosen = false;
    UiLang.askFirst = true;
    await t.pumpWidget(const EnglishUniverseApp());
    await t.pump();
    expect(find.byType(UiLangSelectScreen), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('ui-lang-ko')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('ui-lang-ok')));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    expect(UiLang.chosen, isTrue);
    expect(find.byType(UiLangSelectScreen), findsNothing);
  });
}
