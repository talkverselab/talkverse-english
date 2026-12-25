#!/usr/bin/env python3
"""content_tr 에 빠진 회화 뜻(dialogues)을 언어마다 Opus 5.6 으로 채운다(사용자 12-25 「opus5.6으로」).
  python3 tools/i18n/tr_missing_opus.py [언어 ...]     # 기본 = en 을 뺀 20개 언어, 한 번에 한 언어씩(세션마다 번역 하나)
claude CLI(-p --model claude-opus-5-6) 한 번에 한 언어. 답은 {한국어: 번역} JSON, 키가 다 맞을 때만 저장한다."""
import json, os, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
NAMES = {'de': 'German', 'es': 'Spanish', 'fil': 'Filipino', 'fr': 'French', 'hi': 'Hindi', 'id': 'Indonesian', 'it': 'Italian',
         'ja': 'Japanese', 'kk': 'Kazakh', 'km': 'Khmer', 'lo': 'Lao', 'mn': 'Mongolian (Cyrillic)', 'ms': 'Malay', 'my': 'Burmese',
         'nl': 'Dutch', 'pt': 'Portuguese (Brazil)', 'th': 'Thai', 'uz': 'Uzbek (Latin)', 'vi': 'Vietnamese', 'zh-Hant': 'Traditional Chinese (Taiwan)'}
PROMPT = '''You translate the Korean helper text of an English-learning app into {lang}. The learner reads English dialogue lines; this Korean text is their meaning/explanation, and speakers of {lang} will see your translation instead.
Rules:
- Translate the value of "ko" into natural, short {lang}. Use "en" (the English line it belongs to) only as context.
- kind=line: the meaning of that English line, casual spoken {lang}. kind=note: keep English words/phrases exactly as written, translate only the Korean. kind=title: keep the English subtitle after " · " as is. kind=scene: one or two plain sentences, second person ("you") for the learner ("나").
- Keep placeholders like {{name}} exactly. Keep numbers, $ amounts and times as written.
- Output ONLY one JSON object mapping each Korean "ko" string exactly (same characters) to its translation. No markdown fence, no comments.
Items:
{items}'''


def run(code):
    src = json.loads((ROOT / 'data/i18n/content_src/dialogues.json').read_text(encoding='utf-8'))
    p = ROOT / f'data/i18n/content_tr/{code}/dialogues.json'
    tr = json.loads(p.read_text(encoding='utf-8')) if p.exists() else {}
    miss = [r for r in src if not tr.get(r['ko'])]
    if not miss:
        print(code, '남은 것 없음'); return True
    items = json.dumps([{'ko': r['ko'], 'en': r['en'], 'kind': r.get('kind', '')} for r in miss], ensure_ascii=False, indent=0)
    out = subprocess.run([os.path.expanduser('~/.local/bin/claude'), '-p', '--model', 'claude-opus-5-6', '--output-format', 'json',
                          PROMPT.format(lang=NAMES[code], items=items)], capture_output=True, text=True, timeout=1800, cwd=ROOT)
    d = json.loads(out.stdout)
    if d.get('is_error') or 'claude-opus-5-6' not in (d.get('modelUsage') or {}):
        print(code, 'FAIL 모델/오류', d.get('result', '')[:200]); return False
    txt = d['result'].strip()
    txt = txt[txt.index('{'):txt.rindex('}') + 1]
    got = json.loads(txt)
    lack = [r['ko'] for r in miss if not str(got.get(r['ko'], '')).strip()]
    if lack:
        print(code, 'FAIL 빠짐', len(lack), lack[:3]); return False
    for r in miss:
        tr[r['ko']] = got[r['ko']].strip()
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(tr, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    print(code, 'OK', len(miss)); return True


if __name__ == '__main__':
    codes = sys.argv[1:] or list(NAMES)
    bad = [c for c in codes if not run(c)]
    print('끝', '실패: ' + ' '.join(bad) if bad else '모두 OK')
