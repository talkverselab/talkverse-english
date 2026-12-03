import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/level_label.dart';
import '../core/theme.dart';
import '../widgets/english_decor.dart';
import 'word_freq_screen.dart' show kCliffEnd;

/// 앱 소개 — 이 앱의 뼈대인 **절벽구간**을 설명한다(사용자 지시 2026-11-07, 일본어앱 `about_screen.dart` 구조).
/// 숫자 = 확정한 절벽구간(사용자 2026-12-02, 끝 순위 43·64·435·1,136·1,353·1,626 — `tools/review/progress_en.py`). 누적은 빈도 높은 원형 2,500개가 덮는 말 가운데 몫.
/// 빈도표는 공개 낱말 목록(CC BY-SA 4.0)이라 출처·조건·고친 곳을 이 화면에 적는다(data/freq_src/README.md).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const cliffs = [64, 435, 1136, 1353];
  static const _keys = ['R1', 'R3', 'R4', 'R5', 'R6'];
  static const _pct = ['60.0%', '82.0%', '92.8%', '94.6%', '96.4%'];
  static const _colors = [AppColors.beni, AppColors.ai, AppColors.kinDeep, AppColors.matcha, AppColors.aiDeep, AppColors.sakuraDeep];
  static const sourceUrl = 'http://www.newgeneralservicelist.com';
  static const licenseUrl = 'https://creativecommons.org/licenses/by-sa/4.0/';

  static String _n(int v) => v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

  /// 표 줄 — (구간, 순위 범위, 개수, 누적).
  static List<(String, String, String, String)> rows() {
    final ends = [...cliffs, kCliffEnd];
    return [
      for (var i = 0; i < ends.length; i++)
        (cliffLabel(_keys[i]), '${_n(i == 0 ? 1 : ends[i - 1] + 1)}-${_n(ends[i])}', _n(ends[i] - (i == 0 ? 0 : ends[i - 1])), _pct[i]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(
        title: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(tr('앱 소개'), style: const TextStyle(color: AppColors.sumi, fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(tr('절벽구간 — 이 앱이 단어를 나누는 기준'), style: const TextStyle(color: AppColors.sumiLight, fontSize: 10, letterSpacing: 1)),
        ]),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.washiDeep, border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(8)),
            child: Text(
              tr('자주 쓰는 말은 아주 적습니다. 처음 64개 낱말이 말의 60%를 차지하고, 435개면 82%입니다. 그 뒤로는 낱말을 더 외워도 알아듣는 비율이 조금씩만 오릅니다 — 이 급한 경사를 「절벽」이라 부르고, 경사가 바뀌는 자리마다 구간을 나눕니다.'),
              style: const TextStyle(color: AppColors.sumi, fontSize: 14, height: 1.6),
            ),
          ),
          const SizedBox(height: 18),
          _H(tr('1. 단어 기준')),
          const _CliffTable(),
          const SizedBox(height: 8),
          _Para(tr('낱말의 기본형 1개 = 단어 1개. 앱은 1,626위까지와 수를 세는 낱말 24개를 보여 줍니다.')),
          const SizedBox(height: 10),
          _H(tr('2. 산출 방식')),
          _Para(tr('빈도 — 빈도가 높은 기본형 2,500개를 전체로 놓고, 각 낱말이 차지하는 몫을 빈도순으로 더합니다.')),
          _Para(tr('구간 — L0 는 전체의 60%. L1 은 L0 를 뺀 나머지의 55%. L2·L3·L4 는 L0·L1 을 뺀 나머지의 60%·70%·80%. 끝 순위는 그 비율에 닿기 직전 순위입니다.')),
          const SizedBox(height: 10),
          _H(tr('3. 앱에서 쓰는 곳')),
          _Para(tr('절벽 단어 — L0→L4 순서로 20어씩 한 단원. 「회화 단어 포함」을 누르면 회화에 나오는 단어가 「회화」 구간으로 뒤에 붙습니다.')),
          _Para(tr('회화 — 문장의 밑줄 친 낱말을 누르면 단어 시트가 열립니다.')),
          _Para(tr('그림 단어 퀴즈 — 구간별로 그림을 보고 낱말을 고릅니다.')),
          const SizedBox(height: 10),
          _H(tr('4. 빈도표 출처')),
          _Para(tr('낱말의 순위와 빈도는 공개 낱말 목록 New General Service List 1.2 (Browne, C., Culligan, B., Phillips, J., 2013)에서 가져왔고, 수를 세는 낱말은 New General Service List - Spoken 1.2 (Browne, C., Culligan, B., 2013)를 봤습니다.')),
          const SelectableText(sourceUrl, style: TextStyle(color: AppColors.ai, fontSize: 12.5)),
          const SizedBox(height: 6),
          _Para(tr('두 목록은 Creative Commons Attribution-ShareAlike 4.0 International License 로 공개돼 있습니다. 이 앱은 빈도 높은 낱말만 골라 구간을 나누고 한국어 뜻을 붙였으며, 그렇게 고친 낱말표도 같은 조건으로 공개합니다. 목록은 보증 없이 제공된 것입니다.')),
          const SelectableText(licenseUrl, style: TextStyle(color: AppColors.ai, fontSize: 12.5)),
          const SizedBox(height: 24),
          const BrushDivider(),
        ],
      ),
    );
  }
}

class _H extends StatelessWidget {
  final String text;
  const _H(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(color: AppColors.sumi, fontSize: 16, fontWeight: FontWeight.w800)),
      );
}

class _Para extends StatelessWidget {
  final String text;
  const _Para(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(color: AppColors.sumiLight, fontSize: 13, height: 1.55)),
      );
}

/// 구간표 — 등폭 막대 + 구간별 순위 범위 · 개수 · 누적 %.
class _CliffTable extends StatelessWidget {
  const _CliffTable();

  @override
  Widget build(BuildContext context) {
    final rows = AboutScreen.rows();
    Widget cell(String s, {bool head = false}) => Expanded(
          child: Text(s, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: head ? AppColors.muted : AppColors.sumi, fontWeight: head ? FontWeight.w700 : FontWeight.w600)),
        );
    return Container(
      decoration: BoxDecoration(border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(8)),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: Row(children: [
            for (var i = 0; i < rows.length; i++)
              Expanded(
                child: Container(
                  height: 10,
                  margin: EdgeInsets.only(right: i < rows.length - 1 ? 2 : 0),
                  decoration: BoxDecoration(color: AboutScreen._colors[i], borderRadius: BorderRadius.circular(2)),
                ),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(children: [const SizedBox(width: 34), cell(tr('순위'), head: true), cell(tr('개수'), head: true), cell(tr('누적'), head: true)]),
        ),
        for (var i = 0; i < rows.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line, width: 0.6))),
            child: Row(children: [
              Container(
                width: 34,
                padding: const EdgeInsets.symmetric(vertical: 2),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AboutScreen._colors[i], borderRadius: BorderRadius.circular(3)),
                child: Text(rows[i].$1, style: const TextStyle(color: AppColors.washi, fontSize: 10, fontWeight: FontWeight.w800)),
              ),
              cell(rows[i].$2),
              cell(trf('{0}어', [rows[i].$3])),
              cell(rows[i].$4),
            ]),
          ),
      ]),
    );
  }
}
