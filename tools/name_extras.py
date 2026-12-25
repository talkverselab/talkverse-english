#!/usr/bin/env python3
"""역할로만 적힌 회화 조연에게 미국의 흔한 이름을 붙인다(사용자 12-25). 다시 돌려도 바뀌는 것이 없다.
같은 가게의 같은 사람은 같은 이름. 그림과 목소리의 성별이 다른 편(*)은 남녀 공용 이름."""
import glob, json, re
from pathlib import Path
R = Path(__file__).resolve().parents[1]
N = {
 'tv_01': {'C': 'Vince'}, 'tv_04': {'B': 'Eddie'}, 'tv_08': {'B': 'Brenda'}, 'tv_09': {'B': 'Ashley'},
 'r0_culture_a1': {'B': 'Pat'},  # *
 'r0_culture_a2': {'B': 'Frank'}, 'r1_survival_s1': {'B': 'Frank'}, 'r3_love_b1': {'C': 'Frank'},  # 핫도그 가게
 'r0_survival_a1': {'B': 'Rosa'}, 'l3_scene_16': {'B': 'Rosa'},
 'r0_travel_a2': {'B': 'Megan'}, 'r2_travel_b2': {'B': 'Megan'}, 'l3_scene_22': {'B': 'Megan'},  # 호텔
 'r0_survival_a2': {'B': 'Hank'}, 'l3_scene_21': {'B': 'Joe'}, 'r3_life_c2': {'B': 'Carlos'},
 'r0_travel_a1': {'B': 'Kyle'}, 'r0_work_a1': {'B': 'George'}, 'r1_culture_a1': {'B': 'Toby'}, 'r1_life_a2': {'B': 'Austin'},
 'r1_study_a1': {'B': 'Susan'}, 'r1_survival_s3': {'B': 'Abby'}, 'r1_travel_a1': {'B': 'Heather'}, 'r1_travel_a2': {'B': 'Walter'},
 'r1_work_a1': {'B': 'Linda'}, 'r1_work_a2': {'B': 'Harold'}, 'r2_survival_b2': {'B': 'Hailey'}, 'r2_work_b1': {'B': 'Patricia'},
 'r3_friends_c1': {'C': 'Denise'}, 'r3_survival_c2': {'B': 'Monica'}, 'r3_travel_c1': {'B': 'Gary', 'C': 'Stephanie'},
 'l3_scene_28': {'B': 'Nicole'}, 'l3_scene_29': {'B': 'Barbara'},
 'r1_survival_s4': {'B': 'Alex'}, 'r1_survival_s5': {'B': 'Jamie'}, 'r2_life_b2': {'B': 'Robin'}, 'r2_survival_b1': {'B': 'Terry'},  # *
 'r2_travel_b1': {'B': 'Morgan'}, 'r3_survival_c1': {'B': 'Quinn'}, 'l3_scene_03': {'B': 'Taylor'}, 'l3_scene_15': {'B': 'Jordan'},  # *
 'l3_scene_17': {'B': 'Riley'}, 'l3_scene_36': {'B': 'Casey'},  # *
}


def main():
    cp = R / 'data/tts/cast.json'; cast = json.loads(cp.read_text()); n = 0; seen = set()
    for f in glob.glob(str(R / 'assets/data/dialogues/R*/**/*.json'), recursive=True) + glob.glob(str(R / 'data/newdlg/TV/tv_*.json')):
        raw = Path(f).read_text(encoding='utf-8'); d = json.loads(raw)
        if d.get('id') not in N: continue
        seen.add(d['id']); m = re.search(r'"speakers"\s*:\s*\{(?:[^{}]|\{name\})*\}', raw); blk = m.group(0)
        plan = R / f'data/tts/plan/{d["id"]}.json'; pc = json.loads(plan.read_text())['cast'] if plan.exists() else {}
        for k, new in N[d['id']].items():
            old = d['speakers'][k]
            voice = pc.get(k) or cast.get(old)
            if new == 'Ashley': voice = 'woman_y'  # 음성 만들기 전 — 여자 목소리로 정함
            assert cast.setdefault(new, voice) == voice, (d['id'], new, cast[new], voice)
            blk = re.sub(rf'("{k}"\s*:\s*)"[^"]*"', rf'\1"{new}"', blk)
        out = raw[:m.start()] + blk + raw[m.end():]
        if out != raw: Path(f).write_text(out, encoding='utf-8'); n += 1; json.loads(out)
    assert seen == set(N), set(N) - seen
    cp.write_text(json.dumps(cast, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print('고친 파일', n, '· 편', len(N))


main()
