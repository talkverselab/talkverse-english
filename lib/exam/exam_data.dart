import 'dart:convert';

import '../core/prefs.dart';
import '../services/script_sync.dart';

typedef Json = Map<String, dynamic>;

List<Json> maps(dynamic v) => ((v as List?) ?? const []).cast<Json>();

/// 시험 유형 하나(예: 토익 Part 7, 토익스피킹 Q5-7) — 이름·시간·문항 수는 모두 자료 `exam/formats.json` 에서 온다.
/// 시험이 바뀌면 원고만 고쳐 서버에 올리면 된다(코드에 유형 이름·시간을 적지 말 것).
class ExamPart {
  final Json j;
  const ExamPart(this.j);
  String get id => j['id'] as String;
  String get name => (j['name'] as String?) ?? '';
  String get title => (j['title'] as String?) ?? '';
  String get sub => (j['sub'] as String?) ?? '';
  String get seal => (j['seal'] as String?) ?? '';
  bool get listen => j['listen'] == true;
  bool get hideOptions => j['hideOptions'] == true;
  bool get hideQuestion => j['hideQuestion'] == true;
  bool get repeatLast => j['repeatLast'] == true;
  String? get guide => j['guide'] as String?;
  int get study => (j['study'] as int?) ?? 0;
  int get prep => (j['prep'] as int?) ?? 0;

  /// [i] 번째 질문의 답변 시간(초). 0 = 제한 없음(재기만 한다).
  int time(int i) {
    final ts = (j['times'] as List?)?.cast<int>();
    if (ts != null && ts.isNotEmpty) return ts[i < ts.length ? i : ts.length - 1];
    return (j['time'] as int?) ?? 0;
  }
}

/// 시험 하나의 자료 — 유형 구성표 + 연습 세트.
class ExamBook {
  final String exam;
  final String asOf, note;
  final List<ExamPart> parts; // 세트가 하나라도 있는 유형만
  final List<Json> sets, mocks;
  final String mockTitle, mockSub;
  const ExamBook({required this.exam, required this.asOf, required this.note, required this.parts, required this.sets, required this.mocks, required this.mockTitle, required this.mockSub});

  static Future<ExamBook> load(String exam) async {
    final f = jsonDecode(await ScriptSync.instance.load('exam/formats.json')) as Json;
    final d = jsonDecode(await ScriptSync.instance.load('exam/$exam.json')) as Json;
    return parse(exam, f, d);
  }

  static ExamBook parse(String exam, Json formats, Json data) {
    final x = (formats['exams'] as Json)[exam] as Json;
    final all = maps(data['sets']);
    final parts = [for (final p in maps(x['parts'])) if (all.any((s) => s['part'] == p['id'])) ExamPart(p)];
    final ids = {for (final p in parts) p.id};
    final sets = [for (final s in all) if (ids.contains(s['part'])) s]; // 구성표에 없는 유형은 보이지 않는다
    final have = {for (final s in sets) s['id']};
    final mock = (x['mock'] as Json?) ?? const {};
    return ExamBook(
      exam: exam,
      asOf: (formats['asOf'] as String?) ?? '',
      note: (x['note'] as String?) ?? '',
      parts: parts,
      sets: sets,
      mocks: [for (final m in maps(data['mocks'])) if ((m['items'] as List).every(have.contains)) m],
      mockTitle: (mock['title'] as String?) ?? '',
      mockSub: (mock['sub'] as String?) ?? '',
    );
  }

  ExamPart partOf(Json set) => parts.firstWhere((p) => p.id == set['part']);
  List<Json> setsOf(ExamPart p) => [for (final s in sets) if (s['part'] == p.id) s];
  /// 이용권 없이 열리는 세트 — 자료의 `free`(tools/build_exam.py 가 유형마다 첫 세트에 붙임, 서버 원고로 바꿀 수 있다).
  /// 표시가 하나도 없는 옛 자료면 유형마다 첫 세트. 이어 풀기 세트는 안의 세트가 모두 무료일 때.
  bool isFree(Json s) {
    if (s['items'] != null) return (s['items'] as List).every((id) => isFree(setById(id as String)));
    if (sets.any((x) => x['free'] == true)) return s['free'] == true;
    return sets.firstWhere((x) => x['part'] == s['part'])['id'] == s['id'];
  }

  Json setById(String id) => sets.firstWhere((s) => s['id'] == id);
}

/// 끝낸 세트·틀린 문항·내가 고른 답안 칸 — 기기에만 저장한다.
class ExamStore {
  static const _done = 'exam_done', _wrong = 'exam_wrong';

  static Future<Map<String, String>> done() async {
    final p = await Prefs.getInstance();
    return {
      for (final e in p.getStringList(_done) ?? const <String>[])
        if (e.contains('=')) e.substring(0, e.indexOf('=')): e.substring(e.indexOf('=') + 1),
    };
  }

  /// [score] = 「3/4」처럼 목록에 보일 짧은 기록(말하기는 빈 글).
  static Future<void> markDone(String id, String score) async {
    final m = await done();
    m[id] = score;
    await (await Prefs.getInstance()).setStringList(_done, [for (final e in m.entries) '${e.key}=${e.value}']);
  }

  static Future<Set<String>> wrong() async => (await Prefs.getInstance()).getStringList(_wrong)?.toSet() ?? {};

  static Future<void> answered(String questionId, {required bool right}) async {
    final w = await wrong();
    if (right ? w.remove(questionId) : w.add(questionId)) await (await Prefs.getInstance()).setStringList(_wrong, w.toList());
  }

  static Future<Map<String, String>> slots(String id) async {
    try {
      return (jsonDecode((await Prefs.getInstance()).getString('exam_ans_$id') ?? '{}') as Map).cast<String, String>();
    } catch (_) {
      return {};
    }
  }

  static Future<void> saveSlots(String id, Map<String, String> v) async => (await Prefs.getInstance()).setString('exam_ans_$id', jsonEncode(v));
}

/// 답안 틀 채우기 — `{칸}` 에 고른 말을 넣고, 한국어는 뒤의 `[이/가]` 를 받침에 맞춘다(베트남어앱 opi_practice 와 같은 규칙).
class AnswerFill {
  static final _ref = RegExp(r'\{(\w+)\}(?:\[([^\]]+)\])?');

  static Json? option(Json slot, String? ko) {
    final opts = maps(slot['options']);
    if (opts.isEmpty) return null;
    return opts.firstWhere((o) => o['ko'] == ko, orElse: () => opts.first);
  }

  static String value(Json slot, Map<String, String> ans, String lang) {
    final o = option(slot, ans[slot['id']]);
    if (o != null) return o[lang] as String;
    final t = (ans[slot['id']] ?? '').trim();
    return t.isEmpty ? '___' : t;
  }

  static String fill(String tpl, List<Json> slots, Map<String, String> ans, String lang) => tpl.replaceAllMapped(_ref, (m) {
        final slot = slots.where((s) => s['id'] == m[1]).firstOrNull;
        if (slot == null) return m[0]!;
        final w = value(slot, ans, lang);
        final josa = m[2]?.split('/');
        if (josa == null || josa.length != 2) return w;
        final b = batchim(w);
        return w + ((b == 0 || (josa[0] == '으로' && b == 8)) ? josa[1] : josa[0]);
      });

  /// 끝 글자의 받침 번호(없거나 한글이 아니면 0).
  static int batchim(String w) {
    if (w.isEmpty) return 0;
    final c = w.codeUnitAt(w.length - 1);
    return c >= 0xAC00 && c <= 0xD7A3 ? (c - 0xAC00) % 28 : 0;
  }
}
