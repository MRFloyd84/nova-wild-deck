#!/usr/bin/env python3
"""Fasst Ergebnisse von sim/difficulty.gd zusammen. Aufruf: auswertung.py <dateien...>  (gibt Markdown aus)"""
import json, sys, collections as C
R = []
for f in sys.argv[1:]: R += json.load(open(f))['runs']
n = len(R); won = [r for r in R if r['won']]
pct = lambda a, b: f'{100*a/b:.0f} %' if b else '–'
print(f"KURZ {json.load(open(sys.argv[1]))['diff']} n={n} siege={100*len(won)/n:.1f}% sektor={sum(r['sec'] for r in R)/n:.2f} lumen={sum(r['earn'] for r in R)/n:.0f} besteHand=10^{sum(r['best'] for r in R)/n:.2f}")
print('\nNiederlagen je Sektor:', ' '.join(str(sum(1 for r in R if not r['won'] and r['sec'] == s)) for s in range(1, 9)))
for k, t in (('st', 'Strategie'), ('deck', 'Deck')):
    c = C.defaultdict(list)
    for r in R: c[r[k]].append(r['won'])
    print(f'{t}:', ', '.join(f'{a} {pct(sum(b), len(b))}' for a, b in c.items()))
w, l = C.Counter(), C.Counter()
for r in R:
    w.update(r['beat'])
    if not r['won'] and r['stage'] == 2: l[r['boss']] += 1
print('Boss-Niederlagen (nur bis Sektor 8):', ', '.join(f'{k} {pct(l[k], w[k]+l[k])}' for k in sorted(set(w) | set(l), key=lambda k: -l[k]/(w[k]+l[k]))))
c = C.defaultdict(list)
for r in R:
    for x in r['log']: c[x[0]].append(x)
print('Hände je Runde:', ' '.join(f'{sum(x[3] for x in c[s])/len(c[s]):.1f}' for s in sorted(c)), '| Lumen:', ' '.join(f'{sum(x[4] for x in c[s])/len(c[s]):.0f}' for s in sorted(c)))
print('Punkte je Hand (Median, 10^x):', ' '.join(f'{sorted(x[2] for x in c[s])[len(c[s])//2]:.2f}' for s in sorted(c)))
a = C.defaultdict(list)
for r in R:
    for x in set(r['an']): a[x].append(r['won'])
q = sorted(((sum(v)/len(v), len(v), k) for k, v in a.items() if len(v) >= max(8, n*.01)), reverse=True)
print('Anomalien (Siegquote bei Besitz am Ende):', ', '.join(f'{k} {100*p:.0f}/{m}' for p, m, k in q))
pr = C.defaultdict(list)
for r in R:
    s = sorted(set(r['an']))
    for i in range(len(s)):
        for j in range(i): pr[(s[j], s[i])].append(r['won'])
q = sorted(((sum(v)/len(v), len(v), k) for k, v in pr.items() if len(v) >= max(8, n*.012)), reverse=True)[:12]
print('Stärkste Paare:', ', '.join(f'{k[0]}+{k[1]} {100*p:.0f}/{m}' for p, m, k in q))

t = C.Counter()
for r in R: t.update(r.get('tally', {}))
if t: print('Neue Mechaniken je Durchlauf:', ', '.join(f'{k} {v/n:.2f}' for k, v in t.items()))
