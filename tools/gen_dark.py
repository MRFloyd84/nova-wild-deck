#!/usr/bin/env python3
"""DARK SIGNAL: zweiter Soundtrack von NOVA – Wild Deck, zehn eigene Darksynth-Kompositionen.
Aufruf: python3 tools/gen_dark.py [Stück ...]   (braucht gcc, numpy, ffmpeg)
Alles ist synthetisiert, es gibt keine Samples. Jedes Stück ist eine Liste von Abschnitten zu je acht Takten;
Harmonien, Melodien, Bass-, Schlagzeug- und Maschinenfiguren stehen im Klartext."""
import ctypes, re, subprocess, sys
import numpy as np
import gen_music as G
from gen_music import patch, C, F, D, Lg, fp, SR, hz, nn, chord, voicings, tt, bpn, hpn, metal, NAMES, Par, OUT, write
G.Q.update({'mM7': (0,3,7,11), 'mb6': (0,3,7,8), 'm11': (0,3,10,17), 'maj7s11': (0,4,11,18)})
rg = np.random.default_rng(2084)

# ------------------------------------------------------------------ Instrumente
SUB = patch(wave=3, a=.006, d=.5, s=.85, r=.09, cut=900, env=0, drive=.35, res=0, key=0, drift=0)
GRIND = patch(nosc=3, detune=17, spread=.22, a=.002, d=.17, s=.55, r=.05, cut=210, env=3.0, fd=.10, fs=.17, res=.5, drive=1.1, key=.15)      # verzerrte Basssequenz
REESE = patch(nosc=4, detune=27, spread=.35, a=.01, d=.8, s=.9, r=.12, cut=330, env=1.0, fd=.5, fs=.5, res=.25, drive=.7, lfo=.17, lfod=.7, key=.1)  # schwebender Bass
PULSB = patch(wave=1, nosc=2, detune=8, spread=.1, a=.002, d=.2, s=.45, r=.06, cut=170, env=2.6, fd=.14, fs=.1, res=.42, drive=.45, pw=.36, key=.15)
STEEL = patch(wave=3, nosc=2, detune=6, spread=.2, a=.002, d=.18, s=.4, r=.05, cut=1500, env=1.6, fd=.12, fs=.2, res=.2, drive=.7, fm=3.0, fmr=2.5, fmd=.09)  # metallischer FM-Bass
VOID = patch(nosc=7, detune=21, spread=1., a=1.5, d=2.5, s=.85, r=2.6, cut=330, env=1.3, fd=3.5, fs=.55, res=.18, lfo=.05, lfod=.75)            # dunkle Fläche
WARM = patch(nosc=5, detune=13, spread=.9, a=.7, d=2, s=.8, r=2.2, cut=430, env=1.4, fd=2.2, fs=.45, res=.12, lfo=.08, lfod=.45, drive=.2)
GLASS = patch(wave=1, nosc=4, detune=15, spread=1., a=.9, d=2, s=.75, r=2.4, cut=760, env=.8, fd=2, fs=.5, res=.3, pw=.3, lfo=.07, lfod=.6)
CHOIR = patch(nosc=6, detune=19, spread=.9, a=.55, d=1.5, s=.9, r=1.5, cut=2600, env=.3, fd=1, fs=.7, res=.05, vib=4.6, vibd=.006)                 # läuft durch Formantfilter
HORN = patch(nosc=6, detune=17, spread=.75, a=.025, d=.6, s=.6, r=.4, cut=360, env=2.3, fd=.4, fs=.35, res=.25, drive=.55)                         # massiver Blechakkord
SEQ = patch(nosc=2, detune=8, spread=.3, a=.002, d=.13, s=.1, r=.12, cut=360, env=2.7, fd=.085, fs=.09, res=.52, drive=.25)
SEQP = patch(wave=1, nosc=2, detune=10, spread=.45, a=.002, d=.2, s=.12, r=.2, cut=430, env=2.2, fd=.13, fs=.1, res=.42, pw=.34)
NEEDLE = patch(wave=3, nosc=2, detune=7, spread=.6, a=.002, d=.24, s=0, r=.3, cut=2600, env=.8, fd=.2, fs=.3, res=.1, fm=1.7, fmr=3.5, fmd=.07)      # gläserner FM-Ton
BLADE = patch(nosc=4, detune=17, spread=.4, sub=.25, a=.014, d=.6, s=.75, r=.28, cut=780, env=1.4, fd=.55, fs=.5, res=.32, vibd=.0055, glide=.07, drive=.9)   # verzerrte Melodie
GHOST = patch(wave=2, nosc=3, detune=11, spread=.5, a=.09, d=1.3, s=.7, r=1.1, cut=1500, env=.6, fd=1, fs=.6, res=.1, vibd=.007, glide=.11)       # Theremin-artig
OLD = patch(wave=1, nosc=3, detune=12, spread=.4, a=.04, d=.9, s=.65, r=.6, cut=900, env=.9, fd=.8, fs=.45, res=.18, vibd=.006, glide=.06, pw=.32, drift=2.5)  # verstimmter Analogton
KEYS = patch(wave=1, nosc=3, detune=11, spread=.7, a=.006, d=1.1, s=.2, r=.7, cut=520, env=1.7, fd=.5, fs=.22, res=.18, pw=.3, drift=2.)
DRONE = patch(nosc=5, detune=24, spread=1., a=3., d=4, s=.9, r=4., cut=150, env=.9, fd=5, fs=.6, res=.35, lfo=.043, lfod=1.1, drive=.3, key=.05)

# ------------------------------------------------------------------ Schlagzeug und Maschinen
def norm(x, p=.9): return (x/np.abs(x).max()*p).astype(np.float32)
def end(x, sec=.03): n = int(SR*sec); x[-n:] *= np.linspace(1, 0, n); return x
def bassdrum(p=47, dec=.21, grit=2.4):
    t = tt(.55); f = p+165*np.exp(-t/.018)+55*np.exp(-t/.055); x = np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t/dec)*np.minimum(1, t/.0006)
    x += .30*bpn(len(t), 1200, 6000)*np.exp(-t/.0045)+.16*np.sin(2*np.pi*190*t)*np.exp(-t/.02); return norm(end(np.tanh(x*grit)))
def snaredrum(tone=158, dec=.17):
    t = tt(.5); x = .75*np.sin(2*np.pi*np.cumsum(tone+110*np.exp(-t/.011))/SR)*np.exp(-t/.085)+.3*np.sin(2*np.pi*tone*1.53*t)*np.exp(-t/.05)+.55*bpn(len(t), 600, 5200)*np.exp(-t/dec); return norm(end(np.tanh(x*2.)))
def modal(base, ratios, dec, d=1.6, bright=1., grit=0, noise=.2):
    """Modalsynthese: angeschlagener Metallkörper als Summe unharmonischer, verschieden schnell abklingender Eigentöne."""
    t = tt(d); x = sum(np.sin(2*np.pi*base*r*(1+rg.uniform(-.004, .004))*t+rg.uniform(0, 6))*np.exp(-t/(dec/(1+i*.35)))*bright**i for i, r in enumerate(ratios))
    x = x/len(ratios)+noise*bpn(len(t), base*2, base*12)*np.exp(-t/.012); return norm(end(np.tanh(x*(1+grit*3))), .8)
def steam(d=.7): t = tt(d); return norm(end(bpn(len(t), 1100, 6500)*np.minimum(1, t/.05)*np.exp(-t/(d*.3))), .5)
def servo(d=.5, a=170, b=420):
    t = tt(d); f = a+(b-a)*np.sin(np.pi*t/d)**2; ph = np.cumsum(f)/SR; x = (2*(ph%1)-1)*np.sin(2*np.pi*61*t); X = np.fft.rfft(x); fr = np.fft.rfftfreq(len(x), 1/SR); x = np.fft.irfft(X/(1+(fr/1900)**4)/(1+(200/np.maximum(fr, 1))**4), len(x)); return norm(end(x*np.sin(np.pi*np.minimum(1, t/d))**.5), .5)
def glitch(k):
    r = np.random.default_rng(k); y = np.zeros(int(SR*.42)); p = 0
    while p < len(y)-3000:
        n = int(r.choice([1100, 1650, 2200])); kind = r.integers(0, 3); t = np.arange(n)/SR; hold = int(r.choice([6, 12, 22]))
        z = np.sign(np.sin(2*np.pi*r.choice([110, 165, 220, 330])*t)) if kind == 0 else r.standard_normal(n) if kind == 1 else np.zeros(n)
        y[p:p+n] = np.repeat(z[::hold], hold)[:n]*np.minimum(1, np.minimum(t, t[::-1])/.001); p += n
    X = np.fft.rfft(y); fr = np.fft.rfftfreq(len(y), 1/SR); return norm(end(np.fft.irfft(X/(1+(fr/3400)**4)/(1+(180/np.maximum(fr, 1))**4), len(y))), .5)
def relay(): t = tt(.06); return norm(end(bpn(len(t), 1400, 5200)*(np.exp(-t/.0025)+.6*np.where(t > .014, np.exp(-(t-.014)/.002), 0)), .01), .6)
def drop(): t = tt(3.4); return norm(end(np.tanh(np.sin(2*np.pi*np.cumsum(31+95*np.exp(-t/.16))/SR)*np.exp(-t/.95)*2)+.22*bpn(len(t), 120, 1400)*np.exp(-t/.35), .4))
def swell(d): t = tt(d); x = bpn(len(t), 250, 3800)*(t/d)**2.6; return norm(end(x, .02), .7)
def reverse(d=1.8): x = metal(d, .5, 1800)[::-1].copy(); return norm(end(x, .015), .6)
def tomd(f): return norm(G.tom(f))
KIT = dict(K=bassdrum(), k=bassdrum(50, .15, 1.6), h=metal(.07, .017, 6200), H=metal(.26, .085, 5400), r=metal(.1, .03, 4300), c=G.clap(), t=tomd(118), T=tomd(84), F=tomd(60))
SN = G.gated(snaredrum(), .22, .8); SNB = G.gated(snaredrum(140, .22), .34, 1.05); SNS = snaredrum(172, .09)
TOM = {k: G.gated(KIT[k], .32, .75) for k in 'tTF'}
CR = (G.crash()*.8).astype(np.float32); DROP = drop(); REV = reverse()
IND = dict(a=modal(311, (1, 1.52, 2.31, 3.17, 4.43, 5.9), .5, bright=.8, grit=.4), p=modal(146, (1, 2.12, 2.93, 4.27, 5.41), .8, 2., .75, .2), c=modal(520, (1, 1.34, 1.88, 2.71, 3.6), .12, .5, .9, .8, .5), b=modal(74, (1, 1.71, 2.6, 3.9, 5.3), 1.3, 3., .7, .5), s=steam(), v=servo(), w=servo(.8, 90, 210), g=glitch(3), G=glitch(8), q=relay())
IG = dict(a=.34, p=.42, c=.36, b=.6, s=.34, v=.26, w=.3, g=.24, G=.24, q=.4)

STEMS = ['sub', 'bass', 'drums', 'arp', 'lead', 'ambient', 'industrial', 'pads']
LEVEL = dict(sub=-25.5, bass=-18.0, drums=-17.5, arp=-26.0, lead=-22.5, ambient=-30.0, industrial=-28.0, pads=-24.0)
# Vorbis-Qualität, Abtastrate, Kanäle: dunkle Ebenen brauchen keine 44,1 kHz
QUAL = dict(sub=(-1, 22050, 1), bass=(0, 32000, 2), drums=(1, 44100, 2), arp=(0, 32000, 2), lead=(0, 32000, 2), ambient=(-1, 22050, 2), industrial=(-1, 32000, 2), pads=(0, 32000, 2))
def store(x, path, q, ar, ac): subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 's16le', '-ar', str(SR), '-ac', '2', '-i', '-', '-ar', str(ar), '-ac', str(ac), '-c:a', 'libvorbis', '-q:a', str(q), path], input=(np.clip(x, -1, 1)*32767).astype('<i2').tobytes(), check=True)
def low(c): r = chord(c)[0]+24; return r if r >= 28 else r+12        # E1 .. D#2

DR = {   # 16 Schritte je Takt, abwechselnde Zeilen; Ziffern sind Anschlagstärken
 'heart': [dict(K='x..5............'), dict(K='x..5......3.....')],
 'slow':  [dict(K='x.........x.....', S='........x.......', h='4...3...4...3...'), dict(K='x.....4...x.....', S='........x.......', h='4...3...4..33...')],
 'walk':  [dict(K='x.......x.x.....', S='....x.......x...', h='..5...5...5...5.'), dict(K='x.....x.x.......', S='....x.......x..2', h='..5...5...5..35.')],
 'step':  [dict(K='x.....x...x.....', S='....x.......x...', h='6.4.6.4.6.4.6.4.', r='...3......3.....'), dict(K='x..x..x...x..x..', S='....x..2....x...', h='6.4.6.4.6.4.6.46', r='......3......3..')],
 'half':  [dict(K='x.........x.....', B='........x.......', h='5.3.5.3.5.3.5.3.'), dict(K='x..x............', B='........x.......', h='5.3.5.3.5.3.5353', F='..............6.')],
 'four':  [dict(K='x...x...x...x...', S='....x.......x...', h='..7...7...7...7.')]*2,
 'ebm':   [dict(K='x...x...x...x...', S='....x.......x...', h='..7...7...7...7.', r='4353435343534353'), dict(K='x...x...x...x..6', S='....x.......x...', h='..7...7...7..57.', r='4353435343534353')],
 'war':   [dict(K='x..xx..xx..xx.x.', B='....x.......x...', h='7.5.7.5.7.5.7.5.'), dict(K='x..xx...x..xx...', B='....x.......x..4', h='7.5.7.5.7.5.7.75', r='..4...4...4...4.')],
 'march': [dict(K='x.....x.x.......', F='..5.5.....5.5.5.', B='............x...'), dict(K='x.....x.x...x...', F='..5.5.....5.....', T='............5.7.')],
 'tick':  [dict(h='4...3...4...3...', r='......2.......2.'), dict(h='4...3...4...3.3.', r='...2......2.....')],
}
FILLS = [dict(K='x...x...x.......', S='....x...........', T='........6.7.....', F='............7.8x'), dict(K='x.....x.........', B='........x..5x.6x'), dict(K='x...x...........', S='....x...5.6.7788', F='........x...x...')]
class Song(G.Song):
    def __init__(s, bpm, bars, seed):
        s.b = 60/bpm; s.bars = bars; s.N = int(round(SR*s.b*bars/80))*320; s.st = {k: np.zeros((s.N, 2), np.float32) for k in STEMS+['choir']}; s.kicks = []; s.last = {}; s.push = []; C.seed(ctypes.c_uint(seed)); s.r = np.random.default_rng(seed)
    def beat(s, bar, pat, g=1.):
        for k, row in pat.items():
            for i, ch in enumerate(row):
                if ch == '.': continue
                v = 1. if ch == 'x' else int(ch)/9; bt = i/4; hum = 1+s.r.uniform(-.07, .07)
                if k in 'Kk': s.kicks.append((bar*4+bt)*s.b); s.hit(KIT[k], bar, bt, v*g)
                elif k == 'S': s.hit(SN if v > .5 else SNS, bar, bt, (.60 if v > .5 else .4)*v*g*hum)
                elif k == 'B': s.hit(SNB, bar, bt, .62*v*g*hum)
                elif k in 'tTF': s.hit(TOM[k], bar, bt, .62*v*g*hum, stem='drums')
                else: s.hit(KIT[k], bar, bt, {'h': .27, 'H': .27, 'r': .2, 'c': .45}[k]*v*g*hum, {'h': .28, 'H': .28, 'r': -.4}.get(k, 0))
    def machine(s, bar, row, g=1.):
        for i, ch in enumerate(row):
            if ch != '.': s.hit(IND[ch], bar, i*4/len(row), IG[ch]*g*(1+s.r.uniform(-.15, .15)), float(s.r.uniform(-.75, .75)) if ch not in 'b' else 0., 'industrial')
def thin(m): return '|'.join((b.split() or ['-:4'])[0].split(':')[0]+':3.6' for b in m.split('|'))          # Motiv auf Haupttöne reduziert
def late(m): return '|'.join('-:2 '+(b.split() or ['-:4'])[0].split(':')[0]+':2' for b in m.split('|'))       # Echo in der zweiten Takthälfte

def arrange(s, secs):
    """Abschnitt: ch Akkorde, sub/bass Zeilen, d Schlagzeug, a Sequenz, l Melodien, p Flächen, i Maschinen, x Übergang."""
    ch = sum((q['ch'] for q in secs), []); v = voicings(ch, s.center); cr = [low(c) for c in ch]
    for si, q in enumerate(secs):
        for k in range(8):
            b = si*8+k; r = cr[b]; u = k/7.; mixr = lambda c: c[0]+(c[1]-c[0])*u
            for (p, vel, o) in q.get('p', []): [s.n('choir' if p is CHOIR else 'pads', p, b, 0, 3.95, n+o, vel, (-.45, .4, -.15, .55, 0)[j % 5]) for j, n in enumerate(v[b])]
            if 'sub' in q: s.row('sub', SUB, b, r, q['sub'][k % len(q['sub'])], .8)
            for (p, rows, cut, vel) in q.get('bass', []): s.row('bass', p, b, r, rows[(k+(k//4)) % len(rows)], vel, cut=p['cut']*mixr(cut)*(1+.12*np.sin(b*.9)))
            for (p, pat, octs, cut, vel, div, tr) in q.get('a', []): s.arp(p, b, [n+tr for n in v[b]], pat, vel, div, octs, .75, .8, 'arp', mixr(cut), b*4*div)
            if 'd' in q:
                nm, g = q['d']; nm = nm if isinstance(nm, list) else [nm]
                if k == 7 and q.get('fill', True): s.beat(b, FILLS[(si+b//8) % 3], g)
                else: s.beat(b, DR[nm[(k//4) % len(nm)]][k % 2], g)
            if 'i' in q: rows, g = q['i']; s.machine(b, rows[(k+k//4) % len(rows)], g)
            if 'stab' in q: rows, vel = q['stab']; [s.n('pads', HORN, b, i/4, .55 if c == 'x' else 1.6, n-(12 if j == 0 else 0), vel, (-.5, .45, 0, .2)[j % 4]) for i, c in enumerate(rows[k % len(rows)]) if c != '.' for j, n in enumerate(v[b])]
        for (p, m, vel, tr) in q.get('l', []): s.mel(p, si*8, m, vel, tr)
        for (st, n, o, vel) in [('ambient', 0, 8, q.get('amb', .5)), ('ambient', 7, 8, q.get('amb', .5)*.6)]: s.n(st, DRONE, si*8, 0, 31.5, cr[si*8]+n+12, vel, (-.3 if n else .3)); 
        s.n('ambient', DRONE, si*8+4, 0, 15.8, cr[si*8+4]+24, q.get('amb', .5)*.4, 0)
        x = q.get('x', '')
        if 'd' in x: s.hit(DROP, si*8, 0, .55, 0, 'industrial'); s.hit(CR, si*8, 0, .16)
        if 'c' in x: s.hit(CR, si*8, 0, .2)
        if 'r' in x: s.hit(swell(s.b*8), si*8+6, 0, .34, 0, 'industrial')
        if 'v' in x: s.hit(REV, si*8+7, 4-1.8/s.b, .4, .2, 'industrial')
def row(s, stem, p, bar, root, rows, vel, **k):
    rows = rows.replace(' ', ''); iv = {'0': 0, '1': 12, '5': 7, '7': 10, '2': 1, '3': 3, '4': 5, '6': 8, '8': -2}; i = 0
    while i < len(rows):
        if rows[i] in '.-': i += 1; continue
        j = i+1
        while j < len(rows) and rows[j] == '-': j += 1
        s.n(stem, p, bar, i*4/len(rows), (j-i)*4/len(rows)*.9, root+iv[rows[i]], vel*(1.12 if i % 4 == 0 else .9), 0., **k); i = j
Song.row = row

def circ(n, lo, hi, seed): r = np.random.default_rng(seed); X = np.fft.rfft(r.standard_normal(n)); f = np.fft.rfftfreq(n, 1/SR); return np.fft.irfft(X/(1+(lo/np.maximum(f, 1))**4)/(1+(f/hi)**4), n)
def atmosphere(s, wind=1., hum=1., far=10):
    """Maschinenraum: ferner Wind, Netzbrummen mit Schwebung, vereinzelte Metallschläge. Alle Perioden gehen in der Schleife auf."""
    N = s.N; t = np.arange(N)/N; T = N/SR; w = np.zeros((N, 2)); per = max(2, round(T/19))
    for c in range(2): x = circ(N, 160, 900, 5+c); w[:, c] = x/x.std()*.03*wind*(1+.6*np.sin(2*np.pi*(per*t+.25*c)))
    f0 = round(hz(s.key+24)*T)/T; h = sum(np.sin(2*np.pi*(f0*k+d/T)*t*T)*a for k, d, a in ((1, 0, .05), (2, 5, .035), (3, -7, .02), (4, 11, .012)))*hum*(1+.35*np.sin(2*np.pi*max(1, round(T/7))*t)); w += h[:, None]
    s.st['ambient'] += w.astype(np.float32)
    for i in range(far): s.hit(IND['pbav'[i % 4]], int(s.r.integers(0, s.bars)), float(s.r.integers(0, 8))/2, .10, float(s.r.uniform(-.9, .9)), 'ambient')

def rms(x):
    w = int(SR*.4); e = np.sqrt((x[:len(x)//w*w].reshape(-1, w*2).astype(np.float64)**2).mean(1)); a = e[e > e.max()*.18]; return np.sqrt((a**2).mean()) if len(a) and e.max() > 0 else 0
def lufs(x):
    p = subprocess.run(['ffmpeg', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', '-', '-af', 'ebur128', '-f', 'null', '-'], input=x.astype('<f4').tobytes(), capture_output=True); return float(re.findall(rb'I:\s+(\S+) LUFS', p.stderr)[-1])
def finish(s, name, stems, dist=(3., .55), space=1., dly=.75, duck=.5, levels={}, dyn=None, target=-14.5, fade=None):
    N = Lg(s.N); st = s.st; f = lambda q: fp(st[q]); L = {**LEVEL, **levels}
    if np.abs(st['choir']).max() > 0:       # Vokalformanten „o/u“
        for c in range(2):
            X = np.fft.rfft(st['choir'][:, c]); fr = np.fft.rfftfreq(s.N, 1/SR); H = sum(a/(1+((fr-m)/w)**2) for m, w, a in ((420, 90, 1), (780, 120, .6), (2300, 260, .13), (2900, 300, .07))); st['choir'][:, c] = np.fft.irfft(X*H, s.N)
        r1, r2 = rms(st['choir']), rms(st['pads']); st['pads'] += st['choir']*((r2*.75/r1) if r2 > 0 else 1)
    del st['choir']
    C.tone(f('pads'), N, F(120), F(-3.5), F(0), F(3000)); C.chorus(f('pads'), N, F(.85), F(.35), F(1.2)); C.reverb(f('pads'), N, F(5.2*space), F(.9), F(.30), F(.035))
    C.tone(f('sub'), N, F(26), F(0), F(-6), F(400))
    C.dist(f('bass'), N, F(dist[0]/max(1e-6, rms(st['bass'])*3)), F(dist[1]), F(110), F(2700)) if rms(st['bass']) > 0 else None; C.tone(f('bass'), N, F(62), F(-1), F(1.5), F(1200)); C.tape(f('bass'), N, F(.4), F(.7), F(0))
    C.tone(f('arp'), N, F(170), F(-2), F(-1), F(3600)); C.chorus(f('arp'), N, F(.5), F(.5), F(.8)); C.delay(f('arp'), N, D(dly*s.b), F(.46), F(.5), F(.22)); C.reverb(f('arp'), N, F(3.2*space), F(.45), F(.34), F(.02))
    C.tone(f('lead'), N, F(150), F(-1), F(-1.5), F(3200)); C.chorus(f('lead'), N, F(.45), F(.45), F(.9)); C.delay(f('lead'), N, D(dly*s.b), F(.42), F(.36), F(.2)); C.reverb(f('lead'), N, F(4.*space), F(.6), F(.32), F(.04))
    C.reverb(f('drums'), N, F(1.2), F(.10), F(.35), F(.008)); C.tone(f('drums'), N, F(34), F(0), F(-1), F(5500)); C.tape(f('drums'), N, F(.45), F(.8), F(0))
    C.delay(f('industrial'), N, D(.75*s.b), F(.35), F(.3), F(.25)); C.reverb(f('industrial'), N, F(3.4*space), F(.7), F(.34), F(.02)); C.tone(f('industrial'), N, F(60), F(0), F(-2), F(3500))
    C.reverb(f('ambient'), N, F(6.5*space), F(1.1), F(.25), F(.05)); C.tone(f('ambient'), N, F(45), F(-1), F(-4), F(2200))
    k = np.array(sorted(s.kicks), float)
    if len(k):
        for q, d in (('sub', duck*1.3), ('bass', duck), ('pads', duck*.75), ('arp', duck*.45), ('ambient', duck*.4)): C.duck(f(q), N, k.ctypes.data_as(ctypes.POINTER(D)), Lg(len(k)), F(min(.85, d)), F(s.b*.26))
    for q in STEMS:
        if rms(st[q]) <= 0: continue
        for _ in range(2):
            st[q] *= 10**(L[q]/20)/rms(st[q])
            if _ == 0: C.tape(f(q), N, F(.25), F(.8), F(.4 if q in ('pads', 'lead', 'arp', 'ambient') else 0))
    if dyn:
        dyn = [d**1.7 for d in dyn]
        x = np.interp(np.arange(s.bars*4)/4, sum(([i*8+.4, i*8+7.6] for i in range(len(dyn))), []), sum(([d, dyn[min(i+1, len(dyn)-1)]*.35+d*.65] for i, d in enumerate(dyn)), [])).astype(np.float32)
        for q in STEMS: y = {'drums': np.sqrt(x), 'ambient': np.ones_like(x), 'industrial': np.sqrt(x)}.get(q, x).astype(np.float32).copy(); C.gain(f(q), N, fp(y), Lg(len(y)))
    if fade:
        for q in STEMS: s.curve(q, fade)
    mix = sum(st[q] for q in STEMS); g = 1.
    for _ in range(3):       # Zielwert für Lautheit, danach gemeinsamer Begrenzer für alle Ebenen
        lg = np.ones(s.N, np.float32); m = (mix*g).astype(np.float32); C.limgain(fp(m), N, F(.86), fp(lg)); C.mul(fp(m), N, fp(lg)); I = lufs(m); g *= 10**((target-I)/20)
    for q in STEMS: st[q] *= g; C.mul(f(q), N, fp(lg))
    for q in STEMS if stems else []: store(st[q], f'{OUT}/{name}_{q}.ogg', *QUAL[q])
    m = sum(st[q] for q in STEMS)
    if not stems: store(m, f'{OUT}/{name}.ogg', 1, SR, 2)
    with G.wave.open(f'/tmp/mix_{name}.wav', 'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(m, -1, 1)*32767).astype('<i2').tobytes())
    print(f'{name:18s} {s.N/SR//60:.0f}:{s.N/SR%60:02.0f}  {I:.1f} LUFS  Spitze {np.abs(m).max():.2f}  Begrenzung max {-20*np.log10(lg.min()):.1f} dB, Mittel {-20*np.log10(lg.mean()):.2f} dB', flush=True)
def start(bpm, secs, seed, key, center=54): s = Song(bpm, len(secs)*8, seed); s.key = PCk(key); s.center = center; arrange(s, secs); return s
PCk = lambda k: G.PC[k]
c8 = lambda t: (t.split()*8)[:8]

SONGS = {}
def song(f): SONGS[f.__name__] = f; return f

@song
def dead_frequency():
    A = c8('Cm Cm Abmaj7 Abmaj7 Fm Fm Gsus4 G'); B = c8('Ab Bb Gm Cm Db Db Fm G'); I = c8('Cm Cm Cm Cm Ab Ab Cm Cm')
    mA = 'G4:3 Eb4:1 | D4:4 | C4:2 Eb4:1 G4:1 | Ab4:3 G4:1 | F4:3 Eb4:1 | C4:4 | D4:2 F4:2 | D4:3 B3:1'; mB = 'C5:2 Bb4:1 Ab4:1 | Bb4:3 F4:1 | G4:2 D4:2 | Eb4:4 | F4:2 Ab4:2 | Db5:3 C5:1 | C5:1 Ab4:1 F4:2 | B4:3 G4:1'
    P1 = ['0...............', '0.....0.........']; P2 = ['0-----0-----0---', '0-----0---0-5---']; Bs = ['0..0..0...0.....', '0..0..0...0.3.2.', '0..0..0...0.....', '0..0..0...0.5.3.']
    far = ['................', '..........p.....', '................', '....g...........']; mach = ['q...q...q.q.q...', 'q...q..aq...q...', 'q...q...q.q.q..s', 'q.g.q...q...v...']
    s = start(88, [
     dict(ch=I, sub=P1, p=[(VOID, .4, 0)], i=(far, .8), amb=.8, x='v'),
     dict(ch=A, sub=P1, p=[(VOID, .5, 0)], a=[(NEEDLE, (0, None, None, 2, None, None, 1, None), (0,), (.6, .9), .3, 2, 12)], d=('heart', .7), i=(far, .9), fill=False, x='v'),
     dict(ch=A, sub=P2, p=[(VOID, .5, 0)], l=[(GHOST, mA, .7, 0)], a=[(NEEDLE, (0, None, None, 2, None, None, 1, None), (0,), (.8, 1.), .28, 2, 12)], d=('heart', .8), i=(far, 1.), x='r', fill=False),
     dict(ch=A, sub=P2, bass=[(PULSB, Bs, (.7, 1.1), .75)], p=[(VOID, .5, 0)], a=[(SEQP, (0, 1, 2, 1, 3, 2), (0,), (.6, 1.), .4, 4, 0)], l=[(OLD, thin(mA), .5, 0)], d=('slow', .9), i=(mach, .7), x='d'),
     dict(ch=B, sub=P2, bass=[(PULSB, Bs, (1., 1.4), .8)], p=[(VOID, .5, 0), (CHOIR, .5, 12)], a=[(SEQP, (0, 1, 2, 3, 2, 1), (0, 1), (.8, 1.2), .4, 4, 0)], l=[(BLADE, mB, .6, 0)], d=('slow', 1.), i=(mach, .8), x='cr'),
     dict(ch=I, sub=P1, p=[(GLASS, .35, 0), (CHOIR, .45, 0)], a=[(NEEDLE, (0, None, 2, None, None, 1, None, None, 3, None), (0,), (1., .6), .35, 2, 12)], i=(far, 1.), amb=.9, x='dv'),
     dict(ch=B, sub=P1, p=[(VOID, .5, 0)], l=[(GHOST, thin(mB), .7, 12)], bass=[(REESE, ['0---------------'], (.6, .9), .6)], d=('heart', .9), i=(far, 1.), fill=False, x='r'),
     dict(ch=A, sub=P2, bass=[(GRIND, Bs, (.7, 1.1), .7)], p=[(VOID, .5, 0), (CHOIR, .5, 12)], a=[(SEQP, (0, 2, 1, 3, 1, 2, 0), (0, 1), (.9, 1.3), .42, 4, 0)], l=[(BLADE, mA, .65, 0), (GHOST, late(mA), .35, 12)], d=('slow', 1.), i=(mach, .9), x='dc'),
     dict(ch=B, sub=P2, bass=[(GRIND, Bs, (1.1, .7), .7)], p=[(VOID, .5, 0)], a=[(SEQP, (0, 1, 2, 3, 2, 1), (0, 1), (1.3, .6), .4, 4, 0)], l=[(OLD, mB, .6, 0)], d=('slow', .95), i=(mach, .7), x='c', fill=False),
     dict(ch=I, sub=P1, p=[(VOID, .45, 0)], a=[(NEEDLE, (0, None, None, None, 2, None, None, None), (0,), (.7, .5), .28, 2, 12)], d=('heart', .6), i=(far, .7), fill=False, amb=.8)], 101, 'C')
    atmosphere(s, 1.3); finish(s, 'dead_frequency', False, dist=(2.2, .45), space=1.15, duck=.35, levels=dict(ambient=-28, drums=-19.5, bass=-20), dyn=(.7, .75, .82, .92, 1, .72, .8, 1, .95, .75), target=-15.5)

@song
def neon_abyss():
    A = c8('F#m F#m F#m G F#m F#m D C#m'); B = c8('D E F#m F#m Bm D C# C#'); O = c8('F#m F#m F#m F#m D D F#m F#m')
    mA = 'C#4:3 A4:1 | F#4:4 | -:2 A4:1 G#4:1 | B4:3 A4:1 | C#5:2 A4:2 | F#4:4 | A4:2 F#4:2 | E4:3 G#4:1'; mB = 'F#4:2 A4:2 | B4:3 G#4:1 | A4:3 C#5:1 | C#5:4 | D5:2 B4:2 | A4:3 F#4:1 | G#4:4 | F4:2 G#4:2'
    S1 = ['0-----0-----0---', '0-----0---0---0-']; B1 = ['0.00.0.00.0.0.0.', '0.00.0.00.0.3.2.', '0.00.0.00.0.0.1.', '0.00.0.07.0.5.3.']; B2 = ['0.0.0.010.0.0.0.', '0.0.0.010.0.3.5.']
    m1 = ['q.....q...q.....', 'q.....q...q..a..', 'q.....q...q.....', 'q..v..q...q...g.']; m2 = ['q.c...q...c.q...', 'q.c...q.p.c.q.a.', 'q.c...q...c.q.s.', 'q.c.g.q...c.q...']
    s = start(108, [
     dict(ch=O, sub=S1, bass=[(PULSB, B1, (.5, .8), .7)], p=[(VOID, .4, 0)], d=('tick', .9), i=(m1, .7), amb=.7, fill=False, x='r'),
     dict(ch=A, sub=S1, bass=[(PULSB, B1, (.8, 1.1), .75)], p=[(VOID, .45, 0)], a=[(SEQ, (0, 1, 2, 0, 2, 1), (0,), (.6, .9), .45, 4, 12)], l=[(GHOST, thin(mA), .4, 0)], d=('step', .9), i=(m1, .8), x='d'),
     dict(ch=A, sub=S1, bass=[(PULSB, B1, (.9, 1.3), .75)], p=[(VOID, .5, 0)], a=[(SEQ, (0, 1, 2, 0, 2, 1, 3, 1), (0,), (.9, 1.1), .45, 4, 12)], l=[(OLD, mA, .6, 0)], d=('step', 1.), i=(m1, .9), x='c'),
     dict(ch=B, sub=S1, bass=[(GRIND, B2, (.7, 1.1), .7)], p=[(VOID, .5, 0), (CHOIR, .4, 12)], a=[(SEQP, (0, 1, 2, 3, 1), (0, 1), (.8, 1.2), .42, 4, 0)], l=[(BLADE, mB, .6, 0)], d=('step', 1.), i=(m2, .8), x='cv'),
     dict(ch=O, sub=['0---------------'], p=[(GLASS, .4, 0), (CHOIR, .4, 0)], bass=[(REESE, ['0---------------'], (.5, 1.), .6)], a=[(NEEDLE, (0, None, 1, None, None, 2, None), (0,), (.7, 1.), .4, 4, 12)], l=[(GHOST, thin(mB), .6, 0)], d=('heart', .8), i=(m1, .9), amb=.8, fill=False, x='dr'),
     dict(ch=A, sub=S1, bass=[(PULSB, B1, (.6, 1.4), .8)], p=[(VOID, .5, 0)], a=[(SEQ, (0, None, 2, 1, None, 0, 3), (0,), (.6, 1.3), .5, 4, 12)], l=[(OLD, late(mA), .4, 0)], d=('four', .9), i=(m2, .8), x='d'),
     dict(ch=A, sub=S1, bass=[(GRIND, B1, (.8, 1.2), .72)], p=[(VOID, .5, 0)], a=[(SEQP, (0, 1, 2, 0, 2, 1, 3, 2), (0, 1), (.9, 1.3), .42, 4, 0)], l=[(BLADE, mA, .6, 0), (GHOST, mA, .3, 12)], d=(['four', 'step'], 1.), i=(m2, .9), x='c'),
     dict(ch=B, sub=S1, bass=[(GRIND, B2, (1., 1.4), .74)], p=[(VOID, .5, 0), (CHOIR, .5, 12)], a=[(SEQP, (0, 3, 1, 2, 4), (0, 1), (1.1, 1.5), .42, 4, 0)], l=[(BLADE, mB, .65, 0)], d=('step', 1.), i=(m2, 1.), x='cv'),
     dict(ch=O, sub=S1, bass=[(REESE, ['0-------0-------', '0-----------3-2-'], (.9, .5), .65)], p=[(WARM, .45, 0)], a=[(NEEDLE, (0, None, None, 2, None, 1, None, None, 3), (0,), (1., .6), .4, 4, 12)], d=('half', .85), i=(m1, 1.), amb=.8, x='d'),
     dict(ch=B, sub=S1, bass=[(PULSB, B2, (.6, 1.2), .75)], p=[(WARM, .5, 0)], a=[(SEQ, (0, 1, 2, 1), (0,), (.6, 1.1), .45, 4, 12)], l=[(OLD, thin(mB), .55, 0)], d=('half', .95), i=(m1, 1.), x='r'),
     dict(ch=A, sub=S1, bass=[(GRIND, B1, (1., 1.3), .74)], p=[(VOID, .5, 0), (CHOIR, .5, 12)], a=[(SEQP, (0, 2, 1, 3, 2, 4, 3, 1), (0, 1), (1., 1.5), .44, 4, 0)], l=[(BLADE, mA, .65, 0), (OLD, late(mA), .35, 12)], d=('step', 1.), i=(m2, 1.), x='dc'),
     dict(ch=O, sub=S1, bass=[(PULSB, B1, (1.1, .5), .72)], p=[(VOID, .45, 0)], a=[(SEQ, (0, 1, 2, 0, 2, 1), (0,), (1., .5), .42, 4, 12)], d=('step', .85), i=(m1, .7), fill=False, amb=.7)], 102, 'F#')
    atmosphere(s); finish(s, 'neon_abyss', True, dist=(2.6, .5), dyn=(.76, .84, .92, 1, .74, .86, .97, 1, .78, .86, 1, .82))

@song
def black_circuit():
    A = c8('Em Em Em F Em Em C B'); B = c8('C C Am Am F F B B'); O = ['Em']*8
    mA = 'E4:1.5 G4:.5 F4:2 | E4:3 B3:1 | E4:1.5 G4:.5 B4:2 | A4:3 F4:1 | E4:1.5 G4:.5 F#4:2 | G4:3 E4:1 | G4:2 E4:2 | D#4:4'; mB = 'G4:3 E4:1 | C5:4 | C5:2 B4:1 A4:1 | E4:4 | F4:2 A4:2 | C5:3 A4:1 | B4:4 | F#4:2 D#4:2'
    S1 = ['0---0---0---0---']; S2 = ['0-----0-0-----0-']; G1 = ['0.0.00.0.0.00.2.', '0.0.00.0.0.00.10', '0.0.00.0.0.00.2.', '0.0.00.0.0.32.05']; G2 = ['0010001000100032', '0010001000105020', '0010003000100020']; X1 = ['0..0..0.0..0..2.', '0..0..0.0..3..5.']
    m1 = ['..q...q...q...q.', '..q...qc..q...qa', '..q...q...q.g.q.', '..q...qc..q.s.q.']; m2 = ['c..cq..c..c.q.a.', 'c..cq..c..cGq...', 'c..cq..cp.c.q...', 'c..cv..c..c.qsc.']; m3 = ['b.......v.......', '....p.....g.....', 'b...........s...', '..a....G..w.....']
    s = start(120, [
     dict(ch=O, sub=S1, bass=[(GRIND, G1, (.45, .8), .72)], i=(m3, .8), amb=.7, d=('tick', .9), fill=False, x='r'),
     dict(ch=O, sub=S1, bass=[(GRIND, G1, (.7, 1.), .75)], p=[(VOID, .35, 0)], a=[(SEQ, (0, 0, 1, 0, 2, 0, 1), (0,), (.5, .8), .42, 4, 12)], d=('four', .95), i=(m1, .8), x='d'),
     dict(ch=A, sub=S1, bass=[(GRIND, G1, (.9, 1.2), .76)], p=[(VOID, .45, 0)], a=[(SEQ, (0, 0, 1, 0, 2, 0, 1), (0,), (.8, 1.1), .42, 4, 12)], l=[(OLD, mA, .55, 0)], d=('ebm', 1.), i=(m1, .9), x='c'),
     dict(ch=A, sub=S1, bass=[(GRIND, G2, (.9, 1.4), .76)], p=[(VOID, .45, 0)], a=[(SEQP, (0, 1, 2, 1, 3, 1, 2, 1), (0,), (.8, 1.2), .42, 4, 12)], l=[(BLADE, mA, .6, 0)], d=('ebm', 1.), i=(m2, .8), x='cv'),
     dict(ch=B, sub=S2, bass=[(STEEL, X1, (.8, 1.2), .7)], p=[(VOID, .5, 0), (CHOIR, .45, 12)], a=[(SEQP, (0, 2, 1, 3, 2), (0, 1), (.8, 1.3), .4, 4, 0)], l=[(BLADE, mB, .6, 0)], d=('step', 1.), i=(m2, .9), x='d'),
     dict(ch=O, sub=['0---------------'], bass=[(REESE, ['0-------------2-', '0-----------3-2-'], (.4, 1.), .7)], p=[(GLASS, .35, 0)], a=[(NEEDLE, (0, None, 2, None, 1, None, None), (0,), (.6, 1.), .4, 4, 12)], d=('heart', .9), i=(m3, 1.1), amb=.9, fill=False, x='d'),
     dict(ch=B, sub=S1, bass=[(REESE, ['0---0---0---0---'], (.8, 1.4), .65)], p=[(VOID, .45, 0), (CHOIR, .5, 0)], a=[(SEQ, (0, 1, 2, 3), (0, 1), (.5, 1.4), .45, 4, 12)], l=[(GHOST, thin(mB), .6, 12)], d=('half', .95), i=(m3, 1.1), x='rv'),
     dict(ch=A, sub=S1, bass=[(GRIND, G2, (1., 1.5), .78)], p=[(VOID, .45, 0)], stab=(['x.....x.........', '................'], .34), a=[(SEQP, (0, 1, 2, 1, 3, 1, 2, 4), (0, 1), (1., 1.4), .42, 4, 0)], d=('ebm', 1.), i=(m2, 1.), x='dc'),
     dict(ch=A, sub=S1, bass=[(GRIND, G1, (1.2, 1.6), .78)], p=[(VOID, .45, 0), (CHOIR, .5, 12)], stab=(['x.....x.........', '..........x.....'], .32), a=[(SEQP, (0, 3, 1, 2, 4, 2, 1), (0, 1), (1.1, 1.5), .42, 4, 0)], l=[(BLADE, mA, .65, 0), (GHOST, late(mA), .3, 12)], d=('ebm', 1.), i=(m2, 1.), x='c'),
     dict(ch=O, sub=S2, bass=[(STEEL, X1, (.5, .9), .7)], d=('war', .85), i=(m3, 1.2), a=[(NEEDLE, (0, None, None, 1, None, 2, None, None, None, 3, None), (0,), (.6, .9), .38, 4, 12)], amb=.8, x='d'),
     dict(ch=B, sub=S2, bass=[(STEEL, X1, (.9, 1.4), .72)], p=[(VOID, .5, 0)], a=[(SEQP, (0, 2, 1, 3, 2), (0, 1), (.8, 1.5), .4, 4, 0)], l=[(OLD, mB, .6, 0)], d=('step', 1.), i=(m2, .9), x='cr'),
     dict(ch=A, sub=S1, bass=[(GRIND, G2, (1.2, 1.7), .8)], p=[(VOID, .5, 0), (CHOIR, .55, 12)], stab=(['x.....x...x.....', 'x...............'], .34), a=[(SEQP, (0, 1, 2, 3, 4, 3, 2, 1), (0, 1), (1.2, 1.6), .42, 4, 0)], l=[(BLADE, mA, .7, 0), (BLADE, mA, .35, 12)], d=('ebm', 1.), i=(m2, 1.), x='dc'),
     dict(ch=O, sub=S1, bass=[(GRIND, G1, (1.4, .9), .76)], a=[(SEQ, (0, 0, 1, 0, 2, 0, 1), (0,), (1.2, .8), .42, 4, 12)], p=[(VOID, .4, 0)], d=('ebm', .95), i=(m1, 1.), x='c'),
     dict(ch=O, sub=S1, bass=[(GRIND, G1, (.9, .45), .72)], i=(m3, .9), amb=.7, d=('tick', .9), fill=False, x='d')], 103, 'E')
    atmosphere(s, .9, 1.2); finish(s, 'black_circuit', True, dist=(3.4, .6), duck=.55, levels=dict(industrial=-26.5, pads=-25), dyn=(.76, .84, .92, .97, 1, .74, .82, .97, 1, .8, .92, 1, .9, .78))

@song
def underground():
    A = c8('Am9 Fmaj7 Dm9 Em7 Am9 Fmaj7 Bbmaj7 E'); B = c8('Dm7 Am7 Fmaj7 C Dm7 Bbmaj7 Esus4 E'); O = c8('Am9 Am9 Fmaj7 Fmaj7 Am9 Am9 Dm9 Em7')
    mA = 'E4:2 G4:1 A4:1 | C5:3 A4:1 | F4:2 A4:1 E4:1 | G4:4 | E4:2 A4:1 B4:1 | C5:2 A4:2 | D5:3 A4:1 | G#4:4'; mB = 'A4:1 F4:1 D4:2 | E4:4 | A4:1 C5:1 E5:2 | D5:1 C5:1 G4:2 | F4:1 A4:1 D5:2 | D5:2 Bb4:2 | B4:2 A4:2 | G#4:3 E4:1'
    S1 = ['0---------0-----', '0-------------5-']; Bb = ['0-----..0---....', '0-----..0---5-3-']; far = ['................', '...........q....', '....p...........', '................', '......v.........']; tk = ['....q.......q...', '....q.....q.q...', '....q.......q..c', '....q...s...q...']
    dl = (0, None, 2, None, 1, None, 3, None)
    s = start(82, [
     dict(ch=O, sub=S1, p=[(WARM, .5, 0)], i=(far, 1.), amb=.7, a=[(NEEDLE, (0, None, None, 2, None, None), (0,), (.7, .9), .3, 2, 12)]),
     dict(ch=A, sub=S1, p=[(WARM, .45, 0), (KEYS, .4, 0)], l=[(OLD, thin(mA), .45, 0)], d=('heart', .7), fill=False, i=(tk, .7), a=[(NEEDLE, dl, (0,), (.8, 1.), .28, 2, 12)]),
     dict(ch=A, sub=S1, bass=[(PULSB, Bb, (.7, 1.), .65)], p=[(WARM, .45, 0), (KEYS, .4, 0)], l=[(OLD, mA, .6, 0)], d=('slow', .75), i=(tk, .8), a=[(SEQP, (0, 1, 2, 3), (0,), (.6, .8), .25, 2, 12)], x='c'),
     dict(ch=B, sub=S1, bass=[(PULSB, Bb, (.8, 1.1), .65)], p=[(WARM, .5, 0), (CHOIR, .35, 12)], l=[(GHOST, mB, .65, 0)], d=('slow', .8), i=(tk, .8), a=[(NEEDLE, dl, (0,), (.8, 1.1), .3, 4, 12)], x='v'),
     dict(ch=O, sub=S1, p=[(GLASS, .4, 0), (KEYS, .35, 0)], i=(far, 1.3), amb=.9, a=[(NEEDLE, (0, None, None, 1, None, 3, None), (0,), (1., .7), .32, 2, 12)], l=[(GHOST, 'E5:6 | -:4 | C5:6 | -:4 | B4:6 | -:2 A4:2 | F4:4 | G4:4', .5, 0)], x='d'),
     dict(ch=B, sub=S1, bass=[(REESE, ['0---------------', '0-------0-------'], (.5, .8), .5)], p=[(WARM, .5, 0)], l=[(OLD, thin(mB), .5, 0)], d=('heart', .8), fill=False, i=(tk, .8), a=[(SEQP, (0, 1, 2, 3, 2, 1), (0,), (.5, .9), .26, 2, 12)]),
     dict(ch=A, sub=S1, bass=[(PULSB, Bb, (.9, 1.2), .68)], p=[(WARM, .45, 0), (KEYS, .4, 0), (CHOIR, .35, 12)], l=[(OLD, mA, .6, 0), (GHOST, late(mA), .35, 12)], d=('walk', .75), i=(tk, .9), a=[(SEQP, (0, 2, 1, 3, 2), (0,), (.7, 1.), .26, 4, 12)], x='c'),
     dict(ch=B, sub=S1, bass=[(PULSB, Bb, (1.1, .8), .66)], p=[(WARM, .5, 0), (KEYS, .35, 0)], l=[(GHOST, mB, .65, 0), (OLD, thin(mB), .3, -12)], d=('walk', .75), i=(tk, .8), a=[(NEEDLE, dl, (0,), (1.1, .7), .3, 4, 12)], x='v'),
     dict(ch=O, sub=S1, p=[(WARM, .5, 0)], i=(far, 1.), amb=.8, d=('heart', .6), fill=False, a=[(NEEDLE, (0, None, None, 2, None, None), (0,), (.9, .6), .28, 2, 12)])], 104, 'A', 57)
    atmosphere(s, 1.2, .7, 12); finish(s, 'underground', False, dist=(1.6, .35), space=1.2, duck=.25, levels=dict(drums=-22, bass=-21, pads=-21.5, lead=-22, ambient=-28, arp=-27), dyn=(.78, .84, .94, 1, .78, .84, 1, .97, .8), target=-16)

@song
def dominion():
    A = c8('Fm Fm Fm Gb Fm Fm Db C'); B = c8('Bbm Bbm Fm Fm Gb Gb C C'); O = ['Fm']*8
    mA = 'F4:1 F4:.5 Ab4:.5 Gb4:1 F4:1 | C4:3 Eb4:1 | F4:1 F4:.5 Ab4:.5 C5:2 | Bb4:2 Gb4:2 | F4:1 F4:.5 Ab4:.5 Gb4:1 F4:1 | Ab4:3 F4:1 | F4:2 Ab4:2 | G4:2 E4:2'; mB = 'Db5:3 Bb4:1 | F4:4 | Ab4:2 C5:2 | Ab4:4 | Gb4:2 Bb4:2 | Db5:4 | C5:2 G4:2 | E4:2 G4:1 Bb4:1'
    S1 = ['0---0---0---0---']; S2 = ['0--00--00--00---']; G1 = ['0000100000002030', '0000100000105020', '0000100000002030', '0000100030201000']; G2 = ['0.00.00.0.00.010', '0.00.00.0.00.232']; G3 = ['0..00..00..00.2.', '0..00..00..00.10']
    m1 = ['c...q.c.a...q...', 'c...q.c.....q.cG', 'c...q.c.a...q..s', 'c...q.c...v.q.c.']; m2 = ['b.......a.......', '....g...b.......', 'b.....p.....G...', '..v.....b...s...']; st1 = ['x..x..x.........', '................', 'x..x..x.........', '..........x.x...']
    s = start(132, [
     dict(ch=O, sub=['0---------------'], bass=[(REESE, ['0-------------2-', '0---------------'], (.4, 1.), .7)], i=(m2, 1.2), d=('march', .8), amb=.9, x='dr', fill=False),
     dict(ch=O, sub=S1, bass=[(GRIND, G1, (.6, 1.), .76)], d=('four', .95), i=(m1, .8), p=[(VOID, .35, 0)], x='d'),
     dict(ch=A, sub=S1, bass=[(GRIND, G1, (.9, 1.3), .78)], stab=(st1, .36), p=[(VOID, .4, 0)], a=[(SEQ, (0, 0, 2, 0, 1, 0, 3, 0), (0,), (.6, 1.), .42, 4, 12)], d=('ebm', 1.), i=(m1, .9), x='c'),
     dict(ch=A, sub=S1, bass=[(GRIND, G1, (1.1, 1.5), .78)], p=[(VOID, .4, 0)], a=[(SEQ, (0, 0, 2, 0, 1, 0, 3, 0), (0, 1), (.9, 1.2), .42, 4, 0)], l=[(BLADE, mA, .65, 0)], d=('ebm', 1.), i=(m1, 1.), x='cv'),
     dict(ch=B, sub=S2, bass=[(GRIND, G3, (1., 1.4), .78)], p=[(VOID, .45, 0), (CHOIR, .55, 12)], a=[(SEQP, (0, 1, 2, 3, 2, 1), (0, 1), (.9, 1.3), .42, 4, 0)], l=[(BLADE, mB, .65, 0)], d=('war', 1.), i=(m1, .9), x='dc'),
     dict(ch=A, sub=S1, bass=[(GRIND, G2, (1.2, 1.6), .8)], stab=(st1, .36), p=[(CHOIR, .5, 0)], a=[(SEQP, (0, 2, 1, 3, 4, 3, 1, 2), (0, 1), (1.1, 1.4), .42, 4, 0)], d=('ebm', 1.), i=(m1, 1.), x='c'),
     dict(ch=O, sub=['0---------------'], bass=[(REESE, ['0-----------2---', '0-----------3-2-'], (.4, .8), .7)], p=[(GLASS, .35, 0)], d=('heart', 1.), i=(m2, 1.3), amb=1., fill=False, a=[(NEEDLE, (0, None, None, 1, None, None, 2, None), (0,), (.7, 1.), .4, 4, 12)], x='d'),
     dict(ch=B, sub=S1, bass=[(REESE, ['0---0---0---0---'], (.6, 1.5), .7)], p=[(VOID, .45, 0), (CHOIR, .55, 0)], l=[(GHOST, thin(mB), .6, 12)], d=('half', .95), i=(m2, 1.2), a=[(SEQ, (0, 1, 2, 3), (0, 1), (.5, 1.5), .44, 4, 0)], x='rv'),
     dict(ch=A, sub=S2, bass=[(GRIND, G3, (1.1, 1.5), .8)], stab=(st1, .36), p=[(VOID, .4, 0)], d=('war', 1.), i=(m1, 1.), l=[(BLADE, mA, .6, -12)], a=[(SEQ, (0, 2, 0, 1, 0, 3), (0, 1), (.9, 1.3), .42, 4, 0)], x='dc'),
     dict(ch=A, sub=S1, bass=[(GRIND, G1, (1.3, 1.7), .8)], p=[(VOID, .4, 0), (CHOIR, .55, 12)], stab=(st1, .3), a=[(SEQP, (0, 1, 2, 3, 4, 3, 2, 1), (0, 1), (1.2, 1.6), .42, 4, 0)], l=[(BLADE, mA, .7, 0), (OLD, mA, .35, 12)], d=('ebm', 1.), i=(m1, 1.), x='c'),
     dict(ch=O, sub=S1, bass=[(STEEL, G2, (.6, 1.1), .72)], d=('march', .95), i=(m2, 1.3), amb=.8, x='d'),
     dict(ch=B, sub=S1, bass=[(STEEL, G2, (.9, 1.4), .74)], p=[(VOID, .5, 0)], a=[(SEQP, (0, 3, 1, 2, 4), (0, 1), (.8, 1.5), .42, 4, 0)], l=[(OLD, mB, .6, 0)], d=('four', 1.), i=(m1, .9), x='cr'),
     dict(ch=A, sub=S2, bass=[(GRIND, G3, (1.3, 1.8), .82)], stab=(st1, .36), p=[(VOID, .45, 0), (CHOIR, .6, 12)], a=[(SEQP, (0, 1, 2, 3, 4, 5, 4, 2), (0, 1), (1.3, 1.7), .42, 4, 0)], l=[(BLADE, mA, .7, 0), (BLADE, mA, .4, 12)], d=('war', 1.), i=(m1, 1.1), x='dc'),
     dict(ch=B, sub=S2, bass=[(GRIND, G3, (1.5, 1.), .8)], p=[(VOID, .5, 0), (CHOIR, .55, 12)], a=[(SEQP, (0, 2, 4, 3, 1), (0, 1), (1.5, 1.), .42, 4, 0)], l=[(BLADE, mB, .7, 0)], d=('ebm', 1.), i=(m1, 1.), x='c'),
     dict(ch=O, sub=S1, bass=[(GRIND, G1, (1., .5), .76)], d=('four', .9), i=(m2, 1.), p=[(VOID, .35, 0)], fill=False, x='d')], 105, 'F')
    atmosphere(s, .8, 1.3); finish(s, 'dominion', True, dist=(4., .65), duck=.6, levels=dict(industrial=-26, bass=-17.5, drums=-16.5, pads=-24), dly=.5, dyn=(.78, .86, .94, .98, 1, .96, .74, .84, .97, 1, .82, .93, 1, 1, .84), target=-14)

@song
def final_protocol():
    A = c8('C#m C#m A B C#m C#m F#m G#'); B = c8('A B C#m E F#m A G# G#'); N = c8('C#m C#m D D C#m C#m G# G#'); O = ['C#m']*8
    mA = 'G#4:3 C#5:1 | E5:2 D#5:1 C#5:1 | C#5:3 A4:1 | B4:2 D#5:2 | E5:3 D#5:1 | C#5:2 G#4:2 | A4:1 C#5:1 F#5:2 | D#5:2 C5:2'; mB = 'C#5:2 E5:2 | D#5:3 B4:1 | C#5:2 G#4:2 | B4:4 | A4:2 C#5:2 | E5:3 C#5:1 | D#5:4 | C5:2 G#4:2'; mN = 'G#4:3 E4:1 | C#4:4 | A4:3 F#4:1 | D4:4 | E4:2 G#4:2 | C#5:4 | C5:3 D#5:1 | G#4:4'
    S0 = ['0---------------']; S1 = ['0---0---0---0---']; S2 = ['0--00--00--00---']; G1 = ['0.00.000.0.00.02', '0.00.000.0.00.31', '0.00.000.0.00.02', '0.00.000.0.35.32']; G2 = ['0000100000100020', '0000100000105030']; G3 = ['0..00..00..00.2.', '0..00..00..00.35']
    m1 = ['c...q.c.....q.a.', 'c...q.c...g.q...', 'c...q.c.....q.c.', 'c...q.c.p...q..s']; m2 = ['b...............', '......v.....g...', 'b.........p.....', '....G.......w...']; st = ['x-....x.........', '................', 'x.....x...x.....', '................']; big = ['X...............', '................']
    s = start(138, [
     dict(ch=O, sub=S0, p=[(CHOIR, .4, 0)], bass=[(REESE, S0, (.3, .7), .6)], i=(m2, 1.2), d=('heart', .9), amb=1., fill=False, x='d'),                                       # I  Erwachen
     dict(ch=N, sub=S0, p=[(VOID, .4, 0), (CHOIR, .5, 0)], bass=[(REESE, S0, (.6, 1.2), .65)], l=[(GHOST, mN, .6, 0)], i=(m2, 1.2), d=('march', .9), amb=.9, x='rv'),
     dict(ch=A, sub=S1, bass=[(GRIND, G1, (.7, 1.1), .76)], p=[(VOID, .45, 0)], a=[(SEQ, (0, 1, 2, 1), (0,), (.6, 1.), .42, 4, 12)], d=('four', .98), i=(m1, .8), x='d'),     # II Verfolgung
     dict(ch=A, sub=S1, bass=[(GRIND, G1, (1., 1.3), .78)], p=[(VOID, .45, 0)], a=[(SEQ, (0, 1, 2, 1, 3, 1, 2, 1), (0, 1), (.8, 1.2), .42, 4, 0)], l=[(BLADE, mA, .6, 0)], d=('ebm', 1.), i=(m1, .9), x='c'),
     dict(ch=B, sub=S1, bass=[(GRIND, G2, (1., 1.4), .78)], p=[(VOID, .5, 0), (CHOIR, .5, 12)], a=[(SEQP, (0, 1, 2, 3, 4, 3, 2, 1), (0, 1), (.9, 1.3), .42, 4, 0)], l=[(BLADE, mB, .65, 0)], d=('ebm', 1.), i=(m1, .9), x='cv'),
     dict(ch=N, sub=S2, bass=[(STEEL, G3, (.8, 1.3), .74)], stab=(st, .36), p=[(CHOIR, .5, 0)], a=[(SEQ, (0, 2, 0, 1, 0, 3, 0), (0,), (.8, 1.2), .42, 4, 12)], d=('war', 1.), i=(m1, 1.1), x='d'),
     dict(ch=O, sub=S0, p=[(GLASS, .35, 0), (CHOIR, .5, 0)], i=(m2, 1.3), amb=1., a=[(NEEDLE, (0, None, None, 2, None, None, 1, None, None, None), (0,), (.7, 1.), .4, 4, 12)], x='d'),       # III Stille
     dict(ch=B, sub=S0, p=[(VOID, .5, 0), (CHOIR, .55, 0)], l=[(GHOST, mB, .7, 0)], i=(m2, 1.1), d=('heart', .9), fill=False, a=[(NEEDLE, (0, None, 1, None, 2, None, 3, None), (0,), (.8, 1.1), .36, 4, 12)], amb=.9),
     dict(ch=N, sub=S1, bass=[(REESE, ['0---0---0---0---'], (.5, 1.6), .7)], p=[(VOID, .5, 0)], a=[(SEQ, (0, 1, 2, 3), (0, 1), (.5, 1.5), .45, 4, 0)], l=[(OLD, mN, .6, 0)], d=('march', 1.), i=(m1, 1.), x='rv'),          # IV Aufstieg
     dict(ch=A, sub=S1, bass=[(GRIND, G1, (1.1, 1.5), .8)], stab=(st, .36), p=[(VOID, .45, 0)], a=[(SEQP, (0, 1, 2, 3, 4, 3, 2, 1), (0, 1), (1.1, 1.4), .42, 4, 0)], d=('ebm', 1.), i=(m1, 1.), x='dc'),
     dict(ch=A, sub=S1, bass=[(GRIND, G2, (1.2, 1.6), .8)], p=[(VOID, .5, 0), (CHOIR, .55, 12)], a=[(SEQP, (0, 2, 1, 3, 2, 4, 3, 5), (0, 1), (1.1, 1.5), .42, 4, 0)], l=[(BLADE, mA, .68, 0), (OLD, mA, .35, 12)], d=('ebm', 1.), i=(m1, 1.), x='c'),
     dict(ch=N, sub=S2, bass=[(STEEL, G3, (1., 1.5), .76)], stab=(big, .4), p=[(CHOIR, .55, 0)], d=('war', 1.), i=(m1, 1.2), l=[(BLADE, mN, .6, -12)], x='dr'),
     dict(ch=B, sub=S0, p=[(VOID, .55, 0), (CHOIR, .6, 0)], stab=(big, .34), bass=[(REESE, S0, (.6, 1.4), .7)], l=[(GHOST, mB, .65, 12), (OLD, thin(mB), .4, 0)], d=('half', 1.), i=(m2, 1.2), x='dv'),
     dict(ch=A, sub=S2, bass=[(GRIND, G3, (1.3, 1.8), .82)], p=[(VOID, .5, 0), (CHOIR, .6, 12)], stab=(st, .34), a=[(SEQP, (0, 1, 2, 3, 4, 5, 4, 3), (0, 1), (1.3, 1.7), .42, 4, 0)], l=[(BLADE, mA, .72, 0), (BLADE, mA, .4, 12)], d=('war', 1.), i=(m1, 1.1), x='dc'),   # V Finale
     dict(ch=B, sub=S1, bass=[(GRIND, G2, (1.5, 1.9), .82)], p=[(VOID, .55, 0), (CHOIR, .6, 12)], a=[(SEQP, (0, 2, 4, 3, 5, 3, 4, 2), (0, 1), (1.4, 1.8), .42, 4, 0)], l=[(BLADE, mB, .72, 0), (BLADE, thin(mB), .4, 12)], d=('ebm', 1.), i=(m1, 1.1), x='c'),
     dict(ch=A, sub=S2, bass=[(GRIND, G3, (1.7, 1.2), .82)], p=[(VOID, .55, 0), (CHOIR, .6, 12)], stab=(st, .36), a=[(SEQP, (0, 1, 2, 3, 4, 5, 4, 3), (0, 1), (1.7, 1.2), .42, 4, 0)], l=[(BLADE, mA, .72, 0), (GHOST, late(mA), .35, 12)], d=('war', 1.), i=(m1, 1.1), x='dc'),
     dict(ch=N, sub=S0, p=[(VOID, .45, 0), (CHOIR, .5, 0)], bass=[(REESE, S0, (1.2, .4), .65)], i=(m2, 1.2), d=('heart', .9), fill=False, amb=1., l=[(GHOST, thin(mN), .5, 0)], x='d')], 106, 'C#')
    atmosphere(s, 1., 1.2); finish(s, 'final_protocol', True, dist=(3.8, .6), duck=.55, levels=dict(pads=-22, bass=-17.8, drums=-16.8, industrial=-26.5, lead=-22), dyn=(.7, .78, .88, .94, .97, .95, .7, .78, .88, .95, .97, .97, .86, 1, 1, 1, .74), target=-14)

@song
def beyond_machine():
    A = c8('Dm F C Gm Bb F Gm A'); B = c8('Bb C Dm F Gm Bb C C'); E = c8('Bb C Am Dm Bb C D D'); O = c8('Dm Dm Bb Bb Dm Dm Gm A')
    mA = 'D4:2 A4:2 | A4:3 C5:1 | G4:2 E4:2 | D5:3 Bb4:1 | D5:2 F5:2 | C5:3 A4:1 | Bb4:2 D5:2 | C#5:4'; mB = 'D5:3 F5:1 | E5:2 C5:2 | D5:2 A4:2 | C5:4 | Bb4:2 D5:2 | F5:3 D5:1 | E5:4 | G5:2 E5:2'; mE = 'F5:3 D5:1 | E5:3 G5:1 | E5:2 C5:2 | D5:4 | F5:2 D5:1 F5:1 | G5:3 E5:1 | F#5:4 | D5:2 A4:2'
    S1 = ['0-------0-----0-', '0-------0---5---']; G1 = ['0.0.0.0.0.0.0.1.', '0.0.0.010.0.5.3.']; m = ['q...q...q...q...', 'q...q...q.a.q...', 'q...q...q...q.s.', 'q...q...p...q...']; big = ['X.......x.......', 'X...............']
    s = start(100, [
     dict(ch=E, sub=S1, bass=[(GRIND, G1, (.9, 1.3), .7)], stab=(big, .34), p=[(VOID, .5, 0), (CHOIR, .6, 12)], l=[(BLADE, mE, .62, 0)], a=[(SEQP, (0, 1, 2, 3, 2, 1), (0, 1), (.8, 1.2), .4, 4, 0)], d=('step', 1.), i=(m, .7), x='dc'),
     dict(ch=A, sub=S1, bass=[(PULSB, G1, (.8, 1.1), .74)], p=[(WARM, .5, 0), (CHOIR, .45, 0)], l=[(OLD, mA, .62, 0)], a=[(SEQP, (0, 1, 2, 1), (0,), (.6, 1.), .38, 4, 12)], d=('step', .9), i=(m, .7), x='c'),
     dict(ch=O, sub=['0---------------'], p=[(WARM, .5, 0), (KEYS, .35, 0)], l=[(GHOST, 'A4:6 | -:2 F4:2 | D4:4 | F4:4 | A4:6 | -:2 D5:2 | Bb4:4 | A4:4', .6, 0)], a=[(NEEDLE, (0, None, 1, None, 2, None, 3, None), (0,), (.8, 1.), .34, 4, 12)], i=(m, .5), d=('heart', .8), fill=False, amb=.7, x='r'),
     dict(ch=B, sub=S1, bass=[(PULSB, G1, (.8, 1.4), .76)], p=[(VOID, .5, 0), (CHOIR, .5, 12)], l=[(OLD, mB, .62, 0)], a=[(SEQP, (0, 1, 2, 3, 1), (0, 1), (.8, 1.2), .4, 4, 0)], d=('walk', .95), i=(m, .7), x='c'),
     dict(ch=A, sub=S1, bass=[(GRIND, G1, (.9, 1.3), .72)], p=[(VOID, .5, 0)], l=[(BLADE, mA, .62, 0), (GHOST, mA, .35, 12)], a=[(SEQP, (0, 2, 1, 3, 2, 4), (0, 1), (1., 1.3), .4, 4, 0)], d=('four', .95), i=(m, .8), x='dv'),
     dict(ch=B, sub=S1, bass=[(GRIND, G1, (1.1, 1.4), .74)], p=[(VOID, .5, 0), (CHOIR, .55, 12)], stab=(big, .26), l=[(BLADE, mB, .66, 0)], a=[(SEQP, (0, 1, 2, 3, 4, 3, 2, 1), (0, 1), (1.1, 1.4), .4, 4, 0)], d=('four', 1.), i=(m, .8), x='c'),
     dict(ch=O, sub=['0---------------'], p=[(GLASS, .4, 0), (CHOIR, .45, 0)], l=[(GHOST, thin(mA), .55, 0)], i=(m, .5), amb=.8, a=[(NEEDLE, (0, None, None, 2, None, 1, None), (0,), (.9, .7), .34, 4, 12)], x='d'),
     dict(ch=A, sub=S1, bass=[(REESE, ['0-------0-------'], (.6, 1.2), .6)], p=[(WARM, .5, 0), (CHOIR, .5, 0)], l=[(OLD, mA, .6, 0)], d=('half', .95), i=(m, .7), a=[(SEQ, (0, 1, 2, 3), (0,), (.5, 1.3), .4, 4, 12)], x='r'),
     dict(ch=E, sub=S1, bass=[(GRIND, G1, (1.2, 1.5), .75)], stab=(big, .34), p=[(VOID, .55, 0), (CHOIR, .6, 12)], l=[(BLADE, mE, .68, 0), (OLD, mE, .4, -12)], a=[(SEQP, (0, 1, 2, 3, 4, 5, 4, 2), (0, 1), (1.2, 1.5), .4, 4, 0)], d=('step', 1.), i=(m, .9), x='dc'),
     dict(ch=B, sub=S1, bass=[(PULSB, G1, (1.2, .7), .74)], p=[(WARM, .5, 0), (CHOIR, .45, 0)], l=[(OLD, thin(mB), .55, 0)], a=[(SEQP, (0, 1, 2, 1), (0,), (1., .6), .38, 4, 12)], d=('walk', .85), i=(m, .6), x='c')], 107, 'D')
    atmosphere(s, .8, .7, 6); finish(s, 'beyond_machine', False, dist=(2.6, .5), space=1.1, duck=.42, levels=dict(lead=-21, pads=-22, ambient=-32), dyn=(1, .88, .76, .9, .95, 1, .74, .85, 1, .85))

@song
def silence():
    A = c8('Bbm Bbm Gbmaj7 Gbmaj7 Ebm7 Ebm7 Fsus4 F'); O = c8('Bbm9 Bbm9 Bbm9 Bbm9 Gbmaj7 Gbmaj7 Bbm Bbm')
    m = 'F4:4 | Db4:3 C4:1 | Bb3:4 | Db4:2 F4:2 | Gb4:4 | Eb4:2 Db4:2 | C4:4 | A3:4'; far = ['................', '......g.........', '................', '...........G....', '..p.............']
    s = start(60, [
     dict(ch=A, sub=['0---------------'], p=[(VOID, .5, 0)], l=[(GHOST, m, .65, 0)], i=(far, .9), amb=.7, x='d'),
     dict(ch=A, sub=['0---------------'], p=[(WARM, .5, 0), (CHOIR, .4, 0)], a=[(NEEDLE, (0, None, None, 2, None, None, 1, None), (0,), (.8, .6), .35, 2, 12)], l=[(OLD, thin(m), .5, 0)], i=(far, 1.), d=('heart', .55), fill=False, amb=.8),
     dict(ch=O, sub=['0---------------'], p=[(GLASS, .4, 0), (CHOIR, .4, 0)], l=[(GHOST, 'F5:6 | -:4 | C5:6 | -:4 | Bb4:6 | -:4 | Db5:6 | -:4', .5, 0)], i=(far, 1.2), amb=1.),
     dict(ch=A, sub=['0---------------'], p=[(VOID, .5, 0)], l=[(GHOST, late(m), .5, 0)], a=[(NEEDLE, (0, None, None, None, 1, None, None, None), (0,), (.6, .5), .3, 2, 12)], i=(far, 1.), amb=.9),
     dict(ch=A, sub=['0---------------'], p=[(WARM, .45, 0), (CHOIR, .35, 0)], l=[(OLD, thin(m), .4, -12)], i=(far, .9), amb=.9),
     dict(ch=O, sub=['0---------------'], p=[(VOID, .4, 0)], i=(far, .8), amb=1.)], 108, 'Bb', 55)
    atmosphere(s, 1.5, 1., 8); fd = [(0, 0), (.15, 1), (30, 1), (40, .75), (47.2, 0), (48, 0)]
    finish(s, 'silence', False, dist=(1.5, .3), space=1.4, duck=.1, levels=dict(pads=-20.5, lead=-22, industrial=-27, ambient=-26, drums=-25, sub=-22), target=-17, fade=fd)

@song
def infinite():
    A = ['Gm']*4+['Ebmaj7']*4; B = ['Cm']*4+['Dm']*4; H = ['Ab']*4+['Gm']*4; O = ['Gm']*8
    m1 = 'D4:4 | -:4 | Bb3:4 | C4:4 | G4:6 | -:2 F4:2 | D4:4 | -:4'; m2 = 'Eb4:4 | G4:4 | F4:2 Eb4:2 | C4:4 | F4:4 | A4:4 | D4:6 | -:2 C4:2'; m3 = 'C5:4 | Bb4:2 Ab4:2 | Eb4:4 | -:4 | D5:4 | C5:2 Bb4:2 | G4:4 | -:4'
    S1 = ['0-----0-----0---', '0-------0---0---']; P = ['0..0..0..0..0.0.', '0..0..0..0..0.3.', '0..0..0..0..0.0.', '0..0..0..0..7.5.']; R = ['0---------------']; U = ['0.0..0.0..0.0..0', '0.0..0.0..0.3..2']
    m = ['q.......q.......', 'q.....q.q...a...', 'q.......q....v..', 'q..p....q.......']; h = ['b...............', '......w.........', '..........p.....', '...g............']
    a5 = (0, 1, 2, 3, 1); a7 = (0, 2, 1, None, 3, 1, 2); a11 = (0, None, 1, 2, None, 0, 3, None, 2, 1, None); n9 = (0, None, None, 2, None, 1, None, None, 3)
    s = start(102, [
     dict(ch=O, sub=S1, p=[(VOID, .45, 0)], a=[(SEQ, a5, (0,), (.4, .8), .45, 4, 12)], i=(h, .9), amb=.9, x='v'),
     dict(ch=A, sub=S1, bass=[(PULSB, P, (.5, .9), .72)], p=[(VOID, .45, 0)], a=[(SEQ, a5, (0,), (.8, 1.1), .45, 4, 12)], d=('tick', 1.), i=(m, .8), fill=False),
     dict(ch=A, sub=S1, bass=[(PULSB, P, (.9, 1.2), .74)], p=[(VOID, .5, 0)], a=[(SEQ, a5, (0, 1), (1.1, .8), .42, 4, 0), (NEEDLE, n9, (0,), (.6, .9), .25, 4, 12)], l=[(GHOST, m1, .6, 0)], d=('walk', .85), i=(m, .9), x='c'),
     dict(ch=B, sub=S1, bass=[(PULSB, P, (1.2, .9), .74)], p=[(VOID, .5, 0), (CHOIR, .4, 12)], a=[(SEQP, a7, (0, 1), (.7, 1.2), .42, 4, 0)], l=[(OLD, m2, .55, 0)], d=('walk', .95), i=(m, .9), x='v'),
     dict(ch=H, sub=R, bass=[(REESE, R, (.4, 1.), .6)], p=[(GLASS, .4, 0), (CHOIR, .45, 0)], a=[(NEEDLE, n9, (0,), (.8, 1.1), .38, 4, 12)], l=[(GHOST, m3, .55, 0)], i=(h, 1.2), amb=1., d=('heart', .8), fill=False, x='d'),
     dict(ch=O, sub=S1, bass=[(REESE, R, (1., .5), .6)], p=[(VOID, .45, 0)], a=[(SEQ, a11, (0,), (.4, 1.2), .48, 4, 12)], i=(h, 1.1), amb=.9, d=('tick', 1.), fill=False, x='r'),
     dict(ch=A, sub=S1, bass=[(GRIND, U, (.6, 1.), .7)], p=[(VOID, .5, 0)], a=[(SEQ, a11, (0, 1), (1., 1.3), .44, 4, 0)], d=('step', .95), i=(m, 1.), x='d'),
     dict(ch=B, sub=S1, bass=[(GRIND, U, (1., 1.3), .72)], p=[(VOID, .5, 0), (CHOIR, .45, 12)], a=[(SEQP, a7, (0, 1), (1., 1.4), .42, 4, 0)], l=[(BLADE, m2, .55, 0)], d=('step', 1.), i=(m, 1.), x='c'),
     dict(ch=H, sub=S1, bass=[(GRIND, U, (1.3, .8), .72)], p=[(VOID, .5, 0), (CHOIR, .5, 12)], a=[(SEQP, a5, (0, 1), (1.4, 1.), .42, 4, 0), (NEEDLE, n9, (0,), (1., .7), .25, 4, 12)], l=[(BLADE, m3, .58, 0)], d=('step', 1.), i=(m, 1.), x='cv'),
     dict(ch=O, sub=R, p=[(WARM, .45, 0)], a=[(NEEDLE, a11, (0,), (.6, .9), .38, 4, 12)], i=(h, 1.3), amb=1.1, x='d'),
     dict(ch=B, sub=R, bass=[(REESE, R, (.4, .9), .6)], p=[(WARM, .5, 0), (CHOIR, .45, 0)], l=[(GHOST, m2, .6, 12)], a=[(SEQ, a7, (0,), (.4, .9), .42, 4, 12)], d=('half', .85), i=(h, 1.1), amb=.9, x='r'),
     dict(ch=A, sub=S1, bass=[(PULSB, P, (.8, 1.3), .76)], p=[(VOID, .5, 0)], a=[(SEQ, a5, (0, 1), (.9, 1.4), .42, 4, 0)], l=[(OLD, m1, .55, 0), (GHOST, late(m1), .3, 12)], d=('four', .95), i=(m, 1.), x='d'),
     dict(ch=H, sub=S1, bass=[(PULSB, P, (1.3, 1.5), .76)], p=[(VOID, .5, 0), (CHOIR, .5, 12)], a=[(SEQP, a11, (0, 1), (1.3, 1.6), .42, 4, 0)], l=[(BLADE, m3, .6, 0)], d=('four', 1.), i=(m, 1.), x='c'),
     dict(ch=A, sub=S1, bass=[(PULSB, P, (1.3, .7), .74)], p=[(VOID, .5, 0)], a=[(SEQP, a7, (0,), (1.3, .7), .42, 4, 12)], d=('walk', .9), i=(m, .9), fill=False, x='c'),
     dict(ch=O, sub=S1, p=[(VOID, .45, 0)], a=[(SEQ, a5, (0,), (.8, .4), .45, 4, 12)], i=(h, 1.), amb=.9, d=('tick', .8), fill=False)], 109, 'G')
    atmosphere(s, 1.2, 1., 14); finish(s, 'infinite', True, dist=(2.6, .5), space=1.2, duck=.42, levels=dict(ambient=-28.5, lead=-23.5, drums=-18.5), dyn=(.76, .82, .9, .97, .78, .78, .93, 1, .98, .74, .82, .95, 1, .88, .78), target=-15)

@song
def dead_future():
    A = c8('Ebm9 Bmaj7 Gb Db Ebm9 Bmaj7 Abm7 Bbsus4'); B = c8('Bmaj7 Db Ebm7 Gb Abm7 Bmaj7 Bb Bb'); O = c8('Ebm9 Ebm9 Bmaj7 Bmaj7 Ebm9 Ebm9 Abm7 Bb')
    mA = 'Bb4:2 Gb4:2 | Eb4:3 F4:1 | Db4:2 Bb4:2 | Ab4:4 | Bb4:2 Db5:2 | Eb5:3 Bb4:1 | B4:2 Ab4:2 | Bb4:2 Eb4:2'; mB = 'Eb5:3 Bb4:1 | Ab4:2 F4:2 | Gb4:2 Bb4:2 | Db5:4 | B4:2 Eb5:2 | Gb5:3 Eb5:1 | D5:2 F5:2 | D5:4'
    S1 = ['0---------------', '0---------0-----']; Bs = ['0-----..0-----..', '0-----..0---5---']; far = ['................', '......g.........', '................', '............p...']; tk = ['....q.......q...', '....q.......q.q.', '....q...s...q...']
    s = start(76, [
     dict(ch=O, sub=S1, p=[(WARM, .5, 0)], i=(far, 1.), amb=.8, l=[(OLD, 'Bb4:6 | -:4 | Eb4:6 | -:4 | Gb4:6 | -:2 F4:2 | Eb4:4 | D4:4', .45, 0)]),
     dict(ch=A, sub=S1, p=[(WARM, .5, 0), (KEYS, .42, 0)], l=[(OLD, mA, .6, 0)], i=(far, .9), a=[(NEEDLE, (0, None, 1, None, 2, None, 3, None), (0,), (.7, .9), .24, 2, 12)]),
     dict(ch=A, sub=S1, bass=[(PULSB, Bs, (.7, 1.), .62)], p=[(WARM, .5, 0), (KEYS, .4, 0)], l=[(GHOST, mA, .55, 0)], d=('slow', .7), i=(tk, .8), a=[(SEQP, (0, 1, 2, 3, 2, 1), (0,), (.6, .9), .26, 4, 12)], x='c'),
     dict(ch=B, sub=S1, bass=[(PULSB, Bs, (.9, 1.2), .64)], p=[(WARM, .55, 0), (CHOIR, .45, 0)], l=[(OLD, mB, .62, 0)], d=('slow', .8), i=(tk, .8), a=[(SEQP, (0, 2, 1, 3), (0,), (.8, 1.1), .26, 4, 12)], x='v'),
     dict(ch=O, sub=S1, p=[(GLASS, .4, 0), (CHOIR, .4, 0)], i=(far, 1.3), amb=1., a=[(NEEDLE, (0, None, None, 2, None, 1, None), (0,), (.9, .6), .3, 2, 12)], x='d'),
     dict(ch=B, sub=S1, bass=[(REESE, ['0---------------'], (.5, .9), .5)], p=[(WARM, .5, 0), (KEYS, .4, 0)], l=[(GHOST, thin(mB), .55, 0)], d=('heart', .7), fill=False, i=(far, 1.), x='r'),
     dict(ch=A, sub=S1, bass=[(PULSB, Bs, (1., 1.3), .66)], p=[(WARM, .5, 0), (KEYS, .35, 0), (CHOIR, .45, 12)], l=[(OLD, mA, .62, 0), (GHOST, late(mA), .35, 12)], d=('slow', .85), i=(tk, .9), a=[(SEQP, (0, 1, 2, 3, 4, 3, 2, 1), (0, 1), (.8, 1.1), .26, 4, 0)], x='dc'),
     dict(ch=O, sub=S1, p=[(WARM, .5, 0), (KEYS, .3, 0)], i=(far, 1.), amb=.8, l=[(GHOST, late(mA), .35, 0)], d=('heart', .55), fill=False)], 110, 'Eb', 57)
    atmosphere(s, 1.3, .7, 8); finish(s, 'dead_future', False, dist=(1.5, .3), space=1.25, duck=.25, levels=dict(drums=-22, bass=-21, pads=-21, lead=-21.5, ambient=-28.5, arp=-27.5), dyn=(.76, .86, .93, 1, .76, .84, 1, .8), target=-16)

# ------------------------------------------------------------------ Neue Stücke für 0.5.0
@song
def workshop():
    A = c8('Em Em Em Em C C B B'); B = c8('Am Am Em Em F F B B'); O = ['Em']*8
    mA = 'E4:3 G4:1 | F#4:4 | B3:3 D4:1 | E4:4 | G4:3 E4:1 | C4:4 | D#4:2 F#4:2 | B3:4'; mB = 'C4:2 E4:2 | A4:3 G4:1 | G4:2 E4:2 | B3:4 | A4:2 C5:2 | A4:3 F4:1 | F#4:4 | D#4:3 B3:1'
    S = ['0-----0-----0---', '0-----0---0-----']; G1 = ['0..0..0.0..0..0.', '0..0..0.0..0..2.', '0..0..0.0..0..0.', '0..0..0.0..3..5.']; X = ['0.0...0.0.0...0.', '0.0...0.0.0..32.']
    w1 = ['q.q.a...q.q.c...', 'q.q.a...q.q.c.v.', 'q.q.a...q.q.c...', 'q.q.a..sq.q.c..g']; w2 = ['a..ca..cq.c.a..s', 'a..ca..cq.c.v...', 'a..ca..cq.c.a..G', 'a..cp..cq.c.w...']; far = ['b.......q...q...', '....v.......s...', 'p.......q...q...', '......w.....g...']
    s = start(96, [
     dict(ch=O, sub=S, i=(far, 1.2), amb=.9, d=('tick', .8), fill=False, x='d'),
     dict(ch=O, sub=S, bass=[(STEEL, G1, (.5, .8), .66)], i=(w1, 1.), d=('heart', .9), fill=False, p=[(VOID, .3, 0)]),
     dict(ch=A, sub=S, bass=[(STEEL, G1, (.7, 1.), .68)], i=(w1, 1.1), d=('walk', .9), p=[(VOID, .4, 0)], a=[(SEQ, (0, 0, 1, 0, 2), (0,), (.5, .9), .42, 4, 12)], l=[(GHOST, thin(mA), .45, 0)], x='c'),
     dict(ch=A, sub=S, bass=[(GRIND, X, (.6, 1.), .68)], i=(w2, 1.), d=('walk', 1.), p=[(VOID, .4, 0)], a=[(SEQ, (0, 0, 1, 0, 2), (0,), (.8, 1.1), .42, 4, 12)], l=[(OLD, mA, .55, 0)], x='v'),
     dict(ch=B, sub=['0---------------'], bass=[(REESE, ['0---------------'], (.4, .9), .6)], i=(far, 1.3), amb=1., p=[(GLASS, .35, 0), (CHOIR, .4, 0)], a=[(NEEDLE, (0, None, 1, None, None, 2, None), (0,), (.7, 1.), .36, 4, 12)], l=[(GHOST, thin(mB), .5, 0)], x='d'),
     dict(ch=O, sub=S, bass=[(STEEL, G1, (.6, 1.2), .7)], i=(w2, 1.1), d=('step', .95), a=[(SEQP, (0, 1, 2, 1, 3, 1, 2), (0,), (.6, 1.1), .4, 4, 12)], x='r'),
     dict(ch=B, sub=S, bass=[(GRIND, X, (.9, 1.3), .7)], i=(w2, 1.1), d=('step', 1.), p=[(VOID, .45, 0), (CHOIR, .4, 12)], a=[(SEQP, (0, 1, 2, 1, 3, 1, 2), (0, 1), (.9, 1.2), .4, 4, 0)], l=[(OLD, mB, .55, 0)], x='dc'),
     dict(ch=A, sub=S, bass=[(STEEL, G1, (1.1, .7), .68)], i=(w1, 1.1), d=('walk', .95), p=[(VOID, .4, 0)], a=[(SEQ, (0, 0, 1, 0, 2), (0,), (1.1, .6), .42, 4, 12)], l=[(GHOST, late(mA), .4, 0)], x='c'),
     dict(ch=O, sub=S, i=(far, 1.2), bass=[(STEEL, G1, (.7, .5), .6)], amb=.9, d=('tick', .8), fill=False)], 111, 'E')
    atmosphere(s, .8, 1.4, 12); finish(s, 'workshop', False, dist=(2.8, .5), duck=.4, levels=dict(industrial=-23.5, drums=-20, bass=-19.5, ambient=-28), dyn=(.76, .84, .9, .96, .78, .9, 1, .92, .78), target=-16)

@song
def transmission():
    A = c8('Am9 Am9 Fmaj7 Fmaj7 Dm9 Dm9 Esus4 E'); O = c8('Am9 Am9 Am9 Am9 Bbmaj7 Bbmaj7 Am Am')
    m = 'E5:6 | -:2 C5:2 | A4:6 | -:4 | F4:4 | E4:4 | A4:4 | G#4:4'; n = 'E4:4 | -:2 A4:2 | D5:6 | -:4 | D5:4 | A4:4 | C5:4 | E4:4'
    far = ['................', '......g.........', '..........q.q...', '................', '..p.............', '.............G..']; S = ['0---------------']
    s = start(64, [
     dict(ch=O, sub=S, p=[(VOID, .45, 0)], i=(far, 1.1), amb=1.),
     dict(ch=A, sub=S, p=[(WARM, .45, 0)], i=(far, 1.), amb=.9, l=[(GHOST, m, .55, 0)], a=[(NEEDLE, (0, None, None, 2, None, None, None, 1), (0,), (.7, .9), .3, 2, 12)]),
     dict(ch=O, sub=S, p=[(GLASS, .4, 0), (CHOIR, .4, 0)], i=(far, 1.4), amb=1.1, l=[(GHOST, n, .5, 0)], a=[(NEEDLE, (0, None, 3, None, None, 1, None), (0,), (.9, .7), .32, 4, 12)], x='d'),
     dict(ch=A, sub=S, p=[(VOID, .45, 0), (CHOIR, .4, 12)], bass=[(REESE, ['0---------------'], (.4, .8), .45)], i=(far, 1.1), amb=.9, l=[(OLD, thin(m), .45, -12)], d=('heart', .55), fill=False, a=[(SEQP, (0, 1, 2, 3), (0,), (.4, .8), .22, 2, 12)]),
     dict(ch=A, sub=S, p=[(WARM, .45, 0)], i=(far, 1.2), amb=1., l=[(GHOST, late(m), .45, 0)], a=[(NEEDLE, (0, None, None, None, 2, None, None), (0,), (.8, .6), .28, 2, 12)]),
     dict(ch=O, sub=S, p=[(VOID, .4, 0)], i=(far, 1.1), amb=1.)], 112, 'A', 56)
    atmosphere(s, 1.8, .9, 12); finish(s, 'transmission', False, dist=(1.4, .3), space=1.4, duck=.12, levels=dict(pads=-21, lead=-23, industrial=-26, ambient=-25.5, drums=-25, sub=-24.5), target=-17.5)

@song
def market():
    A = c8('Dm Dm Bb Bb Gm Gm A A'); B = c8('Gm Gm Dm Dm Eb Eb A A'); O = c8('Dm Dm Dm Dm Eb Eb Dm Dm')
    mA = 'D4:3 F4:1 | A4:4 | D4:2 F4:2 | Bb4:3 A4:1 | G4:4 | Bb4:2 G4:2 | A4:4 | C#4:3 E4:1'; mB = 'Bb4:3 A4:1 | G4:4 | F4:2 A4:2 | D4:4 | Eb4:2 G4:2 | Bb4:4 | A4:3 G4:1 | C#4:2 E4:2'
    S = ['0-------0-------', '0-------0-----0-']; P = ['0-----0...0-..2.', '0-----0...0-..3.']; w = ['....c.......a...', '....c.....c.a...', '....c.......p...', '..v.c.......a..s']; far = ['b...............', '......s.........', '....p.......q...', '..........w.....']
    s = start(74, [
     dict(ch=O, sub=S, i=(far, 1.2), amb=.9, p=[(VOID, .4, 0)], d=('heart', .8), fill=False, x='d'),
     dict(ch=A, sub=S, bass=[(PULSB, P, (.5, .8), .66)], i=(w, .9), d=('half', .85), p=[(VOID, .45, 0)], l=[(GHOST, thin(mA), .45, 0)]),
     dict(ch=A, sub=S, bass=[(PULSB, P, (.7, 1.1), .68)], i=(w, 1.), d=('half', .95), p=[(VOID, .45, 0)], l=[(OLD, mA, .58, 0)], a=[(SEQP, (0, 2, 1, 3), (0,), (.5, .8), .28, 4, 12)], x='c'),
     dict(ch=B, sub=S, bass=[(GRIND, P, (.6, 1.), .64)], i=(w, 1.), d=('half', 1.), p=[(VOID, .45, 0), (CHOIR, .45, 12)], l=[(BLADE, mB, .5, 0)], a=[(SEQP, (0, 2, 1, 3, 2), (0,), (.7, 1.), .28, 4, 12)], x='dv'),
     dict(ch=O, sub=['0---------------'], i=(far, 1.4), amb=1., p=[(GLASS, .4, 0), (CHOIR, .4, 0)], a=[(NEEDLE, (0, None, None, 1, None, 2, None), (0,), (.9, .6), .32, 4, 12)], x='d'),
     dict(ch=B, sub=S, bass=[(PULSB, P, (.8, 1.1), .68)], i=(w, 1.), d=('slow', .95), p=[(WARM, .45, 0)], l=[(GHOST, mB, .5, 0), (OLD, thin(mB), .35, -12)], x='r'),
     dict(ch=A, sub=S, bass=[(PULSB, P, (1.1, .5), .66)], i=(w, .9), d=('half', .85), p=[(VOID, .45, 0)], l=[(OLD, late(mA), .45, 0)], a=[(SEQP, (0, 2, 1, 3), (0,), (.8, .4), .28, 4, 12)], x='c')], 113, 'D')
    atmosphere(s, 1.1, 1.1, 10); finish(s, 'market', False, dist=(2.2, .45), space=1.15, duck=.32, levels=dict(industrial=-25.5, drums=-20, bass=-19.5, ambient=-28), dyn=(.78, .86, .94, 1, .78, .94, .84), target=-16)

@song
def ghost():
    A = c8('G#m G#m E E C#m C#m D# D#'); B = c8('E F# G#m G#m C#m E D# D#'); N = c8('G#m G#m A A G#m G#m D# D#'); O = ['G#m']*8
    mA = 'D#4:2 G#4:2 | B4:3 A#4:1 | G#4:3 E4:1 | B4:4 | C#5:2 G#4:2 | E4:3 G#4:1 | F##4:4 | D#4:2 A#4:2'.replace('F##4', 'G4'); mB = 'B4:3 G#4:1 | A#4:3 C#5:1 | B4:2 G#4:2 | D#5:4 | C#5:3 E5:1 | B4:4 | A#4:2 G4:2 | D#4:4'
    S0 = ['0---------------']; S1 = ['0---0---0---0---']; S2 = ['0--00--00--00---']; G1 = ['0.00.0.00.00.0.2', '0.00.0.00.00.310']; G2 = ['0..00.0.0..00.2.', '0..00.0.0..0032.']
    m1 = ['..q...c...q.g...', '..q...c...q...a.', '..q...c...q.G...', '..q.v.c...q..s..']; m2 = ['b.......g.......', '....w...........', 'b.....p.....G...', '......s.....v...']; st = ['x.....x.........', '................']
    s = start(126, [
     dict(ch=O, sub=S0, p=[(CHOIR, .45, 0)], i=(m2, 1.3), amb=1.1, d=('heart', .9), fill=False, bass=[(REESE, S0, (.3, .8), .6)], x='d'),
     dict(ch=N, sub=S1, bass=[(PULSB, G1, (.6, 1.), .74)], p=[(VOID, .4, 0), (CHOIR, .4, 0)], i=(m1, .9), d=('four', .95), a=[(SEQ, (0, None, 1, 2, None, 0, 2), (0,), (.5, .9), .42, 4, 12)], x='r'),
     dict(ch=A, sub=S1, bass=[(GRIND, G1, (.8, 1.2), .76)], p=[(VOID, .45, 0)], i=(m1, 1.), d=('ebm', 1.), a=[(SEQ, (0, None, 1, 2, None, 0, 2), (0,), (.8, 1.1), .42, 4, 12)], l=[(GHOST, mA, .55, 0)], x='d'),
     dict(ch=A, sub=S1, bass=[(GRIND, G1, (1., 1.4), .76)], p=[(VOID, .45, 0), (CHOIR, .5, 12)], i=(m1, 1.), d=('ebm', 1.), a=[(SEQP, (0, 1, 2, 3, 1), (0, 1), (.9, 1.2), .42, 4, 0)], l=[(BLADE, mA, .6, 0)], x='c'),
     dict(ch=B, sub=S2, bass=[(GRIND, G2, (1., 1.4), .78)], p=[(VOID, .45, 0), (CHOIR, .5, 12)], i=(m1, 1.), d=('war', 1.), a=[(SEQP, (0, 2, 1, 3, 2, 4), (0, 1), (1., 1.3), .42, 4, 0)], l=[(BLADE, mB, .62, 0)], x='dc'),
     dict(ch=O, sub=S0, p=[(GLASS, .4, 0), (CHOIR, .55, 0)], i=(m2, 1.5), amb=1.2, a=[(NEEDLE, (0, None, None, 2, None, 1, None, None, 3), (0,), (.7, 1.), .4, 4, 12)], x='d'),
     dict(ch=N, sub=S1, bass=[(REESE, ['0---0---0---0---'], (.4, 1.4), .7)], p=[(VOID, .45, 0), (CHOIR, .5, 0)], i=(m2, 1.2), d=('half', .95), l=[(GHOST, thin(mB), .55, 12)], a=[(SEQ, (0, 1, 2), (0, 1), (.5, 1.3), .44, 4, 0)], x='rv'),
     dict(ch=A, sub=S2, bass=[(STEEL, G2, (.9, 1.3), .74)], stab=(st, .34), p=[(CHOIR, .5, 0)], i=(m1, 1.1), d=('war', 1.), a=[(SEQP, (0, 1, 2, 3, 1), (0, 1), (1., 1.4), .42, 4, 0)], l=[(OLD, mA, .5, 0)], x='dc'),
     dict(ch=B, sub=S1, bass=[(GRIND, G1, (1.2, 1.6), .8)], stab=(st, .3), p=[(VOID, .5, 0), (CHOIR, .6, 12)], i=(m1, 1.1), d=('ebm', 1.), a=[(SEQP, (0, 2, 1, 3, 2, 4), (0, 1), (1.2, 1.6), .42, 4, 0)], l=[(BLADE, mB, .68, 0), (GHOST, late(mB), .35, 12)], x='c'),
     dict(ch=N, sub=S1, bass=[(GRIND, G1, (1.4, .9), .78)], p=[(VOID, .45, 0), (CHOIR, .5, 0)], i=(m1, 1.), d=('ebm', 1.), a=[(SEQ, (0, None, 1, 2, None, 0, 2), (0,), (1.2, .8), .42, 4, 12)], x='c'),
     dict(ch=O, sub=S1, bass=[(PULSB, G1, (.9, .5), .72)], p=[(CHOIR, .4, 0)], i=(m2, 1.2), d=('four', .9), fill=False, amb=1., x='d')], 114, 'G#')
    atmosphere(s, 1.2, 1.2, 10); finish(s, 'ghost', True, dist=(3.4, .58), duck=.55, levels=dict(industrial=-26, bass=-17.8, drums=-16.8, pads=-23), dyn=(.76, .86, .94, .98, 1, .74, .84, .97, 1, .93, .8), target=-14.3)

@song
def beyond_system():
    A = c8('Fm Db Ab Eb Fm Db Bbm C'); B = c8('Db Eb Fm Ab Bbm Db C C'); O = c8('Fm9 Fm9 Dbmaj7 Dbmaj7 Fm9 Fm9 Bbm7 C')
    mA = 'C5:3 Ab4:1 | F4:4 | Eb4:2 C5:2 | Bb4:4 | C5:2 F5:2 | Db5:3 Ab4:1 | Bb4:2 Db5:2 | C5:4'; mB = 'F5:3 Db5:1 | Eb5:2 Bb4:2 | C5:2 Ab4:2 | Eb5:4 | Db5:2 F5:2 | Ab5:3 F5:1 | E5:4 | G5:2 E5:2'
    S = ['0-------0-------', '0-------0-----5-']; P = ['0.0.0.0.0.0.0.1.', '0.0.0.0.0.0.5.3.']; m = ['q.......q.......', 'q.......q...p...', 'q.......q.......', 'q...s...q.......']; big = ['X...............', '................']
    s = start(84, [
     dict(ch=O, sub=['0---------------'], p=[(VOID, .45, 0), (CHOIR, .35, 0)], amb=.9, i=(m, .5), a=[(NEEDLE, (0, None, 1, None, 2, None, 3, None), (0,), (.7, 1.), .3, 2, 12)], x='d'),
     dict(ch=A, sub=S, p=[(WARM, .5, 0), (CHOIR, .4, 0)], l=[(GHOST, mA, .6, 0)], i=(m, .6), d=('heart', .75), fill=False, a=[(NEEDLE, (0, None, 1, None, 2, None, 3, None), (0,), (.9, 1.), .28, 2, 12)], x='r'),
     dict(ch=A, sub=S, bass=[(PULSB, P, (.6, 1.1), .7)], p=[(WARM, .5, 0)], l=[(OLD, mA, .6, 0)], i=(m, .7), d=('slow', .9), a=[(SEQP, (0, 1, 2, 3, 2, 1), (0,), (.6, 1.), .36, 4, 12)], x='d'),
     dict(ch=B, sub=S, bass=[(PULSB, P, (.9, 1.3), .72)], p=[(VOID, .5, 0), (CHOIR, .5, 12)], l=[(BLADE, mB, .56, 0)], i=(m, .7), d=('walk', .95), a=[(SEQP, (0, 1, 2, 3, 2, 1), (0, 1), (.9, 1.2), .36, 4, 0)], x='c'),
     dict(ch=O, sub=['0---------------'], p=[(GLASS, .4, 0), (CHOIR, .5, 0)], l=[(GHOST, thin(mA), .5, 12)], i=(m, .7), amb=1., x='d'),
     dict(ch=B, sub=S, bass=[(REESE, ['0-------0-------'], (.5, 1.2), .6)], p=[(WARM, .5, 0), (CHOIR, .5, 0)], l=[(OLD, thin(mB), .5, 0)], d=('half', .9), i=(m, .7), a=[(SEQ, (0, 1, 2, 3), (0,), (.4, 1.2), .38, 4, 12)], x='r'),
     dict(ch=A, sub=S, bass=[(GRIND, P, (.9, 1.3), .68)], stab=(big, .3), p=[(VOID, .55, 0), (CHOIR, .6, 12)], l=[(BLADE, mA, .62, 0), (GHOST, mA, .35, 12)], i=(m, .8), d=('step', 1.), a=[(SEQP, (0, 1, 2, 3, 4, 3, 2, 1), (0, 1), (1.1, 1.4), .38, 4, 0)], x='dc'),
     dict(ch=O, sub=['0---------------'], p=[(WARM, .5, 0), (CHOIR, .35, 0)], l=[(GHOST, late(mA), .4, 0)], i=(m, .5), amb=.9, d=('heart', .6), fill=False, a=[(NEEDLE, (0, None, None, 2, None, None, 1, None), (0,), (.9, .6), .28, 2, 12)])], 115, 'F', 56)
    atmosphere(s, 1.1, .8, 8); finish(s, 'beyond_system', False, dist=(2.2, .45), space=1.3, duck=.35, levels=dict(pads=-21.5, lead=-21.5, drums=-20, bass=-20), dyn=(.76, .84, .92, .98, .76, .88, 1, .78), target=-15.5)

# ------------------------------------------------------------------ INFINITE SIGNAL (0.6.0): drei Stücke für den Endlosmodus
@song
def infinite_signal():
    # Hypnotisch: lange Akkordbögen, eine Sequenz mit 7 gegen 16, deren Filter über das ganze Stück atmet
    A = ['Bm']*4+['Gmaj7']*2+['Em7']*2; B = ['Em']*2+['G']*2+['A']*2+['F#sus4', 'F#']; H = ['Gmaj7']*4+['Bm']*4; O = ['Bm']*8
    mA = 'F#4:4 | -:2 D4:2 | E4:3 C#4:1 | B3:4 | D4:3 F#4:1 | B4:4 | A4:2 G4:2 | E4:4'; mB = 'G4:3 B4:1 | E5:4 | D5:2 B4:2 | G4:4 | E5:3 C#5:1 | A4:4 | B4:2 C#5:2 | A#4:4'; mH = 'B4:6 | -:2 A4:2 | F#4:4 | -:4 | D5:6 | -:2 C#5:2 | B4:4 | -:4'
    S = ['0-----0---------', '0-----0-----0---']; R = ['0---------------']; P = ['0..0..0.0..0..0.', '0..0..0.0..0..3.', '0..0..0.0..0..0.', '0..0..0.0..5..7.']; G1 = ['0.00..0.0.00..0.', '0.00..0.0.00..3.', '0.00..0.0.00..0.', '0.00..0.1.00..5.']
    far = ['................', '......p.........', '................', '...........w....', '..g.............']; m = ['q.....q...q.....', 'q.....q...q...a.', 'q.....q...q.....', 'q..v..q...q.....']; m2 = ['q...q.c...q.....', 'q...q.c...q.p...', 'q...q.c...q...s.', 'q...q.c.a.q.....']
    a7 = (0, 1, 2, 1, 3, 2, 1); a5 = (0, 2, 1, 3, None); n11 = (0, None, None, 2, None, None, None, 1, None, 3, None)
    s = start(96, [
     dict(ch=O, sub=R, p=[(VOID, .4, 0)], a=[(SEQ, a7, (0,), (.3, .6), .42, 4, 12)], i=(far, .9), amb=.9, fill=False, x='v'),
     dict(ch=A, sub=S, bass=[(REESE, R, (.3, .7), .5)], p=[(VOID, .45, 0)], a=[(SEQ, a7, (0,), (.6, .9), .42, 4, 12)], d=('heart', .85), i=(far, 1.), fill=False),
     dict(ch=A, sub=S, bass=[(PULSB, P, (.6, 1.), .72)], p=[(VOID, .45, 0)], a=[(SEQ, a7, (0,), (.9, 1.2), .42, 4, 12)], l=[(GHOST, mA, .55, 0)], d=('walk', .85), i=(m, .8), x='c'),
     dict(ch=B, sub=S, bass=[(PULSB, P, (1., 1.3), .74)], p=[(VOID, .5, 0), (CHOIR, .4, 12)], a=[(SEQP, a5, (0, 1), (.8, 1.1), .4, 4, 0)], l=[(OLD, mB, .55, 0)], d=('walk', .95), i=(m, .9), x='v'),
     dict(ch=H, sub=R, p=[(GLASS, .4, 0), (CHOIR, .45, 0)], a=[(NEEDLE, n11, (0,), (.7, 1.), .36, 4, 12)], l=[(GHOST, mH, .5, 0)], i=(far, 1.2), amb=1., x='d'),
     dict(ch=A, sub=S, bass=[(GRIND, G1, (.5, .9), .68)], p=[(VOID, .45, 0)], a=[(SEQ, a7, (0, 1), (.7, 1.3), .42, 4, 0), (NEEDLE, n11, (0,), (.6, .8), .22, 4, 12)], d=('step', .92), i=(m2, .9), x='d'),
     dict(ch=B, sub=S, bass=[(GRIND, G1, (.9, 1.3), .7)], p=[(VOID, .5, 0), (CHOIR, .45, 12)], a=[(SEQP, a5, (0, 1), (1., 1.4), .4, 4, 0)], l=[(BLADE, mB, .55, 0)], d=('step', 1.), i=(m2, 1.), x='cv'),
     dict(ch=A, sub=S, bass=[(GRIND, G1, (1.2, .8), .7)], p=[(WARM, .45, 0), (CHOIR, .45, 0)], a=[(SEQ, a7, (0, 1), (1.4, 1.), .42, 4, 0)], l=[(OLD, thin(mA), .5, 0), (GHOST, late(mA), .35, 12)], d=(['four', 'step'], .95), i=(m2, 1.), x='c'),
     dict(ch=H, sub=R, bass=[(REESE, R, (.8, .4), .55)], p=[(GLASS, .4, 0)], a=[(NEEDLE, n11, (0,), (1., .6), .36, 4, 12)], d=('heart', .75), i=(far, 1.2), amb=1., fill=False, x='d'),
     dict(ch=B, sub=S, bass=[(PULSB, P, (.7, 1.2), .72)], p=[(WARM, .5, 0)], a=[(SEQ, a7, (0,), (.5, 1.1), .42, 4, 12)], l=[(GHOST, mB, .5, 0)], d=('half', .9), i=(m, .9), x='r'),
     dict(ch=A, sub=S, bass=[(PULSB, P, (1.1, .6), .72)], p=[(VOID, .5, 0), (CHOIR, .35, 12)], a=[(SEQ, a7, (0,), (1.1, .5), .42, 4, 12)], l=[(OLD, thin(mA), .4, 0)], d=('walk', .85), i=(m, .8), fill=False)], 201, 'B')
    atmosphere(s, 1.2, .9, 10); finish(s, 'infinite_signal', True, dist=(2.4, .48), space=1.15, duck=.42, levels=dict(pads=-22.5, lead=-22, drums=-18.5), dyn=(.72, .78, .88, .95, .74, .9, 1, .98, .76, .88, .82), target=-15)

@song
def system_corruption():
    # Industriell: phrygische Halbtonreibung, Maschinen tragen den Takt, Aussetzer sitzen immer an denselben Stellen
    A = c8('Dm Dm Eb Dm Dm Dm Gm A'); B = c8('Bb Bb Gm Gm Eb Eb A A'); O = c8('Dm Dm Dm Dm Eb Eb Dm Dm')
    mA = 'D4:1 F4:1 Eb4:2 | D4:3 A3:1 | Eb4:1 G4:1 Bb4:2 | A4:4 | D4:1 F4:1 A4:2 | F4:3 D4:1 | Bb4:2 G4:2 | C#4:4'; mB = 'F4:3 D4:1 | Bb4:4 | D5:2 Bb4:2 | G4:4 | G4:2 Bb4:2 | Eb5:3 D5:1 | C#5:4 | E4:2 A4:2'
    S1 = ['0---0---0---0---']; S2 = ['0--0--0-0--0--0-']; G1 = ['0.0.0010.0.0.001', '0.0.0010.0.0.032', '0.0.0010.0.0.001', '0.0.0010.0.53.10']; G2 = ['000.000.00.0.010', '000.000.00.0.320']; X = ['0..0..0..0..0.1.', '0..0..0..0..3.5.']; R = ['0---------------']
    m1 = ['c.q.a.q.c.q...q.', 'c.q.a.q.c.qcg...', 'c.q.a.q.c.q...q.', 'c.q.a.q.p...G...']; m2 = ['b.....v.......q.', '....g.......c...', 'b.....w...p.....', '..c...c.....G.s.']; m3 = ['q.c.q.c.q.c.q.cs', 'q.c.q.c.b.......', 'q.c.q.c.q.c.q.ca', 'q.g.....q.c.G...']; st = ['x.....x.........', '................', 'x.....x.....x...', '................']
    s = start(126, [
     dict(ch=O, sub=R, i=(m2, 1.2), bass=[(REESE, R, (.3, .8), .6)], amb=1., d=('tick', .9), fill=False, x='d'),
     dict(ch=O, sub=S1, bass=[(STEEL, X, (.5, .9), .7)], i=(m1, 1.), d=('four', .92), p=[(VOID, .32, 0)], x='c'),
     dict(ch=A, sub=S1, bass=[(GRIND, G1, (.8, 1.2), .76)], i=(m1, 1.), d=('ebm', .98), p=[(VOID, .4, 0)], l=[(OLD, mA, .5, 0)], x='c'),
     dict(ch=A, sub=S1, bass=[(GRIND, G2, (1., 1.4), .76)], i=(m3, .95), stab=(st, .32), d=('ebm', 1.), a=[(SEQ, (0, 0, 1, None, 2, 0, None), (0,), (.6, 1.1), .4, 4, 12)], p=[(VOID, .4, 0)], x='cv'),
     dict(ch=B, sub=S2, bass=[(STEEL, X, (.9, 1.3), .72)], i=(m1, .9), d=('war', .95), p=[(VOID, .45, 0), (CHOIR, .5, 12)], l=[(BLADE, mB, .58, 0)], a=[(SEQP, (0, 1, 3, 2, 1), (0, 1), (.8, 1.2), .38, 4, 0)], x='d'),
     dict(ch=O, sub=R, i=(m2, 1.4), p=[(GLASS, .34, 0), (CHOIR, .4, 0)], amb=1., a=[(NEEDLE, (0, None, None, 1, None, None, None, 2, None), (0,), (.7, 1.), .36, 4, 12)], x='d'),
     dict(ch=O, sub=S1, bass=[(REESE, ['0---0---0---0---'], (.4, 1.4), .66)], i=(m3, 1.), d=('half', .95), a=[(SEQ, (0, 1, 2), (0, 1), (.4, 1.3), .42, 4, 0)], p=[(VOID, .4, 0)], x='rv'),
     dict(ch=A, sub=S1, bass=[(GRIND, G2, (1.2, 1.6), .8)], i=(m3, 1.05), stab=(st, .35), d=('ebm', 1.), p=[(VOID, .45, 0), (CHOIR, .5, 12)], l=[(BLADE, mA, .62, 0)], x='dc'),
     dict(ch=B, sub=S2, bass=[(GRIND, G1, (1.2, 1.5), .78)], i=(m1, 1.), d=('war', 1.), p=[(VOID, .5, 0)], a=[(SEQP, (0, 2, 1, 3, 4, 2), (0, 1), (1.1, 1.4), .4, 4, 0)], l=[(OLD, mB, .55, 0), (GHOST, thin(mB), .35, 12)], x='c'),
     dict(ch=O, sub=S1, bass=[(STEEL, X, (1., .6), .72)], i=(m2, 1.3), d=('march', .9), amb=.9, x='d'),
     dict(ch=A, sub=S1, bass=[(GRIND, G2, (1.3, 1.7), .8)], i=(m3, 1.1), stab=(st, .34), d=('ebm', 1.), p=[(VOID, .45, 0), (CHOIR, .55, 12)], l=[(BLADE, mA, .64, 0), (OLD, mA, .3, 12)], a=[(SEQ, (0, 0, 1, None, 2, 0, None), (0, 1), (1.1, 1.4), .4, 4, 0)], x='dc'),
     dict(ch=O, sub=S1, bass=[(GRIND, G1, (1., .5), .74)], i=(m1, 1.), d=('four', .9), p=[(VOID, .34, 0)], fill=False, x='v')], 202, 'D')
    atmosphere(s, .9, 1.3, 12); finish(s, 'system_corruption', True, dist=(3.8, .6), duck=.55, levels=dict(industrial=-24.5, bass=-17.8, drums=-17, pads=-24.5), dyn=(.74, .84, .93, .97, .98, .72, .86, 1, 1, .84, 1, .82), target=-14.3)

@song
def the_abyss():
    # Dunkler Ambient in einem einzigen langen Bogen: erst Druck, dann Puls, dann Maschine, zurück in die Tiefe
    O = ['Cm']*4+['Abmaj7']*4; A = c8('Cm Cm Abmaj7 Abmaj7 Fm7 Fm7 Gsus4 G'); B = c8('Fm Fm Db Db Ab Ab G G'); D = ['Cm']*2+['Dbmaj7']*2+['Cm']*4
    mA = 'G4:6 | -:2 Eb4:2 | C4:4 | -:4 | Ab4:6 | -:2 F4:2 | D4:4 | B3:4'; mB = 'C5:4 | Ab4:4 | F4:6 | -:2 Db4:2 | Eb4:4 | C4:4 | D4:4 | G4:4'; mD = 'C4:8 | -:4 | Db4:6 | -:2 F4:2 | G4:8 | -:4 | -:4 | -:4'
    R = ['0---------------']; P2 = ['0-------0-------', '0---------0-----']; far = ['................', 'b...............', '................', '.......w........', '................', '...p............']; mid = ['q...............', '......b.........', 'q.......q.......', '...v......p.....']; mach = ['q.......q.....c.', 'q...b...q.......', 'q.......q...a.c.', 'q..g....q.....w.']
    s = start(58, [
     dict(ch=O, sub=R, p=[(DRONE, .4, 0)], i=(far, 1.1), amb=1.2, x='d'),
     dict(ch=D, sub=R, p=[(DRONE, .4, 0), (VOID, .35, 0)], l=[(GHOST, mD, .5, 0)], i=(far, 1.2), amb=1.1),
     dict(ch=A, sub=R, p=[(VOID, .45, 0), (CHOIR, .4, 0)], l=[(GHOST, mA, .55, 0)], i=(mid, 1.), a=[(NEEDLE, (0, None, None, None, 2, None, None, 1, None, None), (0,), (.6, .8), .28, 2, 12)], amb=1., x='r'),
     dict(ch=A, sub=P2, p=[(VOID, .45, 0)], bass=[(REESE, R, (.3, .8), .5)], d=('heart', .7), i=(mid, 1.1), a=[(SEQ, (0, 1, 2, 1, 3), (0,), (.3, .7), .34, 4, 12)], fill=False, amb=1., x='d'),
     dict(ch=B, sub=P2, p=[(VOID, .5, 0), (CHOIR, .5, 12)], bass=[(PULSB, ['0.0.0.0.0.0.0.0.', '0.0.0.0.0.0.0.1.'], (.5, 1.), .62)], l=[(OLD, mB, .5, 0)], d=('slow', .85), i=(mach, 1.), a=[(SEQ, (0, 1, 2, 1, 3), (0,), (.7, 1.1), .36, 4, 12)], x='c'),
     dict(ch=A, sub=P2, p=[(VOID, .5, 0), (CHOIR, .55, 12)], bass=[(GRIND, ['0.0.0.010.0.0.0.', '0.0.0.010.0.3.1.'], (.7, 1.2), .64)], l=[(BLADE, thin(mA), .5, 0), (GHOST, mA, .4, 12)], d=('march', .9), i=(mach, 1.2), a=[(SEQP, (0, 1, 2, 3, 2), (0, 1), (.9, 1.3), .34, 4, 0)], x='dc'),
     dict(ch=D, sub=R, p=[(DRONE, .45, 0), (CHOIR, .5, 0)], i=(far, 1.5), l=[(GHOST, mD, .5, 12)], amb=1.3, x='d'),
     dict(ch=O, sub=R, p=[(DRONE, .4, 0), (GLASS, .28, 0)], i=(far, 1.2), amb=1.2, a=[(NEEDLE, (0, None, None, None, None, 1, None, None, None), (0,), (.6, .4), .24, 2, 12)])], 203, 'C', 52)
    atmosphere(s, 1.8, 1.3, 14); finish(s, 'the_abyss', False, dist=(2.2, .45), space=1.45, duck=.25, levels=dict(ambient=-25.5, pads=-21, industrial=-25, drums=-20.5, bass=-20.5, lead=-22.5, sub=-23), dyn=(.7, .74, .8, .87, .95, 1, .78, .7), target=-16.5)

if __name__ == '__main__':
    for n in sys.argv[1:] or SONGS: SONGS[n]()
