#!/usr/bin/env python3
"""Fasst Endlosläufe (Umgebung ENDLOS=<Sektor>) zusammen. Aufruf: endlos.py <dateien...>"""
import json,sys,collections as C
R=[]
for f in sys.argv[1:]: R+=json.load(open(f))['runs']
W=[r for r in R if r['won']]; n=len(R)
print(f'n={n} siege={100*len(W)/n:.1f}% davon Endlos: ', end='')
if W:
    s=sorted(r['sec'] for r in W); q=lambda p:s[min(len(s)-1,int(p*len(s)))]
    print('Median',q(.5),'90%',q(.9),'99%',q(.99),'max',s[-1], 'Verteilung',dict(sorted(C.Counter(s).items())))
    w=C.Counter(b for r in W for b in r['beat']); print('Endlosbosse, verlorene Begegnungen:',{k:f"{l0}/{l0+w[k]}" for k in ('observer','archivist','reflection','broken_system','abyss') for l0 in [sum(1 for r in W if r['stage']==2 and r['boss']==k)]})
    print('beste Hand 10^',round(max(r['best'] for r in W),1))
    l=C.Counter((r['boss'] if r['stage']==2 else 'normal') for r in W); print('Ende durch',l.most_common(16)); print('sys beim Ende',C.Counter(x for r in W for x in r.get('sys',[])).most_common())
    t=C.Counter()
    for r in W: t.update(r.get('tally',{}))
    print({k:round(v/len(W),2) for k,v in t.items()})
    print(C.Counter(a for r in W for a in r['an']).most_common(25))
st=C.defaultdict(list)
for r in R: st[r['st']].append((r['won'],r['sec']))
print({k:(len(v),round(100*sum(a for a,b in v)/len(v)),round(sum(b for a,b in v)/len(v),1)) for k,v in st.items()})
