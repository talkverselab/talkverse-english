#!/usr/bin/env python3
"""새 회화 저장본을 만든다. 2026-12-03 밤 사용자 지시로 바꿔쓰기를 그만둠 — 바꿔쓰기 답(para/)이 없는 편은 밑글이 곧 본문(src: claude, 고칠 줄은 fix.tsv 의 edit). written_by: c = Claude 밑글 그대로 · cg = 밑글 + 바꿔쓰기 모델(공지 da7bf34e).
아래는 이미 바꿔쓰기를 거친 편(para/ 에 답이 있는 편)에만 해당: 젬마 변형을 걸러 저장본을 만든다(uk 12-03: 저장하는 본문 = 젬마 문장, 통과한 변형이 없는 줄만 밑글 + 표시).
  python3 tools/newconv/review.py [--show 편id...]     결과 data/review/newconv/out/<레벨>.json, 요약 report.md
기계 검사: 영어 글자만 · {name} 그대로 · 핵심 표현 유지 · 밑글과 같지 않음 · 줄 길이(레벨 한도, 밑글의 0.5~1.8배) · 물음이면 물음.
사람(Claude) 검토 결과는 data/review/newconv/fix.tsv(편id ⇥ 줄 ⇥ 1|2|base|edit ⇥ 고친 글 ⇥ 까닭)로 덮는다 — 뜻·말투·레벨이 밑글과 다르거나 문법이 틀린 것."""
import csv, json, os, re, sys
import nclib as L
MAXW = {'L1': 9, 'L2': 18, 'L3': 27, 'L4': 32}
OKCH = re.compile(r"^[A-Za-z0-9 ,.?!'’\"“”:;\-—…{}()$%&/]+$")


def bad(ep, t, p):
    k = L.keep(ep, t); n = len(p.split()); b = len(t['en'].split())
    if not p or not OKCH.match(p): return '다른 글자'
    if ('{name}' in t['en']) != ('{name}' in p): return '{name}'
    if L._n(p) == L._n(t['en']): return '밑글과 같음'
    if k and L._n(k) not in L._n(p): return '핵심 표현 빠짐'
    if n > MAXW[ep['level']] or n > max(b * 1.8, b + 4) or n < b * 0.5 - 1: return '길이'
    if t['en'].rstrip().endswith('?') != p.rstrip().endswith('?'): return '물음 여부'
    if re.match(r'^[AB]\s*:', p): return '화자 표시'
    return ''


def main():
    fix = {}
    fp = f'{L.D}/fix.tsv'
    if os.path.exists(fp):
        for r in csv.reader(open(fp, encoding='utf-8'), delimiter='\t'):
            if r and not r[0].startswith('#'):
                fix[(r[0], int(r[1]))] = r[2:]
    out, stat = {}, {'편': 0, '줄': 0, '젬마': 0, '고침': 0, '밑글': 0, '변형 통과': 0, '변형 버림': 0}
    show = sys.argv[2:] if '--show' in sys.argv else None
    for ep in L.episodes():
        f = f"{L.D}/para/{ep['id']}.json"
        if not os.path.exists(f):
            rows = []
            for t in ep['turns']:
                fx = fix.get((ep['id'], t['num']))
                rows.append({'n': t['num'], 'speaker': t['speaker'], 'ko': t['ko'], 'emo': t['emo'], 'en': fx[1] if fx and fx[0] == 'edit' else t['en'],
                             'src': 'claude+edit' if fx and fx[0] == 'edit' else 'claude', **{k: True for k in ('key', 'dict', 'heart') if t[k]}})
            stat['밑글 확정 편'] = stat.get('밑글 확정 편', 0) + 1; stat['밑글 확정 줄'] = stat.get('밑글 확정 줄', 0) + len(rows)
            out.setdefault(ep['level'], []).append({k: ep[k] for k in ('id', 'title', 'emoji', 'scene', 'goal', 'B')} | {'written_by': 'c', 'turns': rows, 'keys': ep['keys']})
            continue
        raw = {x['n']: x['p'] for x in json.load(open(f, encoding='utf-8'))['lines']}
        stat['편'] += 1; rows = []
        for t in ep['turns']:
            ps = [(p.replace('’', "'"), bad(ep, t, p)) for p in raw[t['num']]]
            fx = fix.get((ep['id'], t['num']))
            if fx and fx[0] in '12':
                ps = [(p, '' if str(i + 1) == fx[0] else (why or '검토에서 버림')) for i, (p, why) in enumerate(ps)]
            ok = [p for p, why in ps if not why]
            row = {'n': t['num'], 'speaker': t['speaker'], 'ko': t['ko'], 'emo': t['emo'], 'base': t['en'],
                   **{k: True for k in ('key', 'dict', 'heart') if t[k]}}
            if fx and fx[0] == 'edit':
                row.update(en=fx[1], src='gemma+edit'); stat['고침'] += 1
            elif fx and fx[0] == 'base' or not ok:
                row.update(en=t['en'], src='base'); stat['밑글'] += 1; ok = []
            else:
                row.update(en=ok[0], src='gemma'); stat['젬마'] += 1
                if len(ok) > 1:
                    row['alt'] = ok[1]
            row['dropped'] = [{'p': p, 'why': why} for p, why in ps if why] if any(w for _, w in ps) else []
            if not row['dropped']:
                del row['dropped']
            stat['줄'] += 1; stat['변형 통과'] += len(ok); stat['변형 버림'] += 2 - len(ok)
            rows.append(row)
            if show is not None and (not show or ep['id'] in show):
                print(f"{ep['id']} {t['num']:2d} {t['speaker']} | {t['en']}\n      1{'x' if ps[0][1] else ' '} {ps[0][0]}\n      2{'x' if ps[1][1] else ' '} {ps[1][0]}")
        out.setdefault(ep['level'], []).append({k: ep[k] for k in ('id', 'title', 'emoji', 'scene', 'goal', 'B')} | {'written_by': 'cg', 'turns': rows, 'keys': ep['keys']})
    os.makedirs(f'{L.D}/out', exist_ok=True)
    for lv, eps in out.items():
        json.dump({'_meta': '새 회화(2026-12-03): 본문 en = Claude 밑글(src claude). 먼저 바꿔쓰기를 거친 10편만 src gemma·gemma+edit·base. 앱·서버·음성에는 아직 넣지 않음.', 'episodes': eps},
                  open(f'{L.D}/out/{lv.lower()}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    if show is None:
        print(stat)
    return stat


if __name__ == '__main__':
    main()
