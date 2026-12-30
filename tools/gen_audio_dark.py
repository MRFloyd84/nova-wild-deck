#!/usr/bin/env python3
"""Dunkle Fassung der Soundeffekte für DARK SIGNAL und der Maschinenraum als Umgebung.
Gleiche Namen und Tonart (A) wie in gen_audio.py; tiefer, mechanischer, weniger Höhen."""
import os, sys, numpy as np
import fx, gen_dark as K
from fx import Fx, ne, card, patch, C, F, fp, Lg, SR, hz, nn, G, SB
fx.A = os.path.join(fx.A, 'dark'); os.makedirs(fx.A, exist_ok=True)
PK = patch(nosc=2, detune=9, spread=.3, a=.002, d=.12, s=0, r=.14, cut=520, env=2.2, fd=.08, fs=.05, res=.45, drive=.4)            # dumpfer Analogimpuls
RG = patch(wave=3, nosc=2, detune=6, spread=.5, a=.002, d=.4, s=0, r=.45, cut=2400, env=.6, fd=.3, fs=.3, res=.1, fm=1.5, fmr=1.41, fmd=.12)  # resonierender Metallton
HB = patch(nosc=5, detune=17, spread=.7, a=.004, d=.35, s=.3, r=.35, cut=420, env=2.5, fd=.2, fs=.22, res=.3, drive=.7)              # verzerrter Akkord
SW = patch(nosc=5, detune=20, spread=.9, a=.25, d=.8, s=.7, r=.9, cut=260, env=2., fd=.9, fs=.5, res=.3, drive=.5)
TK = patch(wave=1, nosc=1, a=.001, d=.05, s=.2, r=.03, cut=900, env=1.6, fd=.04, res=.4, pw=.3)
HM = {**HB, 'cut': 1000., 'drive': 1.3}      # Mittenanteil: trägt den Schlag auch auf Handylautsprechern
def drop(d): x = K.DROP[:int(SR*d)]; h = np.tanh(x*7); X = np.fft.rfft(h); f = np.fft.rfftfreq(len(h), 1/SR); return x*.40+np.fft.irfft(X/(1+(170/np.maximum(f, 1))**4)/(1+(f/1500)**2), len(h))*.55
I = K.IND; rel = I['q']
bd = lambda p=48, d=.12: K.bassdrum(p, d, 1.8)
Fx(.16).a(card(.7), 0, 1).a(ne(.06, .01, 160, 700), .004, .8).save('deal', -10)
Fx(.24).n(PK, 0, .05, 'A3', .6).a(rel, 0, .35).save('select', -11)
Fx(.24).n(PK, 0, .05, 'E3', .6).a(rel, 0, .3).save('deselect', -12)
Fx(.55).a(ne(.36, .09, 260, 2800, .03), 0, 1, -.3).n(SB, 0, .18, 65., .7, 260., glide=.2).fx(rev=(.8, .3)).save('discard', -9)
Fx(.5).a(bd(50, .11), 0, 1.).a(I['c'][:int(SR*.3)], 0, .25).n(HM, 0, .1, 'A2', .35).fx(rev=(.8, .3), tape=.35).save('play', -7)
Fx(.65).n(PK, 0, .08, 'A3', .7).n(RG, 0, .1, 'A4', .3).a(rel, 0, .2).fx(.3, (.12, .22, .2), (1., .25)).save('points', -10)
Fx(.75).n(HB, 0, .08, 'A2', .55).n(RG, 0, .1, 'E4', .3).a(bd(55, .06), 0, .35).fx(.4, (.12, .22, .18), (1.1, .28), .35).save('mult', -8.5)
Fx(1.3).a(bd(46, .2), 0, .9).n(HM, 0, .2, 'A2', .5).n(HM, 0, .2, 'E3', .4).n(HM, 0, .2, 'A3', .3).a(I['a'][:int(SR*.8)], 0, .2).n(SB, 0, .35, 55., .6).fx(.5, (.15, .32, .25), (1.6, .38), .45).save('xmult', -6.5)
Fx(.7).a(I['c'][:int(SR*.25)], 0, .35).n(RG, .0, .05, 'A5', .4).n(RG, .065, .1, 'E6', .4).fx(.2, None, (.8, .25)).save('money', -12.5)
Fx(.8).n(TK, 0, .05, 'A3', .5).n(TK, .06, .05, 'C4', .5).n(RG, .12, .12, 'E4', .5).a(rel, .12, .3).fx(.5, (.11, .28, .25), (1.1, .3)).save('anomaly', -11)
Fx(2.2).n(SW, 0, .7, 'A3', .4, a=.05).n(RG, .02, .2, 'E4', .5).n(RG, .1, .2, 'A4', .5).n(RG, .18, .3, 'C5', .5).n(SB, 0, .5, 55., .5).fx(.8, (.17, .42, .35), (2.6, .5)).save('resonance', -9, True)
Fx(.5).n(PK, 0, .04, 'E4', .5).n(PK, .07, .05, 'A4', .5).a(K.glitch(5)[:int(SR*.09)], 0, .25).fx(.3, (.07, .22, .2)).save('again', -11)
Fx(.8).a(rel, 0, .6).a(rel, .07, .8).n(PK, .07, .12, 'A3', .6).n(SB, .07, .12, 82., .5).fx(.3, None, (.9, .28)).save('buy', -9.5)
Fx(.7).a(rel, 0, .6).n(PK, 0, .05, 'A3', .5).n(PK, .08, .1, 'E3', .55).fx(.3, None, (.9, .28)).save('sell', -11)
s = Fx(.6); [s.a(rel, i*.045, .5+.05*i, (i-3)*.25) for i in range(7)]; s.a(I['v'][:int(SR*.35)], 0, .3); s.n(PK, .32, .08, 'A3', .5).save('reroll', -10, True)
s = Fx(2.6).a(K.swell(.62), 0, .5).n(HB, 0, .55, 110., .3, 41., glide=.6).a(ne(.5, .1, 500, 6000), .62, .7).a(drop(1.8), .62, .6); [s.n(RG, .62+i*.06, .3, k, .4) for i, k in enumerate(('A3', 'C4', 'E4', 'A4', 'C5'))]; s.fx(.5, (.15, .35, .3), (2.2, .42), .35).save('pack', -6, True)
s = Fx(3.2); [s.n(HB, 0, .8, k, .32) for k in ('A2', 'E3', 'A3', 'C4')]; s.a(drop(2), 0, .35); [s.n(RG, i*.08, .4, k, .42) for i, k in enumerate(('A3', 'C4', 'E4', 'A4', 'C5', 'E5', 'A5'))]; s.fx(.7, (.21, .42, .35), (3., .5), .35).save('rare', -7, True)
Fx(.4).n(TK, 0, .09, 'Bb2', .6, cut=600).n(TK, .1, .12, 'A2', .6, cut=500).a(K.glitch(4)[:int(SR*.1)], 0, .2).save('error', -11)
Fx(1.4).a(K.glitch(6), 0, .5).a(ne(.7, .14, 400, 5200), 0, .5).a(I['b'][:int(SR*1.1)], .02, .5).n(SB, 0, .5, 38., .9, 160., glide=.35).fx(0, (.09, .4, .3), (1.4, .38), .5).save('destroy', -7)
s = Fx(4.).a(drop(3.4), 0, .9); [s.n(K.GRIND, i*.32, .22, 'A1', .6) for i in range(4)]; [s.n(HM, i*.32, .16, k, .36) for i in (0, 1, 2) for k in ('A2', 'Bb2', 'E3')]; [s.n(SW, .1, 1.6, k, .16) for k in ('A3', 'Bb3')]; s.a(I['b'][:int(SR*2)], .96, .5).a(K.swell(.9), .06, .25).fx(.4, (.16, .3, .2), (3., .48), .45).save('boss', -5, True)
s = Fx(3.); [s.n(HM, o, d, k, .34) for o, d, ks in ((0, .13, ('A2', 'E3', 'A3')), (.18, .13, ('A2', 'E3', 'C4')), (.36, .95, ('D3', 'A3', 'D4', 'F#4'))) for k in ks]; s.a(K.SNB.mean(1), .36, .45).a(bd(44, .3), .36, .8); [s.n(RG, .45+i*.08, .3, k, .32) for i, k in enumerate(('D4', 'F#4', 'A4', 'D5'))]; s.fx(.5, (.18, .35, .25), (2.6, .42), .35).save('win', -6, True)
s = Fx(3.2); [s.n(SW, o, .7, hz(nn(k))*.94, .42, hz(nn(k)), a=.02, glide=.6) for o, k in ((0, 'E3'), (.35, 'C3'), (.7, 'A2'), (.7, 'Bb2'))]; s.a(drop(2), .7, .5).a(K.glitch(9), .3, .12).fx(.6, (.25, .3, .2), (3.2, .5), .4).save('lose', -7, True)
s = Fx(2.8).a(drop(3.4), 0, .8).a(K.CR, 0, .15); [s.n(HM, 0, .6, k, .32) for k in ('A1', 'A2', 'E3', 'A3', 'C4')]; s.fx(.5, (.2, .35, .3), (2.6, .42), .45).save('big', -5, True)
s = Fx(4.4).a(K.swell(.35), 0, .5).a(drop(3.4), .35, 1.).a(K.CR, .35, .2).a(I['b'], .35, .5); [s.n(HM, .35+o, d, k, .3) for o, d in ((0, .22), (.3, .22), (.6, 1.1)) for k in ('A1', 'A2', 'E3', 'A3', 'C4', 'E4')]; [s.a(bd(44, .25), .35+o, .7) for o in (.3, .6)]; [s.n(RG, 1.+i*.07, .4, k, .3) for i, k in enumerate(('A4', 'C5', 'E5', 'A5'))]; s.fx(.6, (.2, .4, .3), (3.4, .48), .5).save('huge', -4.5, True)
Fx(.7).a(bd(52, .14), 0, .8).n(HM, 0, .12, 'A2', .4).n(SB, 0, .25, 55., .5).fx(.2, None, (.9, .2), .4).save('deep', -8)
Fx(.08).a(rel, 0, .8).n(PK, 0, .02, 'A3', .15).save('click', -15)
Fx(.14).a(rel, 0, .6).a(rel, .04, .4).n(PK, 0, .03, 'E3', .2).save('back', -15)
s = Fx(3.2); [s.n(TK, i*.09, .07, k, .36) for i, k in enumerate(('A3', 'C4', 'E4', 'A4', 'E4', 'A4', 'C5', 'E5'))]; [s.n(HB, .75, .9, k, .3) for k in ('A2', 'E3', 'A3', 'C4')]; s.a(bd(46, .25), .75, .6).fx(.6, (.17, .42, .35), (2.6, .46), .3).save('unlock', -7, True)
s = Fx(1.2); [s.n(TK, i*.22, .13, k, .4) for i in range(3) for k in ('A3', 'Eb4')]; s.fx(.2, None, (1.1, .32), .35).save('warn', -10)
Fx(.09).a(rel, 0, .5).n(TK, 0, .02, 330., .3).save('type', -20)
s = Fx(5.).a(K.swell(.9), 0, .5).a(drop(3.4), .9, 1.).a(K.CR, .9, .15); [s.n(K.VOID, .9, 2., k, .5, a=.02) for k in ('A1', 'E2', 'A2', 'C3', 'E3', 'B3')]; [s.n(HB, .9, 1., k, .26) for k in ('A2', 'E3', 'A3')]; [s.n(RG, 1.+i*.1, .5, k, .36) for i, k in enumerate(('A3', 'B3', 'E4', 'A4', 'C5'))]; s.fx(.8, (.27, .45, .35), (4., .6), .3).save('logo', -5, True)
# Umgebung: Maschinenraum mit fernen Schlägen und Relais
s = K.Song(60, 9, 77); s.key = 9; K.atmosphere(s, 1.2, .8, 0); r = np.random.default_rng(5)
for i in range(9): s.hit(I['pbavwq'[i % 6]], int(r.integers(0, 9)), float(r.integers(0, 8))/2, (.12, .16, .07, .1, .1, .2)[i % 6], float(r.uniform(-.9, .9)), 'ambient')
b = s.st['ambient']; C.reverb(fp(b), Lg(s.N), F(5.), F(1.6), F(.22), F(.06)); C.tone(fp(b), Lg(s.N), F(38), F(0), F(-6), F(2000)); b *= .28/np.abs(b).max(); G.write(b, os.path.join(fx.A, '../ambience_dark.ogg'), 0)
print(len([x for x in os.listdir(fx.A) if x.endswith('.wav')]), 'dunkle Effekte')
