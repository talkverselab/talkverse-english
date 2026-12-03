#!/usr/bin/env python3
"""공용 메뉴 번역표를 data/i18n/tr/<코드>.json 에 맞춘다 — 표 ~/talkverse/_shared/menu (shared 먼저, app/en 이 우선).

  python3 tools/i18n/apply_menu.py && python3 tools/i18n/pack_ui.py

표의 값이 "" 인 문구와 표에 없는 문구는 지금 번역을 그대로 둔다. 표는 여기서 고치지 않는다.
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MENU = Path.home() / 'talkverse/_shared/menu'


def load(p):
    return json.loads(p.read_text(encoding='utf-8')) if p.exists() else {}


def main():
    src = load(ROOT / 'data/i18n/ui_src.json')['s']
    for p in sorted((ROOT / 'data/i18n/tr').glob('*.json')):
        tab = {**load(MENU / f'shared/{p.name}'), **load(MENU / f'app/en/{p.name}')}
        d = load(p)
        changed = 0
        for k in src:
            v = tab.get(k)
            if v and d['s'].get(k) != v:
                d['s'][k] = v
                changed += 1
        p.write_text(json.dumps(d, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        print(f'{p.stem}: 표에 맞춘 문구 {changed} · 표에 없어 그대로 {sum(k not in tab for k in src)}')


if __name__ == '__main__':
    main()
