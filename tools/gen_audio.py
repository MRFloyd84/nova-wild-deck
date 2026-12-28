#!/usr/bin/env python3
"""Erzeugt alle Klänge und die Musik per Synthese. Aufruf: python3 tools/gen_audio.py (numpy, scipy, ffmpeg)"""
import os, subprocess, numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt, fftconvolve
A = os.path.join(os.path.dirname(__file__), '../assets/audio'); os.makedirs(A, exist_ok=True)
SR = 44100; rg = np.random.default_rng(7)
t_ = lambda d: np.arange(int(SR*d))/SR
f_ = lambda n: 440*2**((n-69)/12)
def filt(x, fc, k='low', o=2): return sosfilt(butter(o, np.clip(fc, 20, SR/2-100), k, fs=SR, output='sos'), x)
def env(n, a=.004, d=.2): t = np.arange(n)/SR; return np.minimum(t/a, 1)*np.exp(-np.maximum(t-a, 0)/d)
def tone(f, d, dec, h=(1, .3, .1), a=.003): t = t_(d); return sum(k*np.sin(2*np.pi*f*(i+1)*t) for i, k in enumerate(h))*env(len(t), a, dec)
def noise(d, dec, lo, hi, a=.002): return filt(filt(rg.standard_normal(int(SR*d)), hi), lo, 'high')*env(int(SR*d), a, dec)
def sweep(f0, f1, d, dec, sh=1.0): t = t_(d); f = f0*(f1/f0)**((t/d)**sh); return np.sin(2*np.pi*np.cumsum(f)/SR)*env(len(t), .004, dec)
def mix(*p):
    n = max(int(o*SR)+len(x) for x, o, g in p); y = np.zeros(n)
    for x, o, g in p: i = int(o*SR); y[i:i+len(x)] += x*g
    return y
def save(name, x, peak=.7):
    x = np.concatenate([x, np.zeros(400)]); x = x/np.abs(x).max()*peak; x[-600:] *= np.linspace(1, 0, 600)
    wavfile.write(f'{A}/{name}.wav', SR, (x*32767).astype(np.int16))
card = lambda f=1: noise(.09, .016, 1400*f, 7000*f)
save('deal', mix((card(), 0, 1), (tone(190, .06, .015), 0, .3)), .4)
save('select', mix((tone(620, .09, .025), 0, .6), (card(1.3), 0, .25)), .35)
save('deselect', mix((tone(430, .09, .025), 0, .6), (card(1.1), 0, .25)), .3)
save('discard', mix((noise(.3, .08, 500, 5000, .02), 0, .8), (sweep(420, 130, .25, .09), 0, .35)), .5)
save('play', mix((noise(.14, .03, 300, 3500), 0, .7), (sweep(150, 60, .22, .07), 0, 1), (tone(330, .16, .05), .01, .25)), .65)
save('points', tone(f_(76), .22, .06, (1, .25, .12, .06)), .4)
save('mult', mix((tone(f_(69), .26, .07, (1, .6, .4, .25, .15)), 0, 1), (tone(f_(76), .22, .06), .02, .3)), .42)
save('xmult', mix((tone(f_(57), .5, .14, (1, .7, .5, .4, .3, .2)), 0, .8), (tone(f_(64), .45, .13, (1, .5, .3)), .03, .5), (sweep(300, 1400, .16, .08), 0, .25)), .55)
save('money', mix((tone(f_(88), .3, .07, (1, .1, .4)), 0, .7), (tone(f_(93), .35, .1, (1, .1, .3)), .06, .8)), .4)
save('anomaly', mix((tone(f_(72), .2, .05, (1, .4)), 0, .6), (tone(f_(79), .25, .07, (1, .3)), .04, .6)), .4)
save('resonance', mix(*[(tone(f_(n), .7, .2, (1, .15, .3), .02), i*.035, .5) for i, n in enumerate((62, 69, 74, 81))]), .5)
save('again', mix((sweep(500, 900, .12, .05), 0, .6), (sweep(700, 1200, .12, .05), .06, .5)), .35)
save('buy', mix((tone(f_(76), .2, .06), 0, .7), (tone(f_(83), .3, .1), .07, .8), (card(), 0, .3)), .45)
save('sell', mix((tone(f_(83), .2, .06), 0, .7), (tone(f_(76), .3, .1), .07, .8)), .4)
save('reroll', mix(*[(card(1+i*.12), i*.045, .8) for i in range(6)]), .45)
save('pack', mix((noise(.9, .3, 200, 2500, .35), 0, .5), (sweep(90, 700, .7, .5, 2), 0, .4), (noise(.4, .09, 900, 9000), .62, 1), *[(tone(f_(n), 1.1, .35, (1, .3, .2)), .62+i*.05, .4) for i, n in enumerate((64, 71, 76, 80))]), .6)
save('rare', mix(*[(tone(f_(n), 1.6, .45, (1, .2, .35, .1), .01), i*.08, .5) for i, n in enumerate((62, 66, 69, 74, 78, 81, 86))]), .55)
save('error', mix((tone(150, .16, .05, (1, .6, .4)), 0, 1), (tone(142, .18, .06, (1, .6, .4)), .08, 1)), .4)
save('destroy', mix((noise(.6, .16, 700, 9000), 0, .8), *[(tone(f, .4, .08, (1, 0, .4)), rg.random()*.12, .25) for f in (1900, 2500, 3100, 3900)], (sweep(200, 50, .4, .15), 0, .7)), .55)
save('boss', mix((sweep(70, 42, 2.2, .9), 0, 1), (tone(55, 2.2, .8, (1, .7, .5, .4, .3, .2), .05), 0, .5), (noise(1.8, .6, 60, 500, .2), 0, .5), (tone(f_(56), 1.6, .5, (1, .5, .3), .08), .35, .22)), .7)
save('win', mix(*[(tone(f_(n), 1.4, .4, (1, .4, .2, .1), .006), o, .5) for n, o in ((62, 0), (66, .1), (69, .2), (74, .32), (78, .32), (81, .46))]), .6)
save('lose', mix(*[(tone(f_(n), 1.6, .5, (1, .5, .25), .02), o, .5) for n, o in ((62, 0), (58, .25), (55, .5), (50, .8))], (noise(1.5, .5, 60, 400, .3), .5, .3)), .55)
save('big', mix((sweep(60, 38, 1.2, .4), 0, 1), (noise(1.0, .28, 100, 4000), 0, .4), *[(tone(f_(n), 1.2, .35, (1, .5, .3, .2)), .02, .3) for n in (50, 57, 62, 66)]), .7)
save('click', tone(880, .05, .012, (1, .3)), .28)

# ------------------------------------------------------------------ Musik: drei gleich lange, taktgleiche Stücke
BPM = 76; B = 60/BPM; BARS = 16; N = int(SR*B*4*BARS)
CH = [(50, 57, 60, 65, 69), (46, 53, 58, 62, 69), (41, 53, 57, 60, 67), (48, 55, 60, 64, 71)]*2 + [(50, 57, 62, 65, 72), (43, 55, 58, 62, 69), (46, 53, 57, 62, 65), (45, 52, 57, 61, 67)]*2
def put(buf, x, at, g=1.0, pan=0.0):
    i = int(at*SR) % N; idx = (i+np.arange(len(x))) % N
    buf[idx, 0] += x*g*np.sqrt((1-pan)/2); buf[idx, 1] += x*g*np.sqrt((1+pan)/2)
def pad(f, d, br):
    t = t_(d); y = np.zeros(len(t))
    for det in (-.0035, 0, .0041):
        ph = 2*np.pi*f*(1+det)*t+rg.random()*6; y += sum(np.sin(k*ph)/k*np.exp(-k*(.55-br)) for k in range(1, 9))
    e = np.minimum(1, t/1.4)*np.minimum(1, (d-t)/1.8); return y*e*(1+.12*np.sin(2*np.pi*.17*t))
def rev(x, sec=3.2, wet=.35):
    n = int(SR*sec); out = np.empty_like(x)
    for c in (0, 1):
        ir = filt(rg.standard_normal(n), 3800)*np.exp(-np.arange(n)/SR*2.1); ir /= np.sqrt((ir**2).sum()); w = fftconvolve(np.concatenate([x[-n:, c], x[:, c]]), ir)[n:n+len(x)]; out[:, c] = x[:, c]+w*wet
    return out
def pluck(n, br=.5, d=.5): return filt(tone(f_(n), d*2, d*.35, (1, .5*br, .4*br, .2*br, .1*br), .004), 1200+4500*br)
def kick(): return sweep(105, 42, .32, .11, .4)
def hat(d=.03): return noise(.12, d, 6500, 14000)
def snare(): return mix((noise(.28, .07, 900, 7000), 0, .8), (tone(185, .15, .04), 0, .5))
def bass(n, d): t = t_(d); return filt(np.sign(np.sin(2*np.pi*f_(n)*t))*.4+np.sin(2*np.pi*f_(n)*t), 320)*np.minimum(1, t/.01)*np.minimum(1, (d-t)/.06)
def song(kind):
    x = np.zeros((N, 2)); dr = np.zeros((N, 2)); br = {'calm': .14, 'boss': .3, 'shop': .1}[kind]; sh = -2 if kind == 'boss' else 0
    for b, c in enumerate(CH):
        T0 = b*4*B; c = [n+sh for n in c]
        if kind == 'boss': c[3] = c[3]-(1 if b % 4 == 3 else 0)
        for i, n in enumerate(c[1:]): put(x, pad(f_(n), 4*B+1.6, br), T0, .05, (-.6, .5, -.2, .6)[i])
        if kind == 'calm':
            put(x, bass(c[0]-12, 1.4*B), T0, .2); put(x, bass(c[0]-12, .9*B), T0+2.5*B, .15)
            seq = (4, 2, 3, 1, 4, 3, 2, 3)
            for i, k in enumerate(seq):
                if (b*3+i*5) % 7 != 0: put(x, pluck(c[k]+12, .35+.2*np.sin(b*.7+i)), T0+i*B/2, .10, .55*np.sin(i*1.3+b)); put(x, pluck(c[k]+12, .15), T0+i*B/2+.75*B, .035, -.5*np.sin(i*1.3+b))
            put(dr, kick(), T0, .34); put(dr, kick(), T0+2.5*B, .26)
            for h in (1, 3): put(dr, snare(), T0+h*B, .10)
            for h in range(8): put(dr, hat(.02+.03*(h % 4 == 3)), T0+h*B/2+(.03 if h % 2 else 0), .045, .3)
        elif kind == 'boss':
            for i in range(8): put(x, bass(c[0]-12+(12 if i in (3, 6) else 0), .42*B), T0+i*B/2, .2)
            for i in range(16): put(x, pluck(c[(1, 3, 2, 4, 3, 2)[i % 6]]+(12 if i % 3 == 0 else 0), .8, .3), T0+i*B/4, .055, .6*np.sin(i*.9))
            for h in range(4): put(dr, kick(), T0+h*B, .42)
            for h in (1, 3): put(dr, snare(), T0+h*B, .2)
            for h in range(16): put(dr, hat(.015), T0+h*B/4, .05 if h % 2 else .075, -.2)
        else:
            put(x, bass(c[0]-12, 2.6*B), T0, .15)
            for i, k in enumerate((1, 3, 4, 2, 3, 4)): put(x, tone(f_(c[k]+12), 1.6, .4, (1, .05, .35, .02, .08), .003), T0+(0, .75, 1.5, 2.25, 2.75, 3.5)[i]*B, .075, .5*np.cos(i*2+b))
            for h in range(8):
                if h % 2: put(dr, hat(.018), T0+h*B/2+.03, .05, .4)
            put(dr, filt(kick(), 300), T0, .24)
    y = rev(x)+dr*.9+rev(dr, 1.2, .0)*0; y = np.tanh(y*1.15); return y/np.abs(y).max()*.72
for k in ('calm', 'boss', 'shop'):
    y = song(k); wavfile.write(f'/tmp/{k}.wav', SR, (y*32767).astype(np.int16))
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', f'/tmp/{k}.wav', '-c:a', 'libvorbis', '-q:a', '4', f'{A}/music_{k}.ogg'], check=True)
print(sorted(os.listdir(A)))
