#!/usr/bin/env python3
"""「영어 절벽구간과 진행률」 페이지를 만든다(vi tools/review/progress_vi.py 와 같은 구획·표·그래프, 2026-12-02).
  ~/.venvs/en/bin/python tools/review/progress_en.py   → data/review/cliff/cliff_progress_en.html · cliff_words_en.csv
빈도표 = data/freq_src/ngsl/NGSL_12_stats.csv(공개 목록, CC BY-SA 4.0 — 사용자 12-02 출처 표기 허용). 모집단 = 상위 2,500 원형.
끊는 법(it·es·pt·ru 와 같음): 전체의 55·60% = L0A·L0B / L0 를 뺀 나머지의 55% = L1 / L0·L1 을 뺀 나머지의 60·70·80% = L2·L3·L4. 끝 = 문턱 직전 순위.
앱 단어장은 tools/cliff_words_en.py 가 이 스크립트가 낸 cliff_words_en.csv 로 만든다."""
import csv, glob, json, os, re, sys, html, datetime
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
os.chdir(R); sys.argv = sys.argv[:1]; sys.path.insert(0, 'tools'); sys.dont_write_bytecode = True
import add_lemmas as A
POP, XM = 2500, 2500
rows = []
for x in csv.DictReader(open('data/freq_src/ngsl/NGSL_12_stats.csv', encoding='utf-8-sig')):
    try: rows.append((x['Lemma'].strip().lower(), float(x['Adjusted Frequency per Million (U)'])))
    except ValueError: pass
rows = sorted(rows, key=lambda r: -r[1])[:POP]
W = [w for w, _ in rows]; F = [f for _, f in rows]; TOT = sum(F); RK = {w: i + 1 for i, w in enumerate(W)}


def ends(start, targets):
    base, s, out, ti = sum(F[start:]), 0, [], 0
    for i in range(start, len(F)):
        s += F[i]
        while ti < len(targets) and s / base * 100 >= targets[ti]: out.append(i); ti += 1
    return out


a, b = ends(0, [55, 60]); (l1,) = ends(b, [55]); l2, l3, l4 = ends(l1, [60, 70, 80])
CUT = [('L0A', 'c0', a), ('L0B', 'c1', b), ('L1', 'c2', l1), ('L2', 'c3', l2), ('L3', 'c5', l3), ('L4', 'c6', l4)]
LV5 = [('L0', 'c0', 0, b), ('L1', 'c2', b, l1), ('L2', 'c3', l1, l2), ('L3', 'c5', l2, l3), ('L4', 'c6', l3, l4)]
KO = {r['word'].lower(): r['ko'] for r in csv.DictReader(open('assets/data/words/en_words.csv', encoding='utf-8'))}
IRR = {'is': 'be', 'are': 'be', 'am': 'be', 'was': 'be', 'were': 'be', 'been': 'be', 'being': 'be', 'an': 'a', 'has': 'have', 'had': 'have', 'did': 'do', 'does': 'do', 'done': 'do',
       'me': 'i', 'my': 'i', 'him': 'he', 'his': 'he', 'her': 'she', 'us': 'we', 'our': 'we', 'them': 'they', 'their': 'they', 'your': 'you', 'its': 'it', 'these': 'this', 'those': 'that'}


def toks(s):
    s = s.replace('’', "'").replace('{name}', ' ').lower()
    s = re.sub(r"can't", 'can not', s); s = re.sub(r"won't", 'will not', s); s = re.sub(r"n't", ' not', s)
    s = re.sub(r"'(m|re)\b", ' be', s); s = re.sub(r"'ll\b", ' will', s); s = re.sub(r"'ve\b", ' have', s); s = re.sub(r"'d\b", ' would', s)
    s = re.sub(r"\b(it|he|she|that|what|where|who|there|here|how|when)'s\b", r'\1 be', s); s = re.sub(r"\blet's\b", 'let we', s); s = re.sub(r"'s\b", '', s)
    return re.findall(r'[a-z]+', s)


def rank(w):
    best = RK.get(w, 10 ** 9)
    for x in (IRR.get(w), A.lemma_of(w) if len(w) > 1 else None):
        if isinstance(x, str): best = min(best, RK.get(x.lower(), 10 ** 9))
    return best


L0S = [x['en'] for s in json.load(open('assets/data/sentences/en_l0_sentences.json'))['sets'] for x in s['sentences']]
DLG = {}
for f in glob.glob('assets/data/dialogues/*/*/*.json'):
    d = json.load(open(f)); DLG.setdefault(d['region'], []).append([t.get('tl') or t.get('en') or '' for t in d['turns']])
allrk = [rank(w) for ep in sum(DLG.values(), []) for line in ep for w in toks(line)]
NEP = sum(len(v) for v in DLG.values())
seen_l0 = {rank(w) for s in L0S for w in toks(s)}
seen_by = {r: {rank(w) for ep in v for line in ep for w in toks(line)} for r, v in DLG.items()}
seen_all = set().union(*seen_by.values())
# 지금 앱 단계 그대로: L1 = 왕초보(R0)+R1, L2 = R2, L3 = R3, L4 = R4
APP = {'L1': ['R0', 'R1'], 'L2': ['R2'], 'L3': ['R3'], 'L4': ['R4']}
dot = lambda c, n: f'<th><span class="dot {c}"></span>{n}</th>'
meter = lambda c, x, y: f'<td class="m"><div class="mt"><span class="{c}" style="width:{min(100, round(x * 100 / y))}%"></span></div><span class="mv">{x}/{y} · {round(x * 100 / y)}%</span></td>'
nep = lambda l: sum(len(DLG.get(r, [])) for r in APP.get(l, []))

# ① 레벨의 뜻과 회화 목표
MEAN = {'L0': ('화자들이 가장 많이 쓰는 문장', '자주 쓰는 문장'), 'L1': ('챗으로 갈 수 있는 교두보', '짧은 채팅(8줄)'), 'L2': ('친구를 만들 수 있는 교두보', '연애 위주의 긴 채팅·대화(8~12줄)'),
        'L3': ('일상 회화 가능', '장면 회화(12~16줄)'), 'L4': ('원하는 분야의 이야기 가능', '다섯 주제로 나눔')}
GOAL = {'L1': 40, 'L2': 30, 'L3': 40}
dr = ''
for l, c, _, _ in LV5:
    have = f'문장 {len(L0S)}개' if l == 'L0' else f'{nep(l)}편<span class="sub">옛 {nep(l)} · 새 0</span>'
    new = meter(c, 0, GOAL[l]) if l in GOAL else '<td class="m">—</td>'
    aud = '녹음 만드는 중(그때까지 기기 음성)' if l == 'L0' else f'{nep(l)}편 녹음 있음'
    dr += f'<tr>{dot(c, l)}<td class="tx">{MEAN[l][0]}</td><td class="tx">{MEAN[l][1]}</td><td>{have}</td>{new}<td class="tx">{aud}</td></tr>'
# 새 회화 리뷰 진행
rv = f'<tr>{dot("c0", "L0")}<td>문장 {len(L0S)}/{len(L0S)}</td><td>검수 없이 게시(사용자 12-02)</td><td>문장 {len(L0S)}</td></tr>' + ''.join(f'<tr>{dot(c, l)}<td>0/{GOAL[l]}</td><td>0</td><td>0</td></tr>' for l, c, _, _ in LV5 if l in GOAL)
# ② 레벨별 낱말 목표
wr = ''; cum_seen = set(seen_l0)
for l, c, s, e in LV5:
    for r in APP.get(l, []): cum_seen |= seen_by.get(r, set())
    n = e - s; goal = round(n * .95); met = sum(1 for k in cum_seen if s < k <= e); anyw = sum(1 for k in (seen_all | seen_l0) if s < k <= e)
    now = f'문장 {len(L0S)}개' if l == 'L0' else f'{nep(l)}편'
    plan = now if l in ('L0', 'L4') else f'{nep(l) + GOAL[l]}편<span class="sub">옛 {nep(l)} + 새 {GOAL[l]}</span>'
    if l == 'L4': wr += f'<tr>{dot(c, l)}<td>{now}</td><td>{plan}<span class="sub">그대로</span></td><td>{n:,}</td><td>0</td><td>—</td><td class="m"><span class="mv">{met}개 · 목표 없음</span></td><td>—</td>{meter(c, anyw, n)}</tr>'
    else: wr += f'<tr>{dot(c, l)}<td>{now}</td><td>{plan}</td><td>{n:,}</td><td>0</td><td>{goal:,}</td>{meter(c, met, goal)}<td>{max(0, goal - met):,}</td>{meter(c, anyw, n)}</tr>'
# ③ 구간 표
tr = ''; prev = 0
for n, c, e in CUT:
    sh = sum(F[prev:e]) / TOT * 100
    tr += f'<tr>{dot(c, n)}<td>{prev + 1:,}~{e:,}위</td><td>{e - prev:,}</td><td>{sh:.1f}%p</td><td>{sum(F[:e]) / TOT * 100:.1f}%</td><td>{sh / (e - prev) * 100:.1f}</td><td class="grp">{sum(k <= e for k in allrk) / len(allrk) * 100:.1f}%</td></tr>'
    prev = e
bars = '<div class="bars" style="margin-top:6px"><span class="lab">낱말 수</span><div class="bar">'
prev = 0
for n, c, e in CUT: bars += f'<span class="{c}" style="flex:{e - prev}" title="{n}"></span>'; prev = e
bars += f'<span class="rest" style="flex:{POP - prev}"></span></div><span class="lab">덮는 몫</span><div class="bar">'; prev = 0
for n, c, e in CUT: bars += f'<span class="{c}" style="flex:{sum(F[prev:e]) / TOT * 100:.1f}" title="{n}"><b>{n}</b></span>'; prev = e
bars += f'<span class="rest" style="flex:{sum(F[prev:]) / TOT * 100:.1f}"></span></div></div>'
ex = lambda s, e, k=8: ' · '.join(W[s:e][:: max(1, (e - s) // k)][:k])
FEAT = [('L0A', 'c0', '말의 뼈대', f'be·have·do 와 대명사, 관사·전치사·접속사처럼 문장을 세우는 말입니다. 낱말 하나가 백만 낱말에 {F[0]:,.0f}~{F[a - 1]:,.0f}번 나옵니다.', ex(0, a)),
        ('L0B', 'c1', '뼈대 마무리', '묻는 말과 때·정도를 말하는 틀. 여기까지가 「자주 쓰는 문장」으로 배우는 범위입니다.', ex(a, b)),
        ('L1', 'c2', '기본 동사·형용사', f'날마다 쓰는 동작, 사람·시간·수, 기분과 생각을 말하는 낱말입니다. {F[b]:,.0f}~{F[l1 - 1]:,.0f}번.', ex(b, l1)),
        ('L2', 'c3', '생활 낱말', f'집·일·돈·사람 사이처럼 생활 이야기에 쓰는 낱말입니다. {F[l1]:,.0f}~{F[l2 - 1]:,.0f}번.', ex(l1, l2)),
        ('L3', 'c5', '장면 낱말', f'장면이 정해져야 나오는 낱말입니다. {F[l2]:,.0f}~{F[l3 - 1]:,.0f}번이라 한 편에 한두 번만 나옵니다.', ex(l2, l3)),
        ('L4', 'c6', '분야 낱말', f'분야에 들어가야 쓰는 낱말입니다. {F[l3]:,.0f}~{F[l4 - 1]:,.0f}번.', ex(l3, l4))]
frow = ''.join(f'<tr>{dot(c, n)}<td class="tx"><b>{t}</b></td><td class="tx">{d}</td><td class="tx" lang="en">{x}</td></tr>' for n, c, t, d, x in FEAT)


def chart(x0, cuts, cols, lab):
    base = sum(F[x0:]); cum = []; t_ = 0
    for x in F[x0:XM]: t_ += x; cum.append(t_ / base * 100)
    Wd, H, l, r, t, bt = 720, 300, 44, 14, 16, 34; pw = Wd - l - r; ph = H - t - bt
    X = lambda rk: l + (rk - x0) / (XM - x0) * pw; Y = lambda p: t + ph - p / 100 * ph
    o = f'<svg viewBox="0 0 {Wd} {H}" role="img" aria-label="{lab}">'
    for p in (0, 20, 40, 60, 80, 100): o += f'<line x1="{l}" x2="{Wd - r}" y1="{Y(p):.1f}" y2="{Y(p):.1f}" class="g"/><text x="{l - 6}" y="{Y(p) + 4:.1f}" class="ax" text-anchor="end">{p}%</text>'
    prev = x0
    for i, c in enumerate(cuts + [XM]):
        pts = [(X(prev), Y(0))] + [(X(k), Y(cum[k - x0 - 1] if k > x0 else 0)) for k in range(prev, c + 1, 2)] + [(X(c), Y(cum[c - x0 - 1])), (X(c), Y(0))]
        o += f'<polygon points="{" ".join(f"{p:.1f},{q:.1f}" for p, q in pts)}" fill="var(--{cols[i]})" opacity=".8"/>'
        if i < len(cuts):
            ty = max(12, Y(cum[c - x0 - 1]) - 26 - (14 if i % 2 else 0))
            o += f'<line x1="{X(c):.1f}" x2="{X(c):.1f}" y1="{ty + 4:.1f}" y2="{Y(0):.1f}" class="cut"/><text x="{min(X(c), Wd - 60):.1f}" y="{ty:.1f}" class="ax" text-anchor="middle">{c:,}위 · {cum[c - x0 - 1]:.0f}%</text>'
        prev = c
    o += f'<polyline points="{" ".join(f"{X(k):.1f},{Y(cum[k - x0 - 1]):.1f}" for k in range(x0 + 1, XM + 1, 3))}" fill="none" stroke="var(--fg)" stroke-width="1.6"/>'
    for xt in (x0 + 1, 1000, 2000, XM):
        if xt > x0: o += f'<text x="{X(xt):.1f}" y="{H - 12}" class="ax" text-anchor="middle">{xt:,}위</text>'
    return o + '</svg>'


g1, g2, g3 = chart(0, [a, b], ['c0', 'c1', 'c4'], 'L0 포함'), chart(b, [l1], ['c2', 'c4'], 'L0 제외'), chart(l1, [l2, l3, l4], ['c3', 'c5', 'c6', 'c4'], 'L0·L1 제외')
# ⑤ 낱말 목록 + CSV
lists = ''; prev = 0; out = []
for n, c, e in CUT + [('학습범위 밖', 'c4', POP)]:
    tiles = ''.join(f'<li><span class="rk">{i + 1:,}</span><span class="vi" lang="en">{html.escape(W[i])}</span><span class="ko">{html.escape(KO.get(W[i], ""))}</span></li>' for i in range(prev, e))
    lists += f'<details class="lv"><summary><span class="dot {c}"></span><b>{n}</b><span class="sm">{prev + 1:,}~{e:,}위 · {e - prev:,}개</span></summary><ul class="tiles">{tiles}</ul></details>'
    out += [(i + 1, W[i], round(F[i]), n, KO.get(W[i], '')) for i in range(prev, e)]; prev = e
with open('data/review/cliff/cliff_words_en.csv', 'w', newline='', encoding='utf-8') as f:
    w = csv.writer(f); w.writerow(['rank', 'word', 'freq', 'level', 'ko']); w.writerows(out)
noko = sum(1 for i in range(l4) if W[i] not in KO)
src = open('/Users/talkverse/talkverse/_shared/cliff_progress_sample_vi.html').read()
css = src[src.index('<style>'):src.index('<main>')].replace(';--vi:"Be Vietnam Pro","Noto Sans KR",system-ui,sans-serif', ';--vi:"Noto Sans KR",system-ui,sans-serif')
E_ = [e for _, _, e in CUT]
page = f'''<!DOCTYPE html>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<title>영어 절벽구간과 진행률</title>
<meta name="claude:viewport-fit-sides" content="cover">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Noto+Sans+KR:wght@400;500;700;900&display=swap">
{css}<main>
<header><h1>영어 절벽구간과 진행률</h1>
<p class="mut">{datetime.datetime.now().strftime('%Y년 %-m월 %-d일 %H:%M')} 기준입니다. 확정한 절벽구간 다섯 단계(L0 1~{b}위 · L1 ~{l1} · L2 ~{l2:,} · L3 ~{l3:,} · L4 ~{l4:,}위, 원형 단위)로 회화와 낱말이 어디까지 됐는지 정리했고, 아래쪽에 구간을 끊은 방법과 그래프, 낱말 목록을 붙였습니다. 회화는 {NEP}편입니다. 앱의 절벽 단어 화면과 단어장도 12월 2일에 이 구간으로 바꿨습니다.</p></header>
<section><h2>레벨의 뜻과 회화 목표</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th style="text-align:left">뜻</th><th style="text-align:left">형식</th><th>지금 있는 것</th><th style="text-align:left">새로 쓰는 회화 / 목표</th><th style="text-align:left">음성</th></tr></thead><tbody>{dr}</tbody></table></div>
<p class="mut" style="margin-top:10px">회화 {NEP}편은 모두 옛 방식(장면을 먼저 정하고 쓴 것)이고, 위 표에는 지금 앱에 보이는 단계 그대로 적었습니다. L1 줄에는 「왕초보」 {len(DLG.get('R0', []))}편이 들어 있습니다. 어느 편을 L1~L3에 남기고 어느 편을 L4로 넘길지는 아직 나누지 않았습니다. 절벽구간 낱말에 맞춰 새로 쓴 회화는 아직 없습니다. 목표 편 수(L1 40 · L2 30 · L3 40)는 기준일 뿐이라 조금 적거나 많아도 됩니다.</p>
<p class="mut" style="margin-top:6px">음성 칸의 녹음은 서버에 올라가 있다는 뜻입니다. 영어앱의 회화 화면은 아직 이 녹음을 틀지 않고 기기 음성으로 읽습니다.</p></section>
<section><h2>새 회화 리뷰 진행</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th>쓴 편 수 / 목표</th><th>사용자 리뷰를 마친 편</th><th>앱에 넣은 편</th></tr></thead><tbody>{rv}</tbody></table></div>
<p style="margin-top:10px"><b>리뷰 페이지 없음 — 초안 0편</b></p>
<p class="mut" style="margin-top:6px">새 회화를 쓰기 시작하면 10편마다 리뷰 페이지(편마다 판정·메모 칸)를 만들어 여기에 링크로 답니다. L0 「자주 쓰는 문장」은 사용자 지시로 검수 없이 12월 2일에 앱에 넣었습니다.</p></section>
<section><h2>레벨별 낱말 목표</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th>회화 편 수(지금)</th><th>회화 편 수(예정)</th><th>학습 낱말</th><th>제외</th><th>목표(95%)</th><th style="text-align:left">그 레벨까지 배우면서 만나는 낱말 / 목표</th><th>더 넣을 낱말</th><th style="text-align:left">전체 회화 어디에든 나오는 낱말</th></tr></thead><tbody>{wr}</tbody></table></div>
<p class="mut" style="margin-top:10px">「그 레벨까지 배우면서 만나는 낱말」은 이런 뜻입니다. 예를 들어 L1 줄은, L0 문장과 L1 회화를 모두 공부한 사람이 L1 낱말 {l1 - b}개 가운데 실제로 한 번이라도 본 낱말 수입니다. 목표는 학습 낱말의 95%입니다. 「더 넣을 낱말」이 목표까지 남은 수이고, 새 회화와 「자주 쓰는 문장」으로 채웁니다. L4는 주제별로 골라 배우는 단계라 낱말 목표를 두지 않습니다. 오른쪽 칸은 레벨과 상관없이 L0 문장이나 앱의 어느 회화에든 나오는 낱말 수입니다. 회화의 낱말은 규칙으로 원형을 찾아 맞춘 것이라 몇 개는 어긋날 수 있습니다. 가르치지 않을 낱말(제외)은 아직 고르지 않았습니다. 뜻풀이는 L4까지 {l4:,}개 모두에 붙어 있고, 그중 304개는 새로 쓴 것이라 검수 전입니다.</p></section>
<h1 style="margin-top:14px">절벽구간</h1>
<section><h2>구간 — L0 · L1 · L2 · L3 · L4</h2>
{bars}
<div class="tw" style="margin-top:14px"><table><thead><tr><th>구간</th><th>빈도 순위</th><th>낱말 수</th><th>덮는 몫</th><th>전체 누적</th><th>낱말 100개당 %p</th><th class="grp">지금 회화 {NEP}편에서 아는 낱말(누적)</th></tr></thead><tbody>{tr}</tbody></table></div>
<h2 style="margin-top:22px">구간별 특징</h2><div class="tw"><table><thead><tr><th>구간</th><th style="text-align:left">성격</th><th style="text-align:left">어떤 낱말인가</th><th style="text-align:left">보기</th></tr></thead><tbody>{frow}</tbody></table></div>
<p class="mut" style="margin-top:10px">L0는 L0A와 L0B 둘로 나뉩니다. 학습 범위는 1~{l4:,}위이고, 그 뒤는 학습범위 밖입니다.</p>
<p class="mut" style="margin-top:6px">끊는 법: 빈도 높은 원형 {POP:,}개를 전체로 놓습니다. L0A · L0B는 전체의 55 · 60%. L1은 L0를 뺀 나머지의 55%. L2 · L3 · L4는 L0 · L1을 뺀 나머지의 60 · 70 · 80%. 끝 순위는 문턱을 넘기 직전 순위입니다.</p>
<p class="mut" style="margin-top:6px">수를 세는 낱말(two · ten · hundred 등)은 이 빈도표에 없어서 구간 밖에 따로 둡니다. 앱에서는 「수」 묶음 24개로 보입니다.</p></section>
<section><h2>그래프 1 — L0 포함, 전체 낱말로</h2><div class="fig">{g1}</div>
<p class="mut" style="margin-top:8px">세로는 낱말 {POP:,}개가 덮는 말 가운데 차지하는 누적 몫입니다. 낱말 {b}개가 60%를 덮습니다.</p></section>
<section><h2>그래프 2 — L0 제외, {b + 1}위부터 남은 낱말로</h2><div class="fig">{g2}</div>
<p class="mut" style="margin-top:8px">L0가 덮는 60%를 빼고 남은 40%를 100%로 놓았습니다. 그 55%에 닿는 {l1}위가 L1의 끝입니다.</p></section>
<section><h2>그래프 3 — L0 · L1 제외, {l1 + 1}위부터 남은 낱말로</h2><div class="fig">{g3}</div>
<p class="mut" style="margin-top:8px">L0 · L1을 빼고 남은 몫을 100%로 놓았습니다. 그 60 · 70 · 80%에 닿는 {l2:,} · {l3:,} · {l4:,}위가 L2 · L3 · L4의 끝입니다.</p></section>
<section><h2>낱말 목록 — {l4:,}위가 기준</h2>{lists}</section>
<section><h2>빈도표 출처</h2>
<p class="mut">순위와 빈도는 공개 낱말 목록 <a href="http://www.newgeneralservicelist.com">New General Service List 1.2</a>(Browne, C., Culligan, B., Phillips, J., 2013)에서 가져왔고, 수를 세는 낱말은 같은 곳의 New General Service List - Spoken 1.2(Browne, C., Culligan, B., 2013)를 봤습니다. 두 목록은 <a href="https://creativecommons.org/licenses/by-sa/4.0/">Creative Commons Attribution-ShareAlike 4.0 International License</a>로 공개돼 있습니다.</p>
<p class="mut" style="margin-top:6px">고친 곳: 빈도 높은 2,500개만 골라 빈도순으로 다시 세우고, 구간(L0A~L4)을 나누고, 한국어 뜻을 붙였습니다. 이렇게 고친 이 페이지의 구간 표와 낱말 목록도 같은 조건(CC BY-SA 4.0)으로 공개합니다. 목록은 보증 없이 제공된 것입니다.</p></section>
</main>
'''
open('data/review/cliff/cliff_progress_en.html', 'w', encoding='utf-8').write(page)
print('끝 순위', E_, '페이지', len(page) // 1024, 'KB', '뜻 없는 낱말', noko)
print(re.sub(r'<[^>]+>', ' ', wr)[:900])
print(re.sub(r'<[^>]+>', ' ', tr))
