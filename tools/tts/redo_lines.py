#!/usr/bin/env python3
"""회화 음성을 **줄 단위로** 다시 만든다(편 전체를 다시 만들지 않음, 12-25). PC 3090 MOSS → 받아쓰기 검사·재생성 → mp4.
  ~/.venvs/whisper/bin/python tools/tts/redo_lines.py make   <작업폴더> <고를 것>...
  python3                     tools/tts/redo_lines.py upload <작업폴더> <고를 것>...   R2 올림 + D1 그 줄만 고침(UPDATE) + audio_en.json
고를 것 = `<편>:<턴,턴|B>[:<m|f|mf>][=목소리]`   예) r3_study_c1:1,2,3   l2_chat_02:B:m=woman_y(남자 학습자가 들을 상대 줄만 여자 목소리로)
올리기 전 서버의 옛 mp4 를 <작업폴더>/old/ 에 남긴다."""
import datetime, hashlib, json, os, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor
os.environ.setdefault('TTS_OUT', 'en_lines1225'); os.environ.setdefault('TTS_REF', 'ref_en3'); os.environ.setdefault('TTS_POST', '2')
import ttslib as L
import pack
PC, PJ, TASK = 'Administrator@100.127.143.37', 'D:/tts_test/job_en3090', 'TTS en 3090'
PASS = 0.85


def sh(*a, check=True):
    return subprocess.run(a, check=check, capture_output=True, text=True)


def pick(specs):
    """[(편, 턴, 판 글자들, 목소리, 조각들, 줄)] — 두 판 소리가 같으면 판 글자 'mf' 하나로."""
    out = []
    for s in specs:
        s, _, voice = s.partition('='); p = s.split(':'); ep, which, gs = p[0], p[1], p[2] if len(p) > 2 else 'mf'
        for r in L.turns(ep):
            if not (r['speaker'] == which if which.isalpha() else str(r['num']) in which.split(',')):
                continue
            for g in ([gs] if r['same'] or len(gs) == 1 else list(gs)):
                x = r[g[0]]; out.append((ep, r['num'], g, voice or x['voice'], x['segs'], r))
    return out


def make(work, sel):
    import qa
    todo = {f'{ep}/{num:02d}_{i}_{g}.wav': (v, emo, text) for ep, num, g, v, segs, _ in sel for i, (emo, text) in enumerate(segs)}
    print('조각', len(todo), flush=True); best = {}
    os.makedirs(f'{work}/wav', exist_ok=True)
    for n in range(4):
        jobs = [{**L.job('x', '', v, e, t, out=f'{L.OUT}/t{n}/{k}'), 'seed': 42 + 97 * n} for k, (v, e, t) in todo.items() if best.get(k, (0,))[0] < PASS]
        if not jobs:
            break
        json.dump(jobs, open(f'{work}/moss_jobs.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
        while 'Ready' not in sh('ssh', PC, f"(Get-ScheduledTask -TaskName '{TASK}').State", check=False).stdout:
            time.sleep(10)
        sh('scp', '-q', f'{work}/moss_jobs.json', f'{PC}:{PJ}/moss_jobs.json'); sh('ssh', PC, f"Start-ScheduledTask -TaskName '{TASK}'"); time.sleep(10)
        while 'Ready' not in sh('ssh', PC, f"(Get-ScheduledTask -TaskName '{TASK}').State", check=False).stdout:
            time.sleep(8)
        sh('scp', '-q', '-r', f'{PC}:{PJ}/out/{L.OUT}/t{n}', f'{work}/')
        for j in jobs:
            k = j['out'].split('/', 2)[2]; f = f'{work}/t{n}/{k}'
            sc = qa.score(f, j['text'])[0] if os.path.exists(f) else 0.0
            if k not in best or sc > best[k][0]:
                best[k] = (sc, f)
        print(time.strftime('%H:%M:%S'), '회차', n, '만듦', len(jobs), '남은 미달', sum(b[0] < PASS for b in best.values()), flush=True)
    for k, (sc, f) in best.items():
        os.makedirs(os.path.dirname(f'{work}/wav/{k}'), exist_ok=True); sh('cp', f, f'{work}/wav/{k}')
        if sc < PASS:
            print('미달', k, round(sc, 2), todo[k])
    os.makedirs(f'{work}/mp4', exist_ok=True); os.makedirs(f'{work}/tmp', exist_ok=True); ms = {}
    for ep, num, g, v, segs, _ in sel:
        o = f'{work}/mp4/{ep}_{num:02d}_{g}.mp4'; ms[os.path.basename(o)] = int(pack.build(f'{work}/wav', ep, num, g, segs, o, f'{work}/tmp') * 1000)
    old = json.load(open(f'{work}/ms.json')) if os.path.exists(f'{work}/ms.json') else {}
    json.dump({**old, **ms}, open(f'{work}/ms.json', 'w')); print('mp4', len(ms))


def upload(work, sel):
    ms = json.load(open(f'{work}/ms.json')); mf = f'{L.R}/data/tts/audio_en.json'; M = json.load(open(mf, encoding='utf-8')); q = lambda s: "'" + s.replace("'", "''") + "'"
    os.makedirs(f'{work}/old', exist_ok=True); rows, sql = [], []
    for ep, num, gs, v, segs, r in sel:
        f = f'{work}/mp4/{ep}_{num:02d}_{gs}.mp4'; sha = hashlib.sha1(open(f, 'rb').read()).hexdigest()
        for g in gs:
            x = r[g]; key = f'audio/en/{ep}/{num:02d}_{g}.mp4'; row = next(z for z in M[ep] if z['turn'] == num and z['voice'] == g)
            rows.append(dict(key=key, f=f, old=f'{work}/old/{ep}_{num:02d}_{g}.mp4', osha=row['sha1']))
            emo = '+'.join(dict.fromkeys(s[0] for s in segs)); m = ms[os.path.basename(f)]
            row.update(speaker=v, emotion=emo, sha1=sha, ms=m, engine='moss', post=pack.POST)
            sql.append(f"UPDATE audio_lines SET speaker='{v}',emotion='{emo}',ms={m},sha1='{sha}',text={q(x['text'])},reading='',rd={q(x['rd'])},ko={q(x['ko'])},created_at='{datetime.datetime.now(datetime.UTC):%Y-%m-%d %H:%M:%S}' WHERE lang='en' AND episode='{ep}' AND turn={num} AND voice='{g}';")

    def keep(r):
        if not os.path.exists(r['old']):
            sh('curl', '-sf', '-A', 'curl/8', '-o', r['old'], f"https://auth.talkverse.uk/art/{r['key']}?v={r['osha'][:8]}")
    with ThreadPoolExecutor(8) as ex:
        list(ex.map(keep, rows)); err = [e for e in ex.map(pack.put, rows) if e]
    if err:
        sys.exit('R2 실패 ' + ' | '.join(err[:3]))
    open(f'{work}/up.sql', 'w', encoding='utf-8').write('\n'.join(sql) + '\n')
    x = subprocess.run(pack.W + ['d1', 'execute', 'talkverse-db', '--remote', '--file', f'{work}/up.sql', '-y'], cwd=L.R, capture_output=True, text=True)
    if x.returncode:
        sys.exit('D1 실패 ' + x.stderr[-400:] + x.stdout[-300:])
    json.dump(M, open(mf, 'w', encoding='utf-8'), ensure_ascii=False, indent=0); print('올림', len(rows), '줄')


if __name__ == '__main__':
    cmd, work, sel = sys.argv[1], os.path.abspath(os.path.expanduser(sys.argv[2])), pick(sys.argv[3:])
    {'make': make, 'upload': upload}[cmd](work, sel)
