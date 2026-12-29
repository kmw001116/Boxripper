"""스크립트의 한국어 문장을 모아서 번역표(i18n_table.gd)를 만듦. 번역이 없는 문장은 MISSING으로 출력."""
import re, glob, json, sys, os
sys.path.insert(0, os.path.dirname(__file__))
from tr_data import T
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'scripts')
hang = re.compile(r'[\uac00-\ud7a3]')
old_keys = json.load(open(os.path.join(os.path.dirname(__file__), 'keys.json')))
trmap = {k: v for k, v in zip(old_keys, T)}
try:
    from tr_extra import EXTRA
    trmap.update(EXTRA)
except ImportError:
    pass
keys = []
def add(k):
    if k not in keys: keys.append(k)
for f in sorted(glob.glob(ROOT + '/*.gd')):
    b = os.path.basename(f)
    if b in ('i18n.gd', 'i18n_table.gd'): continue
    src = open(f).read()
    if b in ('data.gd', 'town.gd', 'coins.gd', 'item_models.gd'):
        for m in re.finditer(r'"((?:[^"\\\n]|\\.)*)"', src):
            if hang.search(m.group(1)): add(m.group(1))
    else:
        for m in re.finditer(r'L\.t\("((?:[^"\\\n]|\\.)*)"\)', src):
            add(m.group(1))
ph = re.compile(r'%[-0-9.]*[sdf%]')
missing = [k for k in keys if k not in trmap]
for k in missing: print('MISSING', repr(k))
def esc(x): return x.replace('\\"', '"').replace('\\n', '\n').replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n')
lines = ['class_name I18nTable', 'extends RefCounted', '## 자동 생성 (tools/build_i18n.py): 한국어 원문 → [English, 日本語, 中文]', '', 'const TR = {']
# (v0.25) 돈 단위 통일: 영어 'won' · 일본어 '円'(엔이라 틀림) · 'ウォン' · 중국어 '元' · '韩元' 이 섞여 있던 것 → 전부 ₩ 앞에 붙이기
_cur = re.compile(r'(%[-0-9.,]*[sd])\s?(?:won|円|ウォン|韩元|元)')
_num = re.compile(r'(?<![\d₩])(\d[\d,]*(?:\s?[~\-–]\s?\d[\d,]*)?)\s?(?:won|円|ウォン|韩元|元)(?![a-z])')
def fix_cur(k, v):
    if '원' not in k:
        return v
    v = _cur.sub(lambda m: '₩' + m.group(1), v)
    return _num.sub(lambda m: '₩' + m.group(1), v)
for k in keys:
    if k not in trmap: continue
    row = [fix_cur(k, x) for x in trmap[k]]
    for v in row:
        assert ph.findall(v) == ph.findall(k), (k, v)
    lines.append('\t"%s": ["%s", "%s", "%s"],' % (esc(k.replace('\\n', '\n')), esc(row[0]), esc(row[1]), esc(row[2])))
lines.append('}')
open(ROOT + '/i18n_table.gd', 'w').write('\n'.join(lines) + '\n')
print('keys', len(keys), 'missing', len(missing))
