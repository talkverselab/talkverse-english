import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'exam_data.dart';

/// 시험 화면들이 함께 쓰는 작은 부품 — 표·지문 카드.
class ExamCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  const ExamCard({super.key, required this.child, this.color});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: color ?? AppColors.washi, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.line)),
        child: child,
      );
}

const examBody = TextStyle(fontSize: 14.5, color: AppColors.sumi, height: 1.5);
const examSmall = TextStyle(fontSize: 12.5, color: AppColors.sumiLight, height: 1.45);
const examHead = TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.sumi, height: 1.35);

PreferredSizeWidget examBar(String title) => AppBar(title: Text(title, style: const TextStyle(color: AppColors.sumi, fontSize: 16, fontWeight: FontWeight.w800)));

/// 표 {title?, meta?, cols, rows} — 광고·일정표·듣기 시각 자료가 같은 것을 쓴다. 칸은 줄을 바꿔 좁은 화면에도 들어간다.
class ExamTable extends StatelessWidget {
  final Json table;
  const ExamTable(this.table, {super.key});
  @override
  Widget build(BuildContext context) {
    TableRow row(List cells, {bool head = false}) => TableRow(
          decoration: BoxDecoration(color: head ? AppColors.washiDeep : null),
          children: [
            for (final c in cells)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                child: Text('$c', style: TextStyle(fontSize: 13, height: 1.35, color: AppColors.sumi, fontWeight: head ? FontWeight.w800 : FontWeight.w500)),
              ),
          ],
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (table['title'] != null) Text(table['title'] as String, textAlign: TextAlign.center, style: examHead),
      for (final m in (table['meta'] as List?) ?? const []) Text('$m', textAlign: TextAlign.center, style: examSmall),
      const SizedBox(height: 8),
      Table(
        border: TableBorder.all(color: AppColors.line),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [row(table['cols'] as List, head: true), for (final r in table['rows'] as List) row(r as List)],
      ),
    ]);
  }
}

/// 지문 하나 — 이메일·공지·기사·광고(제목·머리 줄·본문·표) 또는 문자·채팅(말풍선 줄).
class ExamDoc extends StatelessWidget {
  final Json doc;
  const ExamDoc(this.doc, {super.key});
  @override
  Widget build(BuildContext context) => ExamCard(
        color: AppColors.washiDeep,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final m in (doc['meta'] as List?) ?? const []) Text('$m', style: examSmall.copyWith(fontWeight: FontWeight.w600)),
          if (doc['meta'] != null) const Divider(height: 18, color: AppColors.line),
          if (doc['title'] != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(doc['title'] as String, style: examHead)),
          if (doc['body'] != null) Text(doc['body'] as String, style: examBody),
          if (doc['table'] != null) Padding(padding: const EdgeInsets.only(top: 6), child: ExamTable(doc['table'] as Json)),
          for (final l in maps(doc['lines']))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${l['who']}  ${l['time']}', style: examSmall.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: AppColors.washi, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line)),
                  child: Text(l['text'] as String, style: examBody),
                ),
              ]),
            ),
        ]),
      );
}
