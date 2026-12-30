#!/usr/bin/env python3
"""Soundeffekte und Umgebungsklang, mit demselben Synthesizer wie die Musik erzeugt.
Tonhöhen sind auf A gestimmt; das Spiel transponiert sie passend zum laufenden Stück."""
import os, wave, subprocess, ctypes, numpy as np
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
Fx(.14).a(card(), 0, 1).a(ne(.05, .008, 250, 900), .004, .6).save('deal', -9)
Fx(.22).n(PL, 0, .05, 'A5', .5).a(card(1.3), 0, .22).save('select', -11)
Fx(.22).n(PL, 0, .05, 'E5', .5).a(card(1.1), 0, .22).save('deselect', -12)
Fx(.5).a(ne(.34, .09, 500, 5200, .03), 0, 1, -.3).n(SB, 0, .15, 130., .5, 420., glide=.2).fx(rev=(.6, .3)).save('discard', -9)
Fx(.45).a(ne(.12, .03, 300, 3800), 0, .7).a(G.kick(55, .09, .3), 0, .9).n(BR, 0, .1, 'A3', .35).fx(rev=(.7, .3)).save('play', -7)
Fx(.6).n(PL, 0, .08, 'A4', .6).n(GL, 0, .1, 'A5', .25).fx(.3, (.12, .2, .2), (.8, .22)).save('points', -10)
Fx(.7).n(BR, 0, .07, 'A3', .5).n(PL, 0, .08, 'E5', .3).fx(.4, (.12, .2, .18), (.9, .25)).save('mult', -9)
Fx(1.1).n(BR, 0, .16, 'A3', .5).n(BR, 0, .16, 'E4', .4).n(BR, .0, .16, 'A4', .35).a(ne(.25, .07, 2500, 11000), 0, .22).n(SB, 0, .2, 55., .7).fx(.5, (.15, .3, .25), (1.3, .35)).save('xmult', -7)
Fx(.7).n(GL, 0, .05, 'A6', .5).n(GL, .06, .1, 'E7', .6).n(LA, 0, .03, 'A6', .1).fx(.2, None, (.7, .2)).save('money', -12)
Fx(.7).n(LA, 0, .05, 'A4', .4).n(LA, .055, .05, 'C5', .4).n(LA, .11, .09, 'E5', .45).fx(.5, (.11, .25, .25), (.9, .25)).save('anomaly', -11)
Fx(2.).n(patch(nosc=5, detune=14, spread=.9, a=.05, d=.6, s=.4, r=.7, cut=500, env=2.4, fd=.5, fs=.3, res=.3), 0, .5, 'A4', .4).n(GL, .02, .2, 'E5', .4).n(GL, .09, .2, 'A5', .4).n(GL, .16, .3, 'C6', .4).fx(.8, (.17, .4, .35), (2., .5)).save('resonance', -9, True)
Fx(.45).n(PL, 0, .04, 'E5', .5).n(PL, .07, .05, 'A5', .5).a(ne(.12, .03, 2000, 9000, .05), 0, .2).fx(.3, (.07, .2, .2)).save('again', -11)
Fx(.8).n(LA, 0, .05, 'E5', .4).n(LA, .07, .12, 'A5', .5).a(card(), 0, .3).n(SB, 0, .1, 110., .4).fx(.3, None, (.8, .25)).save('buy', -10)
Fx(.7).n(LA, 0, .05, 'A5', .4).n(LA, .07, .1, 'E5', .45).fx(.3, None, (.8, .25)).save('sell', -11)
s = Fx(.55); [s.a(card(1+i*.1), i*.045, .8, (i-3)*.25) for i in range(7)]; s.n(LA, .3, .06, 'A5', .25).save('reroll', -10, True)
s = Fx(2.4).a(G.riser(.62), 0, .55).n(BR, 0, .55, 220., .3, 55., glide=.6); s.a(ne(.5, .1, 900, 11000), .62, .9).a(G.impact()[:int(SR*1.6)], .62, .5); [s.n(GL, .62+i*.05, .3, k, .4) for i, k in enumerate(('A4', 'C#5', 'E5', 'A5', 'C#6'))]; s.fx(.5, (.15, .35, .3), (1.8, .4)).save('pack', -6, True)
s = Fx(3.); [s.n(BR, 0, .7, k, .3) for k in ('A3', 'E4', 'A4', 'C#5')]; [s.n(GL, i*.07, .4, k, .4) for i, k in enumerate(('A4', 'C#5', 'E5', 'A5', 'C#6', 'E6', 'A6'))]; s.fx(.7, (.21, .4, .35), (2.4, .5)).save('rare', -7, True)
Fx(.4).n(LA, 0, .09, 'Bb3', .5, cut=700).n(LA, .1, .12, 'A3', .5, cut=600).save('error', -12)
Fx(1.2).a(ne(.7, .14, 900, 10000), 0, .7).n(SB, 0, .4, 45., .9, 190., glide=.3).n(LA, 0, .25, 90., .3, 900., glide=.22, res=.7).fx(0, (.09, .4, .3), (1., .35), .5).save('destroy', -7)
s = Fx(3.4).a(G.impact(), 0, .9); [s.n(G.BASSD, i*.32, .2, 'A1', .55) for i in range(4)]; [s.n(BR, i*.32, .14, k, .35) for i in (0, 1, 2) for k in ('A3', 'Bb3')]; s.a(G.riser(.9), .2, .2).fx(.4, (.16, .3, .2), (2.2, .45), .4).save('boss', -5, True)
s = Fx(2.6); [s.n(BR, o, d, k, .34) for o, d, ks in ((0, .12, ('A3', 'E4', 'A4')), (.16, .12, ('A3', 'E4', 'C#5')), (.32, .75, ('D4', 'F#4', 'A4', 'D5')), (.32, .75, ('A5',))) for k in ks]; s.a(G.GS.mean(1), .32, .4); [s.n(GL, .4+i*.07, .3, k, .3) for i, k in enumerate(('D5', 'F#5', 'A5', 'D6'))]; s.fx(.5, (.18, .35, .25), (2., .4)).save('win', -6, True)
s = Fx(2.6); [s.n(patch(nosc=5, detune=16, spread=.8, a=.01, d=.8, s=.4, r=.8, cut=900, env=1.5, fd=.6, fs=.1, res=.3, glide=.5), o, .5, hz(nn(k))*.94, .4, hz(nn(k))) for o, k in ((0, 'E4'), (.3, 'C4'), (.6, 'A3'), (.6, 'E3'))]; s.fx(.6, (.25, .3, .2), (2.4, .5), .4).save('lose', -7, True)
s = Fx(2.6).a(G.impact(), 0, .9).a(G.crash(), 0, .3); [s.n(BR, 0, .5, k, .3) for k in ('A2', 'A3', 'E4', 'A4', 'E5')]; s.fx(.5, (.2, .35, .3), (2.2, .4), .4).save('big', -5, True)
Fx(.12).n(LA, 0, .015, 'A6', .4).a(card(1.4), 0, .3).save('click', -16)
Fx(.2).n(LA, 0, .02, 'E6', .4).n(LA, .035, .02, 'A5', .3).save('back', -16)
s = Fx(3.); [s.n(LA, i*.085, .07, k, .3) for i, k in enumerate(('A4', 'C#5', 'E5', 'A5', 'E5', 'A5', 'C#6', 'E6'))]; [s.n(BR, .7, .8, k, .3) for k in ('A3', 'E4', 'A4', 'C#5')]; s.fx(.6, (.17, .4, .35), (2., .45)).save('unlock', -7, True)
s = Fx(1.); [s.n(LA, i*.2, .1, 'A5', .4) for i in range(3)]; [s.n(LA, i*.2+.0, .1, 'Eb5', .3) for i in range(3)]; s.fx(.2, None, (.8, .3)).save('warn', -10)
Fx(.09).n(LA, 0, .02, 880., .4).save('type', -20)
s = Fx(4.5).a(G.riser(.9), 0, .4).a(G.impact(), .9, .9).a(G.crash(), .9, .3)
[s.n(G.PAD, .9, 1.6, k, .45, a=.02) for k in ('A2', 'E3', 'A3', 'C#4', 'E4', 'B4')]; [s.n(BR, .9, .9, k, .26) for k in ('A3', 'E4', 'A4')]; [s.n(GL, 1.+i*.09, .5, k, .35) for i, k in enumerate(('A4', 'B4', 'E5', 'A5', 'B5', 'E6'))]; s.fx(.8, (.27, .45, .35), (3.2, .6)).save('logo', -5, True)
# Umgebung: Netzbrummen, Bandrauschen, entfernte Spielhalle
s = Fx(24.); N = s.N; t = np.arange(N)/SR; s.a(.10*np.sin(2*np.pi*50*t)+.05*np.sin(2*np.pi*100*t)+.02*np.sin(2*np.pi*150*t), 0); X = np.fft.rfft(np.random.default_rng(3).standard_normal(N)); f = np.fft.rfftfreq(N, 1/SR); s.a(np.fft.irfft(X/(1+(f/5200)**2)/(1+(250/np.maximum(f, 1))**2), N)*.035*(1+.3*np.sin(2*np.pi*t/8)), 0)
r = np.random.default_rng(12); sc = [0, 3, 5, 7, 10, 12]
for _ in range(16):
    o = r.uniform(0, 21); b = 69+12*r.integers(0, 2); [s.n(LA, o+i*.09, .06, hz(b+sc[r.integers(0, 6)]), .022, pan=r.uniform(-.9, .9), cut=900) for i in range(r.integers(3, 8))]
b = s.b; C.reverb(fp(b), Lg(N), F(3.), F(1.4), F(.3), F(.05)); C.tone(fp(b), Lg(N), F(35), F(0), F(-4), F(2500)); b *= .28/np.abs(b).max(); G.write(b, f'{A}/ambience.ogg', 1)
print(len([x for x in os.listdir(A) if x.endswith('.wav')]), 'Effekte')
