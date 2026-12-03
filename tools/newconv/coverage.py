#!/usr/bin/env python3
"""새 회화의 구간별 절벽 낱말 커버률(uk 12-03) — 구간 낱말 중 회화에 나온 수 ÷ 구간 낱말 수(기본형).
  ~/.venvs/en/bin/python tools/newconv/coverage.py [--out] [--miss L1]
기본은 밑글(src), --out 이면 저장본(out/*.json 의 en). 그 레벨까지 배우면서 만나는 낱말 = L0 문장 + 그 레벨까지의 새 회화."""
import csv, json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import add_lemmas as A
import nclib as L
os.chdir(L.R)
W = [r['word'].lower() for r in csv.DictReader(open('assets/data/words/en_words.csv', encoding='utf-8')) if r['level'] in ('R1', 'R2', 'R3', 'R4', 'R5', 'R6')]
LVW = {}
for r in csv.DictReader(open('assets/data/words/en_words.csv', encoding='utf-8')):
    k = {'R1': 'L0', 'R2': 'L0', 'R3': 'L1', 'R4': 'L2', 'R5': 'L3', 'R6': 'L4'}.get(r['level'])
    if k: LVW.setdefault(k, set()).add(r['word'].lower())
IRR = {'is': 'be', 'are': 'be', 'am': 'be', 'was': 'be', 'were': 'be', 'been': 'be', 'being': 'be', 'an': 'a', 'has': 'have', 'had': 'have', 'did': 'do', 'does': 'do', 'done': 'do',
       'me': 'i', 'my': 'i', 'him': 'he', 'his': 'he', 'her': 'she', 'us': 'we', 'our': 'we', 'them': 'they', 'their': 'they', 'your': 'you', 'its': 'it', 'these': 'this', 'those': 'that'}
ALL = set().union(*LVW.values())


def toks(s):
    s = s.replace('’', "'").replace('{name}', ' ').lower()
    s = re.sub(r"can't", 'can not', s); s = re.sub(r"won't", 'will not', s); s = re.sub(r"n't", ' not', s)
    s = re.sub(r"'(m|re)\b", ' be', s); s = re.sub(r"'ll\b", ' will', s); s = re.sub(r"'ve\b", ' have', s); s = re.sub(r"'d\b", ' would', s)
    s = re.sub(r"\b(it|he|she|that|what|where|who|there|here|how|when)'s\b", r'\1 be', s); s = re.sub(r"\blet's\b", 'let we', s); s = re.sub(r"'s\b", '', s)
    return re.findall(r'[a-z]+', s)


def lemmas(s):
    out = set()
    for w in toks(s):
        for x in (w, IRR.get(w), A.lemma_of(w) if len(w) > 1 else None):
            if isinstance(x, str) and x.lower() in ALL: out.add(x.lower())
    return out


def texts(use_out):
    """{레벨: [줄…]}"""
    t = {'L0': [x['en'] for s in json.load(open('assets/data/sentences/en_l0_sentences.json'))['sets'] for x in s['sentences']]}
    if use_out:
        for lv in ('l1', 'l2', 'l3'):
            f = f'{L.D}/out/{lv}.json'
            if os.path.exists(f):
                t[lv.upper()] = [x['en'] for e in json.load(open(f))['episodes'] for x in e['turns']]
    else:
        for e in L.episodes():
            t.setdefault(e['level'], []).extend(x['en'] for x in e['turns'])
    return t


def table(use_out=False):
    t = texts(use_out); seen = set(); rows = []
    for lv in ('L0', 'L1', 'L2', 'L3', 'L4'):
        for line in t.get(lv, []): seen |= lemmas(line)
        n = len(LVW[lv]); met = len(LVW[lv] & seen)
        rows.append((lv, n, met, round(met * 100 / n), sorted(LVW[lv] - seen)))
    allseen = set()
    for v in t.values():
        for line in v: allseen |= lemmas(line)
    return rows, {lv: len(LVW[lv] & allseen) for lv in LVW}


if __name__ == '__main__':
    rows, anyw = table('--out' in sys.argv)
    for lv, n, met, pc, miss in rows:
        print(f'{lv} 낱말 {n} · 그 레벨까지 만나는 낱말 {met} ({pc}%) · 어디에든 나오는 낱말 {anyw[lv]}')
        if '--miss' in sys.argv and lv in sys.argv: print('  안 나온 낱말:', ' '.join(miss))
