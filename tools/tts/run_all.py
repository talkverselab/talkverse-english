#!/usr/bin/env python3
"""전편 회화 음성 생성 진행기(M6 에서 길게 돈다). 묶음마다: 작업 파일 → PC 생성 → 받아 오기 → 받아쓰기 검사·재생성(두 번까지) → mp4·R2·D1.
  <venv>/bin/python tools/tts/run_all.py <작업폴더> [묶음 크기=12]     끝난 편은 <작업폴더>/done.txt 에 적히고 다시 돌리면 건너뛴다.
TTS_ENGINE=vox = 문장도 2060 VoxCPM2(참고 음성 복제)로 — 3090 안 씀(12-09 uk 「회화 음성 2060 차례」, ko 6bb043d 와 같음). 기본은 MOSS(3090).
TTS_EPS=<파일> = 그 파일에 적힌 편만(한 줄에 하나, 11월 MOSS 판이 있는 편을 다시 만들지 않게).
PC 쪽은 작업 스케줄러 'TTS job 2060'(run_job.sh)이 돈다. 중간에 멈춰도 있는 파일은 건너뛰고 이어서 한다."""
import glob, hashlib, json, os, subprocess, sys, time
import ttslib as L
PC = 'Administrator@100.127.143.37'
TASK = os.environ.get('TTS_TASK', 'TTS job 2060'); PJ = os.environ.get('TTS_PCDIR', 'D:/tts_test/job')   # 3090 전용: TTS_TASK='TTS en 3090' TTS_PCDIR=D:/tts_test/job_en3090 (ko f1d8da9 와 같음)
RETAKES = int(os.environ.get('TTS_RETAKES', '3'))   # 미달 조각 재생성 횟수(묶음마다 같은 미달을 되풀이하면 오래 걸린다 — uk 12-11)
HERE = os.path.dirname(os.path.abspath(__file__))
REDO = '--redo' in sys.argv      # 미달 조각만 더 만들기(TTS_TRIES=6 과 함께): 첫 생성·본 파일 받기를 건너뛰고(고른 판을 덮지 않게) 본 파일이 바뀐 편만 올린다
sys.argv = [a for a in sys.argv if a != '--redo']
work = sys.argv[1]; N = int(sys.argv[2]) if len(sys.argv) > 2 else 12
os.makedirs(f'{work}/job', exist_ok=True); os.makedirs(f'{work}/wav', exist_ok=True)
log = lambda *a: print(time.strftime('%H:%M:%S'), *a, flush=True)
ENGINE = os.environ.get('TTS_ENGINE', 'moss')
JOBS = 'vox_jobs.json' if ENGINE == 'vox' else 'moss_jobs.json'


def sh(*a, check=True, **k):
    return subprocess.run(a, check=check, capture_output=True, text=True, **k)


def pc_run():
    """작업 스케줄러를 돌리고 JOB_END 까지 기다린다."""
    while 'Ready' not in sh('ssh', PC, "(Get-ScheduledTask -TaskName '" + TASK + "').State", check=False).stdout:
        time.sleep(30)                     # 앞선 작업(참고 음성 등)이 끝날 때까지
    other = 'moss_jobs.json' if ENGINE == 'vox' else 'vox_jobs.json'
    if TASK == 'TTS job 2060':
        sh('ssh', PC, f"Remove-Item D:\\tts_test\\job\\{other} -ErrorAction SilentlyContinue", check=False)   # 남은 다른 엔진 작업 파일이 같이 돌지 않게(없으면 ssh 가 1 을 돌려준다)
    sh('scp', '-q', f'{work}/job/{JOBS}', f'{PC}:{PJ}/{JOBS}')
    sh('ssh', PC, f"Start-ScheduledTask -TaskName '{TASK}'")
    time.sleep(20)
    while True:
        r = sh('ssh', PC, "(Get-ScheduledTask -TaskName '" + TASK + "').State", check=False).stdout
        if 'Ready' in r:
            return
        time.sleep(30)


def fetch(path):
    os.makedirs(os.path.dirname(f'{work}/wav/{path}'), exist_ok=True)
    sh('scp', '-q', '-r', f'{PC}:{PJ}/out/{L.OUT}/{path}', os.path.dirname(f'{work}/wav/{path}') + '/', check=False)


done = set(open(f'{work}/done.txt').read().split()) if os.path.exists(f'{work}/done.txt') else set()
ids = [e for e in L.planned() if e not in done]
if os.environ.get('TTS_EPS'):
    only = set(open(os.environ['TTS_EPS']).read().split())
    ids = [e for e in ids if e in only]
if REDO:
    ids = sorted({k.split('/')[0] for k, v in json.load(open(f'{work}/wav/qa.json', encoding='utf-8')).items() if not v.get('ok')})
log('남은 편', len(ids))


def stamp(ep):
    return {f: hashlib.sha1(open(f, 'rb').read()).hexdigest() for f in sorted(glob.glob(f'{work}/wav/{ep}/*.wav'))}


for i in range(0, len(ids), N):
    if os.path.exists(f'{work}/STOP'):   # `touch <작업폴더>/STOP` → 묶음 경계에서 멈춤(지우고 다시 실행하면 이어받기)
        log('STOP — 묶음 경계에서 멈춤'); sys.exit(0)
    eps = ids[i:i + N]
    before = {ep: stamp(ep) for ep in eps} if REDO else {}
    if not REDO:
        sh(sys.executable, f'{HERE}/make_jobs.py', f'{work}/job', *eps)
        if ENGINE == 'vox':   # 같은 작업 목록(out·text·reference)을 VoxCPM2 가 읽는다 — language 칸은 무시됨
            os.replace(f'{work}/job/moss_jobs.json', f'{work}/job/vox_jobs.json')
        pc_run()
        for ep in eps:
            fetch(ep)
    for rnd in range(RETAKES):
        # whisper 가 한 파일에서 멈추는 일이 있어(일본어 7시간) 편별 하위 프로세스 + 600초 제한. 넘기면 그 편 재생성본은 버리고 넘어간다.
        tot = 0
        for ep in eps:
            try:
                r = subprocess.run([sys.executable, f'{HERE}/qa.py', f'{work}/wav', ep, '--jobs', f'{work}/job/qa_{ep}.json'], capture_output=True, text=True, timeout=600)
                log(r.stdout.strip() or r.stderr.strip()[-200:])
            except subprocess.TimeoutExpired:
                log('TIMEOUT', ep)
                for f in glob.glob(f'{work}/wav/retake/{ep}/*.wav'):
                    os.remove(f)
        jobs = []
        for ep in eps:
            p = f'{work}/job/qa_{ep}.json'
            if os.path.exists(p):
                jobs += json.load(open(p)); os.remove(p)
        tot = len(jobs)
        if tot == 0:
            break
        json.dump(jobs, open(f'{work}/job/{JOBS}', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
        pc_run()
        for ep in eps:
            fetch(f'retake/{ep}')
    for ep in eps:   # 마지막(3회째) 재생성본 반영 — 빠지면 받아만 두고 예전 판을 올린다(uk 11-24, fr a39cf4b)
        try:
            r = subprocess.run([sys.executable, f'{HERE}/qa.py', f'{work}/wav', ep], capture_output=True, text=True, timeout=600)
            if r.returncode:
                log('QA 실패', ep, r.stderr.strip()[-200:])
        except subprocess.TimeoutExpired:
            log('TIMEOUT', ep)
    for ep in eps:
        if REDO and stamp(ep) == before[ep]:
            log('그대로', ep); continue
        r = sh(sys.executable, f'{HERE}/pack.py', f'{work}/wav', ep, '--upload', check=False)
        if r.returncode:
            log('실패', ep, (r.stderr or r.stdout)[-300:]); continue
        log(r.stdout.strip())
        if ep not in done:
            open(f'{work}/done.txt', 'a').write(ep + '\n')
log('끝')
