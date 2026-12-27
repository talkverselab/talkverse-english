import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart' show PurchaseStateWrapper, ReplacementMode;
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_flavor.dart';
import '../core/prefs.dart';
import 'account.dart';

/// 판매 상품 하나 — 가격은 스토어가 정한다(코드에 원화·할인을 두지 않음, PAYWALL_SPEC §3).
class Plan {
  final String id;
  final int months; // 0 = 평생
  final bool bundle; // 종합(모든 언어)
  final bool pack; // 영어 올인원(영어 + 토익 + 토익스피킹 + OPIc + 비즈니스)
  const Plan(this.id, this.months, {this.bundle = false, this.pack = false});
  bool get lifetime => months == 0;
}

/// 앱 안 결제(이용권) — 결제는 스토어(iOS StoreKit · Android Play Billing), 결과는 기기에 저장(PAYWALL_SPEC §4).
/// 일본어앱 lib/services/purchase.dart 를 옮김. 로그인했으면 영수증을 서버로 보내 계정에 붙인다(로그인 전이면 [pendingKey] 에 모아 둠).
/// - 언어 상품 `lang_en_1m`·`_3m`·`_1y`(자동 갱신 구독)·`_life`(평생), 종합 `all_1y`·`all_life`.
/// - 영어 올인원 `en_pack_1m`·`_1y`·`_life`(사용자 확정 2026-11-22, 앱 코드 2026-12-27) — 토익·토익스피킹·OPIc 앱은 이것만 판다.
///   스토어 구매는 산 앱에만 남는다 — 묶음의 다른 앱은 같은 계정으로 로그인하면 서버 이용권으로 열린다.
/// - 구독 기한(기기): iOS 는 거래마다 날짜가 새로 오므로 「거래 시각 + 기간 + 3일」. 안드로이드는 갱신돼도 첫 결제일이 그대로 와서
///   그 계산이면 첫 갱신 뒤 잠긴다 → 스토어가 「지금 가진 구독」으로 돌려주면(시작 때 조용한 복원·구매) 그때부터 3일 더 열어 두고,
///   시작할 때마다 다시 물어 늘린다(해지하면 스토어가 더는 돌려주지 않아 3일 뒤 닫힘, 외부 리뷰 12-13 — ja 6e1ee8d 와 같음).
/// - 저장: Prefs `entitlement_v1`(= `en_entitlement_v1`), 종합 상품은 22개 언어 공통 `all_entitlement_v1` 에도.
class Purchase {
  Purchase._();

  static const lang = 'en';
  static const _langPlans = [Plan('lang_en_1m', 1), Plan('lang_en_3m', 3), Plan('lang_en_1y', 12), Plan('lang_en_life', 0)];
  static const _packPlans = [Plan('en_pack_1m', 1, pack: true), Plan('en_pack_1y', 12, pack: true), Plan('en_pack_life', 0, pack: true)];
  static const _allPlans = [Plan('all_1y', 12, bundle: true), Plan('all_life', 0, bundle: true)];
  static bool get _english => AppFlavor.current == AppFlavor.english;

  /// 이 앱이 파는 상품(스토어에 없는 것은 결제 화면에 안 보인다).
  static List<Plan> get plans => _english ? const [..._langPlans, ..._packPlans, ..._allPlans] : _packPlans;

  /// 이 앱을 여는 상품인가.
  static bool opens(String id) => id.startsWith('en_pack_') || (_english && (id.startsWith('lang_${lang}_') || id.startsWith('all_')));
  static const _key = 'entitlement_v1';
  static const pendingKey = 'iap_pending'; // 서버로 보낼 영수증
  static const allKey = 'all_entitlement_v1'; // 접두 없음 — 통합 앱의 모든 언어가 같이 본다

  /// 상품 ID → 만료 시각(ms, 평생이면 0)
  static final owned = ValueNotifier<Map<String, int>>(const {});
  static final products = ValueNotifier<Map<String, ProductDetails>>(const {});
  /// 상품 불러오기: 'loading' · 'ok' · 'fail'(스토어 연결 실패 — 결제 화면은 「잠시 뒤 다시 시도」).
  static final load = ValueNotifier<String>('loading');
  /// 구매 진행: null · 'pending' · 'error' · 'done' · 'restored' · 'nothing' · 'expired'(복원됐지만 기한이 끝난 구독) · 'storeError'(복원 중 스토어 연결 실패)
  static final status = ValueNotifier<String?>(null);
  static StreamSubscription<List<PurchaseDetails>>? _sub;

  /// 통합 앱이면 false — 통합 앱의 공용 결제가 스트림 하나를 듣고 [onPurchaseUpdates] 로 넘긴다(일본어앱과 같은 연결).
  static bool ownStream = true;
  static bool _restoring = false, _restoredAny = false, _expiredAny = false;

  /// 영어의 기간 구독 상품인가 — 영어 또는 영어 올인원(평생·종합·다른 언어는 아님). 둘은 겹치므로 서로 바꿔 탄다.
  static bool isLangSub(String id) => RegExp('^(lang_$lang|en_pack)_\\d+[my]\$').hasMatch(id);

  /// [id] 를 살 때 대신 끝낼 옛 구독 — Play 가 준 살아 있는 구매 중 영어·올인원의 다른 기간 구독(가장 최근 것). 없으면 null.
  @visibleForTesting
  static GooglePlayPurchaseDetails? subToReplace(String id, List<GooglePlayPurchaseDetails> live) {
    if (!isLangSub(id)) return null;
    final subs = [
      for (final p in live)
        if (p.productID != id && isLangSub(p.productID) && p.billingClientPurchase.purchaseState == PurchaseStateWrapper.purchased) p,
    ]..sort((a, b) => b.billingClientPurchase.purchaseTime.compareTo(a.billingClientPurchase.purchaseTime));
    return subs.firstOrNull;
  }

  static Plan? plan(String id) => plans.where((p) => p.id == id).firstOrNull;

  /// 이 앱을 열 수 있는가 — [opens] 상품 중 기한이 남은 것이 있으면.
  static bool get active {
    final now = DateTime.now().millisecondsSinceEpoch;
    return owned.value.entries.any((e) => opens(e.key) && (e.value == 0 || e.value > now));
  }

  static Map<String, int> _read(String? raw) {
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map).map((k, v) => MapEntry('$k', (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  /// 기기 저장을 읽고(종합 이용권 공통 키 포함), 스토어 상품·스트림을 연다. 앱 시작 때 한 번.
  static Future<void> configure() async {
    final p = await Prefs.getInstance();
    final raw = await SharedPreferences.getInstance();
    owned.value = {..._read(raw.getString(allKey)), ..._read(p.getString(_key))};
    if (kIsWeb || !(Platform.isIOS || Platform.isAndroid)) {
      load.value = 'fail';
      return;
    }
    Account.user.removeListener(_onAccount);
    Account.user.addListener(_onAccount);
    if (ownStream) _sub ??= InAppPurchase.instance.purchaseStream.listen(onPurchaseUpdates, onError: (_) => status.value = 'error');
    await reloadProducts();
    // 시작 때 복원 조회는 안드로이드만(조용히). iOS 는 restorePurchases 가 Apple ID 암호 창을 띄울 수 있어
    // 미완료 거래 자동 수신(purchaseStream) + 사용자가 누르는 「구매 복원」 단추만(uk 기준 통일 2026-11-23).
    if (Platform.isAndroid) {
      try {
        await InAppPurchase.instance.restorePurchases();
      } catch (_) {}
    }
  }

  /// 상품 정보를 다시 받는다(결제 화면의 「다시 시도」). 끝없이 기다리지 않게 12초 제한.
  static Future<void> reloadProducts() async {
    load.value = 'loading';
    try {
      if (!await InAppPurchase.instance.isAvailable().timeout(const Duration(seconds: 8))) {
        load.value = 'fail';
        return;
      }
      final r = await InAppPurchase.instance.queryProductDetails({for (final x in plans) x.id}).timeout(const Duration(seconds: 12));
      products.value = {for (final d in r.productDetails) d.id: d};
      load.value = products.value.isEmpty ? 'fail' : 'ok';
    } catch (_) {
      load.value = 'fail';
    }
  }

  /// 스토어 표시 가격. 상품을 못 받았으면 null.
  static String? price(String id) => products.value[id]?.price;

  static Future<bool> buy(String id) async {
    final d = products.value[id];
    if (d == null) {
      status.value = 'error';
      return false;
    }
    status.value = 'pending';
    try {
      // 안드로이드: 이 언어의 다른 기간 구독이 살아 있으면 「구독 바꾸기」로 산다(두 번 결제되지 않게).
      // 살아 있는지는 사기 직전에 Play 에 묻는다 — 기억해 둔 구독은 그사이 끝났거나 바뀌었을 수 있다(전 앱 공통 2026-12-25).
      var param = PurchaseParam(productDetails: d);
      if (!kIsWeb && Platform.isAndroid && isLangSub(id)) {
        final past = await InAppPurchase.instance.getPlatformAddition<InAppPurchaseAndroidPlatformAddition>().queryPastPurchases().timeout(const Duration(seconds: 10));
        if (past.error != null) {
          status.value = 'error'; // 옛 구독이 있는지 모르는 채로 새 구독을 팔지 않는다
          return false;
        }
        final old = subToReplace(id, past.pastPurchases);
        if (old != null) {
          param = GooglePlayPurchaseParam(productDetails: d, changeSubscriptionParam: ChangeSubscriptionParam(oldPurchaseDetails: old, replacementMode: ReplacementMode.withTimeProration));
        }
      }
      final ok = await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
      if (!ok) status.value = 'error';
      return ok;
    } catch (_) {
      status.value = 'error'; // 스토어 호출 예외 — 「처리 중」에 멈추지 않게
      return false;
    }
  }

  /// 구매 복원(스토어 심사 요구). 결과는 [status] 로: 'restored' · 'nothing' · 'expired' · 'storeError'.
  static Future<void> restore() async {
    _restoring = true;
    _restoredAny = false;
    _expiredAny = false;
    status.value = 'pending';
    try {
      await InAppPurchase.instance.restorePurchases().timeout(const Duration(seconds: 30));
    } catch (_) {
      // 스토어 오류·시간 초과 — 「복원할 구매 없음」이 아니라 연결 실패로 알린다(외부 리뷰 12-13)
      _restoring = false;
      status.value = _restoredAny ? 'restored' : 'storeError';
      return;
    }
    // 복원할 것이 없으면 스트림에 아무것도 안 오는 플랫폼이 있다 — 잠시 뒤 결과를 정한다
    Future.delayed(const Duration(seconds: 4), () {
      if (_restoring) {
        _restoring = false;
        status.value = _restoredAny ? 'restored' : (_expiredAny ? 'expired' : 'nothing');
      }
    });
  }

  static String? _known(String id) => opens(id) ? id : null;

  /// 구매 갱신 처리. 단독 앱은 스토어 스트림이 직접 부르고, 통합 앱은 공용 결제가 영어 상품(lang_en_*·en_pack_*·all_*)만 골라 부른다.
  static Future<void> onPurchaseUpdates(List<PurchaseDetails> list) async {
    for (final pd in list) {
      final id = _known(pd.productID);
      switch (pd.status) {
        case PurchaseStatus.pending:
          if (!_restoring) status.value = 'pending';
        case PurchaseStatus.error:
          status.value = 'error';
        case PurchaseStatus.canceled:
          status.value = null;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (id != null) {
            await grant(id, int.tryParse(pd.transactionDate ?? ''), live: pd is GooglePlayPurchaseDetails);
            unawaited(_queueReceipt(pd));
            final exp = owned.value[id] ?? 0;
            if (pd.status == PurchaseStatus.restored && exp != 0 && exp <= DateTime.now().millisecondsSinceEpoch) {
              // 기한이 끝난 옛 구독은 「복원됨」으로 세지 않는다(창을 닫지 않고 「기간이 끝난 구독」 안내)
              _expiredAny = true;
              if (ownStream && pd.pendingCompletePurchase) await InAppPurchase.instance.completePurchase(pd);
              continue;
            }
            _restoredAny = true;
            if (status.value == 'pending' || _restoring) status.value = pd.status == PurchaseStatus.restored ? 'restored' : 'done';
            _restoring = false;
          }
      }
      if (ownStream && pd.pendingCompletePurchase) await InAppPurchase.instance.completePurchase(pd);
    }
  }

  /// [live] = 안드로이드 스토어가 「지금 가진 구독」으로 돌려준 것(끝난 구독은 돌려주지 않음) → 지금부터 3일은 연다.
  static int expiry(String id, int? txMs, {bool live = false}) {
    final months = plan(id)?.months ?? (id.endsWith('_1m') ? 1 : id.endsWith('_3m') ? 3 : id.endsWith('_1y') ? 12 : 0);
    if (months == 0) return 0;
    final t = DateTime.fromMillisecondsSinceEpoch(txMs ?? DateTime.now().millisecondsSinceEpoch);
    final byTxn = DateTime(t.year, t.month + months, t.day + 3, t.hour, t.minute).millisecondsSinceEpoch;
    if (!live) return byTxn;
    final now3 = DateTime.now().add(const Duration(days: 3)).millisecondsSinceEpoch;
    return now3 > byTxn ? now3 : byTxn;
  }

  /// 이용권 기록(기한이 더 긴 것이 있으면 유지).
  @visibleForTesting
  static Future<void> grant(String id, int? txMs, {bool live = false}) async {
    final exp = expiry(id, txMs, live: live);
    final cur = owned.value[id];
    final keep = cur != null && (cur == 0 || (exp != 0 && cur > exp));
    if (!keep) owned.value = {...owned.value, id: exp};
    final p = await Prefs.getInstance();
    await p.setString(_key, jsonEncode(owned.value));
    if (id.startsWith('all_')) {
      final raw = await SharedPreferences.getInstance();
      final all = _read(raw.getString(allKey))..[id] = owned.value[id]!;
      await raw.setString(allKey, jsonEncode(all));
    }
  }

  // ── 서버 영수증(POST /me/purchases) — 계정에 붙으면 다른 기기에서도 이용권이 열린다 ──
  static void _onAccount() {
    if (Account.signedIn) flushReceipts();
  }

  static Future<void> _queueReceipt(PurchaseDetails pd) async {
    final rec = {
      'platform': Platform.isIOS ? 'ios' : 'android',
      'product_id': pd.productID,
      if (Platform.isIOS) 'transaction_id': pd.purchaseID,
      if (Platform.isAndroid) 'purchase_token': pd.verificationData.serverVerificationData,
    };
    await queueReceipt(rec);
    await flushReceipts();
  }

  @visibleForTesting
  static Future<void> queueReceipt(Map<String, dynamic> rec) async {
    final p = await Prefs.getInstance();
    await p.setStringList(pendingKey, {...?p.getStringList(pendingKey), jsonEncode(rec)}.toList());
  }

  static bool _flushing = false, _again = false;

  /// 쌓인 영수증을 계정에 붙인다. 서버가 받은 것(200)과 잘못된 것(400)만 지우고 나머지는 남겨 다음에 다시 보낸다.
  /// 한 번에 하나만 돈다 — 보내는 사이 들어온 영수증은 끝난 뒤 이어서 보낸다.
  static Future<void> flushReceipts({http.Client? client, @visibleForTesting Future<String?> Function()? token}) async {
    if (_flushing) {
      _again = true;
      return;
    }
    _flushing = true;
    var sent = false;
    try {
      final at = await (token ?? Account.accessToken)();
      if (at == null) return;
      final p = await Prefs.getInstance();
      for (final s in [...?p.getStringList(pendingKey)]) {
        try {
          final uri = Uri.parse('${Account.base}/me/purchases');
          final headers = {'Authorization': 'Bearer $at', 'Content-Type': 'application/json'};
          final body = jsonEncode({...jsonDecode(s) as Map<String, dynamic>, 'client_id': Account.clientId});
          final r = await (client?.post(uri, headers: headers, body: body) ?? http.post(uri, headers: headers, body: body)).timeout(const Duration(seconds: 15));
          if (r.statusCode == 200) sent = true;
          if (r.statusCode == 200 || r.statusCode == 400) {
            await p.setStringList(pendingKey, [...?p.getStringList(pendingKey)]..remove(s));
          }
        } catch (_) {} // 연결 실패 — 남겨 두고 다음에
      }
    } finally {
      _flushing = false;
    }
    if (sent && token == null) await Account.refresh(); // 이용권 다시 받기
    if (_again) {
      _again = false;
      await flushReceipts(client: client, token: token);
    }
  }

  @visibleForTesting
  static void debugReset() {
    owned.value = const {};
    products.value = const {};
    load.value = 'loading';
    status.value = null;
  }
}
