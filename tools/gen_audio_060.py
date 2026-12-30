#!/usr/bin/env python3
"""Signaleffekte der Version 0.6.0: je ein kurzer Aktivierungsklang für die zehn Legendären, ein Auftritt für die fünf
Endlosbosse, dazu Endlosphase, Rekord und Glitch. Alles in A wie die übrigen Effekte, synthetisiert, ohne Samples."""
import os, numpy as np
import fx, gen_dark as K
from fx import Fx, ne, patch, SR, hz, nn, SB
fx.A = os.path.join(fx.A, 'sig'); os.makedirs(fx.A, exist_ok=True)
I = K.IND; rel = I['q']; bd = lambda p=48, d=.12: K.bassdrum(p, d, 1.8)
PK = patch(nosc=2, detune=9, spread=.3, a=.002, d=.12, s=0, r=.14, cut=520, env=2.2, fd=.08, fs=.05, res=.45, drive=.4)
RG = patch(wave=3, nosc=2, detune=6, spread=.5, a=.002, d=.4, s=0, r=.45, cut=2400, env=.6, fd=.3, fs=.3, res=.1, fm=1.5, fmr=1.41, fmd=.12)
HM = patch(nosc=5, detune=17, spread=.7, a=.004, d=.35, s=.3, r=.35, cut=900, env=2.0, fd=.2, fs=.22, res=.3, drive=1.2)
SW = patch(nosc=5, detune=20, spread=.9, a=.12, d=.5, s=.6, r=.6, cut=300, env=2., fd=.6, fs=.5, res=.3, drive=.4)
TH = patch(wave=2, nosc=3, detune=11, spread=.5, a=.05, d=.5, s=.6, r=.5, cut=1500, env=.6, fd=.5, fs=.6, res=.1, vibd=.01)
V = -10
Fx(1.1).n(SB, 0, .5, 41., .9, 165., glide=.4).a(ne(.6, .2, 90, 900, .12), 0, .6).n(RG, .3, .1, 'A2', .4).fx(.3, None, (1.4, .35), .5).save('lg_collapsar', V)
Fx(1.2).n(TH, 0, .3, 'E4', .4, hz(nn('A3')), glide=.2).n(TH, .16, .35, 'A4', .28, hz(nn('E4')), glide=.2).a(K.glitch(4)[:int(SR*.12)], 0, .25).fx(.8, (.11, .4, .35), (1.8, .5)).save('lg_ghost_core', V-1)
s = Fx(1.2); [s.a(rel, t, .8-.1*i).n(RG, t, .05, k, .4) for i, (t, k) in enumerate(((0, 'A4'), (.16, 'A4'), (.27, 'C5'), (.34, 'E5'), (.38, 'A5')))]; s.fx(.3, (.08, .4, .3), (1.4, .4)).save('lg_chrono_break', V-1)
Fx(1.4).n(SW, 0, .6, 'A2', .5).n(SW, 0, .6, 'Bb2', .35).n(SW, .05, .6, 'E3', .4).a(bd(40, .3), 0, .8).fx(.6, None, (2., .45), .6).save('lg_black_sun', V+1)
s = Fx(1.0); [s.n(PK, i*.055, .05, k, .5) for i, k in enumerate(('A3', 'E4', 'C5', 'A4', 'E5'))]; s.a(rel, .28, .5).fx(.4, (.11, .3, .3), (1.1, .32)).save('lg_masterplan', V-1)
s = Fx(1.5); [s.n(TH, i*.12, .5, k, .3) for i, k in enumerate(('A3', 'E4', 'B4', 'E5'))]; s.fx(.9, (.24, .5, .4), (2.4, .5)).save('lg_infinity', V-1)
Fx(1.0).a(ne(.7, .3, 700, 2600, .02)*np.where((np.arange(int(SR*.7))//int(SR*.045)) % 3 == 0, .15, 1.), 0, .6).n(TH, .1, .35, 'D4', .45, hz(nn('A4')), glide=.5).fx(.3, None, (1.2, .3), .6).save('lg_dead_frequency', V-1)
s = Fx(1.0); r = np.random.default_rng(3); [s.n(PK, float(t), .025, float(f), .42) for t, f in zip(np.linspace(0, .42, 12), 220*2**(r.choice([0, 3, 5, 7, 10, 12, 15], 12)/12))]; s.a(K.glitch(7)[:int(SR*.2)], .1, .2).fx(.2, (.07, .3, .3), (.9, .28)).save('lg_core_dump', V-1)
s = Fx(1.1); [s.n(RG, t, .06, k, .36) for t, k in ((0, 'A4'), (.07, 'C5'), (.1, 'E5'), (.18, 'G5'), (.2, 'B4'), (.29, 'A5'))]; s.fx(.6, (.09, .35, .35), (1.5, .42)).save('lg_neural_net', V-1)
s = Fx(1.6); [s.n(HM, i*.17, .1, k, .4) for i in range(3) for k in ('A3', 'Eb4')]; s.a(bd(44, .3), .51, 1.).n(HM, .51, .4, 'A2', .5).n(HM, .51, .4, 'E3', .4).fx(.3, None, (1.8, .4), .5).save('lg_last_resort', V+2)
# Auftritte der Endlosbosse
def boss(name, f, db=-6): s = Fx(3.6).a(K.drop(), 0, .75); f(s); s.fx(.5, (.17, .35, .25), (2.8, .46), .45).save('bs_'+name, db, True)
boss('observer', lambda s: ([s.n(TH, i*.5, .4, k, .4) for i, k in enumerate(('A3', 'Bb3', 'A3', 'Eb4'))], s.a(I['v'], .2, .3)))
boss('archivist', lambda s: ([s.a(I['c'], .12*i, .3+.03*i, (i-4)*.2) for i in range(9)], [s.n(HM, 1.1, .8, k, .32) for k in ('A2', 'C3', 'F3')], s.a(I['b'][:int(SR*2)], 1.1, .5)))
boss('reflection', lambda s: ([(s.n(RG, t, .3, k, .4, a=.002), s.n(RG, t+.55, .3, k, .2)) for t, k in ((0, 'E5'), (.14, 'C5'), (.28, 'A4'), (.42, 'E4'))], [s.n(SW, .9, 1.1, k, .22) for k in ('A3', 'G#3')]))
boss('broken_system', lambda s: ([s.a(K.glitch(k), t, .4, p) for k, t, p in ((2, 0, -.5), (5, .5, .5), (9, 1.05, 0))], [s.n(HM, t, .14, k, .34) for t in (.35, .5, .95, 1.4) for k in ('A2', 'Bb2')], s.a(I['p'], 1.4, .5)))
boss('abyss', lambda s: ([s.n(K.VOID, 0, 2.4, k, .5, a=.4) for k in ('A1', 'Bb1', 'E2')], s.n(SB, .2, 1.8, 30., .9, 92., glide=1.2), s.a(I['b'], .7, .6)), -5)
# Endlosphase, Rekord, Glitch
s = Fx(4.2).a(K.swell(.8), 0, .45).a(K.drop(), .8, .9); [s.n(K.VOID, .8, 1.8, k, .45, a=.02) for k in ('A1', 'E2', 'A2', 'B2', 'E3')]; [s.n(RG, .9+i*.12, .5, k, .34) for i, k in enumerate(('A3', 'E4', 'B4', 'E5', 'A5'))]; s.fx(.8, (.24, .45, .35), (3.6, .55), .35).save('phase', -6, True)
s = Fx(1.8); [s.n(PK, i*.07, .06, k, .5) for i, k in enumerate(('A3', 'C4', 'E4', 'A4', 'E5'))]; [s.n(HM, .36, .5, k, .26) for k in ('A2', 'E3', 'A3', 'C4')]; s.fx(.5, (.13, .35, .3), (1.8, .42), .3).save('record', -9)
Fx(.4).a(K.glitch(6)[:int(SR*.16)], 0, .5).n(PK, .05, .04, 'E4', .4).fx(.2, None, (.6, .25)).save('glitch', -13)
print(len([x for x in os.listdir(fx.A) if x.endswith('.wav')]), 'Signaleffekte')
