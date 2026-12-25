#!/usr/bin/env python3
"""화면 문구 번역 묶음 만들기 — data/i18n/tr/<코드>.json(번역 원고) → assets/data/i18n/<코드>.json(앱·서버 원고).

  python3 tools/i18n/pack_ui.py

검사: 원본(data/i18n/ui_src.json)에 없는 키는 버리고, 자리표({0}…)가 원문과 다르거나 한글이 남은 번역은 빼고 알린다(앱에서는 한국어로 나온다).
묶음 형식 {"s": {한국어: 번역}}. 새 문구가 생기면 extract_ui.py → 빠진 키만 번역해 tr/<코드>.json 에 더함 → 이 도구 → tools/script_publish.py --publish.
"""
import glob
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣]')
PH = re.compile(r'\{\d+\}')
KEEP_HAN = re.compile('[「」ㄱ-ㅎ]')  # 한글 낱자를 보기로 드는 발음 설명은 한글이 남아도 된다

# 새 코드에서는 빠졌지만 깔려 있는 앱(빌드 67까지)이 아직 쓰는 문구 — 서버 묶음에서 빼면 그 앱에서 한국어로 나온다
KEEP_OLD = {'그림 준비', '나중에 — 앱 먼저 열기', '나중에 — 받기를 멈추고 앱 열기', '모바일 데이터로 받으면 요금이 들 수 있어요. Wi-Fi 에서 받기를 권해요.'}


def main():
    S = set(json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))['s']) | KEEP_OLD
    out_dir = ROOT / 'assets/data/i18n'
    out_dir.mkdir(parents=True, exist_ok=True)
    for p in sorted(glob.glob(str(ROOT / 'data/i18n/tr/*.json'))):
        code = Path(p).stem
        d = json.loads(Path(p).read_text(encoding='utf-8')).get('s', {})
        s, bad_ph, han = {}, 0, 0
        for k, v in d.items():
            if k not in S or not v or v == k:
                continue
            if sorted(PH.findall(k)) != sorted(PH.findall(v)):
                bad_ph += 1
                continue
            if HAN.search(v) and not KEEP_HAN.search(k):
                han += 1
                continue
            s[k] = v
        (out_dir / f'{code}.json').write_text(json.dumps({'s': s}, ensure_ascii=False, separators=(',', ':'), sort_keys=True) + '\n', encoding='utf-8')
        print(f'{code}: 문장 {len(s)}/{len(S)} · 자리표 달라 뺌 {bad_ph} · 한글 남아 뺌 {han} · 원고에 없음 {len(S - set(d))}')


if __name__ == '__main__':
    main()
