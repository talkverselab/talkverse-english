"""새 회화 원문(data/review/newconv/src/*.txt) 읽기 — 짧은 형식.
  === <편id> | 제목 | 이모지 | 장면 | 목표 | 상대 이름[ | 주제]
  화자 | 영어 | 한국어 | 감정 [key] [dict] [heart]
  key: 표현 | 쉬운 영어 풀이 | 한국어 뜻
형식의 뜻은 tools/prompts/dialogue_common.md."""
import glob, os, re
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
D = f'{R}/data/review/newconv'


def episodes():
    out = []
    for p in sorted(glob.glob(f'{D}/src/*.txt')):
        for block in re.split(r'^=== *', open(p, encoding='utf-8').read(), flags=re.M)[1:]:
            L = [l for l in block.splitlines() if l.strip()]
            h = [x.strip() for x in L[0].split('|')]
            ep = {'id': h[0], 'title': h[1], 'emoji': h[2], 'scene': h[3], 'goal': h[4], 'B': h[5], 'domain': h[6] if len(h) > 6 else '',
                  'level': h[0].split('_')[0].upper(), 'turns': [], 'keys': []}
            for l in L[1:]:
                c = [x.strip() for x in l.split('|')]
                if c[0].startswith('key:'):
                    ep['keys'].append({'expr': c[0][4:].strip(), 'def': c[1], 'ko': c[2]})
                    continue
                m = c[3].split()
                ep['turns'].append({'num': len(ep['turns']) + 1, 'speaker': c[0], 'en': c[1], 'ko': c[2], 'emo': m[0],
                                    'key': 'key' in m, 'dict': 'dict' in m, 'heart': 'heart' in m})
            out.append(ep)
    return out


def _n(x):
    return re.sub(r"[^a-z' ]", '', x.lower().replace('’', "'")).strip()


def keep(ep, t):
    """그 줄에 든 핵심 표현(줄 안에 글자 그대로 있는 것만). `…` 가 든 틀은 앞 조각으로 찾는다."""
    if not t['key']:
        return ''
    line = _n(t['en'])
    for k in ep['keys']:
        e = _n(k['expr'].split('…')[0])
        if e and e in line:
            return k['expr'].split('…')[0].strip().rstrip('.?!')
    return ''
