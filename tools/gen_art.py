#!/usr/bin/env python3
"""Erzeugt alle Grafiken von NOVA – Wild Deck. Keine fremden Bilder, alles gezeichnet per Code.
Aufruf: python3 tools/gen_art.py   (braucht numpy, pillow, cairocffi)"""
import json, math, os, random
import numpy as np, cairocffi as cairo
from PIL import Image
R = os.path.join(os.path.dirname(__file__), '..'); A = os.path.join(R, 'assets/art')
os.makedirs(A, exist_ok=True)
D = lambda f: json.load(open(os.path.join(R, 'data', f + '.json')))
hx = lambda s: tuple(int(s[i:i+2], 16) for i in (0, 2, 4))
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
'club':  ["...###...","..#####..","..#####..",".##.#.##.","#########","#########",".##.#.##.","....#....","..#####.."]}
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
FACE = hx('14262e')
T = {}
T[''] = body(FACE, hx('5d7f88'), lambda x, y: (solid(hx('1d3640'), x), (((x+y) % 6 == 0) & (y > 6)).astype(float)*.5), hx('22404b'))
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
T['titanium'] = body(hx('4c565e'), hx('cbd7dd'), lambda x, y: (solid(hx('7b8890'), x), np.broadcast_to(r_, x.shape)*.7), hx('e8f0f4'))
def holo(x, y):
    h = ((x*1.2+y) % 60)/60; c = np.stack([np.abs((h*6+o) % 6-3)-1 for o in (0, 4, 2)], -1).clip(0, 1); return c*150+50, np.where((x+y) % 3 == 0, .75, .5)
T['holo'] = body(hx('1b3138'), hx('b6fff4'), holo, hx('ffffff'))
def anti(x, y):
    d = np.hypot(x-30, y-42); return solid(hx('c9bfa6'), x), dith((np.sin(d*.55)+1)/2, x, y, 3)*.75
T['antimatter'] = body(BONE, hx('ff5a4d'), anti, hx('ffffff'))
for k, v in T.items(): v.save(f"{A}/card_{k or 'plain'}.png")

# Kartenrückseite: Artefakt-Siegel
p = Pix(CW, CH)
im = body(hx('0d1d24'), hx('ffb454'), lambda x, y: (solid(hx('16323c'), x), ((np.hypot(x-29.5, y-41.5) % 5) < 1.4).astype(float)), hx('2b5562'))
for i in range(8):
    a = i*math.pi/4; p.poly([(29.5, 41.5), (29.5+30*math.cos(a), 41.5+30*math.sin(a))], False); p.stroke(hx('2b5562'), 1)
star(p, 29.5, 41.5, 17, hx('ffb454'), 4, .3); star(p, 29.5, 41.5, 11, hx('ff6f61'), 4, .35, math.pi/4); p.circ(29.5, 41.5, 4); p.fill(INK); p.circ(29.5, 41.5, 2); p.fill(BONE)
im.alpha_composite(p.quant([hx('ffb454'), hx('ff6f61'), INK, BONE, hx('2b5562')])); im.save(f'{A}/card_back.png')

# ------------------------------------------------------------------ Bildkarten: Kadett, Navigatorin, Kommandant (36x40)
def court(rank, s):
    c = SUIT[s]; p = Pix(36, 44); d1, d2 = mix(c, INK, .55), mix(c, INK, .3); lt = mix(c, (255,255,255), .55); skin = [hx('c98f6b'), hx('e9c3a0'), hx('8d5a3c'), hx('d9a87f')][(s+rank) % 4]
    p.poly([(4, 44), (6, 33), (13, 29), (23, 29), (30, 33), (32, 44)]); p.fill(d1)
    if rank == 11:   # Kadett: Raumhelm
        p.poly([(14, 44), (18, 33), (22, 44)]); p.fill(c)
        p.circ(18, 17, 13); p.fill(d2); p.circ(18, 17, 13); p.stroke(lt, 1.6)
        p.ell(18, 18, 9.5, 8); p.fill(INK); p.ell(18, 19.5, 6, 6); p.fill(skin)
        p.c.rectangle(12, 12.5, 12, 3.6); p.fill([hx('3b2a20'), hx('d8a24a'), hx('1c1512'), hx('7a2f22')][s])
        for x in (15, 21): p.c.rectangle(x-.8, 18, 1.7, 2.2); p.fill(INK)
        p.poly([(15.5, 23), (20.5, 23)], False); p.stroke(mix(skin, INK, .5), 1)
        p.ell(13.5, 12.5, 3, 1.5, -.6); p.fill((255,255,255), .8)
        p.c.rectangle(3, 14, 3, 7); p.fill(c); p.c.rectangle(30, 14, 3, 7); p.fill(c)
        p.poly([(31, 14), (31, 4)], False); p.stroke(lt, 1); p.circ(31, 4, 1.6); p.fill(hx('ffb454'))
    elif rank == 12: # Navigatorin: Sternenkranz und Orbitring
        hair = [hx('2a3558'), hx('b8432f'), hx('e8d6a0'), hx('3d2a1e')][s]
        p.poly([(7, 34), (6, 15), (12, 5), (24, 5), (30, 15), (29, 34), (24, 30), (12, 30)]); p.fill(hair)
        p.c.rectangle(15.5, 24, 5, 7); p.fill(mix(skin, INK, .25)); p.ell(18, 17.5, 7, 8.5); p.fill(skin)
        p.poly([(10, 15), (12, 8), (18, 11), (24, 8), (26, 15), (22, 12), (18, 13.5), (14, 12)]); p.fill(hair)
        for x in (15, 21): p.ell(x, 18, 1.5, 1.1); p.fill(INK)
        p.poly([(18, 19), (17.3, 21.2)], False); p.stroke(mix(skin, INK, .35), .9); p.ell(18, 23.3, 2.1, .9); p.fill(hx('b5453c'))
        for i in range(-2, 3): star(p, 18+i*5, 5.5+abs(i)*1.7, 3.6 if i == 0 else 2.6, lt if i % 2 == 0 else hx('ffb454'))
        p.ell(18, 35, 13, 3.2, -.12); p.stroke(lt, 1.3); p.circ(29, 33, 2); p.fill(hx('ffb454'))
        p.poly([(13, 31), (18, 40), (23, 31)]); p.fill(c)
    else:            # Kommandant: Bart, Visierkrone, Epauletten
        beard = [hx('9fb0b8'), hx('5b2a1c'), hx('e6dcc4'), hx('2a221c')][s]
        p.ell(18, 18, 8, 9.5); p.fill(skin)
        p.poly([(9.5, 17), (10, 27), (18, 35), (26, 27), (26.5, 17), (23.5, 21), (18, 20.5), (12.5, 21)]); p.fill(beard)
        p.ell(18, 24, 2.6, 1); p.fill(mix(beard, INK, .6))
        p.poly([(8, 14), (7, 2), (12.5, 7), (18, 1), (23.5, 7), (29, 2), (28, 14)]); p.fill(hx('ffb454')); p.poly([(8, 14), (28, 14), (28, 11.5), (8, 11.5)]); p.fill(mix(hx('ffb454'), INK, .45))
        for x, k in ((18, c), (12, lt), (24, lt)): p.circ(x, 8.6, 1.5); p.fill(k)
        p.c.rectangle(11, 15, 14, 3.4); p.fill(INK); p.c.rectangle(12.5, 16, 11, 1.3); p.fill(lt)
        for x in (3, 26): p.c.rectangle(x, 32, 7, 3); p.fill(hx('ffb454'))
        p.poly([(18, 36), (18, 44)], False); p.stroke(c, 2.4)
    pal = [INK, d1, d2, c, lt, skin, mix(skin, INK, .3), mix(skin, (255,255,255), .3), hx('ffb454'), hx('8a6433'), hx('b5453c'), BONE] + [hx(h) for h in ('2a3558','b8432f','e8d6a0','3d2a1e','9fb0b8','5b2a1c','3b2a20','1c1512','7a2f22')]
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

def icon(name, a, b):
    p = Pix(W, W); M[name](p, a, b)
    pal = ramp(a)+ramp(b)+ramp(hx('ffb454'))+ramp(RED)+[INK, BONE, (255,255,255), mix(BONE, INK, .4), mix(BONE, INK, .7), hx('ffd84d'), hx('63d2a4'), hx('58b7f2'), hx('9fdcf2'), hx('fff0c8'), hx('c06bd6')]
    return p.quant(pal)
for d in D('anomalies'):
    c = d['cls']; icon(d['art'] + ('_' if False else ''), CLS[c[0]], CLS[c[-1]]).save(f"{A}/an_{d['id']}.png")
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
DK = {'standard': ('ffb454', star), 'economy': ('ffd84d', lamp), 'crystal': ('9fdcf2', crystal_ := M['crystal']), 'minimal': ('e8eef0', zero), 'gravity': ('8f8cff', binary), 'chaos': ('ff6b6b', shatter), 'void': ('c06bd6', eclipse)}
for k, (c, f) in DK.items():
    c = hx(c); im = body(mix(c, INK, .85), c, lambda x, y: (solid(mix(c, INK, .6), x), ((np.abs(x-29.5)+np.abs(y-41.5)) % 7 < 1.2).astype(float)), mix(c, INK, .4)); p = Pix(W, W)
    if f is star: star(p, C, C, 20, c, 4, .3); star(p, C, C, 13, hx('ff6f61'), 4, .35, .785); p.circ(C, C, 4); p.fill(INK)
    else: f(p, c, hx('ffb454'))
    im.alpha_composite(p.quant(ramp(c)+ramp(hx('ffb454'))+[INK, BONE, hx('ff6f61'), hx('58b7f2')]), (6, 18)); im.save(f'{A}/deck_{k}.png')

# ------------------------------------------------------------------ App-Icon
def app(size, bg=True, fg=True, scale=1.0):
    p = Pix(54, 54); p.c.translate(27, 27); p.c.scale(scale, scale); p.c.translate(-27, -27)
    if bg:
        p.c.save(); p.c.identity_matrix(); p.c.rectangle(0, 0, 54, 54); p.fill(hx('0b1b22'))
        for r in range(6, 44, 6): p.circ(27, 27, r); p.stroke(hx('17343e'), 1.2)
        p.c.restore()
    if fg:
        for rot, c in ((-.32, hx('58b7f2')), (.0, hx('ff6f61')), (.32, hx('ffb454'))):
            p.c.save(); p.c.translate(27, 46); p.c.rotate(rot); p.poly([(-9, -36), (9, -36), (11, -34), (11, -6), (9, -4), (-9, -4), (-11, -6), (-11, -34)]); p.fill(hx('14262e')); p.poly([(-9, -36), (9, -36), (11, -34), (11, -6), (9, -4), (-9, -4), (-11, -6), (-11, -34)]); p.stroke(c, 2); p.c.restore()
        star(p, 27, 26, 15, hx('ffb454'), 4, .3); star(p, 27, 26, 9, BONE, 4, .35, .785); p.circ(27, 26, 2.6); p.fill(hx('ff6f61'))
    im = p.quant([hx('0b1b22'), hx('17343e'), hx('14262e'), hx('58b7f2'), hx('ff6f61'), hx('ffb454'), BONE, INK])
    return im.resize((54*(size//54+1),)*2, 0).resize((size, size), Image.LANCZOS if size % 54 else 0)
app(192).save(f'{A}/icon.png'); app(432, bg=False, scale=.62).save(f'{A}/icon_fg.png'); app(432, fg=False).convert('RGB').save(f'{A}/icon_bg.png')
print(len(os.listdir(A)), 'Dateien')
