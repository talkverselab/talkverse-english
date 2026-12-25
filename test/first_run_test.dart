import 'dart:ui' show Locale;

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

  test('첫 실행 미리 보기 언어 — 목록에 있으면 그 말, 영어·없는 말은 영어, 한국어는 한국어', () {
    expect([for (final l in const [Locale('ko', 'KR'), Locale('ja', 'JP'), Locale('zh', 'TW'), Locale('tl', 'PH'), Locale('en', 'US'), Locale('tr', 'TR'), Locale('ru', 'RU')]) UiLang.previewCode(l)],
        ['ko', 'ja', 'zh-Hant', 'fil', 'en', 'en', 'en']);
  });

  testWidgets('첫 실행 — 내려받기·고르기 화면 문구가 기기 언어로 나온다(고른 것으로 치지 않음)', (t) async {
    SharedPreferences.setMockInitialValues({});
    for (final (dev, second) in [(const Locale('tr', 'TR'), 1), (const Locale('vi', 'VN'), 1)]) {
      UiLang.debugSet('ko', const {});
      await t.runAsync(() => UiLang.previewDevice(dev));
      expect(UiLang.chosen, isFalse);
      for (final x in ['영어유니버스', '그림 준비', '처음 한 번만 그림을 내려받습니다. 다음부터는 바로 열립니다.', '그림 {0}장 · 약 {1}MB', '모바일 데이터로 받으면 요금이 들 수 있어요. Wi-Fi 에서 받기를 권해요.', '지금 받기', '나중에 — 앱 먼저 열기', '나중에 — 받기를 멈추고 앱 열기', '언어를 골라 주세요']) {
        expect(UiLang.tr(x), isNot(matches(RegExp('[가-힣]'))), reason: '$dev $x');
      }
      await t.pumpWidget(MaterialApp(key: UniqueKey(), home: const UiLangSelectScreen()));
      expect(find.text('언어를 골라 주세요'), findsNothing);
      expect(find.text('Choose your language'), UiLang.code == 'en' ? findsNothing : findsNWidgets(second));
    }
  });
}
