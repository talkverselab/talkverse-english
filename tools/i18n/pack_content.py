#!/usr/bin/env python3
"""학습 자료 뜻풀이 묶음 — data/i18n/content_tr/<코드>/*.json → 서버 `script/en/i18n_content/<코드>.json`({"s": {한국어: 번역}}).

  python3 tools/i18n/pack_content.py            # 검사만(묶음은 build/i18n_content/ 에)
  python3 tools/i18n/pack_content.py --upload   # R2 에 올린다 — 앱은 고른 언어 것만 받아 다음 화면부터 쓴다(새 빌드 없이)

검사: 원본(content_src)에 없는 키·빈 값·한글이 남은 값은 뺀다(앱에서는 한국어로 나온다).
"""
import glob
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]')
PH = re.compile(r'\{[A-Za-z0-9_]+\}')


def main():
    src = {r['ko'] for p in glob.glob(str(ROOT / 'data/i18n/content_src/*.json')) for r in json.loads(Path(p).read_text(encoding='utf-8'))}
    out = ROOT / 'build/i18n_content'
    out.mkdir(parents=True, exist_ok=True)
    for d in sorted(glob.glob(str(ROOT / 'data/i18n/content_tr/*/'))):
        code = Path(d).name
        s, han, ph = {}, 0, 0
        for p in sorted(glob.glob(d + '/*.json')):
            for k, v in json.loads(Path(p).read_text(encoding='utf-8')).items():
                if k not in src or not v or v == k:
                    continue
                if HAN.search(v):
                    han += 1
                    continue
                if sorted(PH.findall(k)) != sorted(PH.findall(v)):
                    ph += 1
                    continue
                s[k] = v
        f = out / f'{code}.json'
        f.write_text(json.dumps({'s': s}, ensure_ascii=False, separators=(',', ':'), sort_keys=True) + '\n', encoding='utf-8')
        print(f'{code}: {len(s)}/{len(src)} · 한글 남아 뺌 {han} · 자리표 달라 뺌 {ph}')
        if '--upload' in sys.argv:
            r = subprocess.run(['npx', '-y', 'wrangler@4', 'r2', 'object', 'put', f'talkverse-art/script/en/i18n_content/{code}.json', '--file', str(f),
                                '--content-type', 'application/json; charset=utf-8', '--remote'], cwd=ROOT, capture_output=True, text=True)
            print('  올림' if r.returncode == 0 else '  올리기 실패 ' + r.stderr[-200:])


if __name__ == '__main__':
    main()
