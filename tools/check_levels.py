import json, io
p = r'C:\Users\xing\ho-review\waterworks\app\tools\levels.json'
d = json.load(io.open(p, encoding='utf-8'))
if isinstance(d, dict):
    print('keys', list(d.keys()))
    levels = d.get('levels', d)
else:
    levels = d
print(len(levels), list(levels[0].keys()))
for i, lv in enumerate(levels):
    act = lv['active']
    masks, r0, rs = lv['masks'], lv['initial_rot'], lv['solution_rot']
    diff = sum((rs[j] - r0[j]) % 4 for j in range(49) if str(act)[j] == '1')
    two = all(bin(masks[j] & 15).count('1') == (2 if str(act)[j] == '1' else 1) for j in range(49))
    print(i + 1, 'par', lv['par'], 'diff', diff, 'path', lv.get('path_len'), 'two_or_one', two, 'active', str(act).count('1'))