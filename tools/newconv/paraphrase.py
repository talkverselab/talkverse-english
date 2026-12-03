#!/usr/bin/env python3
"""새 회화 한 편씩 GB10 젬마에 보내 줄마다 바꿔 말한 문장 2개를 받는다(uk 12-03). 한 번에 한 편, 제한 30분, 실패하면 5분 뒤 다시(세 번까지).
  python3 tools/newconv/paraphrase.py [편id...]    받은 답은 data/review/newconv/para/<편id>.json — 있는 편은 건너뛴다.
서버 설정·모델은 건드리지 않는다(다른 서비스가 같이 쓴다)."""
import json, os, sys, time, urllib.request
import nclib as L
URL = 'http://100.84.94.23:11434/api/chat'
LV = {'L1': 'very easy words only (about the 450 most common English words), 2 to 8 words per line',
      'L2': 'easy words (about the 1,100 most common English words), up to 12 words per line',
      'L3': 'common everyday words (about the 1,400 most common English words)', 'L4': 'natural everyday words'}
SYS = ('You rewrite lines of an English conversation for language learners. For every numbered line, write 2 different paraphrases: '
       'the same meaning, the same tone and politeness, the same speaker, natural spoken American English, and the same difficulty. Keep contractions the way people speak; do not expand them into two words. Write numbers as words, never digits. Each paraphrase must be really different from the original in wording, not just one small change. '
       'Keep {name} exactly as it is. If a line has a [keep: ...] note, that exact expression must stay in both paraphrases, word for word; change only the rest of the line (if the whole line is the expression, add or change a small word around it). Do not add new information. Do not copy the original line. English only. '
       'Answer with JSON only: {"lines":[{"n":1,"p":["...","..."]}, ...]} with one item for every line.')


def ask(ep):
    body = '\n'.join(f"{t['num']}. {t['speaker']}: {t['en']}" + (f"  [keep: {k}]" if (k := L.keep(ep, t)) else '') for t in ep['turns'])
    user = f"Scene: {ep['title']} ({'chat messages' if '_chat_' in ep['id'] else 'face to face'}). Difficulty: {LV[ep['level']]}.\n\n{body}"
    req = {'model': 'gemma4:31b-it-qat', 'stream': False, 'think': False, 'format': 'json', 'options': {'temperature': 0.7, 'num_ctx': 4096},
           'messages': [{'role': 'system', 'content': SYS}, {'role': 'user', 'content': user}]}
    r = urllib.request.urlopen(urllib.request.Request(URL, json.dumps(req).encode(), {'Content-Type': 'application/json'}), timeout=1800)
    j = json.loads(json.load(r)['message']['content'])
    lines = {int(x['n']): [str(p).strip() for p in x['p']][:2] for x in j['lines']}
    if set(lines) != {t['num'] for t in ep['turns']}:
        raise ValueError(f'줄 수 다름 {sorted(lines)}')
    return lines


def main():
    os.makedirs(f'{L.D}/para', exist_ok=True); want = set(sys.argv[1:])
    for ep in L.episodes():
        f = f"{L.D}/para/{ep['id']}.json"
        if (want and ep['id'] not in want) or os.path.exists(f):
            continue
        if os.path.exists(f'{L.D}/STOP'):      # 차례가 끝났거나 uk 가 멈추라고 하면 이 파일을 만든다 — 보내 놓은 편은 받고 멈춤
            print('STOP 파일이 있어 멈춤', flush=True); return
        for k in range(3):
            t0 = time.time()
            try:
                lines = ask(ep)
                json.dump({'id': ep['id'], 'lines': [{'n': t['num'], 'speaker': t['speaker'], 'en': t['en'], 'p': lines[t['num']]} for t in ep['turns']]},
                          open(f, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
                print(time.strftime('%H:%M:%S'), ep['id'], f'{time.time() - t0:.0f}초', flush=True); break
            except Exception as e:
                print(time.strftime('%H:%M:%S'), ep['id'], '실패', repr(e)[:150], flush=True); time.sleep(300)


if __name__ == '__main__':
    main()
