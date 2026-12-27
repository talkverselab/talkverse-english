import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/theme.dart';
import '../screens/paywall_screen.dart';
import '../services/entitlement.dart';
import '../screens/main_screen.dart' show NavRow, sectionTitle;
import 'exam_data.dart';
import 'exam_quiz_screen.dart';
import 'exam_speak_screen.dart';
import 'exam_ui.dart';

const _colors = [AppColors.beni, AppColors.sakuraDeep, AppColors.matcha, AppColors.kinDeep];

/// 배우기 탭의 시험 연습 줄 — 구성표의 유형 가운데 문제가 있는 것만 한 줄씩(빈 칸을 만들지 않는다).
class ExamMenu extends StatefulWidget {
  final String exam;
  const ExamMenu({super.key, required this.exam});
  @override
  State<ExamMenu> createState() => _ExamMenuState();
}

class _ExamMenuState extends State<ExamMenu> {
  late final Future<ExamBook> _book = ExamBook.load(widget.exam);

  @override
  Widget build(BuildContext context) => FutureBuilder<ExamBook>(
        future: _book,
        builder: (context, s) {
          final b = s.data;
          if (b == null || b.sets.isEmpty) return const SizedBox.shrink();
          Widget row(int i, ExamPart p) => NavRow(
                seal: p.seal,
                sealColor: _colors[i % _colors.length],
                title: p.name.isEmpty ? p.title : '${p.name} · ${p.title}',
                subtitle: p.sub,
                onTap: () => openPane(context, (_) => ExamListScreen(book: b, part: p)),
              );
          final read = [for (final p in b.parts) if (!p.listen) p], listen = [for (final p in b.parts) if (p.listen) p];
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            sectionTitle(listen.isEmpty ? tr('유형별 연습') : tr('읽기 문제')),
            Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 2),
              child: Text('${b.note}\n${trf('{0} 시험 구성 기준 · 새로 쓴 연습 문제이고 기출문제가 아니에요', [b.asOf])}', style: const TextStyle(fontSize: 11.5, color: AppColors.muted, height: 1.45)),
            ),
            if (b.mocks.isNotEmpty) NavRow(seal: 'Set', sealColor: AppColors.beniDeep, title: b.mockTitle, subtitle: b.mockSub, onTap: () => openPane(context, (_) => ExamListScreen(book: b))),
            for (var i = 0; i < read.length; i++) row(i, read[i]),
            if (listen.isNotEmpty) ...[sectionTitle(tr('듣기 문제')), for (var i = 0; i < listen.length; i++) row(i, listen[i])],
          ]);
        },
      );
}

/// 한 유형의 세트 목록([part] 가 없으면 이어 풀기 세트 목록). 끝낸 것은 표시한다.
class ExamListScreen extends StatefulWidget {
  final ExamBook book;
  final ExamPart? part;
  const ExamListScreen({super.key, required this.book, this.part});
  @override
  State<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends State<ExamListScreen> {
  Map<String, String> _done = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await ExamStore.done();
    if (mounted) setState(() => _done = d);
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.book, p = widget.part;
    final list = p == null ? b.mocks : b.setsOf(p);
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: examBar(p == null ? b.mockTitle : '${p.name} · ${p.title}'),
      body: ListenableBuilder(listenable: Entitlement.changes, builder: (context, _) => ListView(padding: EdgeInsets.fromLTRB(16, 10, 16, 24 + MediaQuery.paddingOf(context).bottom), children: [
        Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(p == null ? b.mockSub : p.sub, style: examSmall)),
        for (var i = 0; i < list.length; i++)
          NavRow(
            seal: '${i + 1}',
            sealColor: _done.containsKey(list[i]['id']) ? AppColors.matcha : AppColors.beni,
            title: list[i]['title'] as String,
            subtitle: _sub(list[i]),
            trailing: Entitlement.examOpen(b, list[i]) ? null : const LockBadge(),
            onTap: () async {
              if (!Entitlement.examOpen(b, list[i])) return PaywallScreen.show(context);
              await openFull(context, (_) => _screen(list[i]));
              await _load();
            },
          ),
      ])),
    );
  }

  String _sub(Json s) {
    final n = s['items'] != null ? (s['items'] as List).fold<int>(0, (a, id) => a + maps(widget.book.setById(id as String)['qs']).length) : maps(s['qs']).length;
    final d = _done[s['id']];
    return [trf('{0}문항', [n]), if (d != null) d.isEmpty ? tr('해 봤어요') : trf('지난번 {0}', [d])].join(' · ');
  }

  Widget _screen(Json s) {
    final b = widget.book, p = widget.part;
    if (p == null) return ExamSpeakScreen(book: b, items: [for (final id in s['items'] as List) b.setById(id as String)], title: s['title'] as String, mockId: s['id'] as String);
    if (maps(s['qs']).first['options'] != null) return ExamQuizScreen(part: p, set: s);
    return ExamSpeakScreen(book: b, items: [s], title: s['title'] as String);
  }
}

/// 복습 탭 — 틀린 시험 문제(없으면 아무것도 그리지 않는다). 지문·듣기 문제는 세트째 다시 푼다.
class ExamReviewRows extends StatefulWidget {
  final String exam;
  const ExamReviewRows({super.key, required this.exam});
  @override
  State<ExamReviewRows> createState() => _ExamReviewRowsState();
}

class _ExamReviewRowsState extends State<ExamReviewRows> {
  List<(ExamPart, Json)> _rows = const [];

  @override
  void initState() {
    super.initState();
    _load().ignore();
  }

  Future<void> _load() async {
    final b = await ExamBook.load(widget.exam);
    final wrong = await ExamStore.wrong();
    final rows = <(ExamPart, Json)>[];
    for (final p in b.parts) {
      final loose = <Json>[];
      for (final s in b.setsOf(p)) {
        final miss = [for (final q in maps(s['qs'])) if (wrong.contains(q['id'])) q];
        if (miss.isEmpty) continue;
        if (s['docs'] == null && s['turns'] == null) {
          loose.addAll(miss);
        } else {
          rows.add((p, s));
        }
      }
      if (loose.isNotEmpty) rows.insert(0, (p, {'id': '${p.id}_wrong', 'part': p.id, 'title': tr('틀린 문제'), 'qs': loose}));
    }
    if (mounted) setState(() => _rows = rows);
  }

  @override
  Widget build(BuildContext context) => _rows.isEmpty
      ? const SizedBox.shrink()
      : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sectionTitle(tr('틀린 시험 문제')),
          for (final (p, s) in _rows)
            NavRow(
              seal: p.seal,
              sealColor: AppColors.sakuraDeep,
              title: '${p.name} · ${s['title']}',
              subtitle: trf('{0}문항 · 맞히면 빠져요', [maps(s['qs']).length]),
              onTap: () async {
                await openFull(context, (_) => ExamQuizScreen(part: p, set: s, review: true));
                await _load();
              },
            ),
        ]);
}
