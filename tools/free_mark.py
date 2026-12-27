#!/usr/bin/env python3
"""이용권 없이 열리는 회화 편에 `free` 를 붙인다(2026-12-03 전 언어 공통: L0 전부 · L1 절반 · L2~L4 다섯 편씩).
  python3 tools/free_mark.py          # 표시를 다시 매기고 data/review/free_episodes_en.json 에 목록
앱은 편 파일의 `free` 만 본다(lib/services/entitlement.dart) — 서버 원고로 올리면 새 빌드 없이 바뀐다(tools/script_publish.py).
고르는 법: 단계 안에서 주제를 돌아가며 한 편씩(주제마다 id 순). L1 = 화면의 왕초보(R0)·L1(R1) 을 각각 절반(올림), R2~R4 = 다섯 편.
이미 `free` 가 붙은 편은 그대로 두고 모자란 만큼만 더 고른다 — 열려 있던 편이 닫히지 않게."""
import glob, json, math, re, collections
QUOTA = {'R0': None, 'R1': None, 'R2': 5, 'R3': 5, 'R4': 5, 'T1': 5}  # T1 = 토익앱 비즈니스 회화(2026-12-27)
by = collections.defaultdict(lambda: collections.defaultdict(list))
for p in sorted(glob.glob('assets/data/dialogues/R[0-4]/*/*.json') + glob.glob('assets/data/toeic/dialogues/T1/*/*.json')):
    d = json.load(open(p, encoding='utf-8'))
    by[d['region']][d['island']].append((d['id'], p, d))
out = {}
for r in sorted(by):
    for i in by[r]:  # g2 가 g10 앞에 오게
        by[r][i].sort(key=lambda e: [int(x) if x.isdigit() else x for x in re.split(r'(\d+)', e[0])])
    eps = [e for i in sorted(by[r]) for e in by[r][i]]
    q = QUOTA[r] if QUOTA[r] is not None else math.ceil(len(eps) / 2)
    pick = [e[0] for e in eps if e[2].get('free') is True]  # 몫보다 많아도 닫지 않는다
    k = 0
    while len(pick) < min(q, len(eps)):
        for i in sorted(by[r]):
            if k < len(by[r][i]) and by[r][i][k][0] not in pick and len(pick) < q:
                pick.append(by[r][i][k][0])
        k += 1
    for eid, p, d in eps:
        want = eid in pick
        if (d.get('free') is True) != want:
            raw = open(p, encoding='utf-8').read()
            if want:  # 파일 모양을 건드리지 않게 id 줄 바로 뒤에 한 줄만 넣는다
                a = f'"id": "{eid}",'
                assert raw.count(a) == 1, p
                raw = raw.replace(a, a + '\n' + raw[:raw.index(a)].split('\n')[-1] + '"free": true,', 1)
            else:
                raw = re.sub(r'\n[ \t]*"free": true,', '', raw, count=1)
            open(p, 'w', encoding='utf-8').write(raw)
            assert (json.load(open(p, encoding='utf-8')).get('free') is True) == want, p
    out[r] = {'all': len(eps), 'free': sorted(pick)}
    print(r, len(eps), '편 중 무료', len(pick))
json.dump(out, open('data/review/free_episodes_en.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
