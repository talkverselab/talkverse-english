import 'dart:io' show Platform;

import 'package:flutter/material.dart';

import '../core/app_flavor.dart';
import '../core/l10n.dart';
import '../services/usage.dart';
import '../core/theme.dart';
import '../services/account.dart';
import '../services/purchase.dart';
import '../widgets/legal_links.dart';
import 'login_screen.dart';

/// 이용권 결제 시트(PAYWALL_SPEC §3, 일본어앱 paywall_screen 을 옮김).
/// 스토어 규정: 가격은 스토어 값만, 기간·자동 갱신·해지 방법을 구매 단추 가까이, 평생은 「서비스 운영 기간 동안」,
/// 구매 복원, 미리 고른 상품 없음, 이용약관·개인정보처리방침 링크. iOS 는 App Store 문구만, 안드로이드는 Google Play 문구만.
class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  static Future<void> show(BuildContext context) {
    Purchase.status.value = null;
    if (Purchase.load.value == 'fail') Purchase.reloadProducts();
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.washi,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (_) => const PaywallScreen(),
    );
  }

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  String? _sel; // 미리 고르지 않는다

  static bool get _ios => Platform.isIOS || Platform.isMacOS;

  String _title(Plan p) => p.pack ? trf('영어 올인원 {0}', [_period(p)]) : _period(p);

  String _period(Plan p) => switch ((p.bundle, p.months)) {
        (false, 1) => tr('1개월'),
        (false, 3) => tr('3개월'),
        (false, 12) => tr('1년'),
        (false, _) => tr('평생 이용권(서비스 운영 기간 동안)'),
        (true, 12) => tr('종합 패키지 1년 — 모든 언어'),
        (true, _) => tr('종합 패키지 평생 — 모든 언어(서비스 운영 기간 동안)'),
      };

  String _terms(Plan p) => p.lifetime ? tr('한 번 결제 · 자동 갱신 없음') : trf('{0}마다 자동 갱신 · 언제든 해지', [p.months == 12 ? tr('1년') : trf('{0}개월', [p.months])]);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: Purchase.status,
      builder: (c, st, _) {
        if (st == 'done' || st == 'restored') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!c.mounted) return;
            // 복원은 성공도 한 줄 알린다(외부 리뷰 12-13)
            if (st == 'restored') ScaffoldMessenger.maybeOf(c)?.showSnackBar(SnackBar(content: Text(tr('구매를 복원했어요.'))));
            if (Navigator.canPop(c)) Navigator.pop(c);
          });
        }
        final busy = st == 'pending';
        return ValueListenableBuilder<String>(
          valueListenable: Purchase.load,
          builder: (c, load, _) {
            final sel = _sel == null ? null : Purchase.plan(_sel!);
            final selPrice = sel == null ? null : Purchase.price(sel.id);
            return SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.paddingOf(context).bottom),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  // 닫기(X)는 늘 보인다 — 끌어내리기만으로 닫히면 못 찾는 사람이 있다(외부 리뷰 12-13)
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(tr('이용권이 필요한 내용이에요'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.beni)),
                        Text(tr('이용권 선택'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.sumi)),
                      ]),
                    ),
                    IconButton(key: const Key('paywall-close'), tooltip: tr('닫기'), icon: const Icon(Icons.close), onPressed: () => Navigator.maybePop(c)),
                  ]),
                  const SizedBox(height: 10),
                  ..._benefits(),
                  const SizedBox(height: 10),
                  if (load == 'fail')
                    _failBox(c)
                  else if (load == 'loading')
                    const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: CircularProgressIndicator()))
                  else if (Purchase.plans.every((x) => Purchase.price(x.id) == null))
                    _failBox(c) // 불러왔지만 파는 상품이 없으면 빈 제목·구매 단추 대신 다시 시도(외부 리뷰 12-13)
                  else ...[
                    if (_onSale((x) => !x.bundle && !x.pack) case final l when l.isNotEmpty) ...[
                      Text(tr('영어'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.sumiLight)),
                      const SizedBox(height: 6),
                      for (final p in l) _planTile(p, busy),
                      const SizedBox(height: 8),
                    ],
                    if (_onSale((x) => x.pack) case final l when l.isNotEmpty) ...[
                      Text(tr('영어 올인원 — 영어·토익·토익스피킹·OPIc·비즈니스'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.sumiLight)),
                      const SizedBox(height: 6),
                      for (final p in l) _planTile(p, busy),
                      Text(tr('묶음의 다른 앱은 같은 Talkverse 계정으로 로그인하면 열립니다.'), key: const Key('paywall-pack-note'), style: const TextStyle(fontSize: 11.5, color: AppColors.sumiLight, height: 1.4)),
                    ],
                    if (Purchase.plans.any((x) => x.bundle && Purchase.price(x.id) != null)) ...[
                    const SizedBox(height: 8),
                    Text(tr('종합 패키지 — Talkverse 모든 언어'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.sumiLight)),
                    const SizedBox(height: 6),
                    for (final p in Purchase.plans.where((x) => x.bundle && Purchase.price(x.id) != null)) _planTile(p, busy),
                    ],
                    const SizedBox(height: 10),
                    if (sel != null && selPrice != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          sel.lifetime
                              ? trf('{0} · {1} · 한 번 결제, 자동 갱신 없음', [_title(sel), selPrice])
                              : trf('{0} · {1} · 기간이 끝나면 같은 가격으로 자동 갱신됩니다. 갱신 24시간 전까지 해지하면 다음 결제가 되지 않습니다.', [_title(sel), selPrice]),
                          style: const TextStyle(fontSize: 12, color: AppColors.sumi, height: 1.45, fontWeight: FontWeight.w600),
                        ),
                      ),
                    FilledButton(
                      key: const Key('paywall-buy'),
                      style: FilledButton.styleFrom(backgroundColor: AppColors.beni, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(54), textStyle: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900), shape: const StadiumBorder()),
                      onPressed: busy || sel == null || selPrice == null ? null : () => Purchase.buy(sel.id),
                      child: busy
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                          : Text(sel == null || selPrice == null ? tr('이용권을 골라 주세요') : '${tr('구매')} · $selPrice'),
                    ),
                  ],
                  // 해지 방법은 상품을 못 불러왔을 때도 보인다(스토어 3.1.2)
                  const SizedBox(height: 8),
                  Text(
                    _ios
                        ? tr('구독 해지: 설정 → 내 이름(Apple 계정) → 구독 → 이 앱 → 구독 취소')
                        : tr('구독 해지: Google Play → 프로필 → 결제 및 정기 결제 → 정기 결제 → 이 앱 → 해지'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.sumiLight, height: 1.4),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton(
                    key: const Key('paywall-restore'),
                    style: OutlinedButton.styleFrom(shape: const StadiumBorder(), side: const BorderSide(color: AppColors.line)),
                    onPressed: busy ? null : () => Purchase.restore(),
                    child: Text(tr('이전 구매 복원'), style: const TextStyle(color: AppColors.sumi, fontWeight: FontWeight.w700)),
                  ),
                  ValueListenableBuilder(
                    valueListenable: Account.user,
                    builder: (c, u, _) => u == null
                        ? TextButton(
                            key: const Key('paywall-login'),
                            onPressed: busy ? null : () => LoginScreen.open(c),
                            child: Text(tr('로그인하면 다른 기기에서도 이용권이 열립니다 (선택)'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: AppColors.ai)),
                          )
                        : Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(tr('로그인됨 — 구매는 Talkverse 계정에 기록되어 다른 기기에서도 열립니다.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                          ),
                  ),
                  // 결과 문구는 상품 목록 밖(복원 단추 바로 밑) — 목록을 못 불러와도 보인다(외부 리뷰 12-13)
                  if (_msg(st) case final m?)
                    Padding(
                      key: const Key('paywall-msg'),
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(m, textAlign: TextAlign.center, style: TextStyle(color: st == 'error' || st == 'storeError' ? Colors.redAccent : AppColors.sumi, fontWeight: FontWeight.w700)),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    _ios
                        ? tr('결제는 App Store 에서 처리됩니다. 표시 가격은 스토어 가격을 따르며 세금이 포함될 수 있습니다.')
                        : tr('결제는 Google Play 에서 처리됩니다. 표시 가격은 스토어 가격을 따르며 세금이 포함될 수 있습니다.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11, color: AppColors.muted, height: 1.4),
                  ),
                  for (final line in [Usage.storeRefundLine, if (Usage.records) Usage.storeRecordLine])
                    Text(line, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppColors.muted, height: 1.4)),
                  const LegalLinks(),
                ]),
              ),
            );
          },
        );
      },
    );
  }

  static List<Plan> _onSale(bool Function(Plan) f) => [for (final p in Purchase.plans) if (f(p) && Purchase.price(p.id) != null) p];

  /// 이용권이 여는 것과 계속 무료인 것 — 앱마다 다르다(services/entitlement.dart 와 같은 범위).
  List<Widget> _benefits() => switch (AppFlavor.current) {
        AppFlavor.english => [
            _row(Icons.check_circle, tr('토크버스 커리큘럼 2단계 이상')),
            _row(Icons.check_circle, tr('주제별 회화 L2~L4 전체')),
            _row(Icons.check_circle, tr('언어감각 익히기 S6부터')),
            _row(Icons.check_circle_outline, tr('자주 쓰는 문장 전부·회화 L1 절반·L2~L4 다섯 편씩·단어·발음은 계속 무료'), muted: true),
          ],
        AppFlavor.toeic => [
            _row(Icons.check_circle, tr('유형별 연습 문제 전체')),
            _row(Icons.check_circle, tr('비즈니스 회화 전체')),
            _row(Icons.check_circle_outline, tr('유형마다 첫 세트·회화 다섯 편·단어·발음은 계속 무료'), muted: true),
          ],
        AppFlavor.toeicSpeaking || AppFlavor.opic => [
            _row(Icons.check_circle, tr('유형별 말하기 연습 전체')),
            _row(Icons.check_circle, tr('이어서 말하는 세트 전체')),
            _row(Icons.check_circle_outline, tr('유형마다 첫 세트·단어·발음은 계속 무료'), muted: true),
          ],
      };

  static String? _msg(String? st) => switch (st) {
        'error' => tr('결제를 마치지 못했습니다. 다시 시도해 주세요.'),
        'nothing' => tr('복원할 구매가 없습니다.'),
        'expired' => tr('기간이 끝난 구독입니다. 다시 구독하면 열립니다.'),
        'storeError' => tr('스토어에 연결하지 못했어요. 다시 시도해 주세요.'),
        _ => null,
      };

  // 상품을 못 불러오면 끝없이 돌지 않고 다시 시도·닫기(§3)
  Widget _failBox(BuildContext c) => Container(
        key: const Key('paywall-fail'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line)),
        child: Column(children: [
          Text(tr('스토어에 연결하지 못했어요. 잠시 뒤 다시 시도해 주세요.'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.sumi)),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('닫기'))),
            const SizedBox(width: 8),
            FilledButton(onPressed: Purchase.reloadProducts, child: Text(tr('다시 시도'))),
          ]),
        ]),
      );

  Widget _planTile(Plan p, bool busy) {
    final on = _sel == p.id;
    final price = Purchase.price(p.id)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Semantics(
        selected: on,
        button: true,
        label: '${_title(p)} $price ${_terms(p)}',
        child: InkWell(
          key: Key('plan-${p.id}'),
          borderRadius: BorderRadius.circular(12),
          onTap: busy ? null : () => setState(() => _sel = p.id),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: on ? AppColors.beni.withValues(alpha: 0.08) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: on ? AppColors.beni : AppColors.line, width: on ? 2 : 1),
            ),
            child: Row(children: [
              Icon(on ? Icons.radio_button_checked : Icons.radio_button_off, size: 20, color: on ? AppColors.beni : AppColors.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_title(p), style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                  Text(_terms(p), style: const TextStyle(fontSize: 11.5, color: AppColors.sumiLight)),
                ]),
              ),
              Text(price, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.sumi)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _row(IconData icon, String text, {bool muted = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18, color: muted ? AppColors.muted : AppColors.matcha),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(fontSize: 13.5, height: 1.35, color: muted ? AppColors.muted : AppColors.sumi, fontWeight: FontWeight.w600))),
        ]),
      );
}

/// 잠긴 곳에 붙는 자물쇠 표시.
class LockBadge extends StatelessWidget {
  const LockBadge({super.key});
  @override
  Widget build(BuildContext context) => const Icon(Icons.lock_outline, size: 18, color: AppColors.muted, key: Key('lock'));
}
