import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/ui_lang.dart';
import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/l0_audio.dart';
import '../services/script_sync.dart';
import '../services/usage.dart';
import '../widgets/l0_map.dart';

/// 토크버스 커리큘럼 L0 — 자주 쓰는 문장, 하루 20문장(베트남어앱 l0_course_screen 을 옮김, 2026-12-02).
/// 2일차부터 **맨 위에 누적 복습(필수)**, 달성률은 낮아도 그대로 보여 준다. 꾸짖는 말은 없다 — 칭찬만.
/// 누적 복습 = 플래시카드. 한국어 뜻을 보고 말해 본 뒤 카드를 뒤집고, **아는 문장만 체크**한다.
/// 달성률 = 복습한 문장 묶음 가운데 체크한(아는) 문장의 비율. 소리는 서버 녹음 먼저, 없으면 기기 TTS(L0Audio). 그림은 아직 없다.
class L0Item {
  final String id, en, ko;
  const L0Item(this.id, this.en, this.ko);
}

class L0Data {
  static const perDay = 20;
  static const asset = 'assets/data/sentences/en_l0_sentences.json';
  static Future<List<L0Item>>? _f;
  /// 서버 원고(ScriptSync)에 새 판이 있으면 그것, 없으면 앱에 묶은 파일.
  static Future<List<L0Item>> load() {
    if (_rev != ScriptSync.instance.rev) _f = null; // 읽은 뒤에 서버 원고가 새로 왔다
    _rev = ScriptSync.instance.rev;
    return _f ??= ScriptSync.instance.load(asset.substring('assets/data/'.length)).then(parse);
  }

  static int _rev = 0;

  /// 시험용 — 파일을 읽지 않고 문장을 꽂는다(위젯 테스트의 가짜 시계에서는 파일 읽기가 끝나지 않는다).
  @visibleForTesting
  static void debugSet(List<L0Item> items) {
    _rev = ScriptSync.instance.rev;
    _f = SynchronousFuture(items);
  }

  static List<L0Item> parse(String raw) => [
        for (final s in (jsonDecode(raw) as Map<String, dynamic>)['sets'] as List)
          for (final x in (s as Map<String, dynamic>)['sentences'] as List) L0Item(x['id'] as String, x['en'] as String, x['ko'] as String? ?? ''),
      ];

  static int dayCount(List<L0Item> all) => (all.length / perDay).ceil();
  static List<L0Item> newOf(List<L0Item> all, int day) => all.skip((day - 1) * perDay).take(perDay).toList();
  static List<L0Item> reviewOf(List<L0Item> all, int day) => all.take((day - 1) * perDay).toList();

  /// 누적 복습 안내(사용자 원문 2026-11-25, 베트남어앱과 같은 말).
  static String message(int day) {
    if (day >= 10) return tr('놀랍지 않나요? 하루 10~20분이면 2주 만에 200문장을 80% 이상 말할 수 있어요.');
    if (day >= 6) return tr('한 주 더 복습하면 80%가 돼요.');
    if (day >= 5) return tr('5일을 채웠어요. 달성률이 50% 이상 올라갈 거예요.');
    return tr('달성률이 10%가 나와도 괜찮아요. 믿고 5일만 누적 복습해 보세요.');
  }

  static int rate(Set<String> known, List<L0Item> items) => items.isEmpty ? 0 : (items.where((x) => known.contains(x.id)).length * 100 / items.length).round();
}

/// 칭찬 — 얼마 만에 오든, 몇 %든 칭찬한다(사용자 지시 2026-11-25).
class L0Cheer {
  /// 달성률 10% 단위 고지(10·20·…·100). [best] = 지금까지 넘은 가장 높은 고지.
  static int step(int pct) => pct ~/ 10 * 10;
  static String? rate(int best, int pct) {
    final s = step(pct);
    if (s <= best || s == 0) return null;
    if (s >= 100) return tr('🏆 달성률 100%! 전부 말했어요. 정말 대단해요!');
    if (s >= 80) return trf('🎉 달성률 {0}% 달성! 목표였던 80%를 넘었어요!', [s]);
    if (s >= 50) return trf('🎉 달성률 {0}% 달성! 절반을 넘었어요. 입에 붙기 시작했어요.', [s]);
    if (s >= 20) return trf('👏 달성률 {0}% 달성! 지난번보다 더 많이 말했어요.', [s]);
    return tr('👏 달성률 10% 달성! 첫 고지를 넘었어요. 이대로만 하면 돼요.');
  }

  /// 지난번 복습한 날과 오늘 사이([gap]일, 처음이면 null).
  static String gap(int? gap, int streak) {
    if (gap == null) return tr('🌱 첫 복습을 해냈어요. 시작이 제일 어려운 거예요!');
    if (gap <= 0) return tr('💪 오늘 또 했어요! 한 번 더 한 만큼 입에 더 붙어요.');
    if (gap == 1) return trf('🔥 {0}일째 매일 하고 있어요. 최고예요!', [streak]);
    if (gap <= 3) return tr('👍 3일 안에 돌아왔어요. 잊기 전에 딱 맞춰 왔어요!');
    if (gap <= 7) return tr('😊 일주일 안에 돌아왔어요. 다시 온 게 제일 잘한 거예요!');
    return tr('🤗 다시 돌아왔어요! 돌아온 것만으로 충분히 잘했어요.');
  }

  static String _day(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// 복습 한 번을 기록하고 칭찬 줄들을 돌려준다.
  static Future<List<String>> record(int pct, {DateTime? now}) async {
    final p = await Prefs.getInstance();
    final today = now ?? DateTime.now();
    final last = DateTime.tryParse(p.getString('l0_last_v1') ?? '');
    final g = last == null ? null : DateTime(today.year, today.month, today.day).difference(DateTime(last.year, last.month, last.day)).inDays;
    var streak = p.getInt('l0_streak_v1') ?? 0;
    streak = g == null ? 1 : g == 0 ? (streak < 1 ? 1 : streak) : g == 1 ? streak + 1 : 1;
    final best = p.getInt('l0_best_v1') ?? 0;
    final r = rate(best, pct);
    await p.setString('l0_last_v1', _day(today));
    await p.setInt('l0_streak_v1', streak);
    if (step(pct) > best) await p.setInt('l0_best_v1', step(pct));
    return [?r, gap(g, streak)];
  }

  static Future<int> streak() async => (await Prefs.getInstance()).getInt('l0_streak_v1') ?? 0;
}

/// 기록 — 말할 수 있는 문장(문장 id), 새 문장을 본 날, 누적 복습을 마친 날.
class L0Progress {
  static const _known = 'l0_known_v1', _days = 'l0_days_v1', _reviewed = 'l0_reviewed_v1';
  static Future<Set<String>> _get(String k) async => ((await Prefs.getInstance()).getStringList(k) ?? const []).toSet();
  static Future<Set<String>> known() => _get(_known);
  static Future<Set<String>> days() => _get(_days);
  static Future<Set<String>> reviewed() => _get(_reviewed);
  static Future<void> _add(String k, String v) async {
    final p = await Prefs.getInstance();
    await p.setStringList(k, ({...?p.getStringList(k), v}).toList());
  }

  static Future<void> markDay(int day) => _add(_days, '$day');
  static Future<void> markReviewed(int day) => _add(_reviewed, '$day');
  static Future<void> setKnown(String id, bool ok) async {
    final p = await Prefs.getInstance();
    final s = (p.getStringList(_known) ?? const []).toSet();
    ok ? s.add(id) : s.remove(id);
    await p.setStringList(_known, s.toList());
  }
}

const _green = AppColors.matcha;
const _greenBg = Color(0xFFE2F5EC);

void _say(String en) => L0Audio.speak(en);

/// 달성률 막대 — 왼쪽 「달성률」, 가운데 막대, 오른쪽 %.
class L0Meter extends StatelessWidget {
  final int pct;
  const L0Meter(this.pct, {super.key});
  @override
  Widget build(BuildContext context) => Row(children: [
        Text(tr('달성률'), style: const TextStyle(fontSize: 12.5, color: AppColors.muted, fontWeight: FontWeight.w700)),
        const SizedBox(width: 10),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(value: pct / 100, minHeight: 10, backgroundColor: AppColors.line, color: _green),
          ),
        ),
        const SizedBox(width: 10),
        Text('$pct%', key: const ValueKey('l0-rate'), style: const TextStyle(fontSize: 14, color: AppColors.sumi, fontWeight: FontWeight.w800)),
      ]);
}

/// 첫 화면 — 날짜 목록.
class L0CourseScreen extends StatefulWidget {
  const L0CourseScreen({super.key});
  @override
  State<L0CourseScreen> createState() => _L0CourseScreenState();
}

class _L0CourseScreenState extends State<L0CourseScreen> {
  List<L0Item>? _all;
  Set<String> _known = {}, _days = {}, _rev = {};
  List<L0Place> _places = const [];
  List<L0Bundle> _bundles = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await L0Data.load();
    final k = await L0Progress.known(), d = await L0Progress.days(), r = await L0Progress.reviewed();
    final pl = await L0Place.load(), bu = await L0Bundle.load();
    if (!mounted) return;
    setState(() {
      _all = all;
      _known = k;
      _days = d;
      _rev = r;
      _places = pl;
      _bundles = bu;
    });
  }

  // 묶음 끝냄 = 묶음의 문장을 모두 「아는 문장」으로 체크(5일 과정과 같은 기록 — 옛 진도가 그대로 묶음 진도가 된다)
  bool _bundleDone(L0Bundle b) => b.ids.every(_known.contains);

  /// 장소를 누르면 그 장소의 묶음 목록(하나뿐이면 바로 연다).
  Future<void> _openPlace(List<L0Item> all, L0Place p) async {
    final bs = _bundles.where((b) => b.place == p.id).toList();
    if (bs.isEmpty) return;
    L0Bundle? pick = bs.length == 1 ? bs.first : null;
    pick ??= await showModalBottomSheet<L0Bundle>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.washi,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${p.emoji} ${tr(p.name)}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.sumi)),
          const SizedBox(height: 6),
          for (final b in bs)
            ListTile(
              key: ValueKey('l0-bundle-${b.id}'),
              leading: Icon(_bundleDone(b) ? Icons.check_circle : Icons.circle_outlined, color: _bundleDone(b) ? AppColors.matcha : AppColors.muted),
              title: Text(tr(b.title), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.sumi)),
              subtitle: Text(trf('{0}문장', [b.ids.length])),
              trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
              onTap: () => Navigator.pop(c, b),
            ),
          const SizedBox(height: 8),
        ]),
      ),
    );
    if (pick == null || !mounted) return;
    final byId = {for (final x in all) x.id: x};
    final items = [for (final id in pick.ids) ?byId[id]];
    await openFull(context, (_) => L0BundleScreen(place: p, bundle: pick!, items: items));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(tr('L0 자주 쓰는 문장'))),
      body: all == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 32 + MediaQuery.paddingOf(context).bottom),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.line)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(trf('하루 10~20분, {0}일 만에 {1}문장', [L0Data.dayCount(all), all.length]), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                    const SizedBox(height: 4),
                    Text(tr('영어 화자가 정말 많이 쓰는 문장을 하루 20문장씩. 2일차부터는 누적 복습이 맨 위에 옵니다. 처음엔 달성률이 10%여도 괜찮아요 — 5일이면 50% 이상, 한 주 더 복습하면 80%가 됩니다.'),
                        style: const TextStyle(fontSize: 13.5, color: AppColors.sumiLight, height: 1.5)),
                    const SizedBox(height: 10),
                    L0Meter(L0Data.rate(_known, all)),
                    const SizedBox(height: 10),
                    Builder(builder: (context) {
                      final seen = [
                        for (var d = 1; d <= L0Data.dayCount(all); d++)
                          if (_days.contains('$d')) ...L0Data.newOf(all, d),
                      ];
                      return SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          key: const ValueKey('l0-review-all'),
                          onPressed: seen.isEmpty
                              ? null
                              : () async {
                                  await openFull(context, (_) => L0ReviewScreen(day: 0, items: seen));
                                  _load();
                                },
                          icon: const Icon(Icons.style_rounded, size: 18),
                          label: Text(seen.isEmpty ? tr('복습 — 1일차를 먼저 열어 보세요') : trf('복습 · 플래시카드 {0}문장', [seen.length])),
                        ),
                      );
                    }),
                  ]),
                ),
                if (_places.isNotEmpty && _bundles.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                    child: Text(tr('상황 지도 · 장소를 누르면 그곳에서 쓰는 문장'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5, fontWeight: FontWeight.w700)),
                  ),
                  L0PlaceMap(
                    key: const ValueKey('l0-map'),
                    places: _places,
                    done: {for (final p in _places) p.id: _bundles.where((b) => b.place == p.id && _bundleDone(b)).length},
                    total: {for (final p in _places) p.id: _bundles.where((b) => b.place == p.id).length},
                    onTap: (p) => _openPlace(all, p),
                  ),
                  const SizedBox(height: 6),
                ],
                const SizedBox(height: 14),
                for (var d = 1; d <= L0Data.dayCount(all); d++) _dayRow(all, d),
              ],
            ),
    );
  }

  Widget _dayRow(List<L0Item> all, int d) {
    final done = _days.contains('$d') && (d == 1 || _rev.contains('$d'));
    final nw = L0Data.newOf(all, d);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.washi,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line)),
        child: InkWell(
          key: ValueKey('l0-day-$d'),
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            await openPane(context, (_) => L0DayScreen(day: d));
            _load();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: done ? _greenBg : AppColors.washiDeep, borderRadius: BorderRadius.circular(11)),
                child: done ? const Icon(Icons.check_rounded, color: _green) : Text('$d', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.sumi, fontSize: 16)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(trf('{0}일차', [d]), style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                  Text(d == 1 ? trf('새 문장 {0}개', [nw.length]) : trf('누적 복습 {0}문장 → 새 문장 {1}개', [(d - 1) * L0Data.perDay, nw.length]),
                      style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ]),
          ),
        ),
      ),
    );
  }
}

/// 지도 묶음 화면 — 그 장소에서 쓰는 문장(누르면 들림) + 플래시카드로 확인(아는 문장 체크 = 5일 과정과 같은 기록). 본보기 ja 6e1ee8d.
class L0BundleScreen extends StatefulWidget {
  final L0Place place;
  final L0Bundle bundle;
  final List<L0Item> items;
  const L0BundleScreen({super.key, required this.place, required this.bundle, required this.items});
  @override
  State<L0BundleScreen> createState() => _L0BundleScreenState();
}

class _L0BundleScreenState extends State<L0BundleScreen> {
  Set<String> _known = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final k = await L0Progress.known();
    if (mounted) setState(() => _known = k);
  }

  @override
  void dispose() {
    L0Audio.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text('${widget.place.emoji} ${tr(widget.bundle.title)}')),
      body: ListView(padding: EdgeInsets.fromLTRB(16, 12, 16, 32 + MediaQuery.paddingOf(context).bottom), children: [
        L0Meter(L0Data.rate(_known, items)),
        const SizedBox(height: 10),
        FilledButton.icon(
          key: const ValueKey('l0-bundle-review'),
          onPressed: () async {
            await openFull(context, (_) => L0ReviewScreen(day: 0, items: items));
            _load();
          },
          icon: const Icon(Icons.style_rounded, size: 18),
          label: Text(trf('플래시카드로 확인 · {0}문장', [items.length])),
        ),
        const SizedBox(height: 14),
        for (var i = 0; i < items.length; i++) L0Card(items[i], n: i + 1),
      ]),
    );
  }
}

/// 하루 화면 — (2일차부터) 누적 복습 상자가 맨 위, 그 아래 새 문장.
class L0DayScreen extends StatefulWidget {
  final int day;
  const L0DayScreen({super.key, required this.day});
  @override
  State<L0DayScreen> createState() => _L0DayScreenState();
}

class _L0DayScreenState extends State<L0DayScreen> {
  List<L0Item>? _all;
  Set<String> _known = {}, _rev = {};

  @override
  void initState() {
    super.initState();
    _load();
    L0Progress.markDay(widget.day);
    Usage.l0Day(widget.day);
  }

  @override
  void dispose() {
    L0Audio.stop();
    super.dispose();
  }

  Future<void> _load() async {
    final all = await L0Data.load();
    final k = await L0Progress.known(), r = await L0Progress.reviewed();
    if (!mounted) return;
    setState(() {
      _all = all;
      _known = k;
      _rev = r;
    });
  }

  @override
  Widget build(BuildContext context) {
    final all = _all, d = widget.day;
    if (all == null) return const Scaffold(backgroundColor: AppColors.washi, body: Center(child: CircularProgressIndicator()));
    final nw = L0Data.newOf(all, d), prev = L0Data.reviewOf(all, d);
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(trf('{0}일차', [d]))),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 32 + MediaQuery.paddingOf(context).bottom),
        children: [
          if (prev.isNotEmpty)
            Container(
              key: const ValueKey('l0-review-box'),
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: _greenBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: _green)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(tr('누적 복습'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                    decoration: BoxDecoration(color: _green, borderRadius: BorderRadius.circular(99)),
                    child: Text(tr('필수'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                  const Spacer(),
                  if (_rev.contains('$d')) const Icon(Icons.check_circle_rounded, color: _green, size: 20),
                ]),
                const SizedBox(height: 6),
                Text(L0Data.message(d), style: const TextStyle(fontSize: 13.5, color: AppColors.sumi, height: 1.5)),
                const SizedBox(height: 10),
                L0Meter(L0Data.rate(_known, prev)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey('l0-review-start'),
                    style: FilledButton.styleFrom(backgroundColor: _green),
                    onPressed: () async {
                      await openFull(context, (_) => L0ReviewScreen(day: d, items: prev));
                      _load();
                    },
                    child: Text(trf('지금까지 배운 {0}문장 다시 말해 보기', [prev.length])),
                  ),
                ),
              ]),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
            child: Row(children: [
              Expanded(child: Text(trf('새 문장 {0}개 · 누르면 들려요', [nw.length]), style: const TextStyle(color: AppColors.muted, fontSize: 12.5, fontWeight: FontWeight.w700))),
              OutlinedButton.icon(
                key: const ValueKey('l0-day-review'),
                onPressed: () async {
                  await openFull(context, (_) => L0ReviewScreen(day: 0, items: nw));
                  _load();
                },
                icon: const Icon(Icons.style_rounded, size: 18),
                label: Text(tr('복습')),
              ),
            ]),
          ),
          for (var i = 0; i < nw.length; i++) L0Card(nw[i], n: (d - 1) * L0Data.perDay + i + 1),
        ],
      ),
    );
  }
}

/// 문장 한 줄 — 번호 · 영어 문장 · 뜻. 누르면 읽어 준다(그림은 아직 없어 글만).
class L0Card extends StatelessWidget {
  final L0Item item;
  final int n;
  const L0Card(this.item, {super.key, required this.n});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: AppColors.washi,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _say(item.en),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 30, child: Text('$n', style: const TextStyle(fontSize: 11, color: AppColors.muted, height: 2))),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.en, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: AppColors.sumi, height: 1.3)),
                    if (UiLang.gloss) const SizedBox(height: 2),
                    if (UiLang.gloss) Text(trWord(item.ko), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.sumiLight, height: 1.35)),
                  ]),
                ),
                const Padding(padding: EdgeInsets.only(left: 6, top: 2), child: Icon(Icons.volume_up_rounded, size: 18, color: AppColors.muted)),
              ]),
            ),
          ),
        ),
      );
}

/// 누적 복습 — 한국어 뜻을 보고 말해 본 뒤 답을 열고 아는 문장만 체크한다. 끝나면 달성률과 칭찬.
class L0ReviewScreen extends StatefulWidget {
  final int day;
  final List<L0Item> items;
  const L0ReviewScreen({super.key, required this.day, required this.items});
  @override
  State<L0ReviewScreen> createState() => _L0ReviewScreenState();
}

class _L0ReviewScreenState extends State<L0ReviewScreen> {
  late final List<L0Item> _q = [...widget.items]..shuffle();
  int _i = 0, _ok = 0;
  List<String> _cheer = const [];
  bool _open = false, _know = false;

  @override
  void dispose() {
    L0Audio.stop();
    super.dispose();
  }

  Future<void> _next({bool finish = false}) async {
    await L0Progress.setKnown(_q[_i].id, _know);
    if (_know) _ok++;
    final end = finish || _i + 1 >= _q.length;
    if (end) {
      if (widget.day > 0) await L0Progress.markReviewed(widget.day);
      _cheer = await L0Cheer.record((_ok * 100 / _q.length).round());
    }
    if (!mounted) return;
    setState(() {
      _i = end ? _q.length : _i + 1;
      _open = false;
      _know = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final done = _i >= _q.length;
    final name = widget.day > 0 ? tr('누적 복습') : tr('복습');
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(done ? trf('{0} 끝', [name]) : '$name ${_i + 1} / ${_q.length}')),
      body: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 20), child: done ? _result() : _card(_q[_i]))),
    );
  }

  Widget _result() {
    final pct = (_ok * 100 / _q.length).round();
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Text(trf('{0}문장 중 {1}문장을 알아요', [_q.length, _ok]), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.sumi)),
      const SizedBox(height: 16),
      L0Meter(pct),
      const SizedBox(height: 14),
      for (final c in _cheer)
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: _greenBg, borderRadius: BorderRadius.circular(12)),
          child: Text(c, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.sumi, height: 1.4)),
        ),
      const SizedBox(height: 8),
      Text(L0Data.message(widget.day > 0 ? widget.day : 2), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.sumiLight, height: 1.5)),
      const SizedBox(height: 24),
      FilledButton(key: const ValueKey('l0-review-done'), onPressed: () => Navigator.of(context).pop(), child: Text(widget.day > 0 ? tr('새 문장 보러 가기') : tr('닫기'))),
    ]);
  }

  Widget _card(L0Item x) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        LinearProgressIndicator(value: _i / _q.length, minHeight: 4, color: _green, backgroundColor: AppColors.line),
        const SizedBox(height: 16),
        Expanded(
          child: Material(
            key: const ValueKey('l0-flashcard'),
            color: AppColors.washiDeep,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: AppColors.line)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                setState(() => _open = !_open);
                if (_open) _say(x.en);
              },
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(trWord(x.ko), key: const ValueKey('l0-q-ko'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: AppColors.sumi, height: 1.35)),
                  const SizedBox(height: 6),
                  Text(tr('영어로 말해 보세요'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                  const SizedBox(height: 18),
                  if (_open) ...[
                    Text(x.en, key: const ValueKey('l0-q-en'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: _green, height: 1.3)),
                    IconButton(onPressed: () => _say(x.en), icon: const Icon(Icons.volume_up_rounded), tooltip: tr('다시 듣기')),
                  ] else
                    Text(tr('카드를 누르면 뒤집혀요'), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        // 아는 문장만 체크한다 — 체크하지 않은 문장은 그냥 넘어간다
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              key: const ValueKey('l0-know'),
              style: FilledButton.styleFrom(backgroundColor: _know ? _green : AppColors.washiDeep, foregroundColor: _know ? Colors.white : AppColors.sumi),
              onPressed: () => setState(() => _know = !_know),
              icon: Icon(_know ? Icons.check_circle_rounded : Icons.circle_outlined, size: 20),
              label: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(tr('아는 문장'))),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton(
              key: const ValueKey('l0-next'),
              onPressed: () => _next(),
              child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text(_i + 1 >= _q.length ? tr('달성률 보기') : tr('다음'))),
            ),
          ),
        ]),
        if (_i + 1 < _q.length) TextButton(key: const ValueKey('l0-rate-now'), onPressed: () => _next(finish: true), child: Text(tr('여기까지 하고 달성률 보기'))),
      ]);
}
