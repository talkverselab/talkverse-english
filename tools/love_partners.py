#!/usr/bin/env python3
"""연애 회화의 상대를 학습자 성별에 맞춘다(사용자 12-25): 기본(남자 학습자) speakers = 여자, 여자 학습자 `speakers_f` = 원래 남자.
  python3 tools/love_partners.py <편id>...      적은 편만 바꾼다. 이어서 make_plan.py 와 redo_lines.py upload <작업폴더> <편>:B:m
장면 그림이 있는 5편(l2_talk_05·17·27, r1_love_a3, r3_love_c2)은 새 그림이 온 뒤에 돌린다."""
import glob, json, sys
from pathlib import Path
R = Path(__file__).resolve().parents[1]
N = {'l2_chat_02': 'Madison', 'l2_chat_08': 'Lauren', 'l2_chat_10': 'Claire', 'l2_chat_12': 'Natalie', 'l2_chat_20': 'Audrey', 'l2_chat_24': 'Bella', 'l2_chat_30': 'Jasmine',
     'l2_talk_05': 'Erin', 'l2_talk_17': 'Vanessa', 'l2_talk_27': 'Molly', 'r1_love_a3': 'Emma', 'r3_love_c2': 'Emma'}
SCENE = {'r1_love_a3': '같은 건물에 사는 친구와 엘리베이터에서 매일 마주치는데, 오늘은 그 친구가 내릴 층을 일부러 지나친다',
         'r3_love_c2': '아침 베이글 가게 줄. 매일 내 뒤에 서는 친구가 일부러 시간을 맞춰 왔다고 털어놓는다'}
cp = R / 'data/tts/cast.json'; cast = json.loads(cp.read_text())
for e in sys.argv[1:]:
    p = Path(glob.glob(str(R / f'assets/data/dialogues/R*/*/{e}.json'))[0]); raw = p.read_text(encoding='utf-8'); d = json.loads(raw)
    if 'speakers_f' in d: print(e, '이미 바뀜'); continue
    out = {}
    for k, v in d.items():
        if k == 'scene' and e in SCENE: v = SCENE[e]
        out[k] = {**v, 'B': N[e]} if k == 'speakers' else v
        if k == 'speakers': out['speakers_f'] = {'B': v['B']}
    nl = '\n' if raw.endswith('\n') else ''; assert json.dumps(d, ensure_ascii=False, indent=1) + nl == raw, e
    p.write_text(json.dumps(out, ensure_ascii=False, indent=1) + nl, encoding='utf-8'); cast.setdefault(N[e], 'woman_y'); print(e, d['speakers']['B'], '→', N[e])
cp.write_text(json.dumps(cast, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
