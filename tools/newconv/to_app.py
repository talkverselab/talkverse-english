#!/usr/bin/env python3
"""새 회화 저장본(data/review/newconv/out/l*.json) → 앱 편 파일(assets/data/dialogues/R<n>/<주제>/<편id>.json).
2026-12-03 밤 사용자 지시 「회화만 쓰고 마무리」 — 새 회화 130편을 앱·서버에 반영.
  python3 tools/newconv/to_app.py     # 편 파일을 쓴다(있으면 덮어씀 — 편 id·줄 번호는 그대로). 뒤이어 add_lemmas → free_mark → check → script_publish
단계: l1 → R1 · l2 → R2 · l3 → R3. 주제(섬)는 제목·장면의 낱말로 정한다(ISLAND, 손으로 정한 것은 FIX).
형식: id 의 chat = 채팅(말풍선) · talk = 짧은 대화 · scene = 긴 장면. 핵심 표현(keys)은 expressions 와 그 줄의 note 로.
앱은 편 순서를 옛 편 뒤에 id 순으로 둔다(orderKey)."""
import glob, json, os, re
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
REG = {'l1': 'R1', 'l2': 'R2', 'l3': 'R3'}
ISLAND = [('love', '연애|데이트|고백|호감|사귄|좋아하는 사람|애인|연인|질투|번호를 받|첫 문자|전 애인|바람맞|장거리|일 주년|부모님을 만나|마음을|커피 한잔|처음으로 만나자'),
          ('travel', '여행|공항|택시|숙소|전망대|기차|막차|버스를 놓|길을 잃|캠핑|놀러'),
          ('work', '회사|직장|동료|퇴근|회의|발표|면접|승진|근무|일이 바|일 이야기|일자리|그만둘'),
          ('study', '수업|시험|학교|학생|공부|도서관|말을 배우'),
          ('culture', '영화|음악|뉴스|게임|책|노래|팀|그림 수업|SNS|사진에'),
          ('life', '가게|식당|은행|병원|이웃|집들이|이사|택배|지갑|룸메이트|설거지|요리|운동|헬스|달리기|중고|소음|아이|엘리베이터|옆집|방 |값이|돈|컴퓨터|우산|줄에|교환|엄마|어머니|가족|개 |차를|아파|점심')]
FIX = {'l2_chat_08': 'love', 'l2_chat_12': 'love', 'l2_chat_26': 'love', 'l2_talk_05': 'love', 'l2_talk_13': 'love', 'l2_talk_29': 'love', 'l1_chat_02': 'work', 'l1_chat_35': 'work'}
DEF = {'l1': 'friends', 'l2': 'friends', 'l3': 'friends'}


def island(ep):
    if ep['id'] in FIX:
        return FIX[ep['id']]
    s = ep['title'] + ' ' + ep['scene'] + ' '
    for name, pat in ISLAND:
        if re.search(pat, s):
            return name
    return DEF[ep['id'][:2]]


def main():
    n = {}
    for f in sorted(glob.glob(f'{R}/data/review/newconv/out/l*.json')):
        for ep in json.load(open(f, encoding='utf-8'))['episodes']:
            lv, form = ep['id'].split('_')[0], ep['id'].split('_')[1]
            isl = island(ep); chat = form == 'chat'
            nz = lambda x: re.sub(r'[^a-z0-9]+', ' ', x.lower().replace('’', "'").replace("'", '')).strip()
            keyko = {nz(k['expr']): k for k in ep['keys']}
            turns = []
            for t in ep['turns']:
                note = ''
                if t.get('key'):
                    low = nz(t['en'])
                    hit = [k for e, k in keyko.items() if e in low]
                    if hit:
                        note = f"{hit[0]['expr']} = {hit[0]['ko']}"
                row = {'num': t['n'], 'speaker': t['speaker'], 'en': t['en'], 'ko': t['ko'], 'note': note, 'tags': [], 'new': []}
                if chat:
                    row['ui'] = 'bubble'
                row['emotion'] = t['emo']
                for k in ('key', 'dict', 'heart'):
                    if t.get(k):
                        row[k] = True
                row['lemmas'] = []
                turns.append(row)
            d = {'id': ep['id'], 'written_by': ep.get('written_by', '?'), 'region': REG[lv], 'island': isl, 'kind': 'chat' if chat else 'short' if form == 'talk' else 'long',
                 'draft': True, 'purpose': [isl], 'domain': [isl], 'title': ep['title'], 'emoji': ep['emoji'], 'scene': ep['scene'], 'where': '채팅' if chat else '',
                 'goal': ep['goal'], 'speakers': {'A': '{name}', 'B': ep['B']}, 'register': 'chat' if chat else 'casual', 'twist': 0, 'twist_type': 'none', 'flags': [],
                 'expressions': [k['expr'] for k in ep['keys']], 'keys': ep['keys'], 'turns': turns}
            p = f"{R}/assets/data/dialogues/{REG[lv]}/{isl}/{ep['id']}.json"
            old = glob.glob(f"{R}/assets/data/dialogues/*/*/{ep['id']}.json")
            if old and old[0] != p:
                os.remove(old[0])
            if os.path.exists(p):  # 무료 표시·레마는 남긴다
                o = json.load(open(p, encoding='utf-8'))
                if o.get('free') is True:
                    d = {'id': d['id'], 'written_by': d['written_by'], 'free': True, **{k: v for k, v in d.items() if k not in ('id', 'written_by')}}
                lem = {t['num']: t.get('lemmas', []) for t in o['turns'] if t.get('en') == next((x['en'] for x in turns if x['num'] == t['num']), None)}
                for t in turns:
                    t['lemmas'] = lem.get(t['num'], [])
            json.dump(d, open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
            open(p, 'a').write('\n')
            n[(REG[lv], isl)] = n.get((REG[lv], isl), 0) + 1
    for k in sorted(n):
        print(*k, n[k])
    print('편', sum(n.values()))


if __name__ == '__main__':
    main()
