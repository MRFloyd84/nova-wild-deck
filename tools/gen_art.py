#!/usr/bin/env python3
"""Erzeugt alle Grafiken von NOVA – Wild Deck. Keine fremden Bilder, alles gezeichnet per Code.
Aufruf: python3 tools/gen_art.py   (braucht numpy, pillow, cairocffi)"""
import json, math, os, random
import numpy as np, cairocffi as cairo
from PIL import Image
R = os.path.join(os.path.dirname(__file__), '..'); A = os.path.join(R, 'assets/art')
os.makedirs(A, exist_ok=True)
D = lambda f: json.load(open(os.path.join(R, 'data', f + '.json')))
PAL = {'071014': '0a0514', 'efe6cf': 'f6ecff', '7fc4ff': '3fe0ff', 'ff6f61': 'ff3f8e', 'ffb454': 'ff9f43', '7ddc9a': '7dff9b', '58b7f2': '2fd6ff', '63d2a4': '5cf5c0', 'ffd84d': 'ffe04d',
 'ff5a4d': 'ff3b4e', '0b171c': '100824', 'c06bd6': 'c04dff', '9fdcf2': 'a5f0ff', 'fff0c8': 'fff3d0', 'c9532d': 'e0407a', '8f8cff': '7d7bff'}
def hx(s): s = PAL.get(s, s); return tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
INK = hx('071014')
CLS = {k: hx(v['color']) for k, v in D('shop')['classes'].items()}
SUIT = [hx('7fc4ff'), hx('ff6f61'), hx('ffb454'), hx('7ddc9a')]
BONE = hx('efe6cf')
mix = lambda a, b, t: tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))

# ------------------------------------------------------------------ Zeichenhilfe
B4 = np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]) / 16.0

class Pix:
    """Zeichnet mit cairo in kleiner Auflösung und rastert dann auf eine feste Palette (Ordered Dithering)."""
    def __init__(s, w, h):
        s.w, s.h = w, h
        s.sf = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h); s.c = cairo.Context(s.sf)
        s.c.set_line_cap(cairo.LINE_CAP_ROUND); s.c.set_line_join(cairo.LINE_JOIN_ROUND)
    def col(s, c, a=1.0): s.c.set_source_rgba(c[0]/255, c[1]/255, c[2]/255, a)
    def fill(s, c, a=1.0): s.col(c, a); s.c.fill()
    def stroke(s, c, w=1.5, a=1.0): s.col(c, a); s.c.set_line_width(w); s.c.stroke()
    def circ(s, x, y, r): s.c.new_sub_path(); s.c.arc(x, y, r, 0, 7)
    def ell(s, x, y, rx, ry, rot=0, a0=0, a1=2*math.pi):
        s.c.save(); s.c.translate(x, y); s.c.rotate(rot); s.c.scale(rx, ry); s.c.new_sub_path(); s.c.arc(0, 0, 1, a0, a1); s.c.restore()
    def poly(s, pts, close=True):
        s.c.new_sub_path()
        for p in pts: s.c.line_to(*p)
        if close: s.c.close_path()
    def ball(s, x, y, r, c, lx=-.4, ly=-.4):
        g = cairo.RadialGradient(x+lx*r, y+ly*r, r*.1, x, y, r*1.05)
        for t, k in ((0, mix(c, (255,255,255), .55)), (.45, c), (1, mix(c, INK, .75))): g.add_color_stop_rgb(t, *[v/255 for v in k])
        s.circ(x, y, r); s.c.set_source(g); s.c.fill()
    def glow(s, x, y, r, c, a=.8):
        g = cairo.RadialGradient(x, y, 0, x, y, r)
        g.add_color_stop_rgba(0, *[v/255 for v in c], a); g.add_color_stop_rgba(1, *[v/255 for v in c], 0)
        s.circ(x, y, r); s.c.set_source(g); s.c.fill()
    def rgba(s):
        b = np.frombuffer(s.sf.get_data(), np.uint8).reshape(s.h, s.sf.get_stride()//4, 4)[:, :s.w].astype(float)
        a = b[..., 3:4]; rgb = np.where(a > 0, b[..., 2::-1] * 255 / np.maximum(a, 1), 0)
        return np.concatenate([rgb, a], 2)
    def quant(s, pal, hard=True):
        im = s.rgba(); h, w = im.shape[:2]; p = np.array(pal, float)
        th = np.tile(B4, (h//4+1, w//4+1))[:h, :w] - .47
        x = im[..., :3] + th[..., None] * 34
        d = ((x[:, :, None] - p[None, None]) ** 2 * [.3, .59, .11]).sum(-1)
        out = np.zeros((h, w, 4), np.uint8); out[..., :3] = p[d.argmin(-1)]
        out[..., 3] = np.where(im[..., 3] / 255 + th * .5 > .5, 255, 0) if hard else im[..., 3]
        return Image.fromarray(out)

def ramp(c, n=5): return [mix(INK, c, (i+1)/n) for i in range(n)] + [mix(c, (255,255,255), .45), mix(c, (255,255,255), .8)]

def star(p, x, y, r, c, n=4, inner=.28, rot=0, a=1):
    p.poly([(x+math.sin(rot+i*math.pi/n)*(r if i%2==0 else r*inner), y-math.cos(rot+i*math.pi/n)*(r if i%2==0 else r*inner)) for i in range(2*n)]); p.fill(c, a)

# ------------------------------------------------------------------ Farbsymbole (Pixelraster)
SUITS = {
'spade': ["....#....","...###...","..#####..",".#######.","#########","#########",".##.#.##.","....#....","..#####.."],
'heart': [".##...##.","####.####","#########","#########",".#######.","..#####..","...###...","....#....","........."],
'diamond':["....#....","...###...","..#####..",".#######.","#########",".#######.","..#####..","...###...","....#...."],
'club':  ["...###...","..#####..","..#####..","...###...",".#######.","#########",".##.#.##.","....#....","...###..."]}
def grid(rows, c, hi=None):
    im = Image.new('RGBA', (len(rows[0]), len(rows)))
    for y, r in enumerate(rows):
        for x, k in enumerate(r):
            if k == '#':
                v = c
                if hi and (y == 0 or rows[y-1][x] != '#'): v = hi
                im.putpixel((x, y), v + (255,))
    return im
for i, k in enumerate(['spade', 'heart', 'diamond', 'club']):
    grid(SUITS[k], SUIT[i], mix(SUIT[i], (255,255,255), .5)).save(f'{A}/suit_{i}.png')
    grid(SUITS[k], (255,255,255)).save(f'{A}/suitw_{i}.png')

# ------------------------------------------------------------------ Kartenkörper 60x84
CW, CH = 60, 84
def body(fill, edge, tex=None, hi=None):
    fill = tuple(fill)
    im = np.zeros((CH, CW, 4), np.uint8)
    yy, xx = np.mgrid[0:CH, 0:CW]
    # abgeschrägte Terminal-Ecken statt runder Ecken
    cut = np.minimum(xx, CW-1-xx) + np.minimum(yy, CH-1-yy)
    m = cut >= 4
    im[m] = list(fill) + [255]
    if tex is not None:
        c, a = tex(xx, yy); im[..., :3][m] = (im[..., :3][m] * (1-a[m][:, None]) + c[m] * a[m][:, None]).astype(np.uint8)
    e = m & ((cut == 4) | (cut == 5) | (xx < 2) | (xx > CW-3) | (yy < 2) | (yy > CH-3))
    im[e] = list(edge) + [255]
    if hi:
        h = m & ~e & ((yy == 2) | (xx == 2)); im[h] = list(hi) + [255]
        l = m & ~e & ((yy == CH-3) | (xx == CW-3)); im[l] = list(mix(fill, INK, .5)) + [255]
    return Image.fromarray(im)
def rnd(seed): return np.random.default_rng(seed)
def dith(v, xx, yy, n=4): return (np.floor(v * n + B4[yy % 4, xx % 4]) / n).clip(0, 1)
def solid(c, xx): return np.broadcast_to(np.array(c, float), xx.shape + (3,))
FACE = hx('170b30')
T = {}
def face(x, y):
    v = np.clip((y-46)/38, 0, 1); gx = np.abs(((x-29.5)/(np.maximum(y-44, 1)*.22)) % 2-1) < .16; gy = np.isin(y, (50, 54, 59, 65, 72, 80)); g = (gx | gy) & (y > 47)
    return np.where((y % 2 == 0)[..., None], hx('1d0f3c'), hx('150a2b')).astype(float), np.where(g, 0, 1)*.8
for i in range(4):
    c = SUIT[i]; T['plain_%d' % i] = body(mix(FACE, c, .22), mix(c, INK, .12), face, mix(c, INK, .62))
T[''] = T['plain_0']
T['gold'] = body(hx('6b4413'), hx('ffcf6b'), lambda x, y: (solid(hx('b87a22'), x), dith((np.sin((x+y*.6)*.16)+1)/2, x, y)), hx('ffe3a1'))
def crystal(x, y):
    v = np.abs(((x*1.7+y) % 34) - 17)/17; w = np.abs(((x*1.3-y+80) % 27) - 13)/13; return solid(hx('9fdcf2'), x), dith(v*w, x, y, 5)*.62
T['crystal'] = body(hx('1c4a66'), hx('d8f6ff'), crystal, hx('ffffff'))
def plasma(x, y):
    v = np.abs(np.sin(x*.19+np.sin(y*.13)*2.2)+np.sin(y*.11+x*.05)); return np.where((v > .9)[..., None], hx('ff4fa0'), hx('7a2bd0')).astype(float), (dith(1-np.minimum(v, 1), x, y, 3)*.75)
T['plasma'] = body(hx('240f3f'), hx('ff7ac0'), plasma, hx('b04bff'))
def obs(x, y):
    k = np.floor((x*.9+y*.5)/9)+np.floor((y*.9-x*.5+60)/12)*3; return solid(hx('39304f'), x), ((k*37 % 7)/7)*.9
T['obsidian'] = body(hx('0a0810'), hx('6c5a94'), obs, hx('8a7ab8'))
r_ = rnd(3).random((CH, 1))
def chrome(x, y):   # Chrom der Achtziger: Himmel oben, Horizontlinie, Boden unten
    v = np.where(y < 44, y/44, (y-44)/40); sky = np.array(hx('24407a'))*(1-v[..., None])+np.array(hx('d8f4ff'))*v[..., None]; gr = np.array(hx('2a1440'))*(1-v[..., None])+np.array(hx('c9a0d8'))*v[..., None]
    return np.where((y < 44)[..., None], sky, gr), np.full(x.shape, .8)
T['titanium'] = body(hx('5a6488'), hx('e6f0ff'), chrome, hx('ffffff'))
def holo(x, y):
    h = ((x*1.2+y) % 60)/60; c = np.stack([np.abs((h*6+o) % 6-3)-1 for o in (0, 4, 2)], -1).clip(0, 1); return c*150+50, np.where((x+y) % 3 == 0, .75, .5)
T['holo'] = body(hx('1b3138'), hx('b6fff4'), holo, hx('ffffff'))
def anti(x, y):
    d = np.hypot(x-30, y-42); return solid(hx('c9bfa6'), x), dith((np.sin(d*.55)+1)/2, x, y, 3)*.75
T['antimatter'] = body(BONE, hx('ff5a4d'), anti, hx('ffffff'))
for k, v in T.items(): v.save(f"{A}/card_{k or 'plain'}.png")

# Kartenrückseiten
def sunset(p, cx, cy, r, top='ffe04d', bot='ff2e97', bars=5):
    g = cairo.LinearGradient(0, cy-r, 0, cy+r); g.add_color_stop_rgb(0, *[v/255 for v in hx(top)]); g.add_color_stop_rgb(1, *[v/255 for v in hx(bot)]); p.circ(cx, cy, r); p.c.save(); p.c.clip(); p.c.rectangle(cx-r, cy-r, 2*r, 2*r); p.c.set_source(g); p.c.fill(); p.c.set_operator(cairo.OPERATOR_CLEAR)
    for i in range(bars): y = cy+r*(.02+.2*i); p.c.rectangle(cx-r, y, 2*r, r*(.045+.022*i)); p.c.fill()
    p.c.restore()
def road(p, w, h, hz_, c, n=7):
    for i in range(-n, n+1): p.poly([(w/2+i*w*.05, hz_), (w/2+i*w*.32, h)], False); p.stroke(c, 1)
    for i in range(7): y = hz_+(h-hz_)*(i/6)**1.8; p.poly([(0, y), (w, y)], False); p.stroke(c, 1)
MAG, CYA, VIO, ORA = hx('ff2e97'), hx('2fe6ff'), hx('5a2a9c'), hx('ff9f43')
def back(name, col, draw, fill='0e0620'):
    im = body(hx(fill), hx(col), None, mix(hx(col), INK, .6)).copy(); p = Pix(CW-10, CH-10); draw(p); q = p.quant([INK, hx('1a0b36'), VIO, MAG, CYA, ORA, hx('ffe04d'), hx('ff5f6d'), BONE, hx('24105a'), hx('5cf5c0'), hx('ff3b4e'), hx('7a1f2e'), hx('12482c'), hx('8b7bb5'), hx('c04dff')]); im.alpha_composite(q, (5, 5)); im.save(f'{A}/{name}.png')
def b_std(p):
    sunset(p, 25, 27, 15); road(p, 50, 74, 44, hx('5a2a9c')); star(p, 25, 58, 9, CYA, 4, .3); star(p, 25, 58, 5, BONE, 4, .3, .785)
def b_sun(p):
    p.c.rectangle(0, 0, 50, 74); p.fill(hx('24105a')); sunset(p, 25, 36, 21, bars=5); [(p.poly([(x, 74), (x+2, 40)], False), p.stroke(INK, 2), [(p.poly([(x+2, 40), (x+2+9*math.cos(q), 40+6*math.sin(q)-2)], False), p.stroke(INK, 2)) for q in (-.3, .3, 2.8, 3.5, -1.2)]) for x in (6, 42)]
def b_cir(p):
    random.seed(4)
    for i in range(16): x, y = random.randint(2, 47), random.randint(2, 71); d = random.choice([-8, 8, 12]); p.poly([(x, y), (x+d, y), (x+d+6, y+7), (x+d+6, y+16)], False); p.stroke(hx('12482c'), 1.4); p.circ(x, y, 1.7); p.fill(hx('5cf5c0'))
    p.c.rectangle(14, 26, 22, 22); p.fill(INK); p.c.rectangle(14, 26, 22, 22); p.stroke(hx('5cf5c0'), 1.5); [(p.c.rectangle(16+i*5, 23, 2, 3), p.c.rectangle(16+i*5, 48, 2, 3), p.c.rectangle(11, 28+i*5, 3, 2), p.c.rectangle(36, 28+i*5, 3, 2), p.fill(ORA)) for i in range(4)]; star(p, 25, 37, 7, ORA)
def b_pix(p):
    inv = ["....#....", "...###...", "...#.#...", "..##.##..", "#.#####.#", "###.#.###", "##.....##", "...#.#..."]; [[(p.c.rectangle(7+(x*4), 6+k*24+y*2.4, 4, 2.4), p.fill([CYA, MAG, ORA][k])) for x, c in enumerate(r) if c == '#'] for k in range(3) for y, r in enumerate(inv)]
def b_tap(p):
    [(p.c.rectangle(3, y, 44, 28), p.fill(hx(c)), p.c.rectangle(7, y+4, 36, 13), p.fill(BONE), p.c.rectangle(13, y+8, 24, 8), p.fill(INK), p.circ(18, y+12, 3), p.fill(hx('8b7bb5')), p.circ(32, y+12, 3), p.fill(hx('8b7bb5')), p.poly([(12, y+28), (15, y+21), (35, y+21), (38, y+28)]), p.fill(INK)) for y, c in ((5, 'ff2e97'), (40, '2fe6ff'))]
def b_hol(p):
    [(p.poly([(25+r*math.cos(i*math.pi/3+r*.06), 37+r*1.4*math.sin(i*math.pi/3+r*.06)) for i in range(6)]), p.stroke([MAG, CYA, ORA, hx('5cf5c0'), hx('c04dff')][(r//5) % 5], 2.4)) for r in range(4, 34, 5)]
def b_fai(p):
    [(p.c.rectangle(0, y, 50, 2), p.fill(hx('7a1f2e'))) for y in range(0, 74, 5)]; p.poly([(25, 16), (45, 54), (5, 54)]); p.fill(hx('ff3b4e')); p.c.rectangle(23, 28, 4, 14); p.fill(INK); p.c.rectangle(23, 45, 4, 4); p.fill(INK)
def b_grd(p):
    [(p.poly([(25, 37), (25+50*math.cos(i*math.pi/12), 37+60*math.sin(i*math.pi/12))], False), p.stroke(VIO, 1)) for i in range(24)]; [(p.c.rectangle(25-r*.62, 37-r, r*1.24, 2*r), p.stroke(mix(CYA, MAG, r/36), 1.6)) for r in (5, 10, 16, 24, 34)]
for n, c, f in (('std', 'ff2e97', b_std), ('sunset', 'ff9f43', b_sun), ('circuit', '5cf5c0', b_cir), ('pixel', '2fe6ff', b_pix), ('tape', 'ffe04d', b_tap), ('holo', 'c04dff', b_hol), ('failure', 'ff3b4e', b_fai), ('grid', '7d7bff', b_grd)): back('back_'+n, c, f)

# ------------------------------------------------------------------ Bildkarten: Kadett, Navigatorin, Kommandant (36x40)
def court(rank, s):
    c = SUIT[s]; p = Pix(36, 44); d1, d2 = mix(c, INK, .6), mix(c, INK, .35); lt = mix(c, (255,255,255), .55); skin = [hx('c98f6b'), hx('f0c4a4'), hx('8d5a3c'), hx('d9a87f')][(s+rank) % 4]; sh = mix(skin, INK, .35)
    for i, y in enumerate((3, 7, 11, 15, 19, 23, 27)): w = math.sqrt(max(0, 15.5**2-(y-17)**2)); p.c.rectangle(18-w, y, 2*w, 3-.25*i); p.fill(mix(hx('ff9f43'), hx('ff2e97'), i/6), .75)
    def shades(y, w=6.4):
        for x in (18-w-.6, 18.6): p.c.rectangle(x, y, w, 4.2); p.fill(INK); p.poly([(x+1, y+3.4), (x+w-1.6, y+.8)], False); p.stroke(hx('2fe6ff') if x < 18 else hx('ff2e97'), 1.2)
        p.c.rectangle(17, y+.6, 2, 1.2); p.fill(INK)
    if rank == 11:   # Bube: Fahrer mit Rennhelm
        p.poly([(3, 44), (5, 35), (12, 31), (24, 31), (31, 35), (33, 44)]); p.fill(d1); p.poly([(13, 31), (18, 38), (23, 31)]); p.fill(c); p.poly([(18, 38), (18, 44)], False); p.stroke(lt, 1.2)
        p.poly([(6, 14), (10, 6), (18, 3.5), (26, 6), (30, 14), (29.5, 26), (25, 31), (11, 31), (6.5, 26)]); p.fill(c); p.poly([(18, 3.5), (26, 6), (30, 14), (29.5, 26), (25, 31), (18, 31)]); p.fill(d2, .55)
        p.poly([(16, 3.5), (20, 3.5), (20, 13), (16, 13)]); p.fill(BONE); p.poly([(7.5, 14), (28.5, 14), (28, 22.5), (23, 25), (13, 25), (8, 22.5)]); p.fill(INK)
        g = cairo.LinearGradient(0, 14, 0, 25); [g.add_color_stop_rgb(o, *[v/255 for v in hx(k)]) for o, k in ((0, '3a1a7a'), (.5, 'ff2e97'), (.75, 'ff9f43'), (.8, '2a0f4a'), (1, '2fe6ff'))]
        p.poly([(9, 15.2), (27, 15.2), (26.6, 21.8), (22.6, 23.8), (13.4, 23.8), (9.4, 21.8)]); p.c.set_source(g); p.c.fill(); p.poly([(12, 21), (16, 16)], False); p.stroke((255,255,255), 1.4)
        [(p.poly([(14+i*2.4, 27), (14+i*2.4, 29.4)], False), p.stroke(INK, 1.1)) for i in range(4)]
    elif rank == 12: # Dame: Synth-Sängerin mit Löwenmähne
        hair = [hx('3a4a9c'), hx('ff5a3c'), hx('ffd76a'), hx('5a2a8c')][s]; hl = mix(hair, (255,255,255), .35)
        p.poly([(2, 30), (2, 18), (5, 9), (11, 3), (18, 1.5), (25, 3), (31, 9), (34, 18), (34, 30), (29, 36), (24, 31), (12, 31), (7, 36)]); p.fill(hair)
        [(p.poly([(18+x, 5), (18+x*2.1, 15), (18+x*1.9, 29)], False), p.stroke(hl, 1.1)) for x in (-6.5, -4, 4, 6.5)]
        p.poly([(5, 44), (8, 36), (14, 33), (22, 33), (28, 36), (31, 44)]); p.fill(d2); p.c.rectangle(15.5, 25, 5, 9); p.fill(sh); p.ell(18, 18, 7, 9); p.fill(skin); p.poly([(10.5, 14), (13, 7), (18, 9), (23, 7), (25.5, 14), (21, 11), (18, 12.5), (15, 11)]); p.fill(hair)
        shades(14.6, 5.8); p.poly([(18, 19.5), (17.4, 21.4)], False); p.stroke(sh, .9); p.ell(18, 23.6, 2.5, 1.1); p.fill(hx('ff2e97'))
        for x in (9.6, 26.4): p.poly([(x, 21), (x-2, 26), (x+2, 26)]); p.fill(hx('ffe04d'))
        p.poly([(12, 35), (18, 43), (24, 35)], False); p.stroke(lt, 1.6); star(p, 18, 41, 3.4, hx('ffe04d')); p.c.rectangle(8, 9.4, 20, 1.8); p.fill(c)
    else:            # König: Automatenboss mit Krone, Spiegelbrille und Schulterpolstern
        beard = [hx('b9c6e8'), hx('7a2f1c'), hx('f0dca0'), hx('2e2440')][s]
        p.poly([(1, 44), (1, 35), (9, 31), (27, 31), (35, 35), (35, 44)]); p.fill(d1); p.poly([(12, 31), (18, 41), (24, 31)]); p.fill(BONE); p.poly([(16.4, 33), (19.6, 33), (20.4, 43), (18, 45), (15.6, 43)]); p.fill(c); p.poly([(9, 31), (14, 42)], False); p.stroke(c, 1.6); p.poly([(27, 31), (22, 42)], False); p.stroke(c, 1.6)
        p.ell(18, 19, 8, 9.5); p.fill(skin); p.poly([(9.6, 18), (10, 27), (14, 32), (18, 33.5), (22, 32), (26, 27), (26.4, 18), (23.5, 22.6), (18, 21.4), (12.5, 22.6)]); p.fill(beard); [(p.poly([(18+x, 25), (18+x*.8, 31)], False), p.stroke(mix(beard, INK, .3), .8)) for x in (-4.5, -2, 2, 4.5)]; p.ell(18, 24.6, 2.7, 1); p.fill(sh)
        p.poly([(8, 13.4), (6.5, 3), (12, 8), (18, .8), (24, 8), (29.5, 3), (28, 13.4)]); p.fill(hx('ffcf4d')); p.poly([(8, 13.4), (28, 13.4), (28, 10.8), (8, 10.8)]); p.fill(hx('c9702a')); [(p.circ(x, 8.4, 1.4), p.fill(k)) for x, k in ((12, hx('2fe6ff')), (18, hx('ff2e97')), (24, hx('2fe6ff')))]
        shades(14.4)
    pal = [INK, d1, d2, c, lt, skin, sh, mix(skin, (255,255,255), .3), BONE] + [hx(h) for h in ('ff9f43','ff2e97','c9702a','ffcf4d','ffe04d','2fe6ff','3a1a7a','2a0f4a','3a4a9c','ff5a3c','ffd76a','5a2a8c','b9c6e8','7a2f1c','f0dca0','2e2440','b0306a','7d3a6a')] + [mix(hx('ff9f43'), hx('ff2e97'), t) for t in (.3, .6)]
    return p.quant(pal)
for r in (11, 12, 13):
    for s in range(4): court(r, s).save(f'{A}/court_{r}_{s}.png')

# ------------------------------------------------------------------ Siegel 13x13 und Eigenschafts-Glyphen 11x11
SEAL = {'time': ('58b7f2', ["#####","#...#",".#.#.","..#..",".#.#.","#...#","#####"]), 'energy': ('ffd84d', ["...##","..##.",".##..","#####","..##.",".##..","##..."]),
 'gravity': ('8f8cff', ["..#..","..#..","..#..","#.#.#",".###.","..#..","#####"]), 'chaos': ('ff6b6b', ["#...#",".#.#.","..#..","#####","..#..",".#.#.","#...#"]),
 'quantum': ('63d2a4', [".###.","#...#","#...#","#...#","#.#.#","#..#.",".##.#"])}
for k, (c, g) in SEAL.items():
    p = Pix(15, 15); c = hx(c); p.poly([(7.5+7*math.cos(i*math.pi/4+math.pi/8), 7.5+7*math.sin(i*math.pi/4+math.pi/8)) for i in range(8)]); p.fill(mix(c, INK, .35))
    p.poly([(7.5+6*math.cos(i*math.pi/4+math.pi/8), 7.5+6*math.sin(i*math.pi/4+math.pi/8)) for i in range(8)]); p.stroke(mix(c, (255,255,255), .5), 1)
    im = p.quant([mix(c, INK, .35), mix(c, (255,255,255), .5), c]); im.alpha_composite(grid(g, (255,255,255)), (5, 4)); im.save(f'{A}/seal_{k}.png')
TR = {'charged': ('58b7f2', ["..#..","..#..","#####","..#..","..#.."]), 'polarized': ('ff6b6b', ["#...#","#...#","#####","#...#","#...#"]), 'resonant': ('ffb454', [".#...","#.#.#","...#.",".#...","#.#.#"]),
 'wild': ('ffffff', ["#.#.#",".###.","#####",".###.","#.#.#"]), 'lucrative': ('ffd84d', ["..#..",".###.","#####",".###.","..#.."]), 'anchored': ('cbd7dd', ["#####","#...#","#...#",".#.#.","..#.."]), 'evolving': ('63d2a4', ["..#..",".###.","#.#.#","..#..","..#.."])}
for k, (c, g) in TR.items():
    im = Image.new('RGBA', (11, 11), hx('0b171c') + (255,)); c = hx(c)
    for i in range(11):
        for q in ((i, 0), (i, 10), (0, i), (10, i)): im.putpixel(q, c + (255,))
    im.alpha_composite(grid(g, mix(c, (255,255,255), .3)), (3, 3)); im.save(f'{A}/trait_{k}.png')
g = ["..###..",".#####.","##.#.##","#######","##.#.##",".#####.","..###.."]
p = Pix(12, 12); star(p, 6, 6, 6, hx('ffb454'), 4, .42); p.circ(6, 6, 2.2); p.fill(hx('fff0c8')); p.quant([hx('ffb454'), hx('fff0c8'), hx('c97a2a')]).save(f'{A}/lumen.png')

# ------------------------------------------------------------------ Motive für Anomalien (48x48)
W = 48; C = 24
M = {}
def motif(f): M[f.__name__.rstrip('_')] = f; return f
@motif
def atom(p, a, b):
    for i in range(3): p.ell(C, C, 19, 7, i*math.pi/3); p.stroke(b, 1.6); q = i*2.1+.4; p.circ(C+19*math.cos(q)*math.cos(i*math.pi/3)-7*math.sin(q)*math.sin(i*math.pi/3), C+19*math.cos(q)*math.sin(i*math.pi/3)+7*math.sin(q)*math.cos(i*math.pi/3), 2.4); p.fill(BONE)
    for x, y, c in ((-3, -2, a), (3, -1, b), (0, 3, a)): p.ball(C+x, C+y, 4.6, c)
@motif
def wave(p, a, b):
    p.circ(C, C, 19); p.fill(mix(b, INK, .8)); p.circ(C, C, 19); p.stroke(b, 1.5)
    for k in range(3): p.poly([(x, C+math.sin(x*.42+k)*(9-abs(x-24)*.35)*(1-k*.3)) for x in range(7, 42)], False); p.stroke(mix(a, (255,255,255), .6-k*.3), 1.8-k*.4)
@motif
def moon(p, a, b):
    p.ball(C, C, 18, a)
    for x, y, r in ((18, 18, 4), (29, 24, 5), (20, 31, 3), (31, 14, 2.4), (13, 26, 2)): p.circ(x, y, r); p.fill(mix(a, INK, .45)); p.ell(x+.6, y+.8, r*.8, r*.75); p.fill(mix(a, INK, .2))
@motif
def binary(p, a, b):
    p.ell(C, C, 19, 9, -.5); p.stroke(mix(b, INK, .4), 1.2); p.glow(15, 29, 13, b); p.glow(33, 18, 15, a); p.ball(15, 29, 7, b); p.ball(33, 18, 9, a)
@motif
def trinary(p, a, b):
    for i, c in enumerate((a, b, BONE)): q = i*2.094-1.57; p.poly([(C+13*math.cos(q+t*.1)*(1-t*.012), C+13*math.sin(q+t*.1)*(1-t*.012)) for t in range(0, 19)], False); p.stroke(mix(c, INK, .45), 2); p.ball(C+13*math.cos(q), C+13*math.sin(q), 6, c)
@motif
def chain(p, a, b):
    for i in range(5): x = 7+i*8.5; y = 32-math.sin(i/4*math.pi)*16; p.poly([(x, y), (7+(i+1)*8.5, 32-math.sin((i+1)/4*math.pi)*16)], False) if i < 4 else None; p.stroke(b, 1); p.ball(x, y, 3+i*.8, mix(a, b, i/4))
@motif
def prism(p, a, b):
    p.poly([(2, 30), (20, 24)], False); p.stroke(BONE, 1.8)
    for i, k in enumerate((hx('ff6b6b'), hx('ffb454'), hx('ffd84d'), hx('63d2a4'), hx('58b7f2'))): p.poly([(28, 22+i), (47, 17+i*5)], False); p.stroke(k, 2)
    p.poly([(24, 8), (39, 35), (9, 35)]); p.fill(mix(a, INK, .6)); p.poly([(24, 8), (39, 35), (9, 35)]); p.stroke(mix(a, (255,255,255), .4), 1.8)
@motif
def redshift(p, a, b):
    for i in range(6, 0, -1): p.ell(14+i*2.6, C, i*3.1, i*3.1); p.stroke(mix(hx('ff6f61'), hx('5d1f24'), i/6), 2)
    p.ball(13, C, 5, hx('ff8a6b'))
@motif
def lamp(p, a, b):
    p.glow(C, 20, 19, hx('ffb454'), .7); p.poly([(18, 32), (30, 32), (33, 13), (24, 5), (15, 13)]); p.fill(mix(hx('ffb454'), INK, .5)); star(p, C, 20, 8, hx('fff0c8')); p.poly([(18, 32), (30, 32), (33, 13), (24, 5), (15, 13)]); p.stroke(a, 1.6); p.c.rectangle(17, 33, 14, 4); p.fill(a); p.c.rectangle(20, 38, 8, 3); p.fill(mix(a, INK, .4))
@motif
def mossmoon(p, a, b):
    p.ball(C, 26, 15, a); random.seed(4)
    for i in range(26): q = random.uniform(-2.9, -.2); r = 15+random.uniform(-3, 1); x, y = C+r*math.cos(q), 26+r*math.sin(q); p.poly([(x, y), (x+3*math.cos(q), y+3*math.sin(q))], False); p.stroke(mix(a, (220,255,180), random.random()*.6), 1.4)
    p.circ(36, 10, 2.5); p.fill(BONE)
@motif
def eclipse(p, a, b):
    p.glow(C, C, 23, a, .9); p.circ(C, C, 15); p.fill(INK); p.ell(C, C, 15, 15, 0, 3.6, 5.6); p.stroke((255,255,255), 1.8); star(p, 34, 13, 5, (255,255,255))
@motif
def stairs(p, a, b):
    for i in range(4): p.c.rectangle(6+i*9, 34-i*8, 9, 9+i*8); p.fill(mix(b, INK, .65-i*.12)); p.c.rectangle(6+i*9, 34-i*8, 9, 2); p.fill(a)
    p.ball(37.5, 6, 3, hx('ffb454'))
def _eye(p, a, r=9, n=0):
    p.c.move_to(4, C); p.c.curve_to(14, 7, 34, 7, 44, C); p.c.curve_to(34, 41, 14, 41, 4, C); p.c.close_path(); p.fill(mix(a, INK, .75)); p.c.move_to(4, C); p.c.curve_to(14, 7, 34, 7, 44, C); p.c.curve_to(34, 41, 14, 41, 4, C); p.c.close_path(); p.stroke(a, 1.8); p.ball(C, C, r, a); p.circ(C, C, r*.45); p.fill(INK); p.circ(C-2.5, C-3, 1.5); p.fill((255,255,255))
@motif
def eye(p, a, b): _eye(p, a)
@motif
def bigeye(p, a, b):
    for i in range(12): q = i*math.pi/6; p.poly([(C+15*math.cos(q), C+15*math.sin(q)), (C+22*math.cos(q), C+22*math.sin(q))], False); p.stroke(hx('ffb454'), 2)
    p.glow(C, C, 22, a, .7); _eye(p, b, 10); p.ell(C, C, 1.6, 8); p.fill(INK)
@motif
def anchor(p, a, b):
    p.circ(C, 9, 4); p.stroke(a, 2.4); p.poly([(C, 13), (C, 41)], False); p.stroke(a, 3); p.poly([(15, 19), (33, 19)], False); p.stroke(a, 2.6); p.ell(C, 27, 15, 14, 0, .15, math.pi-.15); p.stroke(b, 3.2)
    for x in (8, 40): p.poly([(x-4, 31), (x, 23), (x+4, 31)]); p.fill(b)
@motif
def flame(p, a, b):
    for s, c in ((1, hx('c9532d')), (.7, hx('ffb454')), (.38, hx('fff0c8'))): p.c.move_to(C, 42-34*s); p.c.curve_to(C+16*s, 42-18*s, C+14*s, 42, C, 42); p.c.curve_to(C-14*s, 42, C-16*s, 42-16*s, C-4*s, 42-22*s); p.c.close_path(); p.fill(c)
@motif
def crate(p, a, b):
    p.poly([(24, 5), (42, 14), (42, 34), (24, 44), (6, 34), (6, 14)]); p.fill(mix(a, INK, .5)); p.poly([(24, 5), (42, 14), (24, 23), (6, 14)]); p.fill(a); p.poly([(24, 23), (42, 14), (42, 34), (24, 44)]); p.fill(mix(a, INK, .25))
    p.poly([(24, 23), (24, 44)], False); p.stroke(INK, 1.4); p.poly([(15, 9.5), (33, 18.5), (33, 24)], False); p.stroke(hx('ffb454'), 2.4)
@motif
def debris(p, a, b):
    random.seed(8)
    for i in range(9): x, y, r = random.uniform(8, 40), random.uniform(8, 40), random.uniform(3, 7); k = [(x+r*random.uniform(.6, 1)*math.cos(q*1.05), y+r*random.uniform(.6, 1)*math.sin(q*1.05)) for q in range(6)]; p.poly(k); p.fill(mix(a, INK, random.uniform(.1, .6))); p.poly(k); p.stroke(mix(a, (255,255,255), .3), .8)
@motif
def box(p, a, b):
    p.glow(C, 18, 18, hx('ffd84d'), .8); star(p, C, 13, 8, hx('fff0c8')); p.poly([(8, 24), (40, 24), (37, 42), (11, 42)]); p.fill(mix(a, INK, .4)); p.poly([(8, 24), (40, 24), (37, 42), (11, 42)]); p.stroke(a, 1.6); p.poly([(8, 24), (3, 16), (17, 19), (20, 24)]); p.fill(a); p.poly([(40, 24), (45, 16), (31, 19), (28, 24)]); p.fill(a)
@motif
def planet(p, a, b):
    p.ell(C, C, 22, 6, -.35, math.pi, 2*math.pi); p.stroke(b, 2.4); p.ball(C, C, 12, a)
    for y in (-4, 1, 5): p.ell(C, C+y, math.sqrt(144-y*y)-.5, 1); p.fill(mix(a, INK, .4), .7)
    p.ell(C, C, 22, 6, -.35, 0, math.pi); p.stroke(mix(b, (255,255,255), .3), 2.4)
@motif
def cycle(p, a, b):
    for i in range(3):
        q = i*2.094; p.ell(C, C, 15, 15, 0, q, q+1.5); p.stroke(a, 4.5); e = q+1.65; x, y = C+15*math.cos(e), C+15*math.sin(e); t = e+1.57; p.poly([(x+7*math.cos(t), y+7*math.sin(t)), (x+6*math.cos(e), y+6*math.sin(e)), (x-6*math.cos(e), y-6*math.sin(e))]); p.fill(hx('ffb454'))
@motif
def ticket(p, a, b):
    p.c.save(); p.c.translate(C, C); p.c.rotate(-.3); p.c.rectangle(-19, -10, 38, 20); p.fill(BONE); p.c.rectangle(-19, -10, 38, 4); p.fill(a); p.circ(-19, 0, 3.4); p.circ(19, 0, 3.4); p.fill(INK)
    for i in range(5): p.c.rectangle(8, -4+i*3, 1.4, 1.6); p.fill(INK)
    p.c.restore(); star(p, C-5, C+3, 6, a, 5, .45)
@motif
def crown(p, a, b):
    p.poly([(7, 37), (5, 13), (15, 23), (24, 7), (33, 23), (43, 13), (41, 37)]); p.fill(hx('ffb454')); p.c.rectangle(7, 32, 34, 6); p.fill(hx('9c6426'))
    for x, y, c in ((5, 12, a), (24, 7, hx('ff6f61')), (43, 12, a), (15, 35, a), (24, 35, hx('ff6f61')), (33, 35, a)): p.circ(x, y, 2.5); p.fill(c)
@motif
def grid_(p, a, b):
    pr = {2, 3, 5, 7, 11, 13, 17, 19, 23}
    for i in range(25): x, y = 6+(i % 5)*7.6, 6+(i//5)*7.6; p.c.rectangle(x, y, 5.6, 5.6); p.fill(hx('ffd84d') if i+1 in pr else mix(a, INK, .72))
@motif
def dual(p, a, b):
    p.ell(C, C, 18, 18, 0, 1.57, 4.71); p.fill(BONE); p.ell(C, C, 18, 18, 0, -1.57, 1.57); p.fill(hx('2c4650')); p.circ(C, 15, 9); p.fill(BONE); p.circ(C, 33, 9); p.fill(hx('2c4650')); p.circ(C, 15, 3); p.fill(hx('2c4650')); p.circ(C, 33, 3); p.fill(BONE); p.circ(C, C, 18); p.stroke(a, 1.6)
@motif
def spiral(p, a, b):
    p.poly([(C+3+1.05*math.exp(.23*t*.4)*math.cos(t*.4), C+2+1.05*math.exp(.23*t*.4)*math.sin(t*.4)) for t in range(0, 33)], False); p.stroke(hx('ffb454'), 2.6)
    for r in ((4, 8, 40, 32), (4, 8, 25, 32), (29, 8, 15, 17)): p.c.rectangle(*r); p.stroke(mix(b, INK, .3), 1)
@motif
def shatter(p, a, b):
    random.seed(2)
    for i in range(11): q = i*.571; w = .24; r0, r1 = 5+random.random()*4, 15+random.random()*7; p.poly([(C+r0*math.cos(q), C+r0*math.sin(q)), (C+r1*math.cos(q-w), C+r1*math.sin(q-w)), (C+(r1+2)*math.cos(q+w), C+(r1+2)*math.sin(q+w))]); p.fill(mix(a, b, i % 3/2)); 
    p.circ(C, C, 4); p.fill((255,255,255))
@motif
def comet(p, a, b):
    for i in range(16, 0, -1): p.circ(34-i*1.7, 14+i*1.7, 7-i*.36); p.fill(mix(b, INK, i/18))
    p.ball(35, 13, 7.5, hx('9fe4ff')); star(p, 10, 12, 3, BONE); star(p, 38, 36, 4, BONE)
@motif
def dust(p, a, b):
    random.seed(5)
    for i in range(70): q = random.uniform(0, 6.28); r = 21*random.random()**.6; x, y = C+r*math.cos(q), C+r*.75*math.sin(q); p.c.rectangle(x, y, 1.5, 1.5); p.fill(random.choice([a, BONE, hx('ffb454'), mix(a, INK, .4)]))
    star(p, 17, 19, 8, hx('fff0c8')); star(p, 32, 29, 6, a); star(p, 30, 12, 4, BONE)
def _helix(p, a, b, w=11):
    for i in range(13): y = 5+i*3.2; s = math.sin(i*.62)*w; p.poly([(C-s, y), (C+s, y)], False); p.stroke(mix(BONE, INK, .5), 1)
    for sg, c in ((1, a), (-1, b)): p.poly([(C+sg*math.sin(i*.155)*w, 5+i*.8) for i in range(49)], False); p.stroke(c, 3)
@motif
def helix(p, a, b): _helix(p, a, hx('ffb454'), 13)
@motif
def helix2(p, a, b):
    p.ell(17, C, 11, 16, .3); p.stroke(a, 3.4); p.ell(31, C, 11, 16, -.3); p.stroke(b, 3.4); p.glow(C, C, 9, (255,255,255), .9)
    for y in (18, 24, 30): p.circ(C, y, 1.7); p.fill(BONE)
@motif
def chamber(p, a, b):
    p.c.rectangle(10, 7, 28, 34); p.fill(mix(a, INK, .8)); p.ell(C, C, 10, 13); p.fill(INK); p.ell(C, C, 10, 13); p.stroke(a, 1.5)
    for x in (10, 36): p.c.rectangle(x-2, 5, 4, 38); p.fill(mix(a, INK, .3))
    for y in (5, 39): p.c.rectangle(7, y, 34, 4); p.fill(a)
    p.circ(C, C, 1.4); p.fill((255,255,255))
@motif
def hourglass(p, a, b):
    p.poly([(12, 8), (36, 8), (26, 24), (36, 40), (12, 40), (22, 24)]); p.fill(mix(a, INK, .75)); p.poly([(17, 15), (31, 15), (24, 24)]); p.fill(hx('ffb454')); p.poly([(24, 32), (33, 39), (15, 39)]); p.fill(hx('ffb454')); p.poly([(24, 24), (24, 33)], False); p.stroke(hx('ffd84d'), 1.2); p.poly([(12, 8), (36, 8), (26, 24), (36, 40), (12, 40), (22, 24)]); p.stroke(a, 1.6)
    for y in (4, 40): p.c.rectangle(9, y, 30, 4); p.fill(mix(a, INK, .2))
@motif
def rocket(p, a, b):
    p.c.save(); p.c.translate(C, C); p.c.rotate(.6); p.poly([(-5, 12), (0, 24), (5, 12)]); p.fill(hx('ffb454')); p.poly([(-2.5, 12), (0, 19), (2.5, 12)]); p.fill(hx('fff0c8')); p.poly([(-7, 4), (-13, 14), (-6, 12)]); p.fill(hx('ff6f61')); p.poly([(7, 4), (13, 14), (6, 12)]); p.fill(hx('ff6f61')); p.c.move_to(0, -21); p.c.curve_to(10, -10, 8, 6, 6, 12); p.c.line_to(-6, 12); p.c.curve_to(-8, 6, -10, -10, 0, -21); p.fill(BONE); p.circ(0, -5, 3.6); p.fill(b); p.circ(0, -5, 3.6); p.stroke(INK, 1); p.c.restore()
@motif
def claw(p, a, b):
    p.poly([(C, 2), (C, 14)], False); p.stroke(a, 3); p.circ(C, 15, 5); p.fill(a)
    for s in (-1, 1): p.poly([(C+s*3, 17), (C+s*15, 25), (C+s*13, 37), (C+s*5, 41)], False); p.stroke(mix(b, (255,255,255), .2), 3.6)
    p.poly([(19, 32), (24, 26), (30, 31), (27, 38), (20, 38)]); p.fill(hx('ffb454'))
@motif
def shredder(p, a, b):
    p.c.rectangle(14, 3, 20, 17); p.fill(BONE); p.c.rectangle(17, 6, 5, 5); p.fill(hx('ff6f61')); p.c.rectangle(6, 19, 36, 9); p.fill(a); p.c.rectangle(10, 22, 28, 2.4); p.fill(INK)
    for i in range(6): p.poly([(12+i*4.4, 29), (12+i*4.4+math.sin(i*2)*2, 44-(i % 3)*3)], False); p.stroke(BONE, 2.2)
@motif
def reactor(p, a, b):
    p.glow(C, C, 21, hx('ffd84d'), .7); p.poly([(C+19*math.cos(i*math.pi/3), C+19*math.sin(i*math.pi/3)) for i in range(6)]); p.stroke(a, 2.4)
    for i in range(3): q = i*2.094-1.57; p.c.move_to(C, C); p.c.arc(C, C, 14, q-.5, q+.5); p.c.close_path(); p.fill(hx('ffd84d'))
    p.circ(C, C, 5.5); p.fill(INK); p.circ(C, C, 3.2); p.fill(hx('ff6b6b')); p.poly([(37, 5), (33, 13), (38, 14), (34, 23)], False); p.stroke((255,255,255), 1.4)
@motif
def metronome(p, a, b):
    p.poly([(18, 5), (30, 5), (39, 42), (9, 42)]); p.fill(mix(a, INK, .6)); p.poly([(18, 5), (30, 5), (39, 42), (9, 42)]); p.stroke(a, 1.6); p.poly([(C, 36), (34, 9)], False); p.stroke(BONE, 2); p.c.rectangle(29, 13, 6, 5); p.fill(hx('ff6f61')); p.c.rectangle(11, 35, 26, 2); p.fill(b)
@motif
def chart(p, a, b):
    p.c.rectangle(6, 9, 36, 30); p.fill(hx('12303a')); p.c.rectangle(6, 9, 36, 30); p.stroke(BONE, 1.6)
    q = [(12, 32), (18, 20), (27, 25), (33, 14), (37, 29)]; p.poly(q, False); p.stroke(a, 1); [star(p, x, y, 4, hx('ffd84d')) for x, y in q]
    for x in (18, 30): p.poly([(x, 10), (x, 38)], False); p.stroke(mix(BONE, INK, .75), .8)
@motif
def cells(p, a, b):
    for i, (x, y) in enumerate(((16, 14), (31, 12), (11, 28), (25, 26), (38, 26), (18, 39), (33, 39))): p.circ(x, y, 7.4); p.fill(mix(a, INK, .5)); p.circ(x, y, 7.4); p.stroke(a, 1.3); p.circ(x+1, y, 2.6); p.fill(hx('ffb454') if i % 2 else hx('ff6f61'))
@motif
def tetra(p, a, b):
    p.poly([(24, 5), (43, 36), (20, 43)]); p.fill(mix(a, INK, .5)); p.poly([(24, 5), (20, 43), (5, 31)]); p.fill(mix(a, INK, .1)); p.poly([(24, 5), (43, 36), (20, 43), (5, 31)]); p.stroke(BONE, 1.3); p.poly([(24, 5), (20, 43)], False); p.stroke(BONE, 1.3)
    for x, y in ((24, 5), (43, 36), (20, 43), (5, 31)): p.circ(x, y, 2.6); p.fill(hx('ffb454'))
@motif
def clock(p, a, b):
    p.circ(C, C, 19); p.fill(mix(a, INK, .75)); p.circ(C, C, 19); p.stroke(a, 2.4)
    for i in range(12): q = i*math.pi/6; p.circ(C+15*math.cos(q), C+15*math.sin(q), 1.1); p.fill(BONE)
    p.c.move_to(C, C); p.c.arc(C, C, 13, -1.57, .5); p.c.close_path(); p.fill(hx('ffb454'), .8); p.poly([(C, 13), (C, C), (33, 29)], False); p.stroke((255,255,255), 2)
@motif
def paradox(p, a, b):
    p.poly([(C+18*math.sin(t*.1257)/(1+math.cos(t*.1257)**2)*1.05, C+20*math.sin(t*.1257)*math.cos(t*.1257)/(1+math.cos(t*.1257)**2)) for t in range(51)]); p.stroke(a, 5); p.poly([(C+18*math.sin(t*.1257)/(1+math.cos(t*.1257)**2)*1.05, C+20*math.sin(t*.1257)*math.cos(t*.1257)/(1+math.cos(t*.1257)**2)) for t in range(51)]); p.stroke(mix(a, INK, .7), 1.4)
    p.poly([(21, 7), (29, 11), (21, 15)]); p.fill(hx('ffb454')); p.poly([(27, 33), (19, 37), (27, 41)]); p.fill(hx('ffb454'))
@motif
def echo(p, a, b):
    for i in range(4): p.ell(10, C, 8+i*8, 8+i*8, 0, -.8, .8); p.stroke(mix(a, INK, i*.2), 3.4-i*.4)
    p.ball(10, C, 5.5, hx('ffb454'))
@motif
def archive(p, a, b):
    for i in range(3): p.c.rectangle(8, 6+i*12.5, 32, 11); p.fill(mix(a, INK, .72)); p.c.rectangle(8, 6+i*12.5, 32, 11); p.stroke(b, 1.4); p.c.rectangle(19, 9+i*12.5, 10, 4); p.fill([hx('ffb454'), hx('63d2a4'), hx('ff6f61')][i])
@motif
def guard(p, a, b):
    p.poly([(24, 3), (41, 10), (38, 31), (24, 45), (10, 31), (7, 10)]); p.fill(mix(a, INK, .5)); p.poly([(24, 3), (41, 10), (38, 31), (24, 45), (10, 31), (7, 10)]); p.stroke(a, 2); p.poly([(14, 30), (13, 17), (19, 22), (24, 14), (29, 22), (35, 17), (34, 30)]); p.fill(hx('ffb454'))
@motif
def dyson(p, a, b):
    p.glow(C, C, 22, hx('ffd84d'), .8); p.ball(C, C, 9, hx('ffd84d'))
    for i in range(4): p.ell(C, C, 19, 19*abs(math.cos(i*.785))+1.5, i*.785); p.stroke(mix(b, INK, .15*i), 1.6)
@motif
def clone(p, a, b):
    for x, c in ((8, mix(a, INK, .5)), (15, mix(a, INK, .25)), (22, a)): p.poly([(x, 9), (x+16, 9), (x+16, 39), (x, 39)]); p.fill(INK); p.poly([(x, 9), (x+16, 9), (x+16, 39), (x, 39)]); p.stroke(c, 1.8); star(p, x+8, C, 6, c)
@motif
def flask(p, a, b):
    k = [(19, 5), (29, 5), (29, 18), (41, 40), (7, 40), (19, 18)]; p.poly(k); p.fill(mix(a, INK, .8)); p.poly([(14, 27), (34, 27), (41, 40), (7, 40)]); p.fill(a); p.poly(k); p.stroke(BONE, 1.6)
    for x, y, r in ((20, 33, 3), (28, 35, 2.2), (25, 24, 1.8), (23, 14, 1.4)): p.circ(x, y, r); p.fill(hx('ff6f61'))
@motif
def dice(p, a, b):
    for cx, cy, r, n, c in ((17, 29, .3, 5, a), (32, 16, -.35, 3, BONE)):
        p.c.save(); p.c.translate(cx, cy); p.c.rotate(r); p.c.rectangle(-10, -10, 20, 20); p.fill(c); q = {5: ((-5, -5), (5, 5), (-5, 5), (5, -5), (0, 0)), 3: ((-5, -5), (0, 0), (5, 5))}[n]
        for x, y in q: p.circ(x, y, 2.2); p.fill(INK)
        p.c.restore()
@motif
def chainreact(p, a, b):
    L = [[(8, 24)], [(22, 13), (22, 35)], [(38, 6), (38, 18), (38, 30), (38, 42)]]
    for i in range(2):
        for j, u in enumerate(L[i]):
            for v in L[i+1][j*2:j*2+2]: p.poly([u, v], False); p.stroke(hx('ffb454'), 1.4)
    for i, l in enumerate(L):
        for x, y in l: p.ball(x, y, 5.6-i, [hx('ff6b6b'), hx('ffb454'), hx('ffd84d')][i])
@motif
def beast(p, a, b):
    p.poly([(5, 20), (12, 9), (17, 15), (31, 15), (36, 9), (43, 20), (38, 36), (24, 43), (10, 36)]); p.fill(mix(a, INK, .4)); p.poly([(12, 27), (36, 27), (32, 37), (24, 40), (16, 37)]); p.fill(INK)
    for i in range(5): p.poly([(14+i*4.4, 27), (18+i*4.4, 27), (16+i*4.4, 32)]); p.fill(BONE)
    for x in (16, 32): p.poly([(x-5, 20), (x+5, 18 if x < 24 else 22), (x, 24)]); p.fill(hx('ffd84d'))
@motif
def zero(p, a, b):
    p.ell(C, C, 13, 18); p.stroke(BONE, 4.5); p.ell(C, C, 13, 18); p.stroke(b, 2); p.poly([(4, C), (44, C)], False); p.stroke(mix(a, INK, .3), 1.2); p.poly([(C, 3), (C, 45)], False); p.stroke(mix(a, INK, .3), 1.2); p.circ(C, C, 2.6); p.fill(hx('ff6f61'))
@motif
def pocket(p, a, b):
    p.c.move_to(7, 20); p.c.line_to(41, 20); p.c.line_to(39, 38); p.c.curve_to(33, 46, 15, 46, 9, 38); p.c.close_path(); p.fill(mix(a, INK, .5)); p.c.rectangle(7, 18, 34, 4); p.fill(a); p.ball(17, 13, 6, hx('63d2a4')); p.ball(30, 11, 8, hx('ffb454')); p.c.rectangle(7, 19, 34, 4); p.fill(a)
    for i in range(6): p.c.rectangle(11+i*5, 26, 2.4, 1.2); p.fill(BONE)
    star(p, C, 34, 5, BONE)
@motif
def gear(p, a, b):
    p.poly([(C+(19 if (i//2) % 2 else 14.5)*math.cos(i*math.pi/10+.1), C+(19 if (i//2) % 2 else 14.5)*math.sin(i*math.pi/10+.1)) for i in range(20)]); p.fill(a); p.circ(C, C, 9.5); p.fill(INK); p.poly([(C+7*math.cos(i*math.pi/3), C+7*math.sin(i*math.pi/3)) for i in range(6)]); p.fill(b); star(p, C, C, 4.5, BONE)
@motif
def sun(p, a, b):
    for i in range(14): q = i*math.pi/7; p.poly([(C+11*math.cos(q-.13), C+11*math.sin(q-.13)), (C+(22 if i % 2 else 17)*math.cos(q+.12), C+(22 if i % 2 else 17)*math.sin(q+.12)), (C+11*math.cos(q+.2), C+11*math.sin(q+.2))]); p.fill(hx('ff9a4a') if i % 2 else hx('ffd84d'))
    p.ball(C, C, 11, hx('ffd84d'))
@motif
def moons(p, a, b):
    p.ell(C, C, 20, 12, .4); p.stroke(mix(a, INK, .4), 1)
    for x, y, r, c in ((14, 16, 6.5, BONE), (32, 14, 4.5, a), (36, 30, 6, b), (18, 34, 5, hx('ffb454')), (25, 24, 3, BONE)): p.ball(x, y, r, c)
@motif
def crystal(p, a, b):
    for pts, c in (([(24, 3), (31, 13), (29, 42), (19, 42), (17, 13)], hx('9fdcf2')), ([(10, 18), (15, 24), (17, 42), (9, 42), (5, 26)], hx('58b7f2')), ([(38, 15), (43, 25), (39, 42), (31, 42), (32, 24)], hx('6fd0c8'))): p.poly(pts); p.fill(mix(c, INK, .3)); p.poly([pts[0], pts[1], pts[2]]); p.fill(c); p.poly(pts); p.stroke((255,255,255), .9)
@motif
def blackhole(p, a, b):
    p.ell(C, C, 22, 8, -.3); p.fill(hx('c9532d')); p.ell(C, C, 19, 5.5, -.3); p.fill(hx('ffb454')); p.circ(C, C, 11.5); p.fill(hx('fff0c8')); p.circ(C, C, 10); p.fill((4, 4, 8)); p.ell(C, C+1, 21, 6.5, -.3, .2, 2.9); p.stroke(hx('ffd84d'), 2.6)
@motif
def mask(p, a, b):
    p.c.move_to(8, 9); p.c.curve_to(14, 5, 34, 5, 40, 9); p.c.curve_to(42, 28, 34, 41, C, 44); p.c.curve_to(14, 41, 6, 28, 8, 9); p.fill(BONE); p.c.move_to(C, 6); p.c.curve_to(34, 5, 38, 7, 40, 9); p.c.curve_to(42, 28, 34, 41, C, 44); p.c.close_path(); p.fill(a)
    p.ell(16, 20, 4.5, 2.8, .2); p.fill(INK); p.ell(32, 20, 4.5, 2.8, -.2); p.fill(INK); p.ell(C, 28, 8, 6, 0, .3, 2.84); p.stroke(INK, 1.8)
@motif
def nova(p, a, b):
    p.glow(C, C, 24, hx('ffb454'), 1); star(p, C, C, 23, hx('ff6f61'), 8, .4); star(p, C, C, 19, hx('ffd84d'), 8, .4, .39); p.circ(C, C, 6.5); p.fill((255,255,255))
@motif
def singularity(p, a, b):
    for i in range(7): r = 21-i*2.9; p.poly([(C+r*math.cos(k*math.pi/2+i*.22), C+r*math.sin(k*math.pi/2+i*.22)) for k in range(4)]); p.stroke(mix(b, a, i/6) if i < 6 else BONE, 1.7)
    p.circ(C, C, 2.6); p.fill((255,255,255))
@motif
def bang(p, a, b):
    random.seed(1); p.glow(C, C, 24, hx('ff6b6b'), .8)
    for i in range(30): q = random.uniform(0, 6.28); r = random.uniform(12, 23); p.poly([(C+5*math.cos(q), C+5*math.sin(q)), (C+r*math.cos(q), C+r*math.sin(q))], False); p.stroke(random.choice([hx('ffd84d'), hx('ff6b6b'), BONE, hx('58b7f2')]), 1.5)
    p.ball(C, C, 7, (255, 250, 220))
@motif
def loom(p, a, b):
    k = list(CLS.values())
    for i in range(8): x = 7+i*4.9; p.poly([(x, 6), (x, 42)], False); p.stroke(mix(k[i], INK, .35), 1.8)
    for j in range(6): p.poly([(5+i*2, 10+j*5.6+math.sin(i*.65+j*3.14)*2) for i in range(20)], False); p.stroke(k[(j*3) % 8], 2)
# Bosse
def _halo(p, c):
    p.glow(C, C, 23, c, .5)
RED = hx('ff5a4d')
@motif
def b_silence(p, a, b): _halo(p, RED); p.ell(C, C, 15, 18); p.fill(hx('2a1a22')); p.ell(C, C, 15, 18); p.stroke(RED, 1.8); [(p.ell(x, 19, 4, 1.5), p.fill(RED)) for x in (17, 31)]; p.poly([(15, 32), (33, 32)], False); p.stroke(BONE, 1.6); [(p.poly([(x, 29), (x, 35)], False), p.stroke(BONE, 1.3)) for x in (18, 22, 26, 30)]
@motif
def b_warden(p, a, b): _halo(p, RED); guard(p, RED, RED); p.circ(C, 23, 8); p.fill(INK); p.circ(C, 21, 3.4); p.fill(RED); p.poly([(22, 22), (26, 22), (27, 29), (21, 29)]); p.fill(RED)
@motif
def b_mirror(p, a, b): _halo(p, RED); p.ell(C, 21, 13, 17); p.fill(hx('9fdcf2')); p.poly([(16, 32), (29, 7), (33, 12), (21, 36)]); p.fill((255,255,255), .7); p.ell(C, 21, 13, 17); p.stroke(RED, 2.6); p.c.rectangle(21, 38, 6, 8); p.fill(RED); p.poly([(28, 6), (22, 19), (27, 24), (20, 37)], False); p.stroke(INK, 1.3)
@motif
def b_collapse(p, a, b): _halo(p, RED); [(p.poly([(C+r*math.cos(q+r*.05), C+r*math.sin(q+r*.05)) for q in (0, 1.57, 3.14, 4.71)]), p.stroke(mix(RED, INK, r/30), 2)) for r in (22, 17, 12, 7)]; p.circ(C, C, 3.5); p.fill(BONE)
@motif
def b_void(p, a, b): _halo(p, hx('c06bd6')); p.circ(C, C, 17); p.fill((3, 3, 6)); p.circ(C, C, 17); p.stroke(RED, 2); p.ell(C, C, 11, 2); p.fill(hx('c06bd6')); p.circ(C, C, 2); p.fill((255,255,255))
@motif
def b_censor(p, a, b): _halo(p, RED); p.ell(C, C, 14, 18); p.fill(BONE); p.c.rectangle(4, 16, 40, 8); p.fill(INK); p.c.rectangle(4, 16, 40, 8); p.stroke(RED, 1.5); p.c.rectangle(17, 31, 14, 4); p.fill(INK)
@motif
def b_paradox(p, a, b): _halo(p, RED); paradox(p, RED, RED)
@motif
def b_pulsar(p, a, b): p.poly([(C, C), (3, 5), (12, 2)]); p.fill(RED, .8); p.poly([(C, C), (45, 43), (36, 46)]); p.fill(RED, .8); _halo(p, RED); [(p.circ(C, C, r), p.stroke(mix(RED, INK, r/28), 1.3)) for r in (12, 17)]; p.ball(C, C, 8, hx('ffd84d'))
@motif
def b_rising(p, a, b): _halo(p, RED); [(p.c.rectangle(6+i*7.6, 40-h, 5.6, h), p.fill(mix(hx('ffb454'), RED, i/4))) for i, h in enumerate((8, 13, 19, 27, 35))]; p.poly([(5, 28), (36, 4)], False); p.stroke(BONE, 1.6); p.poly([(38, 2), (30, 4), (36, 11)]); p.fill(BONE)
@motif
def b_time(p, a, b): _halo(p, RED); clock(p, RED, RED); hourglass
@motif
def b_toll(p, a, b): _halo(p, RED); p.c.rectangle(8, 14, 32, 28); p.fill(hx('3a2026')); p.c.rectangle(8, 14, 32, 28); p.stroke(RED, 2); p.c.rectangle(15, 20, 18, 3); p.fill(INK); star(p, C, 9, 8, hx('ffb454')); star(p, C, 33, 7, hx('ffb454'))
@motif
def b_blind(p, a, b):
    _halo(p, RED); k = [(C+19*math.cos(i*math.pi/3), C+19*math.sin(i*math.pi/3)) for i in range(6)]
    for i in range(6): q = k[(i+2) % 6]; p.poly([k[i], k[(i+1) % 6], (C+(q[0]-C)*.33, C+(q[1]-C)*.33)]); p.fill(mix(RED, INK, .3+.08*i)); 
    p.poly([(C+6*math.cos(i*math.pi/3+.5), C+6*math.sin(i*math.pi/3+.5)) for i in range(6)]); p.fill(INK)
@motif
def b_magnet(p, a, b): _halo(p, RED); p.ell(C, 22, 13, 13, 0, math.pi, 2*math.pi); p.stroke(RED, 9); p.poly([(11, 22), (11, 34)], False); p.stroke(RED, 9); p.poly([(37, 22), (37, 34)], False); p.stroke(RED, 9); [(p.c.rectangle(x, 34, 9, 6), p.fill(BONE)) for x in (6.5, 32.5)]
@motif
def b_stasis(p, a, b): _halo(p, hx('58b7f2')); [(p.c.save(), p.c.translate(C, C), p.c.rotate(i*math.pi/3), p.poly([(0, 0), (0, -20)], False), p.stroke(hx('9fdcf2'), 2.2), p.poly([(-5, -17), (0, -11), (5, -17)], False), p.stroke(hx('9fdcf2'), 2), p.c.restore()) for i in range(6)]; p.circ(C, C, 4); p.fill(RED)
@motif
def b_damper(p, a, b): _halo(p, RED); p.poly([(6, 14), (42, 14), (33, 30), (15, 30)]); p.fill(mix(RED, INK, .4)); p.c.rectangle(4, 9, 40, 6); p.fill(RED); p.poly([(10, 41), (17, 35), (24, 41), (31, 35), (38, 41)], False); p.stroke(hx('ffb454'), 2.2)
@motif
def b_core(p, a, b):
    p.glow(C, C, 24, RED, 1); [(p.poly([(C+r*math.cos(i*math.pi/3+o), C+r*math.sin(i*math.pi/3+o)) for i in range(6)]), p.stroke(c, 2)) for r, o, c in ((22, 0, RED), (17, .52, hx('ffb454')), (12, 0, RED))]; p.ball(C, C, 7, hx('ffd84d')); p.ell(C, C, 1.8, 6); p.fill(INK)

# ------------------------------------------------------------------ Retro-Motive
SH = lambda p, x, y, w, h, c, e=None, lw=1.4: (p.c.rectangle(x, y, w, h), p.fill(c), e and (p.c.rectangle(x, y, w, h), p.stroke(e, lw)))
GRY, DGR, LGR = hx('8b7bb5'), hx('2a1c48'), hx('d9cdf2')
def tape_(p, x, y, w, col, lab=BONE):
    h = w*.64; SH(p, x, y, w, h, mix(col, INK, .25), col); SH(p, x+w*.1, y+h*.12, w*.8, h*.5, lab); SH(p, x+w*.1, y+h*.12, w*.8, h*.12, col); SH(p, x+w*.24, y+h*.32, w*.52, h*.24, INK)
    for q in (.35, .65): p.circ(x+w*q, y+h*.44, h*.1); p.fill(LGR); p.circ(x+w*q, y+h*.44, h*.04); p.fill(INK)
    p.poly([(x+w*.2, y+h), (x+w*.27, y+h*.76), (x+w*.73, y+h*.76), (x+w*.8, y+h)]); p.fill(INK)
def crt_(p, x, y, w, h, col, scr=INK):
    SH(p, x, y, w, h, LGR); SH(p, x, y+h*.86, w, h*.14, GRY); p.c.new_sub_path(); r = w*.09; [p.c.arc(*q) for q in ((x+w*.9-r, y+h*.1+r, r, -1.57, 0), (x+w*.9-r, y+h*.78-r, r, 0, 1.57), (x+w*.1+r, y+h*.78-r, r, 1.57, 3.14), (x+w*.1+r, y+h*.1+r, r, 3.14, 4.71))]; p.c.close_path(); p.fill(scr); p.circ(x+w*.88, y+h*.92, 1.1); p.fill(col)
def loop_arrow(p, x, y, r, c, a0=.3, a1=5.4, w=2.4):
    p.ell(x, y, r, r, 0, a0, a1); p.stroke(c, w); e = a1+.12; X, Y = x+r*math.cos(e), y+r*math.sin(e); t = e+1.57; p.poly([(X+4.5*math.cos(t), Y+4.5*math.sin(t)), (X+4*math.cos(e), Y+4*math.sin(e)), (X-4*math.cos(e), Y-4*math.sin(e))]); p.fill(c)
@motif
def cassette_loop(p, a, b): tape_(p, 5, 15, 38, MAG); loop_arrow(p, 24, 24, 20.5, CYA, -.6, 1.2, 2.6); loop_arrow(p, 24, 24, 20.5, ORA, 2.54, 4.34, 2.6)
@motif
def turbo_button(p, a, b):
    SH(p, 5, 26, 38, 17, LGR); SH(p, 5, 38, 38, 5, GRY); p.glow(24, 24, 20, hx('ff3b4e'), .8); p.ell(24, 28, 14, 5.5); p.fill(DGR); SH(p, 12, 18, 24, 10, hx('b01f3a')); p.ell(24, 28, 12, 4.6); p.fill(hx('b01f3a')); p.ell(24, 18, 12, 4.6); p.fill(hx('ff4d6a')); p.ell(21, 16.8, 5, 1.4); p.fill((255,255,255), .8)
    [(p.poly([(16+i*6, 13), (19+i*6, 9), (16+i*6, 5)], False), p.stroke(hx('ffe04d'), 2.2)) for i in range(3)]
@motif
def floppy_disk(p, a, b): SH(p, 7, 6, 34, 36, hx('2a55c9'), CYA); SH(p, 14, 6, 19, 12, LGR); SH(p, 26, 8, 4, 8, DGR); SH(p, 11, 23, 26, 19, BONE); [SH(p, 14, y, w, 1.6, MAG if y == 27 else GRY) for y, w in ((27, 18), (31, 14), (35, 20))]; SH(p, 7, 6, 3, 3, INK)
@motif
def high_score(p, a, b):
    SH(p, 4, 5, 40, 34, INK, MAG, 1.8); [(SH(p, 8+i*8.4, 11, 6, 10, hx('ffe04d')), SH(p, 10+i*8.4, 13.4, 2, 5.4, INK)) for i in range(4)]; p.poly([(24, 24), (28, 31), (36, 32), (30, 37), (32, 45), (24, 41), (16, 45), (18, 37), (12, 32), (20, 31)]); p.fill(ORA); p.poly([(24, 24), (28, 31), (24, 35), (20, 31)]); p.fill(hx('fff3d0'))
@motif
def insert_coin(p, a, b):
    SH(p, 12, 4, 24, 40, hx('3a1f63'), VIO); SH(p, 17, 9, 14, 17, INK, ORA); SH(p, 22.6, 12, 2.8, 11, ORA); SH(p, 17, 31, 14, 9, INK, GRY); p.circ(37, 14, 7.5); p.fill(hx('ffcf4d')); p.circ(37, 14, 7.5); p.stroke(hx('c9702a'), 1.4); star(p, 37, 14, 4.6, hx('c9702a')); [(p.poly([(43, 5+i*4), (47, 4+i*4)], False), p.stroke(BONE, 1)) for i in range(3)]
@motif
def rewind(p, a, b): tape_(p, 8, 5, 32, hx('5a3fd0')); [(p.poly([(x, 30), (x, 44), (x-13, 37)]), p.fill(c)) for x, c in ((25, MAG), (40, CYA))]
@motif
def synthesizer(p, a, b):
    p.poly([(4, 12), (44, 12), (46, 40), (2, 40)]); p.fill(DGR); SH(p, 4, 11, 40, 12, hx('3a2a66')); [(p.circ(9+i*6, 17, 2), p.fill([MAG, CYA, ORA][i % 3])) for i in range(6)]; SH(p, 4, 9, 40, 2.5, hx('c98f5a'))
    [SH(p, 4+i*5, 24, 4.2, 15, BONE) for i in range(8)]; [SH(p, 7.2+i*5, 24, 2.8, 8.5, INK) for i in (0, 1, 3, 4, 5)]; p.poly([(6, 6), (10, 2), (14, 7), (18, 3), (22, 6), (26, 1), (30, 6)], False); p.stroke(CYA, 1.5)
@motif
def eight_bit(p, a, b):
    SH(p, 11, 11, 26, 26, DGR, LGR); [(SH(p, 13+i*6, 5, 3, 6, ORA), SH(p, 13+i*6, 37, 3, 6, ORA), SH(p, 5, 13+i*6, 6, 3, ORA), SH(p, 37, 13+i*6, 6, 3, ORA)) for i in range(4)]
    g = ["##.###", "##.#.#", "##.###", "...#.#", "##.###"]; e = ["###", "#.#", "###", "#.#", "###"]; [[SH(p, 20+x*2.8, 17+y*2.8, 2.9, 2.9, hx('7dff9b')) for x, k in enumerate(r) if k == '#'] for y, r in enumerate(e)]; p.circ(14, 14, 1.2); p.fill(MAG)
@motif
def overclock(p, a, b):
    SH(p, 14, 20, 22, 22, DGR, LGR); [(SH(p, 16+i*5, 42, 2.6, 4, ORA), SH(p, 10, 22+i*5, 4, 2.6, ORA), SH(p, 36, 22+i*5, 4, 2.6, ORA)) for i in range(4)]
    for q, c in ((1, hx('ff3b4e')), (.66, ORA), (.34, hx('fff3d0'))): p.c.move_to(25, 36); p.c.curve_to(25+15*q, 34, 25+12*q, 36-18*q, 25+3*q, 36-33*q); p.c.curve_to(25+1*q, 36-22*q, 25-6*q, 36-22*q, 25-8*q, 36-16*q); p.c.curve_to(25-14*q, 36-6*q, 25-8*q, 36, 25, 36); p.fill(c)
@motif
def vhs_archive(p, a, b):
    for i, (c, y) in enumerate(((MAG, 8), (CYA, 20), (ORA, 32))): x = 4+i*2; SH(p, x, y, 38, 11, INK, GRY, 1); SH(p, x+4, y+2.5, 22, 6, BONE); SH(p, x+4, y+2.5, 22, 1.8, c); SH(p, x+29, y+3, 6, 5, DGR); p.circ(x+32, y+5.5, 1.6); p.fill(LGR)
@motif
def glitch(p, a, b):
    crt_(p, 5, 5, 38, 36, MAG); random.seed(6); y = 9
    while y < 32: h = random.choice([1.5, 2, 3]); x = random.uniform(9.5, 20); SH(p, x, y, random.uniform(6, 37-x), h, random.choice([MAG, CYA, BONE, hx('ffe04d'), VIO])); y += h+random.choice([0, .7])
@motif
def arcade_master(p, a, b): cabinet(p, 13, MAG); p.poly([(13, 12), (12, 2), (18, 7), (24, 0), (30, 7), (36, 2), (35, 12)]); p.fill(hx('ffcf4d'))
def cabinet(p, x, c, w=22):
    p.poly([(x, 10), (x+w, 10), (x+w, 45), (x, 45)]); p.fill(mix(c, INK, .55)); SH(p, x+1.5, 11, w-3, 5, hx('ffe04d')); SH(p, x+2.5, 17, w-5, 11, INK, CYA, 1); p.poly([(x-2, 30), (x+w+2, 30), (x+w+2, 34), (x-2, 34)]); p.fill(LGR); p.poly([(x+6, 31), (x+6, 27.5)], False); p.stroke(INK, 1.4); p.circ(x+6, 27, 1.7); p.fill(hx('ff3b4e')); [(p.circ(x+w*.55+i*3.4, 31.6, 1.2), p.fill([MAG, CYA, ORA][i])) for i in range(3)]; SH(p, x+w*.3, 38, w*.4, 5, INK); star(p, x+w/2, 22, 4, ORA)
def car(p, cx, y, k=1., c=None):
    c = c or MAG; X = lambda v: cx+v*k; Y = lambda v: y+v*k
    p.poly([(X(-9), Y(-8)), (X(9), Y(-8)), (X(13), Y(-1)), (X(-13), Y(-1))]); p.fill(hx('1a2c6a')); p.poly([(X(-17), Y(-1)), (X(17), Y(-1)), (X(19), Y(7)), (X(-19), Y(7))]); p.fill(c); SH(p, X(-19), Y(5), 38*k, 5*k, mix(c, INK, .5)); [SH(p, X(v), Y(1), 9*k, 2.6*k, hx('ff5f6d')) for v in (-16, 7)]; SH(p, X(-5), Y(3), 10*k, 3*k, BONE); [SH(p, X(v), Y(9), 6*k, 5*k, INK) for v in (-16, 10)]; p.poly([(X(-14), Y(-1)), (X(14), Y(-1))], False); p.stroke(mix(c, (255,255,255), .5), 1)
@motif
def midnight_driver(p, a, b): sunset(p, 24, 19, 15); road(p, 48, 48, 26, VIO, 6); car(p, 24, 32)
@motif
def analog_signal(p, a, b):
    p.poly([(24, 20), (14, 45), (34, 45)]); p.stroke(LGR, 1.8); p.poly([(18, 35), (30, 35)], False); p.stroke(LGR, 1.4); p.circ(24, 17, 3); p.fill(MAG)
    for i in range(3): [(p.ell(24, 17, 8+i*5, 8+i*5, 0, m-.6, m+.6), p.stroke([CYA, MAG, ORA][i], 2)) for m in (0, math.pi)]
@motif
def ghost_machine(p, a, b):
    crt_(p, 3, 3, 42, 41, MAG); p.glow(24, 20, 17, CYA, .7); p.c.move_to(14, 34); p.c.line_to(14, 19); p.c.curve_to(14, 5, 34, 5, 34, 19); p.c.line_to(34, 34); [p.c.line_to(34-i*3.33, 30 if i % 2 else 34) for i in range(1, 7)]; p.c.close_path(); p.fill(hx('e8fbff')); [(p.ell(x, 19, 2.3, 3.2), p.fill(INK), p.circ(x+.6, 18, .8), p.fill(MAG)) for x in (20, 28)]; p.ell(24, 26, 2, 1.4); p.fill(hx('8bb8d8'))
# weitere Motive für die bisherigen Anomalien
@motif
def chip(p, a, b):
    SH(p, 10, 10, 28, 28, DGR, a); [(SH(p, 12+i*5.4, 5, 2.6, 5, hx('ffcf4d')), SH(p, 12+i*5.4, 38, 2.6, 5, hx('ffcf4d')), SH(p, 5, 12+i*5.4, 5, 2.6, hx('ffcf4d')), SH(p, 38, 12+i*5.4, 5, 2.6, hx('ffcf4d'))) for i in range(5)]; p.glow(24, 24, 13, a, .9); p.poly([(18, 17), (31, 17), (24, 32)], False); p.stroke(BONE, 3)
@motif
def static(p, a, b):
    crt_(p, 4, 6, 40, 36, a); random.seed(3)
    for y in range(11, 32, 2):
        for x in range(9, 39, 2):
            if random.random() < .5: SH(p, x, y, 2, 2, random.choice([BONE, GRY, LGR, a]))
    p.poly([(16, 6), (10, 0)], False); p.stroke(LGR, 1.3); p.poly([(30, 6), (38, 0)], False); p.stroke(LGR, 1.3)
@motif
def joystick(p, a, b): p.poly([(8, 31), (40, 31), (45, 43), (3, 43)]); p.fill(DGR); p.poly([(8, 31), (40, 31), (45, 43), (3, 43)]); p.stroke(a, 1.5); p.poly([(22, 34), (27, 15)], False); p.stroke(LGR, 4); p.ball(28, 11, 7.5, hx('ff3b4e')); p.circ(36, 37, 3); p.fill(b); p.circ(12, 37, 2.2); p.fill(ORA)
@motif
def dualtv(p, a, b): crt_(p, 2, 18, 26, 24, a, mix(a, INK, .3)); crt_(p, 20, 6, 26, 24, b, mix(b, INK, .4)); star(p, 14, 28, 6, BONE); star(p, 32, 16, 6, BONE)
@motif
def trio(p, a, b): [cabinet(p, x, c, 12) for x, c in ((2, MAG), (18, CYA), (34, ORA))]
@motif
def leds(p, a, b): SH(p, 3, 12, 42, 24, INK, GRY); [(p.glow(8+i*6.6, 24-6*math.sin(i*.9), 5, [MAG, ORA, hx('ffe04d'), hx('7dff9b'), CYA, a][i], .9), p.circ(8+i*6.6, 24-6*math.sin(i*.9), 2.4), p.fill([MAG, ORA, hx('ffe04d'), hx('7dff9b'), CYA, a][i])) for i in range(6)]; p.poly([(8+i*6.6, 24-6*math.sin(i*.9)) for i in range(6)], False); p.stroke(BONE, .8)
@motif
def taillights(p, a, b): [(p.poly([(24, 20), (x, 48)], False), p.stroke(c, w)) for x, c, w in ((4, hx('7a1f3e'), 5), (12, hx('ff3b4e'), 3), (38, hx('ff3b4e'), 3), (46, hx('7a1f3e'), 5))]; sunset(p, 24, 16, 13, 'ffb347', 'ff3b4e'); car(p, 24, 33, .9, hx('8a1f4a'))
@motif
def amber(p, a, b): crt_(p, 4, 4, 40, 34, ORA, hx('2a1206')); [SH(p, 10, 10+i*4, w, 2, ORA) for i, w in enumerate((18, 24, 12, 20))]; SH(p, 24, 22, 4, 3, hx('ffe04d')); SH(p, 8, 40, 32, 5, LGR); [SH(p, 10+i*3.6, 41.4, 2.4, 1.6, GRY) for i in range(8)]
@motif
def camera(p, a, b): SH(p, 10, 14, 26, 16, LGR); SH(p, 10, 25, 26, 5, GRY); SH(p, 36, 17, 7, 10, DGR); p.circ(14, 18, 1.8); p.fill(hx('ff3b4e')); p.poly([(22, 30), (22, 38), (8, 42)], False); p.stroke(LGR, 3); p.poly([(43, 19), (48, 12), (48, 33), (43, 26)]); p.fill(CYA, .7); star(p, 25, 20, 5, a)
@motif
def weights(p, a, b): SH(p, 22, 4, 4, 34, GRY); [SH(p, x, y, w, 7, c, INK, 1) for x, y, w, c in ((13, 15, 22, MAG), (10, 22.5, 28, hx('7d7bff')), (7, 30, 34, CYA))]; SH(p, 4, 38, 40, 6, LGR); p.circ(24, 5, 4); p.stroke(LGR, 2)
@motif
def battery(p, a, b): SH(p, 13, 9, 22, 35, DGR, LGR); SH(p, 19, 4, 10, 5, LGR); [SH(p, 16, 36-i*6.4, 16, 5, [hx('ff3b4e'), ORA, hx('ffe04d'), hx('7dff9b')][i]) for i in range(4)]; p.poly([(27, 12), (20, 26), (25, 26), (21, 38), (30, 22), (25, 22)]); p.fill(BONE)
@motif
def truck(p, a, b): SH(p, 3, 12, 28, 22, mix(ORA, INK, .2)); SH(p, 3, 17, 28, 4, MAG); p.poly([(32, 18), (40, 18), (45, 26), (45, 34), (32, 34)]); p.fill(CYA); p.poly([(35, 20), (39, 20), (42, 26), (35, 26)]); p.fill(INK); [(p.circ(x, 36, 5), p.fill(INK), p.circ(x, 36, 2), p.fill(LGR)) for x in (11, 24, 38)]; star(p, 17, 27, 5, BONE)
@motif
def wreck(p, a, b): crt_(p, 8, 10, 32, 28, a); p.poly([(14, 14), (24, 22), (20, 27), (34, 16)], False); p.stroke(BONE, 1.4); p.poly([(24, 22), (30, 30)], False); p.stroke(BONE, 1.2); random.seed(9); [SH(p, random.uniform(2, 42), random.uniform(36, 44), 4, 3, random.choice([LGR, GRY, a])) for _ in range(9)]
@motif
def recycle_vcr(p, a, b): SH(p, 4, 26, 40, 15, DGR, LGR); SH(p, 9, 30, 20, 4, INK); [(p.circ(34+i*4, 35, 1.3), p.fill(c)) for i, c in enumerate((MAG, CYA))]; loop_arrow(p, 24, 14, 9, hx('7dff9b'), 0, 4.6, 3)
@motif
def robot(p, a, b):
    p.poly([(24, 8), (24, 3)], False); p.stroke(LGR, 1.5); p.circ(24, 3, 2); p.fill(hx('ff3b4e')); SH(p, 11, 8, 26, 19, LGR); SH(p, 14, 13, 20, 7, INK); [(p.circ(x, 16.5, 2.5), p.fill(a)) for x in (19, 29)]; [SH(p, 17+i*4, 23, 2.4, 2, INK) for i in range(4)]; SH(p, 14, 29, 20, 14, GRY); SH(p, 18, 32, 12, 7, INK); [SH(p, 19.5+i*3.4, 33.5, 2, 4, [MAG, ORA, CYA][i]) for i in range(3)]; SH(p, 7, 30, 5, 11, LGR); SH(p, 36, 30, 5, 11, LGR); SH(p, 8, 13, 3, 7, a); SH(p, 37, 13, 3, 7, a)
@motif
def twobots(p, a, b): p.c.save(); p.c.scale(.62, .62); p.c.translate(-7, 14); robot(p, MAG, b); p.c.translate(36, 0); robot(p, CYA, b); p.c.restore(); [(p.poly([(20+i*3, 6), (24+i*3, 9), (20+i*3, 12)], False), p.stroke(ORA, 1.6)) for i in range(2)]
@motif
def drummachine(p, a, b): SH(p, 3, 8, 42, 33, LGR); SH(p, 3, 36, 42, 5, GRY); SH(p, 7, 12, 14, 7, INK); SH(p, 9, 14, 6, 3, hx('ff3b4e')); [(p.circ(26+i*5, 15.5, 2), p.fill(DGR)) for i in range(4)]; [SH(p, 6+(i % 8)*4.7, 23+(i//8)*6.4, 3.7, 4.8, [hx('ff3b4e'), ORA, hx('ffe04d'), BONE][(i % 8)//2] if (i*5) % 7 < 4 else DGR) for i in range(16)]
@motif
def radar(p, a, b):
    p.circ(24, 24, 20); p.fill(hx('062018')); [(p.circ(24, 24, r), p.stroke(hx('1c7a4a'), 1)) for r in (7, 13, 19.5)]; p.poly([(24, 4), (24, 44)], False); p.stroke(hx('1c7a4a'), .9); p.poly([(4, 24), (44, 24)], False); p.stroke(hx('1c7a4a'), .9); p.c.move_to(24, 24); p.c.arc(24, 24, 19, -1.4, -.5); p.c.close_path(); p.fill(hx('7dff9b'), .55); [star(p, x, y, 3.4, hx('ffe04d')) for x, y in ((33, 14), (15, 30), (30, 34), (14, 15))]; p.circ(24, 24, 20); p.stroke(LGR, 1.8)
@motif
def digiclock(p, a, b):
    SH(p, 3, 13, 42, 22, INK, hx('7a1f3e'), 2); seg = {'1': 'bc', '2': 'abged', '9': 'abcdfg', '8': 'abcdefg', '4': 'bcfg'}; P_ = dict(a=(1, 0, 5, 1.7), b=(5, 1, 1.7, 5), c=(5, 7, 1.7, 5), d=(1, 11.4, 5, 1.7), e=(0, 7, 1.7, 5), f=(0, 1, 1.7, 5), g=(1, 5.7, 5, 1.7))
    for i, ch in enumerate('1984'): [SH(p, 7+i*8.6+(1.5 if i > 1 else 0)+P_[k][0], 17.5+P_[k][1], P_[k][2], P_[k][3], hx('ff4d6a')) for k in seg[ch]]
    [SH(p, 24, y, 1.7, 1.7, hx('ff4d6a')) for y in (21, 27)]; SH(p, 8, 35, 6, 3, GRY); SH(p, 34, 35, 6, 3, GRY)
@motif
def shelf(p, a, b): SH(p, 4, 4, 40, 40, hx('1a0f33'), GRY); [SH(p, 7+i*4.2, 8+(i % 3), 3.4, 14-(i % 3), [MAG, CYA, ORA, BONE, hx('7dff9b')][(i*2) % 5]) for i in range(8)]; SH(p, 5, 22.5, 38, 2, LGR); [SH(p, 7+i*8.6, 27, 7.4, 8, [hx('2a55c9'), DGR, MAG, hx('2a55c9')][i], LGR, .8) for i in range(4)]; SH(p, 5, 36, 38, 2, LGR)
@motif
def dice80(p, a, b): dice(p, MAG, CYA)
@motif
def speaker(p, a, b): SH(p, 8, 3, 24, 42, DGR, LGR); [(p.circ(20, y, r), p.fill(INK), p.circ(20, y, r), p.stroke(a, 1.6), p.circ(20, y, r*.35), p.fill(LGR)) for y, r in ((13, 6), (31, 9.5))]; [(p.ell(32, 24, 5+i*5, 9+i*5, 0, -.8, .8), p.stroke([MAG, ORA, CYA][i], 2)) for i in range(3)]
@motif
def solar80(p, a, b): sunset(p, 24, 24, 20, 'fff3a0', 'ff2e97', 5)
@motif
def rocket80(p, a, b): sunset(p, 33, 34, 11); rocket(p, MAG, CYA)
@motif
def flashlight(p, a, b): p.poly([(20, 22), (47, 4), (47, 40)]); p.fill(hx('ffe04d'), .55); p.c.save(); p.c.translate(14, 23); SH(p, -12, -4, 16, 8, GRY); p.poly([(4, -4), (10, -8), (10, 8), (4, 4)]); p.fill(LGR); SH(p, -7, -4, 4, 2.5, hx('ff3b4e')); p.c.restore()
@motif
def shredvcr(p, a, b): tape_(p, 10, 3, 28, MAG); SH(p, 5, 20, 38, 9, LGR); SH(p, 9, 23, 30, 2.6, INK); random.seed(5); [(p.poly([(11+i*3.6, 30), (11+i*3.6+random.uniform(-3, 3), 36), (11+i*3.6, 44-random.randint(0, 6))], False), p.stroke([hx('7a3a2a'), MAG, INK][i % 3], 1.8)) for i in range(8)]
@motif
def satellite(p, a, b): p.c.save(); p.c.translate(24, 24); p.c.rotate(-.5); [SH(p, x, -7, 14, 14, hx('2a55c9'), CYA, 1) for x in (-22, 8)]; [(p.poly([(x, -7), (x, 7)], False), p.stroke(CYA, .8)) for x in (-15, 15)]; SH(p, -7, -9, 14, 18, LGR); SH(p, -4, -5, 8, 6, ORA); p.poly([(0, 9), (0, 14)], False); p.stroke(LGR, 1.5); p.ell(0, 16, 6, 2.6); p.fill(BONE); p.c.restore()
# neue Bosse
@motif
def b_sys_failure(p, a, b): _halo(p, RED); crt_(p, 5, 5, 38, 35, RED, hx('1a0408')); p.poly([(24, 10), (34, 29), (14, 29)]); p.stroke(RED, 2.4); SH(p, 22.8, 16, 2.4, 7, RED); SH(p, 22.8, 25, 2.4, 2.2, RED)
@motif
def b_corrupted(p, a, b): _halo(p, RED); floppy_disk(p, RED, RED); random.seed(8); [SH(p, random.uniform(3, 36), 8+i*4, random.uniform(5, 12), 2.2, random.choice([RED, INK, CYA])) for i in range(9)]
@motif
def b_overheat(p, a, b): _halo(p, RED); overclock(p, RED, ORA); [(p.poly([(6+i*3, 30-j*7+3), (9+i*3, 27-j*7), (6+i*3, 24-j*7)], False), p.stroke(RED, 1.3)) for i in (0, 11) for j in range(2)]
@motif
def b_leak(p, a, b): _halo(p, RED); chip(p, hx('7dff9b'), RED); [(p.c.move_to(x, y), p.c.curve_to(x+4, y+6, x+3, y+9, x, y+9), p.c.curve_to(x-3, y+9, x-4, y+6, x, y), p.fill(hx('7dff9b'))) for x, y in ((12, 38), (24, 36), (35, 38))]
@motif
def b_black_screen(p, a, b): crt_(p, 3, 4, 42, 38, RED, (2, 1, 5)); p.poly([(10, 21), (37, 21)], False); p.stroke(BONE, 1.4); p.glow(24, 21, 7, (255,255,255), .9)
@motif
def b_virus(p, a, b): _halo(p, hx('7dff9b')); [(p.poly([(24+11*math.cos(i*.785), 24+11*math.sin(i*.785)), (24+20*math.cos(i*.785), 24+20*math.sin(i*.785))], False), p.stroke(hx('7dff9b'), 2), p.circ(24+20*math.cos(i*.785), 24+20*math.sin(i*.785), 2.6), p.fill(RED)) for i in range(8)]; p.ball(24, 24, 12.5, hx('3fae6a')); [(p.ell(x, 22, 2.4, 3), p.fill(INK)) for x in (19.6, 28.4)]; p.poly([(18, 29), (21, 31), (24, 29), (27, 31), (30, 29)], False); p.stroke(INK, 1.5)
@motif
def b_blue_screen(p, a, b): crt_(p, 3, 4, 42, 38, BONE, hx('1432d8')); [SH(p, 9, 10+i*4, w, 2, BONE) for i, w in enumerate((12, 27, 23, 27, 9))]
@motif
def b_final_protocol(p, a, b): p.glow(24, 24, 24, RED, 1); [(p.poly([(24+r*math.cos(i*math.pi/2+o), 24+r*math.sin(i*math.pi/2+o)) for i in range(4)]), p.stroke(c, 2.2)) for r, o, c in ((22, 0, RED), (22, .785, MAG), (14, .39, ORA))]; SH(p, 15, 16, 18, 15, INK, RED); [(p.circ(x, 22, 2.4), p.fill(hx('ffe04d'))) for x in (20, 28)]; [SH(p, 17+i*3.2, 27, 2, 2.4, BONE) for i in range(5)]
# Hintergründe hinter den Motiven, je nach erster Resonanzklasse
def backdrop(k):
    p = Pix(W, W); SH(p, 0, 0, W, W, hx('10062a')); random.seed(len(k)*7)
    if k in ('energy', 'gravity'): sunset(p, 24, 24, 17); road(p, 48, 48, 31, hx('4a1f8a'), 6)
    elif k == 'time': [SH(p, 0, y, W, 1, hx('221048')) for y in range(0, 48, 3)]; [(p.circ(24, 24, r), p.stroke(hx('3a1f7a'), 1)) for r in (12, 18, 23)]
    elif k == 'matter': [(p.poly([(x, y), (x+7, y), (x+11, y+5)], False), p.stroke(hx('1f4a4a'), 1), p.circ(x, y, 1.2), p.fill(hx('2a7a6a'))) for x, y in [(random.randint(0, 44), random.randint(0, 44)) for _ in range(18)]]
    elif k == 'order': [(p.poly([(i*6, 0), (i*6, 48)], False), p.stroke(hx('261452'), 1), p.poly([(0, i*6), (48, i*6)], False), p.stroke(hx('261452'), 1)) for i in range(9)]
    elif k == 'chaos': [SH(p, random.uniform(-4, 40), y, random.uniform(6, 26), 2, random.choice([hx('5a1238'), hx('123a5a'), hx('3a1a6a')])) for y in range(1, 48, 4)]
    elif k == 'void': [SH(p, random.randint(0, 47), random.randint(0, 47), 1, 1, random.choice([BONE, GRY, MAG])) for _ in range(34)]; p.glow(34, 12, 18, hx('5a1f8a'), .8)
    else: [(SH(p, x, 48-h, 7, h, hx('1c0d40')), [SH(p, x+1.5+3*(j % 2), 48-h+3+4*(j//2), 1.4, 1.6, random.choice([hx('7a4a2a'), hx('2a5a7a'), hx('1c0d40')])) for j in range(int(h//2)-2)]) for x, h in zip(range(-1, 48, 7), (22, 32, 17, 37, 25, 30, 20))]
    im = p.quant([INK, hx('10062a'), hx('221048'), hx('261452'), hx('3a1f7a'), hx('4a1f8a'), hx('1f4a4a'), hx('2a7a6a'), hx('5a1238'), hx('123a5a'), hx('3a1a6a'), hx('5a1f8a'), hx('1c0d40'), hx('7a4a2a'), hx('2a5a7a'), MAG, ORA, hx('ff5f6d'), GRY, BONE], False)
    return Image.blend(Image.new('RGBA', im.size, hx('10062a')+(255,)), im, .55)
BD = {k: backdrop(k) for k in CLS}

def icon(name, a, b):
    p = Pix(W, W); M[name](p, a, b)
    pal = ramp(a)+ramp(b)+ramp(hx('ffb454'))+ramp(RED)+[INK, BONE, (255,255,255), mix(BONE, INK, .4), mix(BONE, INK, .7), MAG, CYA, VIO, GRY, DGR, LGR, hx('2a55c9'), hx('7dff9b'), hx('3fae6a'), hx('ff5f6d'), hx('b01f3a'), hx('1a2c6a'), hx('1432d8'), hx('7a1f3e'), hx('062018'), hx('1c7a4a'), hx('e8fbff'), hx('ffcf4d'), hx('ffd84d'), hx('63d2a4'), hx('58b7f2'), hx('9fdcf2'), hx('fff0c8'), hx('c06bd6')]
    return p.quant(pal)
for d in D('anomalies'):
    c = d['cls']; ic = icon(d['art'], CLS[c[0]], CLS[c[-1]]); im = BD[c[0]].copy(); al = np.array(ic)[..., 3] > 0; ol = np.zeros_like(al)
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)): ol |= np.roll(al, (dy, dx), (0, 1))
    o = np.zeros((W, W, 4), np.uint8); o[ol] = INK+(255,); im.alpha_composite(Image.fromarray(o)); im.alpha_composite(ic); im.save(f"{A}/an_{d['id']}.png")
for d in D('bosses'): icon(d['art'], RED, hx('ffb454')).save(f"{A}/boss_{d['id']}.png")

# ------------------------------------------------------------------ Anomalie-Rahmen 60x84 je Seltenheit
RAR = [hx(r['color']) for r in D('shop')['rarities']]
def frame(c, lvl):
    im = body(mix(c, INK, .86), mix(c, INK, .25), lambda x, y: (solid(mix(c, INK, .7), x), dith((84-y)/84*.6, x, y)), mix(c, INK, .5)).copy(); px = im.load()
    for y in range(9, 57):
        for x in range(6, 54): px[x, y] = mix(c, INK, .93) + (255,)
    for x in range(5, 55):
        for y in (8, 57): px[x, y] = mix(c, INK, .35) + (255,)
    for y in range(8, 58):
        for x in (5, 54): px[x, y] = mix(c, INK, .35) + (255,)
    n = lvl+1; x0 = 30-(n*5-2)//2
    for i in range(n):
        for dx, dy in ((1, 0), (0, 1), (1, 1), (2, 1), (1, 2)): px[x0+i*5+dx, 4+dy-1] = mix(c, (255,255,255), .4) + (255,)
    return im
for i, c in enumerate(RAR): frame(c, i).save(f'{A}/frame_{i}.png')

# Verbrauchskarten: gemeinsame Rahmen, Symbole nach Wirkung
KC = {k: hx(v['color']) for k, v in D('shop')['kinds'].items()}
for i, k in enumerate(KC): frame(KC[k], 0).save(f'{A}/kind_{k}.png')
def cicon(d):
    c = KC[d['kind']]; p = Pix(W, W); op = d['op']; v = d.get('v')
    HO = [h['id'] for h in D('hands')]
    if op == 'level':   # Organismus aus so vielen Zellen, wie die Kombination Karten braucht
        i = HO.index(v); n = {'high': 1, 'pair': 2, 'two_pair': 4, 'three': 3, 'four': 4}.get(v, 5); p.glow(C, C, 23, c, .45)
        q = [(C+(0 if n == 1 else 12)*math.cos(k*6.283/n-1.57+i*.3), C+(0 if n == 1 else 12)*math.sin(k*6.283/n-1.57+i*.3)) for k in range(n)]
        if v in ('straight', 'straight_flush', 'royal_flush'): q = [(8+k*8, 36-k*6) for k in range(5)]
        for u in range(n): p.poly([q[u], q[(u+1) % n] if 'straight' not in v and v != 'royal_flush' else q[min(u+1, n-1)]], False); p.stroke(mix(c, INK, .3), 2.4)
        for u, (x, y) in enumerate(q): p.ball(x, y, 6.6 if n > 1 else 13, hx(['63d2a4', 'ffb454', '58b7f2', 'ff6f61'][(i+(u if 'flush' not in v else 0)//(2 if 'pair' in v or 'house' in v else 9)) % 4])); p.circ(x+1, y+1, 2); p.fill(INK)
        im = p.quant(ramp(c)+ramp(hx('ffb454'))+ramp(hx('58b7f2'))+ramp(hx('ff6f61'))+[INK, BONE]); return im
    base = Image.new('RGBA', (W, W))
    if op in ('material', 'suit', 'rank', 'duplicate', 'destroy', 'trait', 'seal'):
        t = T[v if op == 'material' else ''].resize((30, 42), 0); base.alpha_composite(t, (9, 3))
        if op == 'duplicate': base = Image.new('RGBA', (W, W)); base.alpha_composite(t, (3, 1)); base.alpha_composite(t, (15, 5))
        q = Pix(W, W); 
        if op == 'suit': s = Image.open(f'{A}/suit_{v}.png').resize((18, 18), 0); base.alpha_composite(s, (15, 15))
        elif op == 'seal': s = Image.open(f'{A}/seal_{v}.png').resize((30, 30), 0); base.alpha_composite(s, (9, 9))
        elif op == 'trait': s = Image.open(f"{A}/trait_{'wild' if v == 'wild' else 'evolving'}.png").resize((22, 22), 0); base.alpha_composite(s, (13, 13))
        elif op == 'rank': u = v; [(q.poly([(14, C+(5*u)+k*8), (24, C-(5*u)+k*8), (34, C+(5*u)+k*8)], False), q.stroke(hx('ffb454'), 3)) for k in (-1, 0, 1)]
        elif op == 'destroy': q.poly([(5, 5), (43, 43)], False); q.stroke(RED, 4); q.poly([(43, 5), (5, 43)], False); q.stroke(RED, 4)
        base.alpha_composite(q.quant([hx('ffb454'), RED, INK])); return base
    {'money_double': lambda: (p.glow(C, C, 23, hx('ffb454')), star(p, 17, 28, 13, hx('ffb454')), star(p, 32, 16, 12, hx('ffd84d'))),
     'anomaly': lambda: planet(p, c, hx('58b7f2')), 'mutate_deck': lambda: b_pulsar(p, c, c), 'extra_hand': lambda: hourglass(p, c, c), 'extra_discard': lambda: cycle(p, c, c),
     'restore': lambda: echo(p, c, c), 'level_best': lambda: helix(p, c, c), 'sacrifice': lambda: shatter(p, RED, hx('ffb454')), 'new_deck': lambda: zero(p, RED, RED), 'converge': lambda: b_collapse(p, c, c),
     'null_boss': lambda: (b_core(p, c, c), p.poly([(4, 44), (44, 4)], False), p.stroke(BONE, 4)), 'level_all': lambda: comet(p, c, RED), 'slot': lambda: singularity(p, hx('ffb454'), RED)}[op]()
    return p.quant(ramp(c)+ramp(hx('ffb454'))+ramp(hx('58b7f2'))+ramp(RED)+[INK, BONE, (255,255,255), hx('ffd84d')])
for d in D('consumables'): cicon(d).save(f"{A}/co_{d['id']}.png")
for k, f in (('futures', b_rising), ('loan', b_toll), ('blackbox', box)): p = Pix(W, W); f(p, ORA, MAG); p.quant(ramp(ORA)+ramp(MAG)+ramp(RED)+[INK, BONE, hx('ffe04d'), hx('fff0c8')]).save(f'{A}/inv_{k}.png')
# Kapseln und Module
PC = {'anomaly': 'c58bff', 'evolution': '63d2a4', 'transmutation': '58b7f2', 'cards': 'efe6cf', 'paradox': 'ff6b6b'}
PI = {'anomaly': planet, 'evolution': helix, 'transmutation': flask, 'cards': clone, 'paradox': paradox}
for k, c in PC.items():
    c = hx(c); p = Pix(60, 84); s = lambda a, b: mix(c, INK, a)
    p.c.new_sub_path(); p.c.arc(30, 24, 22, math.pi, 0); p.c.arc(30, 60, 22, 0, math.pi); p.c.close_path(); p.fill(mix(c, INK, .55)); p.c.rectangle(8, 22, 7, 40); p.fill(mix(c, INK, .2)); p.c.rectangle(44, 22, 8, 40); p.fill(mix(c, INK, .75))
    p.c.new_sub_path(); p.c.arc(30, 24, 22, math.pi, 0); p.c.arc(30, 60, 22, 0, math.pi); p.c.close_path(); p.stroke(mix(c, (255,255,255), .3), 2)
    for y in (17, 64): p.c.rectangle(7, y, 46, 4); p.fill(hx('ffb454'))
    im = p.quant(ramp(c)+[hx('ffb454'), INK]); q = Pix(W, W); q.circ(C, C, 23); q.fill(INK, .85); PI[k](q, c, hx('ffb454')); i2 = q.quant(ramp(c)+ramp(hx('ffb454'))+[INK, BONE, hx('ff6f61')]).resize((36, 36), 0); im.alpha_composite(i2, (12, 24)); im.save(f'{A}/pack_{k}.png')
MI = {'slot': chain, 'cons': crate, 'hand': clock, 'discard': cycle, 'size': claw, 'interest': lamp, 'reroll': eye, 'rare': chart, 'choice': archive}
for k, f in MI.items():
    im = frame(hx('ffb454'), 0); p = Pix(W, W); f(p, hx('ffb454'), hx('63d2a4')); im.alpha_composite(p.quant(ramp(hx('ffb454'))+ramp(hx('63d2a4'))+[INK, BONE, hx('ff6f61'), hx('58b7f2')]), (6, 9)); im.save(f'{A}/mod_{k}.png')
# Startdecks: eigene Rückseiten
DK = {'neon': ('ff2e97', dualtv), 'arcade': ('2fe6ff', arcade_master), 'highroller': ('ffe04d', insert_coin), 'standard': ('ffb454', star), 'economy': ('ffd84d', lamp), 'crystal': ('9fdcf2', crystal_ := M['crystal']), 'minimal': ('e8eef0', zero), 'gravity': ('8f8cff', binary), 'chaos': ('ff6b6b', shatter), 'void': ('c06bd6', eclipse)}
for k, (c, f) in DK.items():
    c = hx(c); im = body(mix(c, INK, .85), c, lambda x, y: (solid(mix(c, INK, .6), x), ((np.abs(x-29.5)+np.abs(y-41.5)) % 7 < 1.2).astype(float)), mix(c, INK, .4)); p = Pix(W, W)
    if f is star: star(p, C, C, 20, c, 4, .3); star(p, C, C, 13, hx('ff6f61'), 4, .35, .785); p.circ(C, C, 4); p.fill(INK)
    else: f(p, c, hx('ffb454'))
    im.alpha_composite(p.quant(ramp(c)+ramp(hx('ffb454'))+[INK, BONE, hx('ff6f61'), hx('58b7f2')]), (6, 18)); im.save(f'{A}/deck_{k}.png')

# Leuchtmaske für animierte Rahmen seltener Karten
gm = np.zeros((CH, CW, 4), np.uint8); yy, xx = np.mgrid[0:CH, 0:CW]; cut = np.minimum(xx, CW-1-xx)+np.minimum(yy, CH-1-yy); md = np.minimum(np.minimum(xx, CW-1-xx), np.minimum(yy, CH-1-yy)); e = (cut >= 4) & ((cut <= 5) | (md < 2)); gm[e] = 255; gm[(cut >= 4) & ~e & (md < 4)] = (255, 255, 255, 90); Image.fromarray(gm).save(f'{A}/frame_glow.png')
# Schriftzug: Chromschrift mit Horizont, darüber Neonschreibschrift
from PIL import ImageFont, ImageDraw, ImageFilter
def logo(w=1100, h=470):
    FT = lambda n, z: ImageFont.truetype(os.path.join(R, 'assets/fonts', n), z); im = Image.new('RGBA', (w, h)); m = Image.new('L', (w, h)); d = ImageDraw.Draw(m); f = FT('head.ttf', 250); bb = d.textbbox((0, 0), 'NOVA', font=f); d.text(((w-bb[2]+bb[0])//2-bb[0], 20-bb[1]), 'NOVA', 255, font=f); y0, y1 = 20, 20+bb[3]-bb[1]
    v = np.clip((np.arange(h)-y0)/(y1-y0), 0, 1); st = [(0, '3a5bd8'), (.3, 'b8ecff'), (.5, 'ffffff'), (.52, '2a0f4a'), (.7, 'c02a8a'), (1, 'ffc27a')]; g = np.stack([np.interp(v, [q[0] for q in st], [hx(q[1])[i] for q in st]) for i in range(3)], -1)[:, None].repeat(w, 1)
    ol = m.filter(ImageFilter.MaxFilter(9)); gl = ol.filter(ImageFilter.GaussianBlur(16)); im.paste(Image.new('RGBA', (w, h), hx('ff2e97')+(255,)), (0, 0), gl.point(lambda q: int(q*.55))); im.paste(Image.new('RGBA', (w, h), hx('2a0f4a')+(255,)), (0, 0), ol); im2 = m.filter(ImageFilter.MaxFilter(5)); im.paste(Image.new('RGBA', (w, h), hx('e8d8ff')+(255,)), (0, 0), im2); im.paste(Image.fromarray(g.astype(np.uint8)).convert('RGBA'), (0, 0), m)
    s2 = Image.new('L', (w, h)); d = ImageDraw.Draw(s2); f = FT('script.ttf', 190); bb = d.textbbox((0, 0), 'Wild Deck', font=f); d.text(((w-bb[2]+bb[0])//2+60-bb[0], h-bb[3]-52), 'Wild Deck', 255, font=f); s2 = s2.rotate(4, Image.BICUBIC)
    gl = s2.filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.GaussianBlur(14)); im.paste(Image.new('RGBA', (w, h), INK+(255,)), (0, 0), s2.filter(ImageFilter.MaxFilter(13)).filter(ImageFilter.GaussianBlur(3)).point(lambda q: int(q*.8))); g2 = Image.new('RGBA', (w, h), hx('ff2e97')+(255,)); im.alpha_composite(Image.merge('RGBA', (*g2.split()[:3], gl.point(lambda q: int(q*.8))))); im.paste(Image.new('RGBA', (w, h), hx('ff5fb4')+(255,)), (0, 0), s2.filter(ImageFilter.MaxFilter(3))); im.paste(Image.new('RGBA', (w, h), hx('fff0fa')+(255,)), (0, 0), s2.filter(ImageFilter.MinFilter(5)))
    im.save(f'{A}/logo.png')
logo()

# ------------------------------------------------------------------ App-Icon
def app(size, bg=True, fg=True, scale=1.0):
    p = Pix(54, 54); p.c.translate(27, 27); p.c.scale(scale, scale); p.c.translate(-27, -27)
    if bg:
        p.c.save(); p.c.identity_matrix(); p.c.rectangle(0, 0, 54, 54); p.fill(hx('12062e')); sunset(p, 27, 25, 19); road(p, 54, 54, 37, hx('7a2fc0'))
        p.c.restore()
    if fg:
        for rot, c in ((-.32, hx('58b7f2')), (.0, hx('ff6f61')), (.32, hx('ffb454'))):
            p.c.save(); p.c.translate(27, 46); p.c.rotate(rot); p.poly([(-9, -36), (9, -36), (11, -34), (11, -6), (9, -4), (-9, -4), (-11, -6), (-11, -34)]); p.fill(hx('170b30')); p.poly([(-9, -36), (9, -36), (11, -34), (11, -6), (9, -4), (-9, -4), (-11, -6), (-11, -34)]); p.stroke(c, 2); p.c.restore()
        star(p, 27, 26, 15, hx('ffb454'), 4, .3); star(p, 27, 26, 9, BONE, 4, .35, .785); p.circ(27, 26, 2.6); p.fill(hx('ff6f61'))
    im = p.quant([hx('12062e'), hx('7a2fc0'), hx('170b30'), MAG, hx('ffe04d'), hx('ff5f6d'), hx('ff9a5a'), hx('58b7f2'), hx('ff6f61'), hx('ffb454'), BONE, INK])
    return im.resize((54*(size//54+1),)*2, 0).resize((size, size), Image.LANCZOS if size % 54 else 0)
app(192).save(f'{A}/icon.png'); app(432, bg=False, scale=.62).save(f'{A}/icon_fg.png'); app(432, fg=False).convert('RGB').save(f'{A}/icon_bg.png')
print(len(os.listdir(A)), 'Dateien')
