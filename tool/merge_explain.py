"""Merge tool/explain_src/*.txt (id|de|en[|ar|tr|ru]) into assets/data/questions.json as field 'x'."""
import glob, json
P = 'assets/data/questions.json'
d = json.load(open(P, encoding='utf8'))
by = {q['id']: q for q in d}
n = 0
for f in sorted(glob.glob('tool/explain_src/*.txt')):
    for line in open(f, encoding='utf8'):
        line = line.rstrip('\n')
        if not line.strip():
            continue
        p = line.split('|')
        assert p[0] in by, p[0]
        langs = ['de', 'en', 'ar', 'tr', 'ru']
        by[p[0]]['x'] = {l: t.strip() for l, t in zip(langs, p[1:]) if t.strip()}
        n += 1
json.dump(d, open(P, 'w', encoding='utf8'), ensure_ascii=False, separators=(',', ':'))
print('merged', n, 'of', len(d))
