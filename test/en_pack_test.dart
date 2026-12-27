import 'dart:convert';
import 'dart:io';

import 'package:english_universe/core/app_flavor.dart';
import 'package:english_universe/exam/exam_data.dart';
import 'package:english_universe/exam/exam_menu.dart';
import 'package:english_universe/screens/paywall_screen.dart';
import 'package:english_universe/screens/profile_screen.dart';
import 'package:english_universe/services/account.dart';
import 'package:english_universe/services/dialogue_service.dart';
import 'package:english_universe/services/entitlement.dart';
import 'package:english_universe/services/purchase.dart';
import 'package:english_universe/services/usage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 영어 올인원(en_pack_*, 2026-12-27) — 앱마다 파는 상품, 여는 상품, 잠금.
Json _json(String p) => jsonDecode(File(p).readAsStringSync()) as Json;
ExamBook _book(String e) => ExamBook.parse(e, _json('assets/data/exam/formats.json'), _json('assets/data/exam/$e.json'));
void _stock() {
  Purchase.load.value = 'ok';
  Purchase.products.value = {for (final p in Purchase.plans) p.id: ProductDetails(id: p.id, title: p.id, description: '', price: '₩1', rawPrice: 1, currencyCode: 'KRW')};
}

void main() {
  const exams = [AppFlavor.toeic, AppFlavor.toeicSpeaking, AppFlavor.opic];
  void reset() {
    AppFlavor.debugCurrent = null;
    Purchase.debugReset();
    Account.user.value = null;
    Account.entitlements.value = const [];
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    reset();
  });
  tearDown(reset);

  test('파는 상품 — 영어앱은 영어·올인원·종합, 시험 앱은 올인원만', () {
    expect([for (final p in Purchase.plans) p.id], ['lang_en_1m', 'lang_en_3m', 'lang_en_1y', 'lang_en_life', 'en_pack_1m', 'en_pack_1y', 'en_pack_life', 'all_1y', 'all_life']);
    for (final f in exams) {
      AppFlavor.debugCurrent = f;
      expect([for (final p in Purchase.plans) p.id], ['en_pack_1m', 'en_pack_1y', 'en_pack_life']);
    }
  });

  test('올인원은 네 앱을 모두 열고, 영어 한 개 이용권은 시험 앱을 열지 않는다', () async {
    await Purchase.grant('en_pack_1y', DateTime.now().millisecondsSinceEpoch);
    for (final f in AppFlavor.values) {
      AppFlavor.debugCurrent = f;
      expect(Entitlement.premium, isTrue, reason: f.id);
    }
    Purchase.owned.value = {'lang_en_life': 0};
    AppFlavor.debugCurrent = AppFlavor.english;
    expect(Entitlement.premium, isTrue);
    for (final f in exams) {
      AppFlavor.debugCurrent = f;
      expect(Entitlement.premium, isFalse, reason: f.id);
    }
    Purchase.owned.value = {'en_pack_1m': DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch};
    expect(Entitlement.premium, isFalse);
    expect(Purchase.expiry('en_pack_1m', DateTime(2026, 11, 23).millisecondsSinceEpoch), DateTime(2026, 12, 26).millisecondsSinceEpoch);
    expect(Purchase.expiry('en_pack_life', 1), 0);
  });

  test('계정의 이용권 — 앱마다 제 이름만 본다', () {
    Account.entitlements.value = const ['en'];
    expect(Entitlement.owned, isTrue);
    AppFlavor.debugCurrent = AppFlavor.toeicSpeaking;
    expect(Entitlement.owned, isFalse);
    Account.entitlements.value = const ['en', 'toeic_speaking'];
    expect(Entitlement.owned, isTrue);
  });

  test('안드로이드 — 영어 구독과 올인원 구독은 바꿔 탄다(두 번 결제 막기)', () {
    GooglePlayPurchaseDetails p(String id) => GooglePlayPurchaseDetails.fromPurchase(PurchaseWrapper(
        orderId: 'o', packageName: 'p', purchaseTime: 1, purchaseToken: 't', signature: 's', products: [id], isAutoRenewing: true, originalJson: '{}', isAcknowledged: true, purchaseState: PurchaseStateWrapper.purchased)).first;
    expect(Purchase.subToReplace('en_pack_1y', [p('en_pack_1m')])?.productID, 'en_pack_1m');
    expect(Purchase.subToReplace('en_pack_1m', [p('lang_en_1y')])?.productID, 'lang_en_1y');
    expect(Purchase.subToReplace('lang_en_1m', [p('en_pack_1y')])?.productID, 'en_pack_1y');
    expect(Purchase.subToReplace('en_pack_1y', [p('en_pack_life'), p('lang_ja_1m'), p('all_1y')]), isNull);
  });

  test('로그인 콜백 — 네 앱이 서로 다르고 안드로이드 설정과 같다', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect({for (final f in AppFlavor.values) f.authScheme}.length, AppFlavor.values.length);
    for (final f in AppFlavor.values) {
      final block = gradle.split('create("${f.id}")')[1].split('create("').first;
      expect(block, contains('manifestPlaceholders["authScheme"] = "${f.authScheme}"'));
    }
    AppFlavor.debugCurrent = AppFlavor.toeic;
    expect((Account.clientId, Account.scheme, Usage.records), ('toeic', 'talkverse.en.toeic', false));
  });

  test('무료 세트 — 유형마다 하나, 이어 풀기는 안의 것이 모두 무료일 때, 표시 없는 옛 자료는 첫 세트', () {
    for (final f in exams) {
      AppFlavor.debugCurrent = f;
      final b = _book(f.id);
      for (final p in b.parts) {
        expect([for (final s in b.setsOf(p)) Entitlement.examOpen(b, s)], [true, for (var i = 1; i < b.setsOf(p).length; i++) false], reason: p.id);
      }
      final d = _json('assets/data/exam/${f.id}.json');
      for (final s in maps(d['sets'])) {
        s.remove('free');
      }
      final old = ExamBook.parse(f.id, _json('assets/data/exam/formats.json'), d);
      expect([for (final s in old.sets) old.isFree(s)], [for (final s in b.sets) b.isFree(s)]);
    }
    final opic = _book('opic');
    expect([for (final m in opic.mocks) if (opic.isFree(m)) m['id']], ['op_combo_home']);
    expect(_book('toeic_speaking').mocks.any(_book('toeic_speaking').isFree), isFalse);
  });

  test('토익 비즈니스 회화 — 다섯 편 무료', () {
    AppFlavor.debugCurrent = AppFlavor.toeic;
    final eps = [for (final f in Directory('assets/data/toeic/dialogues').listSync(recursive: true).whereType<File>()) Dialogue.fromJson(_json(f.path))];
    expect((eps.where(Entitlement.episodeOpen).length, eps.length), (5, 18));
  });

  testWidgets('시험 목록 — 잠긴 세트는 자물쇠, 누르면 올인원만 있는 결제 화면, 사면 그 자리에서 열린다', (t) async {
    t.view.physicalSize = const Size(320 * 3, 9000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    AppFlavor.debugCurrent = AppFlavor.toeic;
    _stock();
    final b = _book('toeic'), part = b.parts.firstWhere((p) => p.id == 'p5');
    await t.pumpWidget(MaterialApp(home: ExamListScreen(book: b, part: part)));
    await t.pumpAndSettle();
    expect(find.byType(LockBadge), findsNWidgets(b.setsOf(part).length - 1));
    await t.tap(find.byType(LockBadge).first);
    await t.pumpAndSettle();
    expect(find.byType(PaywallScreen), findsOneWidget);
    expect(find.byKey(const Key('plan-en_pack_1y')), findsOneWidget);
    expect(find.byKey(const Key('plan-lang_en_1y')), findsNothing);
    expect(find.byKey(const Key('paywall-pack-note')), findsOneWidget);
    expect(find.text(Usage.storeRecordLine), findsNothing);
    await t.tap(find.byKey(const Key('paywall-close')));
    await t.pumpAndSettle();
    await t.runAsync(() => Purchase.grant('en_pack_life', null));
    await t.pumpAndSettle();
    expect(find.byType(LockBadge), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('영어앱 결제 화면 — 스토어에 올인원이 없으면 올인원 칸이 안 보인다', (t) async {
    t.view.physicalSize = const Size(320 * 3, 6000);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    _stock();
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: PaywallScreen())));
    await t.pump();
    expect(find.byKey(const Key('plan-en_pack_1m')), findsOneWidget);
    Purchase.products.value = {...Purchase.products.value}..removeWhere((k, _) => k.startsWith('en_pack_'));
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: PaywallScreen(key: Key('again')))));
    await t.pump();
    expect(find.byKey(const Key('plan-lang_en_1m')), findsOneWidget);
    expect(find.byKey(const Key('paywall-pack-note')), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('시험 앱 프로필 — 로그인과 이용권 칸이 있다', (t) async {
    t.view.physicalSize = const Size(1080, 5200);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    AppFlavor.debugCurrent = AppFlavor.opic;
    await t.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await t.pump();
    expect(find.text('로그인'), findsOneWidget);
    expect(find.text('영어 올인원 — 모든 연습 세트 열기'), findsOneWidget);
  });
}
