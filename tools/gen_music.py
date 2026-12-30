#!/usr/bin/env python3
"""Soundtrack von NOVA – Wild Deck: zehn eigene Kompositionen, komplett synthetisiert.
Aufruf: python3 tools/gen_music.py [Stück ...]   (braucht gcc, numpy, ffmpeg)
Harmonien, Melodien, Bass- und Schlagzeugfiguren stehen unten im Klartext. Es werden keine Samples verwendet."""
import ctypes, os, re, subprocess, sys, tempfile, wave
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, '../assets/audio/music'); os.makedirs(OUT, exist_ok=True)
SR = 44100
so = os.path.join(tempfile.gettempdir(), 'nova_synth.so')
subprocess.run(['gcc', '-O3', '-march=native', '-ffast-math', '-shared', '-fPIC', '-w', '-o', so, os.path.join(HERE, 'synth/synth.c'), '-lm'], check=True)
C = ctypes.CDLL(so); F = ctypes.c_float; D = ctypes.c_double; Lg = ctypes.c_long; FP = ctypes.POINTER(F)
NAMES = 'wave nosc detune spread sub noise a d s r cut env fd fs res key lfo lfod vib vibd drive pw glide vel pan drift fm fmr fmd'.split()
class Par(ctypes.Structure): _fields_ = [(n, F) for n in NAMES]
fp = lambda x: x.ctypes.data_as(FP)
BASE = dict(wave=0, nosc=1, detune=0, spread=0, sub=0, noise=0, a=.005, d=.3, s=.6, r=.2, cut=1200, env=1, fd=.3, fs=.3, res=.2, key=.3, lfo=.2, lfod=0, vib=5.2, vibd=0, drive=0, pw=.5, glide=0, vel=1, pan=0, drift=1, fm=0, fmr=1, fmd=.2)
def patch(**k): return {**BASE, **k}
PAD = patch(nosc=7, detune=16, spread=.95, a=1.1, d=2, s=.85, r=2.2, cut=620, env=1.3, fd=3, fs=.55, res=.12, lfo=.07, lfod=.55)
PADD = patch(nosc=5, detune=11, spread=.8, sub=.25, a=.9, d=2, s=.8, r=1.8, cut=330, env=1.2, fd=2.5, fs=.4, res=.3, lfo=.11, lfod=.7)
STR = patch(wave=1, nosc=4, detune=12, spread=.9, a=.35, d=1.5, s=.8, r=1.1, cut=1500, env=.6, fd=1.5, fs=.5, res=.1, pw=.4, lfo=.13, lfod=.3)
BRASS = patch(nosc=5, detune=13, spread=.7, a=.03, d=.7, s=.65, r=.35, cut=620, env=2.1, fd=.45, fs=.4, res=.2, drive=.2)
BASS = patch(nosc=2, detune=7, sub=.45, a=.002, d=.22, s=.55, r=.07, cut=170, env=2.7, fd=.13, fs=.12, res=.38, drive=.35, key=.2)
BASSR = patch(nosc=2, detune=5, sub=.4, a=.004, d=.5, s=.7, r=.12, cut=240, env=1.6, fd=.3, fs=.3, res=.2, drive=.25, key=.2)
BASSD = patch(nosc=3, detune=14, spread=.15, sub=.5, a=.002, d=.16, s=.6, r=.05, cut=230, env=3.1, fd=.1, fs=.16, res=.5, drive=1.0, key=.2)
ARP = patch(wave=1, nosc=2, detune=9, spread=.45, a=.002, d=.2, s=.12, r=.18, cut=620, env=2.4, fd=.13, fs=.1, res=.4, pw=.38)
ARPS = patch(nosc=2, detune=7, spread=.3, a=.002, d=.14, s=.1, r=.12, cut=480, env=2.8, fd=.09, fs=.08, res=.5)
BELL = patch(wave=2, nosc=3, detune=6, spread=.6, a=.002, d=.7, s=.0, r=.7, cut=2600, env=1.2, fd=.4, fs=.3, res=.1)
KEYS = patch(wave=1, nosc=3, detune=8, spread=.6, a=.006, d=.9, s=.25, r=.4, cut=800, env=1.7, fd=.5, fs=.25, res=.15, pw=.3)
LEAD = patch(nosc=3, detune=10, spread=.35, a=.018, d=.6, s=.75, r=.3, cut=1250, env=1.1, fd=.7, fs=.55, res=.25, vibd=.0055, glide=.06, drive=.3)
LEADP = patch(wave=1, nosc=2, detune=7, spread=.25, a=.03, d=.8, s=.7, r=.4, cut=1500, env=.8, fd=.8, fs=.5, res=.15, vibd=.005, glide=.05, pw=.3)
LEADD = patch(nosc=5, detune=18, spread=.5, sub=.3, a=.01, d=.5, s=.8, r=.2, cut=1500, env=1.6, fd=.4, fs=.5, res=.35, vibd=.004, glide=.07, drive=.9)
SOFT = patch(wave=2, nosc=3, detune=8, spread=.4, a=.06, d=1.2, s=.7, r=.8, cut=2200, env=.5, fd=1, fs=.6, res=.1, vibd=.006, glide=.09)

Q = {'': (0,4,7), 'm': (0,3,7), 'maj7': (0,4,7,11), 'm7': (0,3,7,10), '7': (0,4,7,10), 'add9': (0,4,7,14), 'm9': (0,3,7,10,14), 'maj9': (0,4,7,11,14), 'sus4': (0,5,7), 'sus2': (0,2,7), '5': (0,7,12), 'dim': (0,3,6)}
PC = {'C':0,'C#':1,'Db':1,'D':2,'D#':3,'Eb':3,'E':4,'F':5,'F#':6,'Gb':6,'G':7,'G#':8,'Ab':8,'A':9,'A#':10,'Bb':10,'B':11}
def chord(c): m = re.match(r'([A-G][#b]?)(.*)', c); return PC[m[1]], Q[m[2]]
def nn(s): m = re.match(r'([A-G][#b]?)(\d)', s); return PC[m[1]] + 12*(int(m[2])+1)
hz = lambda n: 440.0*2**((n-69)/12)
def voicings(ch, center=60):
    out, prev = [], None
    for c in ch:
        r, q = chord(c); best = None
        for o in range(-1, 3):
            for inv in range(len(q)):
                v = sorted((r+48+12*o+i) for i in q); v = sorted(v[inv:]+[x+12 for x in v[:inv]])
                if v[0] < center-12 or v[-1] > center+19: continue
                k = abs(np.mean(v)-center-3)*.35 + (sum(min(abs(x-y) for y in prev) for x in v) if prev else 0)
                if best is None or k < best[0]: best = (k, v)
        prev = best[1]; out.append(prev)
    return out

# ------------------------------------------------------------------ Schlagzeug (eigene Synthese)
rg = np.random.default_rng(1984)
def tt(d): return np.arange(int(SR*d))/SR
def hpn(n, fc): x = rg.standard_normal(n); X = np.fft.rfft(x); f = np.fft.rfftfreq(n, 1/SR); return np.fft.irfft(X*(1/(1+(fc/np.maximum(f, 1))**4)), n)
def bpn(n, lo, hi): x = rg.standard_normal(n); X = np.fft.rfft(x); f = np.fft.rfftfreq(n, 1/SR); return np.fft.irfft(X*(1/(1+(lo/np.maximum(f, 1))**4))/(1+(f/hi)**4), n)
def kick(p=48, dec=.2, click=.5): t = tt(.5); f = p+130*np.exp(-t/.022)+40*np.exp(-t/.006); x = np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t/dec)*np.minimum(1, t/.0008); x += click*hpn(len(t), 2500)*np.exp(-t/.004)*.35; return np.tanh(x*1.7)*.85*np.minimum(1, (.5-t)/.05)
def snare(tone=185, dec=.14): t = tt(.4); x = .55*np.sin(2*np.pi*np.cumsum(tone+90*np.exp(-t/.012))/SR)*np.exp(-t/.075)+.25*np.sin(2*np.pi*tone*1.78*t)*np.exp(-t/.05)+.62*bpn(len(t), 900, 8500)*np.exp(-t/dec); return np.tanh(x*1.5)
def clap(): t = tt(.35); e = sum(np.where(t >= o, np.exp(-(t-o)/.009), 0) for o in (0, .011, .023))*.6+np.where(t >= .03, np.exp(-(t-.03)/.09), 0); return bpn(len(t), 900, 5200)*e*.6
def metal(d, dec, hp=7000):
    t = tt(d); x = sum(np.sign(np.sin(2*np.pi*f*t)) for f in (263, 400, 421, 474, 587, 845))/6; X = np.fft.rfft(x+.6*rg.standard_normal(len(t))); f = np.fft.rfftfreq(len(t), 1/SR)
    return np.fft.irfft(X/(1+(hp/np.maximum(f, 1))**6), len(t))*np.exp(-t/dec)*np.minimum(1, (d-t)/.01)
def tom(f): t = tt(.55); return np.tanh((np.sin(2*np.pi*np.cumsum(f*(1+.9*np.exp(-t/.03)))/SR)*np.exp(-t/.17)+.12*bpn(len(t), 400, 4000)*np.exp(-t/.03))*1.5)*.8*np.minimum(1, (.55-t)/.05)
def crash(): return metal(2.2, .75, 4200)*.8
def riser(d): t = tt(d); return bpn(len(t), 700, 7000)*(t/d)**2.4*np.minimum(1, (d-t)/.02)
def impact(): t = tt(2.2); return np.tanh(np.sin(2*np.pi*np.cumsum(34+70*np.exp(-t/.09))/SR)*np.exp(-t/.6)*1.6)*.8+bpn(len(t), 200, 2500)*np.exp(-t/.25)*.25
def gated(x, hold=.24, wet=.9):
    """Klassische Gated-Reverb-Snare: dichter Raum, der nach 'hold' Sekunden abrupt schließt."""
    n = int(SR*.62); b = np.zeros((n*4, 2), np.float32); b[:len(x)] = x[:, None]; C.reverb(fp(b), Lg(len(b)), F(1.7), F(1.0), F(.62), F(.004)); w = b[:n]-0; w[:len(x)] -= x[:, None].astype(np.float32)
    t = tt(.62)[:n]; g = np.where(t < hold, 1, np.exp(-(t-hold)/.018)); y = w*g[:, None]*wet*2.2; y[:len(x)] += x[:, None]*.95; return y.astype(np.float32)
KIT = dict(k=kick(), K=kick(44, .26, .8), s=snare(), c=clap(), h=metal(.09, .022), H=metal(.3, .1), t=tom(150), T=tom(105), F=tom(74), r=metal(.12, .035, 5200))
GS = gated(KIT['s']); GSD = gated(snare(165, .17), .3, 1.1); GT = {k: gated(KIT[k], .3, .7) for k in 'tTF'}

STEMS = ['pads', 'bass', 'drums', 'arp', 'lead']
LEVEL = dict(pads=-22.5, bass=-18.5, drums=-17.5, arp=-25.0, lead=-21.5)
class Song:
    def __init__(s, bpm, bars, seed=1):
        s.b = 60/bpm; s.bars = bars; s.N = int(round(SR*s.b*4*bars)); s.st = {k: np.zeros((s.N, 2), np.float32) for k in STEMS}; s.kicks = []; s.last = {}; C.seed(ctypes.c_uint(seed)); s.send = np.zeros((s.N, 2), np.float32)
    def n(s, stem, p, bar, beat, dur, note, vel=1., pan=None, **k):
        q = {**p, **k}; q['vel'] = q['vel']*vel; q['pan'] = q['pan'] if pan is None else pan; t = (bar*4+beat)*s.b; f = hz(note); fr = s.last.get((stem, id(p)), 0); s.last[(stem, id(p))] = f
        C.note(fp(s.st[stem]), Lg(s.N), D(t), D(dur*s.b), D(f), D(fr), ctypes.byref(Par(**{n: float(q[n]) for n in NAMES})))
    def hit(s, x, bar, beat, g=1., pan=0., stem='drums'):
        t = (bar*4+beat)*s.b
        if x.ndim == 1: y = x.astype(np.float32).copy(); C.add(fp(s.st[stem]), Lg(s.N), fp(y), Lg(len(y)), D(t), F(g*1.414), F(pan))
        else: i = (int(t*SR)+np.arange(len(x))) % s.N; s.st[stem][i] += x*g
    def drums(s, bar, pat, g=1., sn=None):
        """pat: dict Zeichen -> 16 Schritte; Ziffern 1-9 = Anschlagstärke, x = voll"""
        for k, row in pat.items():
            row = row.replace(' ', '')
            for i, ch in enumerate(row):
                if ch == '.': continue
                v = 1. if ch == 'x' else int(ch)/9; beat = i*4/len(row)
                if k in 'kK': s.kicks.append((bar*4+beat)*s.b)
                hum = 1+rg.uniform(-.06, .06)
                if k == 'S': s.hit(sn if sn is not None else GS, bar, beat, .62*v*g*hum)
                elif k in 'tTF': s.hit(GT[k], bar, beat, .6*v*g, {'t': -.4, 'T': 0, 'F': .4}[k])
                else: s.hit(KIT[k], bar, beat, {'k': .95, 'K': 1., 's': .55, 'c': .5, 'h': .30, 'H': .30, 'r': .22}[k]*v*g*hum, {'h': .25, 'H': .25, 'r': -.35, 'c': -.1}.get(k, 0))
    def pad(s, p, bar, v, bars=1, vel=.5, stem='pads'):
        for i, n in enumerate(v): s.n(stem, p, bar, 0, 4*bars*.98, n, vel, (-.35, .3, -.15, .45, 0)[i % 5])
    def mel(s, p, bar, text, vel=.8, tr=0, stem='lead', echo=None):
        for bi, m in enumerate(text.split('|')):
            t = 0
            for tok in m.split():
                a, d = tok.split(':'); d = float(d)
                if a != '-': s.n(stem, p, bar+bi, t, d*.96, nn(a)+tr, vel*(1.06 if t == 0 else .94))
                t += d
    def arp(s, p, bar, v, pat, vel=.5, div=4, octs=(0,), pan=.5, gate=.85, stem='arp', cut=1.0, start=0):
        L = sum(([n+12*o for n in v] for o in octs), []); st = 4*div
        for i in range(st):
            k = pat[(i+start) % len(pat)]
            if k is None: continue
            s.n(stem, p, bar, i/div, gate/div, L[k % len(L)]+12*(k//len(L)), vel*(1.15 if i % div == 0 else .88), pan*np.sin((bar*st+i)*.9), cut=p['cut']*cut)
    def bassline(s, p, bar, root, row, vel=.8, div=4, cut=1.):
        """row: 16 Zeichen, 0 Grundton, 1 Oktave, 5 Quinte, 7 kleine Septime, 2 kl. Sekunde, 3 kl. Terz, - halten"""
        row = row.replace(' ', ''); iv = {'0': 0, '1': 12, '5': 7, '7': 10, '2': 1, '3': 3, '4': 5}; i = 0
        while i < len(row):
            if row[i] in '.-': i += 1; continue
            j = i+1
            while j < len(row) and row[j] == '-': j += 1
            s.n('bass', p, bar, i*4/len(row), (j-i)*4/len(row)*.92, root+iv[row[i]], vel*(1.1 if i % 4 == 0 else .92), cut=p['cut']*cut); i = j
    def curve(s, stem, pts):
        """Lautstärkeverlauf in Takten: [(Takt, Pegel), ...]"""
        x = np.interp(np.arange(s.bars*16)/16, [q[0] for q in pts], [q[1] for q in pts]).astype(np.float32); C.gain(fp(s.st[stem]), Lg(s.N), fp(x), Lg(len(x)))

ROOT = lambda c, o=2: (lambda r: r+12*(o+1) if r+12*(o+1) >= 28+12*(o-1)-0 else r+12*(o+2))(chord(c)[0])
def bassroot(c): r = chord(c)[0]+24; return r if r >= 33 else r+12     # A1 .. G#2, auch auf Handylautsprechern hörbar

def finish(s, name, tempo_delay=.75, dark=False, space=1.0, duck=.35, levels={}, arpdelay=.42, dyn=(.72, .85, 1, .92, .7, .95, 1, .9)):
    N = Lg(s.N); k = np.array(sorted(s.kicks), float)
    st = s.st
    C.tone(fp(st['pads']), N, F(140), F(-3), F(2.0), F(3200)); C.chorus(fp(st['pads']), N, F(.8), F(.45), F(1.)); C.reverb(fp(st['pads']), N, F(4.2*space), F(.95), F(.42), F(.03))
    C.tone(fp(st['bass']), N, F(48), F(-1.5), F(2.5), F(900)); C.tape(fp(st['bass']), N, F(.5), F(.75), F(0))
    C.tone(fp(st['arp']), N, F(200), F(-3), F(1.5), F(4000)); C.chorus(fp(st['arp']), N, F(.45), F(.6), F(.7)); C.delay(fp(st['arp']), N, D(tempo_delay*s.b), F(arpdelay), F(.5), F(.32)); C.reverb(fp(st['arp']), N, F(2.6*space), F(.4), F(.5), F(.02))
    C.tone(fp(st['lead']), N, F(180), F(-2), F(1.5 if not dark else .5), F(3500)); C.chorus(fp(st['lead']), N, F(.4), F(.5), F(.8)); C.delay(fp(st['lead']), N, D(tempo_delay*s.b), F(.38), F(.38), F(.28)); C.reverb(fp(st['lead']), N, F(3.4*space), F(.55), F(.46), F(.035))
    C.reverb(fp(st['drums']), N, F(1.1), F(.10), F(.5), F(.008)); C.tone(fp(st['drums']), N, F(42), F(-1.5), F(1.0), F(6000))
    if len(k):
        for q, d in (('pads', duck), ('bass', duck*.9), ('arp', duck*.5)): C.duck(fp(st[q]), N, k.ctypes.data_as(ctypes.POINTER(D)), Lg(len(k)), F(d), F(s.b*.3))
    for q in STEMS:
        x = st[q]; w = int(SR*.4); e = np.sqrt((x[:len(x)//w*w].reshape(-1, w*2)**2).mean(1)); act = e[e > e.max()*.18] if e.max() > 0 else e
        if len(act) == 0 or e.max() == 0: continue
        x *= 10**(({**LEVEL, **levels}[q])/20)/np.sqrt((act**2).mean())
        C.tape(fp(x), N, F(.22), F(.86), F(.35 if q in ('pads', 'lead', 'arp') else 0)); x *= 10**(({**LEVEL, **levels}[q])/20)/max(1e-9, np.sqrt(np.mean((lambda e: e[e > e.max()*.18]**2)(np.sqrt((x[:len(x)//w*w].reshape(-1, w*2)**2).mean(1))))))
    # Dramaturgie: Abschnitte zu 8 Takten atmen in der Lautstärke, das Schlagzeug weniger als der Rest
    x = np.interp(np.arange(s.bars*4)/4, sum(([i*8+.5, i*8+7.5] for i in range(s.bars//8)), []), sum(([dyn[i % len(dyn)]]*2 for i in range(s.bars//8)), [])).astype(np.float32)
    for q in STEMS: y = np.sqrt(x).astype(np.float32) if q == 'drums' else x; C.gain(fp(st[q]), N, fp(y), Lg(len(y)))
    mix = sum(st.values()); pk = np.percentile(np.abs(mix), 99.97); g = .66/pk
    for q in STEMS: st[q] *= g
    return g

def write(x, path, q):
    x = np.clip(x, -1, 1); y = (x*32767).astype('<i2'); p = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 's16le', '-ar', str(SR), '-ac', '2', '-i', '-', '-c:a', 'libvorbis', '-q:a', str(q), path], stdin=subprocess.PIPE); p.communicate(y.tobytes())
def export(s, name, stems):
    if stems:
        for q, ql in (('pads', 1), ('bass', 0), ('drums', 2), ('arp', 1), ('lead', 1)):
            C.limiter(fp(s.st[q]), Lg(s.N), F(.92)); write(s.st[q], f'{OUT}/{name}_{q}.ogg', ql)
    m = sum(s.st.values()); C.limiter(fp(m), Lg(s.N), F(.93))
    if not stems: write(m, f'{OUT}/{name}.ogg', 3)
    y = (np.clip(m, -1, 1)*32767).astype('<i2')
    with wave.open(f'/tmp/mix_{name}.wav', 'wb') as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(y.tobytes())
    print(name, f'{s.N/SR:.0f} s')

SONGS = {}
def song(f): SONGS[f.__name__] = f; return f
UP = (0, 1, 2, 3); FILL = dict(k='x.....x.........', S='....x...........', t='........x.x.....', T='............x...', F='..............x.')

@song
def power_on():
    s = Song(80, 40, 3); A = ['Dm9', 'Bbmaj7', 'Fadd9', 'C', 'Dm9', 'Bbmaj7', 'Gm7', 'Csus4']; Bp = ['Bbmaj7', 'C', 'Am7', 'Dm', 'Bbmaj7', 'C', 'Fadd9', 'C']
    ch = A+A+Bp+A+Bp; v = voicings(ch)
    mA = 'A5:3 G5:1 | F5:2 D5:2 | C5:3 F5:1 | G5:4 | A5:3 C6:1 | D6:2 A5:2 | Bb5:2 A5:1 G5:1 | G5:4'; mB = 'D5:1 F5:1 Bb5:2 | A5:1 G5:1 E5:2 | C5:1 E5:1 A5:2 | F5:4 | D5:1 F5:1 Bb5:2 | C6:2 G5:2 | A5:4 | G5:3 -:1'
    for b, c in enumerate(ch):
        s.pad(PAD, b, v[b]); r = bassroot(c)
        if b >= 4: s.bassline(BASSR, b, r, '0-------------5-' if b % 2 else '0-----------0---', .7)
        if b >= 8 or b < 2: s.arp(BELL, b, [n+12 for n in v[b]], (0, 2, 1, 3, 2, 1, 3, 2), .34, 2, pan=.7)
        if b >= 16: s.drums(b, dict(k='x.........x.....', S='....x.......x...', h='6.4.6.4.6.4.6.45'), .8); s.arp(ARP, b, v[b], (0, 1, 2, 3, 2, 1), .3, 4, pan=.6, cut=.7+.3*np.sin(b*.4))
        if b in (15, 23, 31): s.drums(b, dict(t='........x.......', T='..........x.....', F='............x.x.'), .8)
        if b in (16, 24, 32): s.hit(crash(), b, 0, .22)
    s.mel(SOFT, 8, mA, .7); s.mel(LEADP, 16, mB, .75); s.mel(LEADP, 24, mA, .75); s.mel(SOFT, 24, mA, .35, -12); s.mel(LEAD, 32, mB, .7); s.mel(SOFT, 32, mB, .4, 12)
    s.curve('drums', [(0, 1), (36, 1), (39.5, .0), (39.9, 1)]); finish(s, 'power_on', levels=dict(drums=-20, lead=-20.5)); export(s, 'power_on', False)

@song
def highway():
    s = Song(100, 64, 5); A = ['Am', 'F', 'C', 'G']*2; A[7] = 'E'; Bp = ['F', 'G', 'Am', 'C', 'F', 'G', 'E', 'E']; Br = ['Am9'.replace('9', '7'), 'Am7', 'Fmaj7', 'Fmaj7', 'Dm7', 'Dm7', 'E', 'E']
    ch = A+A+Bp+A+Br+A+Bp+A; v = voicings(ch)
    mA = 'E5:3 D5:1 | C5:2 A4:1 C5:1 | G4:3 C5:1 | D5:3 B4:1 | E5:3 G5:1 | A5:2 G5:1 F5:1 | E5:3 C5:1 | B4:3 G#4:1'; mB = 'A5:1.5 G5:.5 A5:1 C6:1 | B5:3 G5:1 | A5:1.5 E5:.5 A5:2 | G5:3 E5:1 | F5:1.5 E5:.5 F5:1 A5:1 | G5:2 B5:2 | G#5:4 | B5:2 G#5:1 E5:1'
    for b, c in enumerate(ch):
        sec = b//8; r = bassroot(c); s.pad(PAD, b, v[b], vel=.5)
        s.bassline(BASS, b, r, ('0.0.0.0.0.0.0.1.', '0.0.01.00.0.0151')[b % 2] if sec != 4 else '0-------0-----0-', .8, cut=.8+.5*(sec in (2, 6))+.15*np.sin(b*.39))
        s.arp(ARP, b, [n+12 for n in v[b]], ((0, 1, 2, 0, 1, 2, 1, 2), (0, 2, 1, 2), (2, 1, 0, 1, 2, 3, 2, 1))[sec % 3], .45, 4, pan=.65, cut=(.65, .8, 1.2, .9, .55, .9, 1.3, 1.)[sec])
        if sec == 4: s.drums(b, dict(k='x.......x.......', h='4...4...4...4...'), .8)
        elif b % 8 == 7: s.drums(b, {**FILL, 'h': '8.5.8.5.........'})
        else: s.drums(b, dict(k='x...x...x...x...' if sec not in (0, 1) else 'x.......x.......', S='....x.......x...', h='..8...8...8...8.', r='6464646464646464' if sec in (2, 5, 6) else '................'))
        if b % 16 == 0: s.hit(crash(), b, 0, .25)
        if b % 16 == 15: s.hit(riser(s.b*4), b, 0, .16)
    s.mel(LEAD, 8, mA, .7); s.mel(LEAD, 16, mB, .75); s.mel(LEADP, 24, mA, .6); s.mel(SOFT, 32, 'E5:4 | G5:4 | A5:6 | -:2 C6:2 | A5:4 | F5:4 | E5:4 | G#5:4', .6); s.mel(LEAD, 40, mA, .7); s.mel(LEAD, 48, mB, .75); s.mel(LEADP, 48, mB, .4, 12); s.mel(SOFT, 56, mA, .5, 12)
    finish(s, 'highway'); export(s, 'highway', True)

@song
def midnight():
    s = Song(104, 64, 7); A = ['Em', 'Em', 'C', 'D', 'Em', 'Em', 'F', 'B']; Bp = ['Am', 'Am', 'Em', 'Em', 'C', 'D', 'F', 'B']
    ch = A+A+Bp+A+A+Bp+A+A; v = voicings(ch, 57)
    mA = 'B4:4 | -:2 D5:1 E5:1 | G5:3 F#5:1 | D5:4 | B4:4 | -:2 E5:1 G5:1 | A5:2 F5:2 | D#5:4'; mB = 'A5:3 G5:1 | E5:2 C5:2 | B4:3 E5:1 | G5:4 | E5:1 G5:1 C6:2 | A5:2 F#5:2 | A5:3 F5:1 | F#5:2 D#5:2'
    for b, c in enumerate(ch):
        sec = b//8; r = bassroot(c); s.pad(PADD, b, v[b], vel=.55)
        if sec in (2, 5, 7): s.pad(STR, b, [n+12 for n in v[b]], vel=.22)
        s.bassline(BASS, b, r, ('00.00.00.00.0.07', '00.00.00.0010.32')[b % 2], .8, cut=.7+.25*sec/7+.2*np.sin(b*.3))
        s.arp(ARPS, b, [n+12 for n in v[b]], (0, None, 1, 2, None, 0, 2, 1, None, 2, 0, 1), .5, 4, octs=(0, 1) if sec % 2 else (0,), pan=.75, cut=.6+.12*sec, start=b*4)
        if sec == 0: s.drums(b, dict(k='x.....x...x.....', h='..5...5...5...5.'), .9)
        elif sec == 4: s.drums(b, dict(K='x...............', S='........x.......', h='5.353.355.353.35'), .9, GSD)
        elif b % 8 == 7: s.drums(b, dict(k='x..x......x.....', S='....x...........', t='........xx......', T='..........xx....', F='............x.xx', h='8.5.8.5.........'))
        else: s.drums(b, dict(k='x..x..x...x..x..' if b % 2 else 'x.....x...x.....', S='....x.......x..3', h='8353835383538353'), 1, GSD if sec > 4 else None)
        if b % 16 == 0: s.hit(impact(), b, 0, .3)
    s.mel(LEADP, 8, mA, .6); s.mel(LEAD, 16, mB, .7); s.mel(SOFT, 32, mA, .6, 12); s.mel(LEAD, 40, mB, .75); s.mel(LEADD, 48, mA, .45); s.mel(LEAD, 56, mA, .6); s.mel(LEADP, 56, mA, .4, 12)
    finish(s, 'midnight', dark=True, duck=.4, levels=dict(pads=-22, arp=-24)); export(s, 'midnight', True)

@song
def coin():
    s = Song(92, 48, 9); A = ['Fmaj7', 'Em7', 'Dm7', 'Cmaj7', 'Fmaj7', 'G', 'Em7', 'Am7']; Bp = ['Dm7', 'G', 'Cmaj7', 'Am7', 'Dm7', 'Em7', 'Fmaj7', 'G']
    ch = A+A+Bp+A+Bp+A; v = voicings(ch, 62)
    mA = 'A5:1 C6:1 A5:1 G5:1 | E5:2.5 G5:.5 B5:1 | A5:1.5 F5:.5 D5:2 | E5:4 | A5:1 C6:1 E6:1 C6:1 | D6:2 B5:2 | G5:1.5 E5:.5 B5:2 | C6:4'; mB = 'F5:1 A5:1 C6:1 A5:1 | B5:2 G5:2 | E5:1.5 G5:.5 B5:2 | C6:2 A5:2 | F5:1 A5:1 D6:1 C6:1 | B5:2 G5:2 | A5:3 C6:1 | B5:4'
    for b, c in enumerate(ch):
        sec = b//8; r = bassroot(c)
        for i, (bt, d) in enumerate(((0, 1.4), (1.5, .9), (2.5, 1.3))): [s.n('pads', KEYS, b, bt, d, n, .42*(1 if i == 0 else .75), (-.4, .35, -.15, .5)[j % 4]) for j, n in enumerate(v[b])]
        s.pad(PAD, b, v[b][:3], vel=.25); s.bassline(BASSR, b, r, ('0---..0-0--.5-7.', '0---..0-0---1-5.')[b % 2], .75)
        if sec: s.drums(b, dict(k='x.....x.x.......' if b % 2 else 'x.......x.x.....', c='....8.......8...', s='....3.......3...', h='7.474.747.474.74'), .75)
        if b % 8 == 7: s.drums(b, dict(t='............x...', T='.............x..', F='..............x.'), .5)
        if sec % 2 or sec == 4: s.arp(BELL, b, [n+12 for n in v[b]], (0, 1, 2, 3, None, 2, None, 1), .3, 4, pan=.8)
        if b % 4 == 3: [s.n('arp', patch(wave=1, a=.001, d=.05, s=.3, r=.04, cut=5000, env=0, res=0), b, 3+i*.125, .11, v[b][0]+24+k, .10, .4*(-1)**i) for i, k in enumerate((0, 4, 7, 12, 16, 19))]
    s.mel(LEADP, 8, mA, .62); s.mel(SOFT, 16, mB, .7); s.mel(LEADP, 24, mA, .6); s.mel(BELL, 24, mA, .35, 12); s.mel(LEADP, 32, mB, .62); s.mel(SOFT, 40, mA, .6)
    finish(s, 'coin', levels=dict(drums=-20.5, pads=-20.5, arp=-26), duck=.2, space=.8); export(s, 'coin', False)

@song
def overload():
    s = Song(118, 64, 11); A = ['Dm', 'Dm', 'Eb', 'Dm', 'Dm', 'Bb', 'Gm', 'A']; Bp = ['Bb', 'Bb', 'Gm', 'Gm', 'Eb', 'Eb', 'A', 'A']
    ch = A+A+Bp+A+A+Bp+A+A; v = voicings(ch, 55)
    for b, c in enumerate(ch):
        sec = b//8; r = bassroot(c); half = sec == 4
        s.pad(PADD, b, v[b], vel=.5); s.bassline(BASSD, b, r, ('0010001000100020', '0010001000103132', '0010007000100050')[(b+sec) % 3] if not half else '0---------------', .8, cut=.75+.1*sec+.25*np.sin(b*.5))
        if sec in (1, 3, 6, 7): [s.n('lead', BRASS, b, bt, .4, n+12, .42, (-.4, .4, 0)[j % 3]) for bt in ((0, 1.5, 2.75) if b % 2 == 0 else (0, 1.5)) for j, n in enumerate(v[b])]
        s.arp(ARPS, b, [n+12 for n in v[b]], (0, 0, 1, 0, 2, 0, 1, 0, 0, 2, 0, 1, 3, 1, 2, 1) if sec > 1 else (0, None, 0, 1), .5, 4, pan=.7, cut=.55+.13*sec)
        if half: s.drums(b, dict(K='x...............', S='........x.......', F='............5.7.' if b % 2 else '................', h='6...6...6...6...'), 1, GSD)
        elif b % 8 == 7: s.drums(b, dict(K='x...x...x...x...', S='....x...x.x.xxxx', t='......x.........'), 1, GSD)
        else: s.drums(b, dict(K='x...x...x...x...', S='....x.......x...', h='..9...9...9...9.', r='5353535353535353'), 1, GSD)
        if b % 8 == 0: s.hit(impact(), b, 0, .4); s.hit(crash(), b, 0, .22)
        if b % 16 == 15: s.hit(riser(s.b*4), b, 0, .22)
    m = 'D5:3 Eb5:1 | D5:2 A4:2 | Bb4:3 G4:1 | A4:4 | D5:3 F5:1 | D5:2 Bb4:2 | G4:2 Bb4:2 | C#5:4'; mb = 'F5:3 D5:1 | F5:4 | G5:3 D5:1 | Bb4:4 | G5:3 Bb5:1 | G5:4 | A5:2 E5:2 | C#5:2 E5:2'
    s.mel(LEADD, 16, mb, .6); s.mel(LEADD, 24, m, .5); s.mel(SOFT, 32, m, .7, 12); s.mel(LEADD, 40, mb, .65); s.mel(LEADD, 48, m, .6); s.mel(LEADD, 56, m, .5); s.mel(LEAD, 56, m, .5, 12)
    finish(s, 'overload', dark=True, duck=.5, levels=dict(bass=-17, drums=-16.5, lead=-20.5, arp=-24.5), arpdelay=.3); export(s, 'overload', True)

@song
def final():
    s = Song(122, 80, 13); A = ['Dm', 'Bb', 'F', 'C', 'Dm', 'Bb', 'Gm', 'A']; Bp = ['Bb', 'C', 'Dm', 'F', 'Gm', 'Bb', 'A', 'A']; I = ['Dm', 'Dm', 'Bb', 'Bb', 'Gm', 'Gm', 'A', 'A']
    ch = I+A+A+A+I+Bp+Bp+A+A+Bp; v = voicings(ch, 58)
    mA = 'D5:3 E5:1 | F5:2 D5:2 | C5:3 F5:1 | G5:2 E5:2 | F5:3 G5:1 | A5:2 F5:2 | Bb5:2 A5:1 G5:1 | A5:4'; mB = 'D6:3 C6:1 | C6:2 G5:2 | A5:3 F5:1 | A5:4 | Bb5:2 A5:1 G5:1 | F5:2 D5:2 | E5:3 C#5:1 | E5:2 A5:2'
    for b, c in enumerate(ch):
        sec = b//8; r = bassroot(c); s.pad(PAD if sec in (4, 5, 6, 9) else PADD, b, v[b], vel=.5)
        if sec >= 3: s.pad(STR, b, [n+12 for n in v[b]], vel=.26)
        if sec == 0: s.bassline(BASSR, b, r, '0---------------', .7)
        elif sec == 4: s.bassline(BASSR, b, r, '0-------0-------', .8)
        else: s.bassline(BASSD if sec > 6 else BASS, b, r, ('0.00.00.0.00.001', '0.00.00.0.001051')[b % 2], .8, cut=.8+.06*sec)
        s.arp(ARP, b, [n+12 for n in v[b]], ((0, 1, 2, 1), (0, 1, 2, 3, 4, 3, 2, 1))[sec > 2], .45, 4, octs=(0, 1), pan=.7, cut=.5+.09*sec)
        if sec == 0: s.drums(b, dict(h='6...6...6...6...'), .8)
        elif sec == 1: s.drums(b, dict(k='x...x...x...x...', h='..7...7...7...7.'), .9)
        elif sec == 4: s.drums(b, dict(K='x...............', F='x.....x.....x...', T='...x............', S='................' if b % 2 else '........x.......'), .9, GSD)
        elif b % 8 == 7: s.drums(b, dict(K='x...x...x...x...', S='....x...x...x.x.', t='........x.x.....', T='..........x.x...', F='............x.xx'), 1, GSD)
        else: s.drums(b, dict(K='x...x...x...x...', S='....x.......x...', h='..9...9...9...9.', r='6464646464646464' if sec > 4 else '................'), 1, GSD)
        if b % 8 == 0 and sec: s.hit(crash(), b, 0, .26)
        if b in (15, 39, 47, 63): s.hit(riser(s.b*4), b, 0, .25)
        if b in (16, 32, 40, 64): s.hit(impact(), b, 0, .45)
    s.mel(LEAD, 16, mA, .7); s.mel(LEAD, 24, mA, .7); s.mel(LEADP, 24, mA, .4, 12); s.mel(SOFT, 32, 'A5:6 | -:2 D6:2 | F6:4 | D6:4 | Bb5:4 | D6:4 | C#6:4 | E6:4', .7); s.mel(LEAD, 40, mB, .75); s.mel(LEAD, 48, mB, .75); s.mel(LEADD, 48, mB, .4, -12); s.mel(LEADD, 56, mA, .6); s.mel(LEAD, 64, mA, .7, 12); s.mel(LEADD, 64, mA, .5); s.mel(LEAD, 72, mB, .8); s.mel(LEADP, 72, mB, .4, 12)
    finish(s, 'final', duck=.45, levels=dict(pads=-21.5, bass=-17.5, drums=-16.5)); export(s, 'final', True)

@song
def high_score():
    s = Song(108, 32, 15); A = ['D', 'A', 'Bm', 'G', 'D', 'A', 'G', 'G']; Bp = ['G', 'A', 'F#m', 'Bm', 'G', 'A', 'D', 'D']; ch = A+Bp+A+Bp; v = voicings(ch, 62)
    mA = 'F#5:1.5 A5:.5 D6:2 | C#6:1 B5:1 A5:2 | B5:1.5 D6:.5 F#6:2 | D6:1 B5:1 G5:2 | F#5:1.5 A5:.5 D6:2 | E6:2 C#6:1 A5:1 | B5:2 D6:2 | D6:4'; mB = 'B5:2 D6:1 E6:1 | C#6:3 A5:1 | A5:1.5 C#6:.5 F#6:2 | D6:4 | B5:2 D6:1 G6:1 | E6:2 C#6:2 | D6:4 | A5:4'
    s.hit(impact(), 0, 0, .4)
    for b, c in enumerate(ch):
        r = bassroot(c); s.pad(PAD, b, v[b]); s.bassline(BASS, b, r, '0.0.0.010.0.0151' if b % 2 else '0.0.0.0.0.0.0.0.', .8, cut=1.2); s.arp(ARP, b, [n+12 for n in v[b]], (0, 1, 2, 1, 3, 2, 1, 2), .45, 4, octs=(0, 1), pan=.7)
        [s.n('lead', BRASS, b, 0, 1.6, n, .3, (-.4, .4, 0)[j % 3]) for j, n in enumerate(v[b])]
        s.drums(b, {**FILL, 'h': '8.5.8.5.........'} if b % 8 == 7 else dict(k='x...x...x...x...', S='....x.......x...', h='..9...9...9...9.', r='6464646464646464'))
        if b % 8 == 0: s.hit(crash(), b, 0, .28)
    s.mel(LEAD, 0, mA, .75); s.mel(LEAD, 8, mB, .75); s.mel(LEAD, 16, mA, .75); s.mel(LEADP, 16, mA, .45, 12); s.mel(LEAD, 24, mB, .8); s.mel(BELL, 24, mB, .5, 12)
    finish(s, 'high_score', levels=dict(lead=-19.5)); export(s, 'high_score', False)

@song
def signal_lost():
    s = Song(66, 20, 17); ch = ['Bm9', 'Gmaj7', 'D', 'A', 'Bm9', 'Gmaj7', 'Em7', 'F#sus4']*2+['Bm9', 'Bm9', 'Bm9', 'Bm9']; v = voicings(ch, 58)
    m = 'F#5:3 E5:1 | D5:4 | A4:2 D5:2 | C#5:4 | B4:3 D5:1 | F#5:2 E5:1 D5:1 | G5:2 F#5:2 | C#5:4'
    for b, c in enumerate(ch[:18]):
        s.pad(PAD, b, v[b], vel=.5); s.n('bass', BASSR, b, 0, 3.8, bassroot(c), .6)
        if b < 17: s.arp(BELL, b, [n+12 for n in v[b]], (0, 2, 1, None, 3, None, 2, 1), .35, 2, pan=.8)
        if 8 <= b < 16: s.drums(b, dict(K='x...............', S='........6.......'), .6, GSD)
    s.mel(SOFT, 0, m, .7); s.mel(LEADP, 8, m, .6); s.mel(SOFT, 8, m, .4, 12); s.mel(SOFT, 16, 'B5:8', .5)
    for q in STEMS: s.curve(q, [(0, 0), (.25, 1), (15, 1), (19.2, 0), (20, 0)])
    finish(s, 'signal_lost', levels=dict(pads=-20.5, drums=-22), space=1.3, duck=.15)
    for q in STEMS: s.curve(q, [(0, 0), (.1, 1), (17, 1), (19.6, 0), (20, 0)])
    export(s, 'signal_lost', False)

@song
def beyond():
    s = Song(96, 80, 19); A = ['F#m', 'F#m', 'D', 'E', 'F#m', 'F#m', 'Bm', 'C#m']; Bp = ['Dmaj7', 'E', 'F#m', 'F#m', 'Bm7', 'C#m', 'Dmaj7', 'E']; ch = (A+A+Bp+A+Bp)*2; v = voicings(ch, 58)
    for b, c in enumerate(ch):
        sec = b//8; r = bassroot(c); s.pad(PAD, b, v[b], vel=.5); w = .5+.5*np.sin(b*2*np.pi/40-1.2)
        s.bassline(BASS, b, r, '0..0..0..0..0.0.' if sec % 5 else '0-----0-----0---', .75, cut=.6+.7*w)
        s.arp(ARP, b, [n+12 for n in v[b]], (0, 1, 2, 3, 1), .42, 4, octs=(0, 1), pan=.8, cut=.5+.8*w, start=b*16)
        if sec % 2: s.arp(BELL, b, [n+24 for n in v[b]], (0, None, None, 2, None, 1, None), .28, 4, pan=.9, start=b*16)
        if sec in (0, 5): s.drums(b, dict(k='x.......x.......', h='..4...4...4...4.'), .85)
        elif b % 8 == 7: s.drums(b, dict(k='x...x...x.......', S='....x.......x...', T='............x...', F='..............x.', h='7.5.7.5.7.5.....'))
        else: s.drums(b, dict(k='x...x...x...x...', S='....x.......x...' if sec % 5 != 1 else '............x...', h='..8...8...8...8.', r='5353535353535353' if sec in (3, 4, 8, 9) else '................'))
        if b % 16 == 0: s.hit(crash(), b, 0, .18)
    a = 'C#5:6 | -:2 F#5:2 | A5:4 | G#5:4 | F#5:6 | -:2 A5:2 | B5:4 | G#5:4'; c2 = 'F#5:2 A5:2 | B5:4 | C#6:3 A5:1 | F#5:4 | D5:2 F#5:2 | G#5:4 | F#5:2 A5:2 | B5:4'
    s.mel(SOFT, 8, a, .7); s.mel(LEADP, 16, c2, .6); s.mel(LEADP, 24, a, .55); s.mel(LEAD, 32, c2, .65); s.mel(SOFT, 48, a, .65, 12); s.mel(LEAD, 56, c2, .65); s.mel(LEADP, 64, a, .6); s.mel(LEAD, 72, c2, .7); s.mel(SOFT, 72, c2, .4, 12)
    finish(s, 'beyond', duck=.42); export(s, 'beyond', True)

@song
def memories():
    s = Song(72, 32, 21); A = ['Gmaj7', 'D', 'Em7', 'Cmaj7', 'Gmaj7', 'D', 'Cmaj7', 'D']; Bp = ['Em7', 'Bm7', 'Cmaj7', 'G', 'Am7', 'Bm7', 'Cmaj7', 'Dsus4']; ch = A+A+Bp+A; v = voicings(ch, 60)
    mA = 'B5:2 D6:2 | A5:3 F#5:1 | G5:2 B5:2 | E5:4 | B5:2 D6:1 E6:1 | D6:3 A5:1 | G5:1 A5:1 B5:2 | A5:4'; mB = 'G5:3 F#5:1 | D5:4 | E5:2 G5:2 | B5:4 | C6:3 B5:1 | A5:2 F#5:2 | G5:2 E5:2 | A5:4'
    for b, c in enumerate(ch):
        s.pad(PAD, b, v[b], vel=.5); s.n('bass', BASSR, b, 0, 3.7, bassroot(c), .6)
        [s.n('arp', KEYS, b, i*.5, 1.2, [*v[b], *[n+12 for n in v[b]]][k], .4, .5*np.sin(i*1.7+b)) for i, k in enumerate((0, 2, 1, 3, 4, 3, 2, 1))]
        if b >= 16: s.drums(b, dict(k='x.........x.....', c='........5.......', r='5...3...5...3...'), .55)
    s.mel(BELL, 0, mA, .45); s.mel(SOFT, 8, mA, .75); s.mel(LEADP, 16, mB, .65); s.mel(SOFT, 24, mA, .7); s.mel(BELL, 24, mA, .4, 12)
    finish(s, 'memories', levels=dict(drums=-24, arp=-22.5, pads=-21), space=1.25, duck=.12); export(s, 'memories', False)

if __name__ == '__main__':
    for k in (sys.argv[1:] or SONGS): SONGS[k]()
