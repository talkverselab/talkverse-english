import 'ui_lang.dart';

/// 화면 문구 — 원문은 한국어, 고른 화면 언어의 번역 묶음에 있으면 그 말로(UiLang, 2026-12-03).
String tr(String ko) => UiLang.tr(ko);

/// 낱말 뜻 — 화면 문구와 겹치는 낱말은 낱말 뜻을 먼저.
String trWord(String ko) => UiLang.trWord(ko);

/// 낱말 뜻을 갈래로 — 쉼표·가운뎃점·빗금에서 나누되 괄호 안은 나누지 않는다(「(산·나무를) 오르다」).
List<String> glossParts(String s) {
  final out = <String>[];
  final b = StringBuffer();
  var depth = 0;
  for (final ch in s.split('')) {
    if (ch == '(' || ch == '（') depth++;
    if (ch == ')' || ch == '）') depth--;
    if (depth <= 0 && ',;·/，、；・'.contains(ch)) {
      out.add(b.toString().trim());
      b.clear();
    } else {
      b.write(ch);
    }
  }
  out.add(b.toString().trim());
  return out.where((x) => x.isNotEmpty).toList();
}

/// 좁은 칸(타일·칩)에 보일 첫 뜻 — 화면 언어로 옮긴 것.
String firstGloss(String ko) => glossParts(trWord(ko)).firstOrNull ?? '';

/// 보간 문구 — 템플릿의 `{0}`, `{1}`… 자리에 값을 채운다. 템플릿을 먼저 옮기고 값을 채운다.
String trf(String template, List<Object?> args) {
  var s = UiLang.tr(template);
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  // 영어 화면: 「1 episodes」 → 「1 episode」(번역 원고는 복수 한 가지라 1 일 때만 고친다, it 과 같음 — EN_SCREEN_CHECK)
  if (UiLang.code == 'en') s = s.replaceAllMapped(_enOne, (m) => '1 ${m[1]}');
  return s;
}

final _enOne = RegExp(r'(?<![\d.,/])\b1 (episode|session|day|item|sentence|word|question|line|card|lesson|pattern|example|level)s\b');
