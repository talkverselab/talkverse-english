import 'dart:convert';
import 'dart:io';

import 'package:english_universe/core/prefs.dart';
import 'package:english_universe/screens/login_screen.dart';
import 'package:english_universe/screens/profile_screen.dart';
import 'package:english_universe/services/account.dart';
import 'package:english_universe/services/entitlement.dart';
import 'package:english_universe/services/purchase.dart';
import 'package:english_universe/services/usage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 로그인(Talkverse ID)·서버 영수증·열람률(2026-12-25).
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Purchase.debugReset();
  });
  tearDown(() {
    Account.user.value = null;
    Account.entitlements.value = const [];
  });

  test('계정 이용권 — 영어가 있으면 열리고, 다른 언어면 잠긴 채', () {
    expect(Entitlement.premium, isFalse);
    var told = 0;
    void f() => told++;
    Entitlement.changes.addListener(f);
    addTearDown(() => Entitlement.changes.removeListener(f));
    Account.entitlements.value = const ['ja'];
    expect(Entitlement.premium, isFalse);
    Account.entitlements.value = const ['ja', 'en'];
    expect((Entitlement.premium, told), (true, 2));
  });

  test('영수증 — 받은 것(200)·잘못된 것(400)만 지우고 나머지는 남긴다, 같은 것은 한 번만', () async {
    for (final id in ['ok', 'bad', 'off', 'net', 'ok']) {
      await Purchase.queueReceipt({'platform': 'android', 'product_id': 'lang_en_1m', 'purchase_token': id});
    }
    final seen = <Map>[];
    final client = MockClient((r) async {
      final b = jsonDecode(r.body) as Map;
      seen.add(b);
      expect((r.url.path, r.headers['Authorization'], b['client_id']), ('/me/purchases', 'Bearer t', 'en'));
      return switch (b['purchase_token']) { 'ok' => http.Response('{}', 200), 'bad' => http.Response('{}', 400), 'off' => http.Response('{}', 503), _ => throw const SocketException('x') };
    });
    await Purchase.flushReceipts(client: client, token: () async => 't');
    expect(seen.length, 4);
    final left = (await Prefs.getInstance()).getStringList(Purchase.pendingKey)!;
    expect([for (final s in left) (jsonDecode(s) as Map)['purchase_token']], ['off', 'net']);
  });

  test('영수증 — 보내는 사이 들어온 것도 잃지 않고 이어서 보낸다', () async {
    await Purchase.queueReceipt({'product_id': 'a'});
    final sent = <String>[];
    final client = MockClient((r) async {
      final id = (jsonDecode(r.body) as Map)['product_id'] as String;
      sent.add(id);
      if (id == 'a') {
        await Purchase.queueReceipt({'product_id': 'b'});
        await Purchase.flushReceipts(token: () async => 't'); // 겹친 호출은 바로 돌아온다
      }
      return http.Response('{}', 200);
    });
    await Purchase.flushReceipts(client: client, token: () async => 't');
    expect(sent, ['a', 'b']);
    expect((await Prefs.getInstance()).getStringList(Purchase.pendingKey), isEmpty);
  });

  test('로그인 전에는 영수증을 보내지 않고 모아 둔다', () async {
    await Purchase.queueReceipt({'product_id': 'a'});
    await Purchase.flushReceipts(client: MockClient((_) async => fail('보내면 안 됨')));
    expect((await Prefs.getInstance()).getStringList(Purchase.pendingKey)!.length, 1);
  });

  test('열람률 — 유료 칸만', () {
    final u = UsageSummary.parse({'tiers': [{'tier': 'free', 'total': 90, 'viewed': 50}, {'tier': 'pro', 'total': 147, 'viewed': 15}]});
    expect((u.viewed, u.total, u.pct), (15, 147, 10));
    expect(UsageSummary.parse(const {}).pct, 0);
  });

  test('로그인 콜백 주소가 앱·안드로이드 설정에서 같다', () {
    expect(Account.clientId, 'en');
    expect(File('android/app/build.gradle.kts').readAsStringSync(), contains('manifestPlaceholders["authScheme"] = "${Account.scheme}"'));
  });

  testWidgets('프로필 — 로그인 전 / 뒤, 로그인 화면', (t) async {
    t.view.physicalSize = const Size(1080, 5200);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await t.pump();
    expect(find.text('로그인'), findsOneWidget);
    expect(find.text('계정 삭제'), findsNothing);
    Account.user.value = {'display_name': '하늘', 'email': 'a@example.com'};
    await t.pump();
    expect(find.text('하늘'), findsOneWidget);
    expect(find.text('로그아웃'), findsOneWidget);
    await t.tap(find.text('계정 삭제'));
    await t.pumpAndSettle();
    expect(find.text('계정을 삭제할까요?'), findsOneWidget);
    await t.pumpWidget(const MaterialApp(home: LoginScreen()));
    await t.pumpAndSettle();
    expect(find.textContaining('로그인은 선택입니다'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
