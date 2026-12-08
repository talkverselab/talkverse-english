import 'package:english_universe/core/ui_lang.dart';
import 'package:english_universe/embed.dart';
import 'package:english_universe/screens/about_screen.dart';
import 'package:english_universe/screens/paywall_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 화면 찍기(integration_test/screens_tour_test.dart)가 쓰는 방식 — 뿌리 Navigator 로 올리고·내리고·시트 열기 — 이 기기 없이도 되는지.
void main() {
  testWidgets('화면을 올린 뒤에도 뿌리 Navigator 로 뒤로 가고 시트를 연다', (t) async {
    t.view.physicalSize = const Size(1179, 2556);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    UiLang.askFirst = false;
    await t.pumpWidget(const EnglishUniverseApp());
    await t.pump(const Duration(milliseconds: 500));
    NavigatorState nav() => t.state<NavigatorState>(find.byType(Navigator).first);
    expect(find.byType(NavigationBar), findsOneWidget);
    nav().push(MaterialPageRoute<void>(builder: (_) => const AboutScreen()));
    await t.pump(const Duration(milliseconds: 800));
    await t.pump(const Duration(milliseconds: 800));
    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing); // 그래서 NavigationBar 로 Navigator 를 찾으면 안 된다
    while (nav().canPop()) {
      nav().pop();
      await t.pump(const Duration(milliseconds: 800));
    }
    await t.pump(const Duration(milliseconds: 800));
    expect(find.byType(NavigationBar), findsOneWidget);
    PaywallScreen.show(nav().overlay!.context).ignore();
    await t.pump(const Duration(milliseconds: 800));
    await t.pump(const Duration(milliseconds: 800));
    expect(find.byType(PaywallScreen), findsOneWidget);
  });
}
