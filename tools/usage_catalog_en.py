#!/usr/bin/env python3
"""화면 열람 기록의 화면 목록을 tool/usage_catalog.json 으로 내보낸다(USAGE_LOG.md §앱 5, 독일어앱 판을 옮김 2026-12-01).
  python3 tools/usage_catalog_en.py [빌드 번호]
화면 ID 와 tier 는 앱과 같은 기준 — lib/services/usage.dart(ID) · entitlement.dart(잠금).
  회화: 편 id. 무료 = 편 파일에 free 가 붙은 편(L1 절반 · L2~L4 다섯 편씩, tools/free_mark.py). 나머지 pro.
  자주 쓰는 문장: l0/day<일차>(20문장씩). 무료.
  언어감각: sense/<회 id>. 무료 = 앞에서 freeSenseLevels 급(외울 대화가 없는 급 제외).
회화·언어감각이 늘거나 잠금 범위가 바뀌면 다시 내보내고 uk 세션에 알린다(올리기는 uk)."""
import glob, json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
J = lambda p: json.load(open(p, encoding='utf-8'))
free_sense = J(f'{R}/assets/curriculum_en.json')['freeSenseLevels']
pages = []
add = lambda page, tier, title: pages.append({'page': page, 'tier': tier, 'title': title})

for f in sorted(glob.glob(f'{R}/assets/data/dialogues/*/*/*.json')):
    e = J(f)
    add(e['id'], 'free' if e.get('free') is True else 'pro', e.get('title') or e['id'])

has = lambda l: bool(l.get('points') if l.get('kind') == 'ref' else l.get('sentences'))
levels = [l for l in J(f'{R}/assets/data/grammar/sense_course.json')['levels'] if any(has(x) and x.get('kind') != 'ref' for x in l.get('lessons', []))]
for i, lv in enumerate(levels):
    for ls in filter(has, lv['lessons']):
        add(f"sense/{ls['id']}", 'free' if i < free_sense else 'pro', f"S{lv['id'][1:]} {ls.get('title', '')}".strip())

n = sum(len(s['sentences']) for s in J(f'{R}/assets/data/sentences/en_l0_sentences.json')['sets'])
for d in range(1, (n + 19) // 20 + 1):
    add(f'l0/day{d}', 'free', f'자주 쓰는 문장 {d}일차')

bad = [p['page'] for p in pages if not re.match(r'^[\w./:#-]{1,120}$', p['page'], re.A)]
assert not bad, bad
assert len({p['page'] for p in pages}) == len(pages), '겹치는 화면 ID'
out = {'pages': pages}
if len(sys.argv) > 1:
    out = {'build': int(sys.argv[1]), **out}
os.makedirs(f'{R}/tool', exist_ok=True)
json.dump(out, open(f'{R}/tool/usage_catalog.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('화면', len(pages), {t: sum(p['tier'] == t for p in pages) for t in ('free', 'pro')})
