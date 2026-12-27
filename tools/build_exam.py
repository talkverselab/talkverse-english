#!/usr/bin/env python3
"""시험 연습(토익·토익스피킹·OPIc) 원고 → 앱 자료. 원고 = data/exam/*_src.py · formats.json(유형 구성표).

  python3 tools/build_exam.py      # 검사하고 assets/data/exam/*.json 을 다시 만든다 → tools/script_publish.py 로 서버에

규칙: 문제·답안은 모두 새로 쓴다(책·기출 문장, 책 이름 금지). 유형 이름·시간·문항 수는 formats.json 에만 두고 코드에 적지 않는다(시험이 바뀌면 원고만 고침).
문항 id: 토익은 유형+차례(p5_01 …)라 새 세트는 원고 끝에만 더할 것(틀린 문제 기록이 id 로 남는다).
"""
import collections
import json
import random
import re
import runpy
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC, OUT = ROOT / 'data/exam', ROOT / 'assets/data/exam'
err = []


def need(ok, msg):
    if not ok:
        err.append(msg)


def write(name, d):
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / name).write_text(json.dumps(d, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')


def free(sets):
    """유형마다 첫 세트는 이용권 없이 연다(앱은 이 표시만 본다 — lib/exam/exam_data.dart isFree)."""
    seen = set()
    for s in sets:
        if s['part'] not in seen:
            seen.add(s['part'])
            s['free'] = True


def toeic(parts):
    n = collections.Counter()
    pos = collections.Counter()
    sets = runpy.run_path(str(SRC / 'toeic_src.py'))['S']
    for s in sets:
        need(s['part'] in parts, f"모르는 유형 {s['part']}")
        n[s['part']] += 1
        s['id'] = f"{s['part']}_{n[s['part']]:02d}"
        for i, q in enumerate(s['qs'], 1):
            q['id'] = f"{s['id']}_{i}"
            want = 3 if parts[s['part']].get('hideOptions') else 4
            need(len(q['options']) == want == len(set(q['options'])), f"{q['id']} 보기 수·겹침")
            need(q['ko'].strip() != '', f"{q['id']} 해설 없음")
            need(not re.search(r'\([A-D]\)', q['ko']), f"{q['id']} 해설에 보기 기호")
            if s['part'] == 'p5':
                need(q['q'].count('_____') == 1, f"{q['id']} 빈칸 하나가 아님")
            if q.get('tag') == 'graphic':
                need('graphic' in s, f"{q['id']} 시각 자료 없음")
            if q.get('tag') == 'cross':
                need(len(s['docs']) > 1, f"{q['id']} 지문이 하나")
            if not q.pop('fixed', False):
                order = list(range(want))
                random.Random(q['id']).shuffle(order)
                q['options'] = [q['options'][j] for j in order]
                if 'optionsKo' in q:
                    q['optionsKo'] = [q['optionsKo'][j] for j in order]
                q['answer'] = order.index(0)
            pos[q['answer']] += 1
        if s['part'] == 'p6':
            need(len(s['qs']) == 4 and sum(q['tag'] == 'sentence' for q in s['qs']) == 1, f"{s['id']} 4문항·문장 고르기 1개가 아님")
            body = s['docs'][0]['body']
            need(all(f'({i}) _____' in body or f'({i}) ' in body for i in range(1, 5)), f"{s['id']} 빈칸 번호")
        for t in s.get('turns', []):
            need(t['s'] in ('W', 'W2', 'M', 'M1', 'M2'), f"{s['id']} 화자 {t['s']}")
    free(sets)
    write('toeic.json', {'sets': sets})
    print('토익', dict(n), '문항', sum(len(s['qs']) for s in sets), '정답 자리', dict(pos))


def speak(name, parts):
    m = runpy.run_path(str(SRC / f'{name}_src.py'))
    items = m['S']
    ids = [s['id'] for s in items]
    need(len(ids) == len(set(ids)), f'{name} id 겹침')
    for s in items:
        p = parts.get(s['part'])
        need(p, f"{s['id']} 모르는 유형 {s['part']}")
        if p and 'times' in p:
            need(len(s['qs']) == len(p['times']), f"{s['id']} 문항 수")
        slots = {x['id'] for x in s.get('slots', [])}
        used = set()
        for q in s['qs']:
            need(q['basic'], f"{s['id']} 기본 답안 없음")
            for l in q['basic'] + q['up']:
                a, b = (set(re.findall(r'\{(\w+)\}', l[k])) for k in ('en', 'ko'))
                need(a == b, f"{s['id']} 칸이 다름: {l}")
                used |= a
        need(used == slots, f"{s['id']} 안 쓰는·없는 칸 {used ^ slots}")
        for q in s['qs']:
            for k in ('prep', 'time'):
                if k in q and p:  # 구성표 값과 같으면 적지 않는다
                    q.pop(k)
        if not s.get('slots'):
            s.pop('slots', None)
    free(items)
    d = {'sets': items}
    if 'MOCK' in m:
        for k in m['MOCK']:
            need(all(i in ids for i in k['items']), f"{k['id']} 없는 문항")
        d['mocks'] = m['MOCK']
    write(f'{name}.json', d)
    print(name, dict(collections.Counter(s['part'] for s in items)), '질문', sum(len(s['qs']) for s in items))


def main():
    f = json.loads((SRC / 'formats.json').read_text(encoding='utf-8'))
    P = {e: {p['id']: p for p in v['parts']} for e, v in f['exams'].items()}
    toeic(P['toeic'])
    speak('toeic_speaking', P['toeic_speaking'])
    speak('opic', P['opic'])
    write('formats.json', f)
    if err:
        sys.exit('오류\n' + '\n'.join(err))


if __name__ == '__main__':
    main()
