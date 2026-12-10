import 'ui_lang.dart';

/// 화면 문구 — 원문은 한국어, 고른 화면 언어의 번역 묶음에 있으면 그 말로(UiLang, 2026-12-03).
String tr(String ko) => UiLang.tr(ko);

/// 낱말 뜻 — 화면 문구와 겹치는 낱말은 낱말 뜻을 먼저.
String trWord(String ko) => UiLang.trWord(ko);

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
