#!/usr/bin/env python3
"""학습 자료 뜻풀이 뽑기 — 자주 쓰는 문장(L0)의 뜻, 절벽 단어(학습 범위 + 수)의 뜻, 회화의 뜻을 번역 원본으로.

  python3 tools/i18n/extract_content.py   → data/i18n/content_src/{sentences,words,dialogues,screens}.json  [{"ko": 한국어, "en": 영어 원문}]

dialogues 는 영어앱 회화의 대사 뜻·메모·제목·장면(kind 칸). 화면에 안 나오는 where·goal 과 토익 회화는 넣지 않는다.
화면 문구(ui_src.json)와 같은 문장은 뺀다 — 메뉴 번역표가 우선.
번역 원고 data/i18n/content_tr/<코드>/<갈래>.json {한국어: 번역} → tools/i18n/pack_content.py 가 서버 묶음으로.
"""
import csv
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def main():
    dst = ROOT / 'data/i18n/content_src'
    dst.mkdir(parents=True, exist_ok=True)
    seen = set(json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))['s'])
    first = set()  # 문장·낱말은 화면 문구와 겹쳐도 지금까지의 키를 지킨다

    def put(name, rows, skip=first):
        out = []
        for r in rows:
            ko = r[0]
            if ko and ko not in skip and re.search('[가-힣]', ko):
                skip.add(ko)
                out.append({'ko': ko, 'en': r[1], **({'kind': r[2]} if len(r) > 2 else {})})
        (dst / f'{name}.json').write_text(json.dumps(out, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        print(name, len(out), '문장', sum(len(r['ko']) for r in out), '글자')

    s = json.loads((ROOT / 'assets/data/sentences/en_l0_sentences.json').read_text(encoding='utf-8'))
    put('sentences', [(x.get('ko', ''), x['en']) for st in s['sets'] for x in st['sentences']])
    shown = {w['word'].lower() for w in json.loads((ROOT / 'assets/data/freq/conv_words_en.json').read_text(encoding='utf-8'))['words']}
    for q in [*(ROOT / 'assets/data/dialogues').glob('R*/*/*.json'), *(ROOT / 'assets/data/toeic/dialogues').glob('T*/*/*.json')]:
        for t in json.loads(q.read_text(encoding='utf-8'))['turns']:
            shown |= {x[1].lower() for x in t.get('lemmas', [])}
    with open(ROOT / 'assets/data/words/en_words.csv', encoding='utf-8') as f:
        # 구간 밖(X)이라도 회화 낱말 칩·「회화 단어」 묶음에 나오는 것은 옮긴다(12-26 — 66개가 한국어로 나오고 있었다)
        put('words', [(r['ko'], r['word']) for r in csv.DictReader(f) if r['level'] != 'X' or r['word'].lower() in shown] +
            [(x['ko'], x['w']) for x in json.loads((ROOT / 'assets/data/toeic/toeic_words.json').read_text(encoding='utf-8'))['words']])  # 토익 단어(12-26)
    rows = []
    for q in sorted((ROOT / 'assets/data/dialogues').glob('R*/*/*.json')):
        d = json.loads(q.read_text(encoding='utf-8'))
        english = ' / '.join(t['en'] for t in d['turns'][:3])
        rows.append((d.get('title', ''), english, 'title'))
        rows.append((d.get('scene', ''), english, 'scene'))
        for t in d['turns']:
            rows.append((t.get('ko', ''), t['en'], 'line'))
            rows.append((t.get('note', ''), t['en'], 'note'))
    put('dialogues', rows, seen | first)
    # 화면 제목(언어감각 급·회차 제목, 커리큘럼 단계 설명) — 영어 화면에 한국어로 남던 것(uk 12-09 3차 리뷰 ①)
    sc = json.loads((ROOT / 'assets/data/grammar/sense_course.json').read_text(encoding='utf-8'))
    cur = json.loads((ROOT / 'assets/curriculum_en.json').read_text(encoding='utf-8'))
    put('screens', [(t, '', k) for t, k in
                    [(lv['title'], 'sense') for lv in sc['levels']] + [(x['title'], 'sense') for lv in sc['levels'] for x in lv['lessons']] +
                    [(st.get('desc', ''), 'stage') for st in cur['stages']]], seen | first)
    # 언어감각 과정 본문(12-10) — kind: line = 외울 대화의 뜻({뜻|n} 표시는 영어의 {낱말|n} 과 짝 — 번호를 그대로 둔다) ·
    # point = 한눈에 예문 뜻 · head = 한눈에 제목 · tip = 요령 · foot = 「한국어와 다른 곳」 메모 · note = 과정 안내
    rows = []
    for lv in sc['levels']:
        for ls in lv['lessons']:
            rows.append((ls.get('note', ''), '', 'note'))
            for x in ls.get('sentences', []):
                rows.append((x.get('ko', ''), x['en'], 'line'))
            for f in ls.get('footnotes', []):
                rows.append((f, '', 'foot'))
            for pt in ls.get('points', []):
                rows.append((pt.get('head', ''), '', 'head'))
                rows.append((pt.get('tip', ''), '', 'tip'))
                for x in pt.get('sentences', []):
                    rows.append((x.get('ko', ''), x['en'], 'point'))
    put('sense', rows, seen | first)
    # 뿌리 단어(12-10) — root = 어근 뜻 · word = 단어장 밖 낱말 뜻 · hint = 낱말 풀이(「→」 앞뒤 구조를 지킨다)
    rt = json.loads((ROOT / 'assets/data/roots/roots_en.json').read_text(encoding='utf-8'))
    rows = []
    for r in rt['roots']:
        rows.append((r['ko'], r['meaning'], 'root'))
        for w in r['words']:
            rows.append((w.get('ko', ''), w['w'], 'word'))
            rows.append((w.get('hint', ''), w['w'], 'hint'))
    put('roots', rows, seen | first)


if __name__ == '__main__':
    main()
