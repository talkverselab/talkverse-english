#!/usr/bin/env python3
"""학습 자료 뜻풀이 뽑기 — 자주 쓰는 문장(L0)의 뜻과 절벽 단어(학습 범위 + 수)의 뜻을 번역 원본으로.

  python3 tools/i18n/extract_content.py   → data/i18n/content_src/{sentences,words}.json  [{"ko": 한국어 뜻, "en": 영어 원문}]

회화의 한국어 뜻은 아직 넣지 않는다(옛 회화는 새 회화로 바뀔 예정 — 새 회화가 앱에 들어온 뒤에).
번역 원고 data/i18n/content_tr/<코드>/<갈래>.json {한국어: 번역} → tools/i18n/pack_content.py 가 서버 묶음으로.
"""
import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def main():
    dst = ROOT / 'data/i18n/content_src'
    dst.mkdir(parents=True, exist_ok=True)
    seen = set()

    def put(name, rows):
        out = []
        for ko, en in rows:
            if ko and ko not in seen:
                seen.add(ko)
                out.append({'ko': ko, 'en': en})
        (dst / f'{name}.json').write_text(json.dumps(out, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        print(name, len(out), '문장', sum(len(r['ko']) for r in out), '글자')

    s = json.loads((ROOT / 'assets/data/sentences/en_l0_sentences.json').read_text(encoding='utf-8'))
    put('sentences', [(x.get('ko', ''), x['en']) for st in s['sets'] for x in st['sentences']])
    with open(ROOT / 'assets/data/words/en_words.csv', encoding='utf-8') as f:
        put('words', [(r['ko'], r['word']) for r in csv.DictReader(f) if r['level'] != 'X'])


if __name__ == '__main__':
    main()
