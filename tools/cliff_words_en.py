#!/usr/bin/env python3
"""앱 단어장 assets/data/words/en_words.csv 를 확정한 절벽구간으로 만든다(사용자 확정 2026-12-02).
  python3 tools/cliff_words_en.py   (주의: 단어장에 직접 고친 뜻이 있어 다시 돌리면 덮어쓴다 — 돌린 뒤 git diff 로 확인, 12-25)
1~1,626위 = data/review/cliff/cliff_words_en.csv(공개 낱말 목록에서 만든 순위 — data/freq_src/README.md, CC BY-SA 4.0)의 학습 범위.
  구간(내부 키) R1 L0 ≤64(2026-12-03 L0A·L0B 를 L0 하나로 — 키 R2 는 쓰지 않음) · R3 L1 ≤435 · R4 L2 ≤1,136 · R5 L3 ≤1,353 · R6 L4 ≤1,626.
그 뒤 = 수 낱말 24개(N, 그 목록에 없어 따로 붙임) · 옛 단어장에만 있던 낱말(X — 화면 목록에는 안 보이고 회화 낱말 칩·그림·뿌리 가족이 쓴다).
뜻·품사·그림 가능 여부 = 옛 단어장(data/words_src/en_words_old.csv) → 없으면 data/review/cliff/gloss_add_en.txt."""
import csv, os
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); os.chdir(R)
ENDS = [('R1', 64), ('R3', 435), ('R4', 1136), ('R5', 1353), ('R6', 1626)]
NUMS = [('two', '둘, 2'), ('three', '셋, 3'), ('four', '넷, 4'), ('five', '다섯, 5'), ('six', '여섯, 6'), ('seven', '일곱, 7'), ('eight', '여덟, 8'), ('nine', '아홉, 9'), ('ten', '열, 10'),
        ('eleven', '열하나, 11'), ('twelve', '열둘, 12'), ('fifteen', '열다섯, 15'), ('nineteen', '열아홉, 19'), ('twenty', '스물, 20'), ('thirty', '서른, 30'), ('forty', '마흔, 40'),
        ('fifty', '쉰, 50'), ('sixty', '예순, 60'), ('seventy', '일흔, 70'), ('eighty', '여든, 80'), ('ninety', '아흔, 90'), ('hundred', '백, 100'), ('thousand', '천, 1,000'), ('million', '백만')]
old = {}
for r in csv.DictReader(open('data/words_src/en_words_old.csv', encoding='utf-8')): old.setdefault(r['word'].lower(), r)
add = {l.split('|')[0]: l.strip().split('|') for l in open('data/review/cliff/gloss_add_en.txt', encoding='utf-8') if l.strip()}
new = [r['word'] for r in csv.DictReader(open('data/review/cliff/cliff_words_en.csv', encoding='utf-8'))][:ENDS[-1][1]]
out = []; seen = set()


def row(w, level, ko=None):
    o = old.get(w); a = add.get(w)
    k = ko or (o['ko'] if o else a[1]); pos = 'num' if level == 'N' else (o['pos'] if o else a[2]); pic = o['picturable'] if o else (a[3] if a else 'N')
    out.append([len(out) + 1, o['word'] if o else w, '', k, w, pos, level, pic]); seen.add(w)


for i, w in enumerate(new):
    row(w, next(k for k, e in ENDS if i < e))
for w, ko in NUMS:
    assert w not in seen, w
    row(w, 'N', ko)
for w in old:
    if w not in seen: row(w, 'X')
DROP = {'shit', 'fuck', 'fucking', 'bitch', 'ass', 'damn', 'dick', 'sexual'}   # 욕설·속어·성 낱말은 넣지 않는다(사용자 12-25 문화 점검 · 12-26 「모두 빼기」) — 다른 낱말의 순위 번호는 그대로 둔다
out = [r for r in out if r[1].lower() not in DROP]
with open('assets/data/words/en_words.csv', 'w', newline='', encoding='utf-8') as f:
    wr = csv.writer(f, lineterminator='\n'); wr.writerow(['rank', 'word', 'reading', 'ko', 'en', 'pos', 'level', 'picturable']); wr.writerows(out)
from collections import Counter
print(len(out), dict(Counter(r[6] for r in out)), '뜻 빈 줄', sum(1 for r in out if not r[3]))
