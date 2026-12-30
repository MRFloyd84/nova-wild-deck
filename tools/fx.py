"""Gemeinsames Werkzeug für Soundeffekte: Puffer, Effektkette, Klangfarben."""
import os, wave, ctypes, numpy as np
import gen_music as G
from gen_music import patch, hz, nn, C, F, fp, Lg, D, NAMES, Par, bpn, hpn, metal, SR
A = os.path.join(G.HERE, '../assets/audio')
class Fx:
    def __init__(s, sec): s.N = int(SR*sec); s.b = np.zeros((s.N, 2), np.float32); C.seed(ctypes.c_uint(9))
    def n(s, p, t, d, note, v=.5, fr=0, **k):
        q = {**p, **k, 'vel': v}; f = hz(nn(note)) if isinstance(note, str) else note; C.note(fp(s.b), Lg(s.N), D(t), D(d), D(f), D(fr), ctypes.byref(Par(**{n: float(q[n]) for n in NAMES}))); return s
    def a(s, x, t, g=1., pan=0.):
        y = np.asarray(x, np.float32); i = int(t*SR); y = y[:s.N-i]; l, r = np.cos((pan+1)*np.pi/4)*1.414, np.sin((pan+1)*np.pi/4)*1.414; s.b[i:i+len(y), 0] += y*g*l; s.b[i:i+len(y), 1] += y*g*r; return s
    def fx(s, cho=0, dly=None, rev=None, tape=.2):
        pad = np.zeros((s.N*2, 2), np.float32); pad[:s.N] = s.b; N = Lg(s.N*2)
        if cho: C.chorus(fp(pad), N, F(cho), F(.8), F(1))
        if dly: C.delay(fp(pad), N, D(dly[0]), F(dly[1]), F(dly[2]), F(.35))
        if rev: C.reverb(fp(pad), N, F(rev[0]), F(rev[1]), F(.5), F(.01))
        C.tape(fp(pad), N, F(tape), F(.85), F(0)); s.b = pad[:s.N].copy(); return s
    def save(s, name, db, stereo=False):
        x = s.b if stereo else s.b.mean(1, keepdims=True); f = int(SR*.03); x = x.copy(); x[-f:] *= np.linspace(1, 0, f)[:, None]; pk = np.abs(x).max(); x = x/pk*10**(db/20)
        k = np.nonzero(np.abs(x).max(1) > 10**(-62/20))[0]; x = x[:k[-1]+400] if len(k) else x; x[-200:] *= np.linspace(1, 0, min(200, len(x)))[:, None]
        with wave.open(f'{A}/{name}.wav', 'wb') as w: w.setnchannels(x.shape[1]); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x*32767).astype('<i2').tobytes())
ne = lambda d, dec, lo, hi, at=.002: (lambda n: bpn(n, lo, hi)*np.minimum(1, np.arange(n)/SR/at)*np.exp(-np.arange(n)/SR/dec))(int(SR*d))
PL = patch(nosc=2, detune=8, spread=.4, a=.002, d=.11, s=0, r=.12, cut=900, env=2.4, fd=.09, fs=.05, res=.35)          # gezupfter Analogklang
GL = patch(wave=2, nosc=3, detune=5, spread=.6, a=.002, d=.35, s=0, r=.4, cut=3200, env=1, fd=.3, fs=.3, res=.1)       # Glas
BR = patch(nosc=5, detune=14, spread=.8, a=.006, d=.35, s=.3, r=.35, cut=700, env=2.6, fd=.22, fs=.25, res=.2, drive=.3)
LA = patch(wave=1, nosc=2, detune=6, a=.002, d=.1, s=.2, r=.05, cut=1600, env=2, fd=.08, res=.45, pw=.3)
SB = patch(wave=3, a=.002, d=.18, s=0, r=.1, cut=6000, env=0)
def card(f=1.): return ne(.09, .014, 1500*f, 7500*f)
