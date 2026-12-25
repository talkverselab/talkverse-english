import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../screens/word_freq_screen.dart' show EnWord;
import '../services/tts_service.dart';
import '../widgets/flashcards.dart';
import '../widgets/leave_guard.dart';
import 'exam_data.dart';
import 'exam_ui.dart';

enum _Stage { ready, study, ask, prep, answer, review }

/// 말하기 연습 — 질문 듣기 → 준비 → 답하기 → 모범 답안. 시간은 구성표(ExamPart)에서 읽는다.
/// [items] 가 하나면 질문마다 답안을 보고, [mock] 이면 시험처럼 쉬지 않고 이어 간 뒤 끝에서 모두 본다.
/// 녹음·채점은 하지 않는다(마이크를 쓰지 않는 앱).
class ExamSpeakScreen extends StatefulWidget {
  final ExamBook book;
  final List<Json> items;
  final String title;
  final String? mockId;
  const ExamSpeakScreen({super.key, required this.book, required this.items, required this.title, this.mockId});

  @override
  State<ExamSpeakScreen> createState() => _ExamSpeakScreenState();
}

class _ExamSpeakScreenState extends State<ExamSpeakScreen> with WidgetsBindingObserver {
  late final List<(Json, int)> _steps = [
    for (final it in widget.items)
      for (var i = 0; i < maps(it['qs']).length; i++) (it, i),
  ];
  int _pos = 0;
  _Stage _stage = _Stage.ready;
  int _left = 0, _total = 0, _spent = 0; // _total 0 = 제한 없이 재기만
  Timer? _timer;
  DateTime? _away;
  int _run = 0;
  bool _showText = false;
  bool _finished = false; // 이어 풀기를 끝까지 함 → 답안 모아 보기

  bool get _mock => widget.mockId != null;
  Json get _item => _steps[_pos].$1;
  int get _qi => _steps[_pos].$2;
  Json get _q => maps(_item['qs'])[_qi];
  ExamPart get _part => widget.book.partOf(_item);
  String get _qText => (_q['q'] as String?) ?? '';
  bool get _running => _stage != _Stage.ready && _stage != _Stage.review && !_finished;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _run++;
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    TtsService.instance.stop().ignore();
    super.dispose();
  }

  /// 앱이 뒤로 간 동안에는 시계가 멈출 수 있어서, 돌아오면 지난 시간만큼 뺀다.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused) {
      _away = DateTime.now();
      _timer?.cancel();
    } else if (s == AppLifecycleState.resumed && _away != null) {
      final gone = DateTime.now().difference(_away!).inSeconds;
      _away = null;
      if (_stage == _Stage.study || _stage == _Stage.prep || _stage == _Stage.answer) _tick(gone);
    }
  }

  void _clock(_Stage stage, int seconds) {
    _timer?.cancel();
    HapticFeedback.mediumImpact().ignore();
    setState(() {
      _stage = stage;
      _total = _left = seconds;
      _spent = 0;
    });
    _tick(0);
  }

  void _tick(int seconds) {
    _timer?.cancel();
    if (!mounted) return;
    setState(() {
      _spent += seconds;
      if (_total > 0) _left = _total - _spent;
    });
    if (_total > 0 && _left <= 0) {
      _next();
      return;
    }
    _timer = Timer(const Duration(seconds: 1), () => _tick(1));
  }

  /// 시작 단추 — 표가 있으면 먼저 읽을 시간을 준다.
  void _start() {
    _showText = false;
    if (_qi == 0 && _part.study > 0 && _item['table'] != null) {
      _clock(_Stage.study, _part.study);
    } else {
      _ask();
    }
  }

  Future<void> _ask() async {
    final run = ++_run;
    _timer?.cancel();
    setState(() => _stage = _Stage.ask);
    Future<void> say(String t) async {
      if (t.isEmpty || run != _run) return;
      try {
        await TtsService.instance.speak(t).timeout(Duration(seconds: 6 + t.split(' ').length)); // 음성이 없어도 넘어가게
      } catch (_) {}
    }

    if (_qi == 0) await say((_item['intro'] as String?) ?? '');
    if (_part.id != 'scene') await say(_qText);
    if (_part.repeatLast && _qi == maps(_item['qs']).length - 1) await say(_qText); // 마지막 질문은 두 번
    if (mounted && run == _run) _prep();
  }

  void _prep() => _part.prep > 0 ? _clock(_Stage.prep, _part.prep) : _clock(_Stage.answer, _part.time(_qi));

  /// 지금 단계를 끝내고 다음으로(시간이 다 됐거나 「건너뛰기」).
  void _next() {
    _run++;
    _timer?.cancel();
    TtsService.instance.stop().ignore();
    switch (_stage) {
      case _Stage.study:
        _ask();
      case _Stage.ask:
        _prep();
      case _Stage.prep:
        _clock(_Stage.answer, _part.time(_qi));
      case _Stage.answer:
        HapticFeedback.heavyImpact().ignore();
        if (!_mock) {
          setState(() => _stage = _Stage.review);
          if (_pos == _steps.length - 1) ExamStore.markDone(_item['id'] as String, '').ignore();
        } else if (_pos < _steps.length - 1) {
          setState(() => _pos++);
          _start();
        } else {
          ExamStore.markDone(widget.mockId!, '').ignore();
          setState(() {
            _finished = true;
            _stage = _Stage.review;
          });
        }
      case _Stage.ready || _Stage.review:
        break;
    }
  }

  void _go(int pos) => setState(() {
        _pos = pos;
        _stage = _Stage.ready;
        _showText = false;
      });

  @override
  Widget build(BuildContext context) => LeaveGuard(
        busy: _running,
        child: Scaffold(
          backgroundColor: AppColors.washi,
          appBar: examBar(widget.title),
          body: ListView(
            key: ValueKey('speak-$_pos-$_finished'),
            padding: EdgeInsets.fromLTRB(16, 10, 16, 24 + MediaQuery.paddingOf(context).bottom),
            children: _finished ? _allAnswers() : _stepView(),
          ),
        ),
      );

  List<Widget> _stepView() {
    final hidden = _part.hideQuestion && !_showText && _stage != _Stage.review;
    return [
      Row(children: [
        Expanded(child: Text('${_part.name} · ${_item['title']}', style: examSmall.copyWith(fontWeight: FontWeight.w700))),
        if (_steps.length > 1) Text('${_pos + 1} / ${_steps.length}', style: examSmall),
      ]),
      const SizedBox(height: 8),
      if (_item['intro'] != null)
        ExamCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_item['intro'] as String, style: examBody), const SizedBox(height: 4), Text(_item['introKo'] as String, style: examSmall)])),
      if (_item['table'] != null) ExamCard(color: AppColors.washiDeep, child: ExamTable(_item['table'] as Json)),
      if (_item['text'] != null) ExamCard(color: AppColors.washiDeep, child: Text(_item['text'] as String, style: examBody.copyWith(fontSize: 16.5, height: 1.65))),
      if (_item['memo'] != null)
        ExamCard(
          color: AppColors.washiDeep,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('장면 메모 — 이런 사진이라고 생각하고 말해 보세요'), style: examSmall.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            for (final m in _item['memo'] as List) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('· $m', style: examBody)),
          ]),
        ),
      if (_qText.isNotEmpty)
        ExamCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Text(hidden ? tr('질문은 소리로 나와요') : _qText, style: examHead)),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.volume_up, color: AppColors.beni),
                onPressed: _stage == _Stage.ready || _stage == _Stage.review ? () => TtsService.instance.speak(_qText).ignore() : null,
              ),
            ]),
            if (hidden) TextButton(key: const Key('speak-show'), onPressed: () => setState(() => _showText = true), child: Text(tr('질문 글 보기'))) else Text(_q['qKo'] as String, style: examSmall),
          ]),
        ),
      if (_stage == _Stage.review) ...[
        SpeakAnswer(key: ValueKey('ans-$_pos'), item: _item, qi: _qi),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => _go(_pos), child: Text(tr('다시 말해 보기')))),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton(
              key: const Key('speak-next'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.beni),
              onPressed: _pos < _steps.length - 1 ? () => _go(_pos + 1) : () => Navigator.of(context).pop(),
              child: Text(_pos < _steps.length - 1 ? tr('다음 질문') : tr('목록으로')),
            ),
          ),
        ]),
      ] else
        _control(),
    ];
  }

  Widget _control() {
    if (_stage == _Stage.ready) {
      final t = _part.time(_qi);
      final time = [
        if (_part.study > 0 && _qi == 0) trf('읽기 {0}초', [_part.study]),
        if (_part.prep > 0) trf('준비 {0}초', [_part.prep]),
        if (t > 0) trf('답변 {0}초', [t]) else if (_part.guide != null) trf('답변 {0}', [_part.guide]),
      ].join(' · ');
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 6),
        FilledButton(
          key: const Key('speak-start'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.beni, minimumSize: const Size.fromHeight(52), shape: const StadiumBorder()),
          onPressed: _start,
          child: Text(tr('시작'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 8),
        Text(time, textAlign: TextAlign.center, style: examSmall),
        if (!_mock) TextButton(key: const Key('speak-peek'), onPressed: () => setState(() => _stage = _Stage.review), child: Text(tr('답안 먼저 보기'))),
      ]);
    }
    final speaking = _stage == _Stage.answer;
    final color = speaking ? AppColors.sakuraDeep : AppColors.beni;
    final label = switch (_stage) {
      _Stage.study => tr('표를 읽어 두세요'),
      _Stage.ask => tr('질문을 들으세요'),
      _Stage.prep => tr('준비하세요'),
      _ => tr('지금 말하세요'),
    };
    final s = _total > 0 ? _left : _spent;
    return ExamCard(
      color: color.withValues(alpha: 0.07),
      child: Column(children: [
        Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
        if (_stage != _Stage.ask) ...[
          const SizedBox(height: 4),
          Text('${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}', key: const Key('speak-clock'), style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: color)),
          if (_total > 0) LinearProgressIndicator(value: _left / _total, color: color, backgroundColor: AppColors.line, minHeight: 5),
        ],
        const SizedBox(height: 10),
        OutlinedButton(key: const Key('speak-skip'), onPressed: _next, child: Text(speaking ? tr('다 말했어요') : tr('건너뛰기'))),
      ]),
    );
  }

  List<Widget> _allAnswers() => [
        Text(tr('끝까지 했어요. 문항마다 모범 답안과 견주어 보세요.'), style: examBody),
        const SizedBox(height: 10),
        for (var i = 0; i < _steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('${i + 1}. ${_steps[i].$1['title']}', style: examHead),
              if (((maps(_steps[i].$1['qs'])[_steps[i].$2]['q'] as String?) ?? '').isNotEmpty) Text(maps(_steps[i].$1['qs'])[_steps[i].$2]['q'] as String, style: examSmall),
              const SizedBox(height: 6),
              SpeakAnswer(item: _steps[i].$1, qi: _steps[i].$2),
            ]),
          ),
      ];
}

/// 모범 답안 — 기본/더 길게, 칸이 있으면 내 이야기로 바꾸기, 스스로 점검, 외우기 카드.
class SpeakAnswer extends StatefulWidget {
  final Json item;
  final int qi;
  const SpeakAnswer({super.key, required this.item, required this.qi});
  @override
  State<SpeakAnswer> createState() => _SpeakAnswerState();
}

class _SpeakAnswerState extends State<SpeakAnswer> {
  bool _up = false;
  Map<String, String> _ans = {};
  final Set<int> _checked = {};
  final _text = TextEditingController();

  List<Json> get _slots => maps(widget.item['slots']);
  Json get _q => maps(widget.item['qs'])[widget.qi];

  @override
  void initState() {
    super.initState();
    if (_slots.isEmpty) return;
    ExamStore.slots(widget.item['id'] as String).then((v) {
      if (!mounted) return;
      setState(() => _ans = {...v});
      for (final s in _slots) {
        if (s['options'] == null) _text.text = _ans[s['id']] ?? '';
      }
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(String id, String v) {
    setState(() => _ans[id] = v);
    ExamStore.saveSlots(widget.item['id'] as String, _ans).ignore();
  }

  List<(String, String)> get _lines => [
        for (final l in maps(_q[_up ? 'up' : 'basic'])) (AnswerFill.fill(l['en'] as String, _slots, _ans, 'en'), AnswerFill.fill(l['ko'] as String, _slots, _ans, 'ko')),
      ];

  @override
  Widget build(BuildContext context) {
    final lines = _lines;
    final check = (widget.item['check'] as List?)?.cast<String>() ?? const [];
    final title = '${widget.item['title']}';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (_slots.isNotEmpty)
        ExamCard(
          color: AppColors.washiDeep,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('내 이야기로 바꾸기'), style: examHead),
            for (final s in _slots) ...[
              const SizedBox(height: 8),
              Text(s['ask'] as String, style: examSmall.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              if (s['options'] == null)
                TextField(
                  key: Key('slot-${s['id']}'),
                  controller: _text,
                  maxLength: 20,
                  decoration: const InputDecoration(isDense: true, counterText: '', border: OutlineInputBorder()),
                  onChanged: (v) => _set(s['id'] as String, v.trim()),
                )
              else
                Wrap(spacing: 6, runSpacing: 2, children: [
                  for (final o in maps(s['options']))
                    ChoiceChip(
                      label: Text(o['ko'] as String),
                      showCheckmark: false,
                      selected: AnswerFill.option(s, _ans[s['id']])!['ko'] == o['ko'],
                      onSelected: (_) => _set(s['id'] as String, o['ko'] as String),
                    ),
                ]),
            ],
          ]),
        ),
      if (maps(_q['up']).isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Wrap(spacing: 8, children: [
            ChoiceChip(key: const Key('ans-basic'), label: Text(tr('기본 답안')), showCheckmark: false, selected: !_up, onSelected: (_) => setState(() => _up = false)),
            ChoiceChip(key: const Key('ans-up'), label: Text(tr('더 길게')), showCheckmark: false, selected: _up, onSelected: (_) => setState(() => _up = true)),
          ]),
        ),
      for (final (en, ko) in lines)
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => TtsService.instance.speak(en).ignore(),
            child: ExamCard(
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(en, style: examBody.copyWith(fontWeight: FontWeight.w700)), const SizedBox(height: 3), Text(ko, style: examSmall)])),
                const Padding(padding: EdgeInsets.only(left: 6, top: 2), child: Icon(Icons.volume_up, size: 18, color: AppColors.beni)),
              ]),
            ),
          ),
        ),
      if (widget.item['tip'] != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(trf('읽는 법: {0}', [widget.item['tip']]), style: examSmall)),
      if (check.isNotEmpty)
        ExamCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('스스로 점검'), style: examHead),
            for (var i = 0; i < check.length; i++)
              InkWell(
                onTap: () => setState(() => _checked.contains(i) ? _checked.remove(i) : _checked.add(i)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(_checked.contains(i) ? Icons.check_circle : Icons.circle_outlined, size: 19, color: _checked.contains(i) ? AppColors.matcha : AppColors.muted),
                    const SizedBox(width: 8),
                    Expanded(child: Text(check[i], style: examBody)),
                  ]),
                ),
              ),
          ]),
        ),
      if (widget.item['text'] == null)
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FlashcardScreen(title: title, deckId: 'exam_${widget.item['id']}_${widget.qi}', deck: cards(lines)))),
          icon: const Icon(Icons.style_outlined, size: 18),
          label: Text(trf('이 답안 외우기 · {0}문장', [lines.length])),
        ),
    ]);
  }

  static List<EnWord> cards(List<(String, String)> lines) => [
        for (var i = 0; i < lines.length; i++) EnWord(rank: i + 1, word: lines[i].$1, ko: lines[i].$2, pos: '', level: '', picturable: false),
      ];
}
