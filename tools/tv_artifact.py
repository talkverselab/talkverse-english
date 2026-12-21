#!/usr/bin/env python3
"""필수 회화(tv_01~) 원고를 한 장짜리 HTML 로 낸다 — 한 화면 한 편, 채팅형(화자·원문·한국어 뜻).
  python3 tools/tv_artifact.py            # data/newdlg/TV/tv_*.json → data/review/tv_artifact/index.html
uk 전달 12-21(RELAY_tv_from_ko): 편 머리에 주제와 고른 까닭."""
import glob, html, json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'data/review/tv_artifact/index.html'
E = html.escape


def name(s):
    return s.replace('{name}', '나')


def episode(d, n, total):
    sp = d.get('speakers', {})
    topic, _, sub = d['title'].partition(' · ')
    rows = []
    for t in d['turns']:
        me = t['speaker'] == 'A'
        who = '나' if me else sp.get(t['speaker'], t['speaker'])
        rows.append(f'<li class="{"me" if me else "them"}"><span class="who">{E(who)}</span>'
                    f'<div class="bubble"><p class="en" lang="en">{E(name(t["en"]))}</p><p class="ko">{E(name(t["ko"]))}</p></div></li>')
    why = d.get('why') or d.get('goal', '')
    status = '서버에 올라 있음' if d.get('published') else '원고만 — 서버에 올리지 않음'
    return f'''<section class="ep" id="{d["id"].replace("_", "-")}" aria-label="{E(d["title"])}">
<header><p class="no">{n} / {total} · {E(status)}</p>
<h2><span class="emoji" aria-hidden="true">{E(d.get("emoji", ""))}</span> {E(topic.replace(" 필수 다이얼로그", ""))} <span class="sub" lang="en">{E(sub)}</span></h2>
<p class="scene">{E(name(d.get("scene", "")))}</p>
<p class="why"><b>고른 까닭</b> {E(name(why))}</p></header>
<ol class="chat">{"".join(rows)}</ol></section>'''


def main():
    eps = [json.load(open(f)) for f in sorted(glob.glob(str(ROOT / 'data/newdlg/TV/tv_[0-9][0-9].json')))]
    for d in eps:
        d['published'] = bool(glob.glob(str(ROOT / f'assets/data/dialogues/*/*/{d["id"]}.json')))
    body = ''.join(episode(d, i + 1, len(eps)) for i, d in enumerate(eps))
    nav = ''.join(f'<a href="#{d["id"].replace("_", "-")}">{i + 1}</a>' for i, d in enumerate(eps))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(PAGE.replace('__BODY__', body).replace('__NAV__', nav).replace('__N__', str(len(eps))), encoding='utf-8')
    print(OUT, len(eps), '편', sum(len(d['turns']) for d in eps), '줄')


PAGE = '''<!DOCTYPE html>
<html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>영어 필수 회화</title>
<meta name="claude:search" content="영어 학습 앱의 토크버스 필수 회화 원고 __N__편을 한 화면에 한 편씩 채팅 말풍선으로 보여 주는 검토용 페이지. 옆으로 넘기며 화자, 영어 원문, 한국어 뜻과 편마다 주제를 고른 까닭을 읽는다. English essential dialogues script review.">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Fraunces:opsz,wght@9..144,600&family=Gowun+Dodum&family=Nunito:wght@500;700&display=swap">
<style>
/* 배치: 옆으로 넘기는 스냅 스크롤, 한 화면 한 편. 위에 편 번호 띠, 편 머리(주제·장면·까닭) 아래 채팅. */
:root{--paper:#f3f1ea;--ink:#1d2433;--muted:#5d6577;--line:#d9d5c8;--me:#1f4e79;--me-ink:#f5f8fc;--them:#ffffff;--accent:#c2410c;
--display:"Fraunces","Gowun Dodum",Georgia,serif;--body:"Nunito","Gowun Dodum","Apple SD Gothic Neo",system-ui,sans-serif}
@media (prefers-color-scheme:dark){:root:not([data-theme="light"]){--paper:#151922;--ink:#e8e6df;--muted:#9aa2b3;--line:#2c3342;--me:#3b77ad;--me-ink:#f5f8fc;--them:#222938;--accent:#f08a4b;color-scheme:dark}}
:root[data-theme="dark"]{--paper:#151922;--ink:#e8e6df;--muted:#9aa2b3;--line:#2c3342;--me:#3b77ad;--me-ink:#f5f8fc;--them:#222938;--accent:#f08a4b;color-scheme:dark}
*{box-sizing:border-box}html,body{height:100%;margin:0}
body{background:var(--paper);color:var(--ink);font-family:var(--body);display:flex;flex-direction:column}
.top{display:flex;align-items:center;gap:12px;padding:10px 16px;border-bottom:1px solid var(--line);flex-wrap:wrap}
.top h1{font-family:var(--display);font-size:1.15rem;margin:0;margin-right:auto}
.top nav{display:flex;gap:4px;flex-wrap:wrap}
.top a,.top button{font:inherit;font-size:.85rem;font-variant-numeric:tabular-nums;min-width:30px;padding:4px 8px;text-align:center;border:1px solid var(--line);border-radius:6px;background:transparent;color:var(--ink);text-decoration:none;cursor:pointer}
.top a[aria-current="true"]{background:var(--accent);border-color:var(--accent);color:#fff}
.top a:focus-visible,.top button:focus-visible{outline:2px solid var(--accent);outline-offset:2px}
.deck{flex:1;min-height:0;display:flex;overflow-x:auto;scroll-snap-type:x mandatory}
.ep{flex:0 0 100%;min-width:0;scroll-snap-align:start;overflow-y:auto;padding:20px 16px 40px}
.ep>*{max-width:640px;margin-inline:auto}
.no{font-size:.8rem;color:var(--muted);margin:0 0 6px;font-variant-numeric:tabular-nums}
h2{font-family:var(--display);font-size:1.6rem;line-height:1.2;margin:0 0 10px;text-wrap:balance}
h2 .sub{display:block;font-size:1.05rem;color:var(--accent)}
.scene,.why{margin:0 0 6px;font-size:.92rem;line-height:1.55;color:var(--muted)}
.why b{color:var(--ink);margin-right:6px}
.chat{list-style:none;padding:0;margin-top:18px;display:flex;flex-direction:column;gap:10px;border-top:1px solid var(--line);padding-top:18px}
.chat li{display:flex;flex-direction:column;max-width:86%}
.chat .me{align-self:flex-end;align-items:flex-end}.chat .them{align-self:flex-start}
.who{font-size:.72rem;color:var(--muted);margin:0 6px 3px}
.bubble{padding:9px 13px;border-radius:14px;background:var(--them);border:1px solid var(--line)}
.me .bubble{background:var(--me);border-color:var(--me);color:var(--me-ink);border-bottom-right-radius:4px}
.them .bubble{border-bottom-left-radius:4px}
.bubble p{margin:0}.en{font-weight:700;line-height:1.4}.ko{font-size:.86rem;line-height:1.45;opacity:.8;margin-top:3px!important}
@media (prefers-reduced-motion:no-preference){.deck{scroll-behavior:smooth}}
</style></head><body>
<div class="top"><h1>영어 필수 회화</h1><button id="prev" type="button" aria-label="앞 편">←</button><nav aria-label="편 고르기">__NAV__</nav><button id="next" type="button" aria-label="다음 편">→</button></div>
<main class="deck" id="deck" tabindex="0">__BODY__</main>
<script>
const deck=document.getElementById('deck'),eps=[...deck.children],links=[...document.querySelectorAll('.top nav a')];
const cur=()=>Math.round(deck.scrollLeft/deck.clientWidth);
const go=i=>{i=Math.max(0,Math.min(eps.length-1,i));deck.scrollTo({left:i*deck.clientWidth});};
const mark=()=>links.forEach((a,i)=>a.setAttribute('aria-current',i===cur()));
deck.addEventListener('scroll',mark,{passive:true});
links.forEach((a,i)=>a.addEventListener('click',e=>{e.preventDefault();go(i);history.replaceState(null,'',a.hash)}));
document.getElementById('prev').onclick=()=>go(cur()-1);document.getElementById('next').onclick=()=>go(cur()+1);
addEventListener('keydown',e=>{if(e.key==='ArrowRight')go(cur()+1);if(e.key==='ArrowLeft')go(cur()-1)});
const open=()=>{const i=eps.findIndex(s=>'#'+s.id===location.hash);if(i>=0)deck.scrollTo({left:i*deck.clientWidth,behavior:'instant'});mark()};
addEventListener('hashchange',open);open();
</script></body></html>'''

if __name__ == '__main__':
    main()
