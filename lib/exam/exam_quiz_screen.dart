import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/tts_service.dart';
import '../widgets/leave_guard.dart';
import 'exam_data.dart';
import 'exam_ui.dart';

/// 고르는 문제 한 세트 — 문장 빈칸·글 빈칸·독해·듣기가 이 화면 하나를 쓴다. 자료에 있는 것만 그린다:
/// 지문(docs, 둘 이상이면 탭) · 듣기(turns + 시각 자료) · 문항(qs). 답을 누르면 바로 정답과 해설, 듣기 대본은 다 푼 뒤에.
class ExamQuizScreen extends StatefulWidget {
  final ExamPart part;
  final Json set;

  /// 틀린 문제만 모은 판이면 세트 기록을 남기지 않는다.
  final bool review;
  const ExamQuizScreen({super.key, required this.part, required this.set, this.review = false});

  @override
  State<ExamQuizScreen> createState() => _ExamQuizScreenState();
}

class _ExamQuizScreenState extends State<ExamQuizScreen> {
  final Map<int, int> _pick = {};
  int _doc = 0;
  int _run = 0; // 듣기 재생 번호 — 멈추거나 다시 누르면 앞의 재생이 스스로 끝난다
  bool _playing = false;

  List<Json> get _qs => maps(widget.set['qs']);
  List<Json> get _docs => maps(widget.set['docs']);
  List<Json> get _turns => maps(widget.set['turns']);
  bool get _finished => _pick.length == _qs.length;
  int get _right => [for (final e in _pick.entries) if (_qs[e.key]['answer'] == e.value) 1].length;

  @override
  void dispose() {
    _run++;
    TtsService.instance.stop().ignore();
    super.dispose();
  }

  Future<void> _play() async {
    if (_playing) {
      _run++;
      setState(() => _playing = false);
      TtsService.instance.stop().ignore();
      return;
    }
    final run = ++_run;
    setState(() => _playing = true);
    Future<void> say(String text, String who) async {
      if (run != _run) return;
      try {
        // 음성이 없는 기기에서도 멈춰 있지 않게 글 길이에 맞춰 끊는다
        await TtsService.instance
            .speakAs(text, gender: who.startsWith('W') ? 'female' : 'male', pitch: who.endsWith('2') ? 0.8 : null)
            .timeout(Duration(seconds: 6 + text.split(' ').length));
      } catch (_) {}
      if (run == _run) await Future<void>.delayed(const Duration(milliseconds: 350));
    }

    for (final t in _turns) {
      await say(t['en'] as String, t['s'] as String);
    }
    if (widget.part.hideOptions) {
      for (final q in _qs) {
        final opts = (q['options'] as List).cast<String>();
        for (var i = 0; i < opts.length; i++) {
          await say('${_letter(i)}. ${opts[i]}', _turns.first['s'].toString().startsWith('W') ? 'M' : 'W');
        }
      }
    }
    if (mounted && run == _run) setState(() => _playing = false);
  }

  void _answer(int qi, int i) {
    if (_pick.containsKey(qi)) return;
    setState(() => _pick[qi] = i);
    final q = _qs[qi];
    ExamStore.answered(q['id'] as String, right: q['answer'] == i).ignore();
    if (_finished && !widget.review) ExamStore.markDone(widget.set['id'] as String, '$_right/${_qs.length}').ignore();
  }

  static String _letter(int i) => String.fromCharCode(65 + i);

  @override
  Widget build(BuildContext context) {
    final passage = [
      if (_turns.isNotEmpty) _listenCard(),
      if (widget.set['graphic'] != null) ExamCard(child: ExamTable(widget.set['graphic'] as Json)),
      if (_docs.length > 1)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Wrap(spacing: 8, children: [
            for (var i = 0; i < _docs.length; i++)
              ChoiceChip(key: Key('exam-doc-$i'), label: Text(trf('지문 {0}', [i + 1])), selected: _doc == i, showCheckmark: false, onSelected: (_) => setState(() => _doc = i)),
          ]),
        ),
      if (_docs.isNotEmpty) ExamDoc(_docs[_doc]),
      if (_turns.isNotEmpty && _finished) _script(),
    ];
    final questions = [for (var i = 0; i < _qs.length; i++) _question(i), if (_finished) _result()];
    final bottom = 24 + MediaQuery.paddingOf(context).bottom;
    return LeaveGuard(
      busy: _pick.isNotEmpty && !_finished,
      child: Scaffold(
        backgroundColor: AppColors.washi,
        appBar: examBar('${widget.part.name} · ${widget.set['title']}'),
        body: LayoutBuilder(
          builder: (context, c) => c.maxWidth >= 720 && passage.isNotEmpty
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: ListView(padding: EdgeInsets.fromLTRB(16, 10, 8, bottom), children: passage)),
                  Expanded(child: ListView(padding: EdgeInsets.fromLTRB(8, 10, 16, bottom), children: questions)),
                ])
              // 위로 다시 올라가도 고른 답이 남게 상태는 이 화면이 들고 있다
              : ListView(padding: EdgeInsets.fromLTRB(16, 10, 16, bottom), children: [...passage, ...questions]),
        ),
      ),
    );
  }

  Widget _listenCard() => ExamCard(
        color: AppColors.washiDeep,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          FilledButton.icon(
            key: const Key('exam-play'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.beni, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
            onPressed: _play,
            icon: Icon(_playing ? Icons.stop : Icons.volume_up),
            label: Text(_playing ? tr('멈추기') : tr('듣기'), style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 8),
          Text(widget.part.hideOptions ? tr('질문과 보기는 소리로만 나와요. 고르면 글이 보여요.') : tr('문항을 먼저 읽고 들으세요. 대본은 다 풀면 보여요.'), textAlign: TextAlign.center, style: examSmall),
        ]),
      );

  Widget _script() => ExamCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(tr('대본'), style: examHead),
          const SizedBox(height: 6),
          for (final t in _turns)
            InkWell(
              onTap: () => TtsService.instance.speakAs(t['en'] as String, gender: (t['s'] as String).startsWith('W') ? 'female' : 'male').ignore(),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${t['s']}: ${t['en']}', style: examBody.copyWith(fontWeight: FontWeight.w600)),
                  Text('${t['ko']}', style: examSmall),
                ]),
              ),
            ),
        ]),
      );

  Widget _question(int qi) {
    final q = _qs[qi];
    final opts = (q['options'] as List).cast<String>();
    final ko = (q['optionsKo'] as List?)?.cast<String>();
    final picked = _pick[qi];
    final hide = widget.part.hideOptions && picked == null;
    final text = (q['q'] as String?) ?? '';
    return ExamCard(
      key: ValueKey('exam-q-$qi'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(text.isEmpty ? tr('알맞은 답을 고르세요.') : (_qs.length > 1 && !text.startsWith('(') ? '${qi + 1}. $text' : text), style: examHead),
        if (q['quote'] != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text('“${q['quote']}”', style: examBody.copyWith(fontStyle: FontStyle.italic))),
        const SizedBox(height: 10),
        for (var i = 0; i < opts.length; i++) _option(qi, i, hide ? null : opts[i], picked == null ? null : ko?[i], picked, q['answer'] as int),
        if (picked != null) ...[
          const SizedBox(height: 4),
          Text(picked == q['answer'] ? tr('맞았어요') : trf('정답은 {0}', [_letter(q['answer'] as int)]), style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: picked == q['answer'] ? AppColors.matcha : AppColors.sakuraDeep)),
          const SizedBox(height: 4),
          Text(q['ko'] as String, style: examSmall),
        ],
      ]),
    );
  }

  Widget _option(int qi, int i, String? text, String? ko, int? picked, int answer) {
    final c = picked == null ? AppColors.line : (i == answer ? AppColors.matcha : (i == picked ? AppColors.sakuraDeep : AppColors.line));
    final on = c != AppColors.line;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: on ? c.withValues(alpha: 0.1) : AppColors.washi,
        shape: RoundedRectangleBorder(side: BorderSide(color: c, width: on ? 1.6 : 1), borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          key: Key('exam-opt-$qi-$i'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => _answer(qi, i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Text.rich(TextSpan(children: [
              TextSpan(text: '(${_letter(i)})  ', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.muted)),
              if (text != null) TextSpan(text: text),
              if (ko != null) TextSpan(text: '\n$ko', style: examSmall),
            ]), style: examBody),
          ),
        ),
      ),
    );
  }

  Widget _result() => ExamCard(
        color: AppColors.washiDeep,
        child: Column(children: [
          Text(trf('{0}문항 가운데 {1}개 맞음', [_qs.length, _right]), key: const Key('exam-result'), style: examHead),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => setState(_pick.clear), child: Text(tr('다시 풀기')))),
            const SizedBox(width: 10),
            Expanded(child: FilledButton(style: FilledButton.styleFrom(backgroundColor: AppColors.beni), onPressed: () => Navigator.of(context).pop(), child: Text(tr('목록으로')))),
          ]),
        ]),
      );
}
