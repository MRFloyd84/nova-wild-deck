#!/usr/bin/env python3
"""Grafiken der Version 0.6.0: zehn Legendäre, fünf Endlosbosse, drei Startdecks, vier Rückseiten, Signal-Kapsel, Systemsymbole.
Legendäre sind keine Symbole vor Hintergrund, sondern ganze Szenen mit eigener Farbwelt. Aufruf: python3 tools/gen_art_060.py"""
import os, sys, tempfile, math, random
H = os.path.dirname(os.path.abspath(__file__)); src = open(os.path.join(H, 'gen_art_050.py')).read()
src = src[:src.index("# ---------------- Fusionen")].replace('os.path.abspath(__file__)', repr(os.path.join(H, 'gen_art_050.py')))
exec(compile(src, 'gen_art_050.py', 'exec'))
BL, DBL = hx('ff3b4e'), hx('7a1f3e'); NIGHT, DEEP, PLUM = hx('07030f'), hx('120627'), hx('24105a'); TEAL = hx('0c3a4a'); cos, sin, pi = math.cos, math.sin, math.pi
def scene(name, draw, pal, kind='an'):
    p = Pix(W, W); p.c.rectangle(0, 0, W, W); p.fill(NIGHT); draw(p)
    im = p.quant([NIGHT, INK, DEEP, BONE, WHT]+[c for q in pal for c in ramp(q)])
    im.save(f'{A}/{kind}_{name}.png')
def stars(p, n, seed, c=BONE): random.seed(seed); [SH(p, random.randint(0, 47), random.randint(0, 47), 1, 1, mix(c, NIGHT, random.random()*.7)) for _ in range(n)]
def scan(p, a=.16): [(p.c.rectangle(0, y, 48, 1), p.fill(NIGHT, a)) for y in range(0, 48, 3)]

# ---------------- Legendäre
def collapsar(p):          # Akkretionsscheibe mit Linseneffekt: das Licht der Rückseite wölbt sich über das Loch
    stars(p, 26, 2); p.glow(24, 25, 26, PUR, .5)
    for i in range(4): p.ell(24, 25, 23-i*2.2, 6.4-i*1.1, -.16); p.stroke([PUR, hx('ff5fb0'), hx('ffb38a'), WHT][i], 2.4-i*.4)
    for r, c, w in ((14.5, PUR, 2.6), (12.6, hx('ff8fc0'), 1.8), (11.3, WHT, .9)): p.ell(24, 24, r, r, 0, pi*1.02, pi*1.98); p.stroke(c, w)
    disc(p, 24, 24, 10.2, (2, 1, 5)); p.ell(24, 26, 21, 5.2, -.16, .15, pi-.15); p.stroke(hx('ffb38a'), 2.6); p.ell(24, 26, 21, 5.2, -.16, .3, pi-.3); p.stroke(WHT, 1)
    [shape(p, [(x, y), (x+3, y+1), (x+1, y+3)], PUR) for x, y in ((40, 8), (6, 40), (43, 38), (9, 9))]; scan(p, .2)
def ghost_core(p):         # gesprungener Prozessorwürfel, aus dem ein Gesicht aus Licht tritt
    stars(p, 12, 5, CYA); p.glow(24, 22, 24, CYA, .45); shape(p, [(24, 4), (41, 13), (41, 33), (24, 43), (7, 33), (7, 13)], hx('0a1c2c'), CYA, 1.6); line(p, [(7, 13), (24, 23), (41, 13)], CYA, 1.2); line(p, [(24, 23), (24, 43)], CYA, 1.2)
    [line(p, [(10+i*4, 18+i*2.3), (10+i*4, 30+i*2.3)], mix(CYA, NIGHT, .6), 1) for i in range(4)]; [line(p, [(28+i*4, 25-i*2.3), (28+i*4, 37-i*2.3)], mix(CYA, NIGHT, .6), 1) for i in range(4)]
    p.glow(24, 21, 13, WHT, .75); p.c.move_to(16, 32); p.c.line_to(16, 18); p.c.curve_to(16, 8, 32, 8, 32, 18); p.c.line_to(32, 32); [p.c.line_to(32-i*2.67, 29 if i % 2 else 32) for i in range(1, 7)]; p.c.close_path(); p.fill(hx('dffcff'), .92); [(p.ell(x, 19, 2, 3), p.fill(NIGHT)) for x in (20.5, 27.5)]
    line(p, [(35, 2), (31, 10), (35, 15), (30, 24)], NIGHT, 2.6); line(p, [(35, 2), (31, 10), (35, 15), (30, 24)], WHT, .8); [SH(p, x, y, w, 2, c) for x, y, w, c in ((2, 20, 5, CYA), (41, 26, 6, MAG), (37, 5, 5, CYA), (3, 38, 6, MAG))]
def chrono_break(p):       # Uhr in Scherben, jede zeigt eine andere Zeit
    p.glow(24, 24, 25, CYA, .35); [(p.ell(24, 24, 22-i*3, 22-i*3, 0, i*.9, i*.9+2.2), p.stroke(mix(CYA, NIGHT, .5+i*.1), 1)) for i in range(4)]
    for (cx, cy), a0, a1, t in (((22, 22), 2.5, 4.6, -2.2), ((27, 21), 4.75, 6.7, -.9), ((26.5, 27), .5, 2.35, .9)):
        p.c.move_to(cx, cy); p.c.arc(cx, cy, 17, a0, a1); p.c.close_path(); p.fill(hx('143a5c')); p.c.move_to(cx, cy); p.c.arc(cx, cy, 17, a0, a1); p.c.close_path(); p.stroke(CYA, 1.6); n = 5
        [line(p, [(cx+14*cos(q), cy+14*sin(q)), (cx+16*cos(q), cy+16*sin(q))], BONE, 1.4) for q in [a0+.2+i*(a1-a0-.4)/(n-1) for i in range(n)]]; line(p, [(cx, cy), (cx+11*cos(t), cy+11*sin(t))], WHT, 1.8)
    def gear(x, y, r, c, rot=0): [(p.c.save(), T(p, x, y, rot+i*pi/4), SH(p, -1.3, -r-2, 2.6, 4, c), p.c.restore()) for i in range(8)]; disc(p, x, y, r, c); disc(p, x, y, r*.42, NIGHT)
    gear(41, 8, 4.4, hx('ffb454')); gear(6, 40, 5, hx('ff8a5c'), .3); gear(41, 41, 3.2, hx('ffb454'), .2); disc(p, 24.5, 23.5, 2.4, WHT, CYA)
def black_sun(p):          # totale Finsternis, blutrote Korona über einem Horizont aus Türmen
    p.glow(24, 20, 27, BL, .85); random.seed(11)
    for i in range(30): q = i*pi/15+random.uniform(-.06, .06); r = random.uniform(16, 24); shape(p, [(24+12*cos(q-.07), 20+12*sin(q-.07)), (24+r*cos(q), 20+r*sin(q)), (24+12*cos(q+.07), 20+12*sin(q+.07))], mix(BL, hx('ffb454'), random.random()*.5))
    p.circ(24, 20, 13.4); p.stroke(hx('ffd2a0'), 1.6); disc(p, 24, 20, 12.6, (3, 1, 6)); disc(p, 34.6, 13, 1.7, WHT)
    SH(p, 0, 42, 48, 6, (3, 1, 6)); [SH(p, x, 48-h, w, h, (3, 1, 6)) for x, w, h in ((1, 5, 12), (8, 3, 17), (13, 6, 9), (28, 5, 11), (35, 3, 19), (40, 6, 13))]; [SH(p, x, y, 1, 1, BL) for x, y in ((3, 39), (9, 34), (15, 42), (30, 40), (36, 32), (43, 38), (43, 42))]
def masterplan(p):         # Zeichentisch: Lichtkonstruktion über einer Terminalplatte
    [line(p, [(i*6, 0), (i*6, 48)], TEAL, .8) for i in range(9)]; [line(p, [(0, i*6), (48, i*6)], TEAL, .8) for i in range(9)]; G_ = hx('5cf5c0'); p.glow(24, 20, 20, G_, .3)
    P3 = lambda x, y, z: (24+(x-y)*.86*9, 26+(x+y)*.42*9-z*10); cub = [P3(*q) for q in ((-1, -1, 0), (1, -1, 0), (1, 1, 0), (-1, 1, 0), (-1, -1, 1.5), (1, -1, 1.5), (1, 1, 1.5), (-1, 1, 1.5))]
    [line(p, [cub[a], cub[b]], G_, 1.5) for a, b in ((0, 1), (1, 2), (2, 3), (3, 0), (4, 5), (5, 6), (6, 7), (7, 4), (0, 4), (1, 5), (2, 6), (3, 7))]; top = P3(0, 0, 2.5); [line(p, [cub[i], top], CYA, 1.2) for i in (4, 5, 6, 7)]; disc(p, *top, 2.2, WHT, CYA); [disc(p, *q, 1.5, WHT) for q in cub]
    p.ell(24, 20, 20, 7, .3); p.stroke(hx('ffb454'), 1.2); disc(p, 5.4, 15.4, 2, hx('ffb454')); disc(p, 42, 26, 2, hx('ffb454')); shape(p, [(4, 41), (44, 41), (47, 48), (1, 48)], hx('16283c'), G_, 1.2); [SH(p, 8+i*5, 43.5, 3.2, 1.6, [G_, CYA, hx('ffb454')][i % 3]) for i in range(7)]
def infinity(p):           # Möbiusband: eine Fläche, eine Kante, Licht wandert von Gold nach Violett
    stars(p, 24, 8); p.glow(13, 24, 15, hx('ffd84d'), .4); p.glow(35, 24, 15, PUR, .5); N = 120; f = lambda t: (24+18*sin(t), 24+17*sin(t)*cos(t)); w = lambda t: 5.2+2.6*cos(t)
    def seg(i, c, k): line(p, [f(i*2*pi/N), f((i+1.4)*2*pi/N)], c, k)
    for part in (range(N//4, 3*N//4), list(range(3*N//4, N))+list(range(0, N//4))):       # hintere Schleife zuerst, dann die vordere darüber
        [seg(i, NIGHT, w(i*2*pi/N)+3) for i in part]; [seg(i, hx('fff3d0'), w(i*2*pi/N)+1) for i in part]
        for i in part: t = i*2*pi/N; seg(i, mix(mix(hx('ffd84d'), PUR, .5+.5*sin(t)), NIGHT, .12+.5*(.5-.5*cos(t))), w(t)-1)
    line(p, [f(i*2*pi/N) for i in range(-14, 15)], WHT, 1.2); [star(p, *f(t), r, WHT, 4, .25) for t, r in ((1.35, 6), (4.75, 4.4))]
def dead_frequency(p):     # verlassener Funkplatz bei Nacht, das Signal reißt ab
    V = hx('9a6bff'); p.glow(24, 12, 24, V, .4); stars(p, 14, 3); line(p, [(38, 46), (41, 4)], hx('5a4a86'), 1.6); line(p, [(44, 46), (41, 4)], hx('5a4a86'), 1.6); [line(p, [(38.6+i*.4, 38-i*8), (43.6-i*.4, 32-i*8)], hx('5a4a86'), .9) for i in range(4)]; disc(p, 41, 4, 1.8, BL); p.glow(41, 4, 6, BL, .7)
    SH(p, 3, 19, 31, 25, hx('241a40'), hx('6a5a9c'), 1.4); SH(p, 6, 22, 25, 11, (5, 2, 14)); random.seed(4); pts = [(6.5+i, 27.5+(4*sin(i*.95)*(1 if i < 13 else 0)+(random.uniform(-3.4, 3.4) if 13 <= i < 19 else 0))) for i in range(25)]; line(p, pts, V, 1.5); line(p, pts[:13], WHT, .7)
    [disc(p, x, 38.5, 2.6, hx('100824'), hx('6a5a9c'), 1) for x in (9, 16)]; [SH(p, 21+i*3.4, 36.5, 2.2, 4, V if i == 0 else hx('43356e')) for i in range(3)]; line(p, [(3, 44), (0, 46)], hx('6a5a9c'), 1); [(p.ell(41, 4, r, r, 0, 2., 2.9), p.stroke(mix(V, NIGHT, r/30), 1.2)) for r in (9, 15, 21)]
def core_dump(p):          # gebrochener Speicherbaustein, Bits rieseln heraus
    O = hx('ff9a3c'); p.glow(24, 16, 20, O, .4); SH(p, 6, 6, 36, 19, hx('2a1c12'), O, 1.6); [SH(p, 9+i*5.4, 2, 2.6, 4, hx('ffcf4d')) for i in range(6)]; [(SH(p, 9+i*8.2, 10, 6, 10, hx('120a08'), mix(O, NIGHT, .3), 1)) for i in range(4)]; [SH(p, 10.6+i*8.2, 12+j*2.6, 2.6, 1.2, O if (i+j) % 3 else WHT) for i in range(4) for j in range(3)]
    shape(p, [(14, 26), (18, 19), (22, 23), (27, 17), (31, 24), (36, 26)], NIGHT); line(p, [(14, 25), (18, 19), (22, 23), (27, 17), (31, 24), (36, 25)], WHT, 1); random.seed(21)
    for i in range(46): y = random.uniform(24, 47); x = 25+random.gauss(0, 3+(y-24)*.32); s = random.choice((1, 1.6, 2.2)); SH(p, x, y, s, s, random.choice((O, O, CYA, hx('ffcf4d'), WHT)) if y < 40 else mix(O, NIGHT, .5))
def neural_net(p):         # drei Schichten Neuronen, ein Pfad feuert
    P_ = hx('ff5fb0'); L_ = [[(6, y) for y in (10, 24, 38)], [(18, y) for y in (5, 17, 30, 43)], [(31, y) for y in (9, 23, 38)], [(43, y) for y in (16, 32)]]; p.glow(24, 22, 24, P_, .32)
    [line(p, [a, b], mix(random.choice((P_, PUR, CYA)), NIGHT, .5), .9) for i in range(3) for a in L_[i] for b in L_[i+1]]; hot = [L_[0][1], L_[1][1], L_[2][1], L_[3][0]]; line(p, hot, P_, 3); line(p, hot, WHT, 1.1)
    [(p.glow(x, y, 6, c, .7), disc(p, x, y, 3.1, mix(c, NIGHT, .3), c, 1.3)) for i, l in enumerate(L_) for (x, y) in l for c in [(CYA, PUR, P_, BL)[i]]]; [(p.glow(x, y, 8, WHT, .6), disc(p, x, y, 2.6, WHT)) for x, y in hot]
def last_resort(p):        # Notfallkonsole: Glas eingeschlagen, ein einziger Knopf leuchtet
    [shape(p, [(24, 21), (24+40*cos(q-.13), 21+40*sin(q-.13)), (24+40*cos(q+.13), 21+40*sin(q+.13))], hx('2c0812')) for q in [i*pi/4+.2 for i in range(8)]]; p.glow(24, 21, 22, BL, .7)
    shape(p, [(7, 4), (41, 4), (45, 44), (3, 44)], hx('1c1420'), hx('6a4a58'), 1.6); [shape(p, [(8+i*6, 4), (11+i*6, 4), (8+i*6, 9), (5+i*6+(i == 0)*2, 9)], hx('ffcf4d')) for i in range(6)]
    shape(p, [(24, 12), (36, 32), (12, 32)], (6, 1, 5), BL, 2.4); SH(p, 22.7, 18, 2.6, 7, BL); SH(p, 22.7, 27, 2.6, 2.4, BL); disc(p, 24, 38.5, 4.2, DBL, hx('6a4a58'), 1.4); disc(p, 24, 38, 3, BL); disc(p, 23, 37, 1, WHT); p.glow(24, 38, 8, BL, .7)
    [SH(p, x, 36.5, 5, 1.6, hx('4a3440')) for x in (9, 34)]; [SH(p, x, 40, 5, 1.6, hx('4a3440')) for x in (9, 34)]; [line(p, q, hx('ffd2d8'), .8) for q in ([(38, 12), (33, 17), (37, 21)], [(38, 12), (42, 17)], [(33, 17), (29, 16)])]
LEG = {'collapsar': (collapsar, [PUR, hx('ff8fc0'), hx('ffb38a')]), 'ghost_core': (ghost_core, [CYA, MAG, hx('0a1c2c')]), 'chrono_break': (chrono_break, [CYA, hx('ffb454'), hx('143a5c'), hx('ff8a5c')]), 'black_sun': (black_sun, [BL, hx('ffb454'), hx('ffd2a0')]),
 'masterplan': (masterplan, [hx('5cf5c0'), CYA, hx('ffb454'), TEAL, hx('16283c')]), 'infinity': (infinity, [hx('ffd84d'), PUR, hx('fff3d0')]), 'dead_frequency': (dead_frequency, [hx('9a6bff'), BL, hx('6a5a9c'), hx('241a40')]), 'core_dump': (core_dump, [hx('ff9a3c'), CYA, hx('ffcf4d'), hx('2a1c12')]),
 'neural_net': (neural_net, [hx('ff5fb0'), PUR, CYA, BL]), 'last_resort': (last_resort, [BL, hx('ffcf4d'), hx('6a4a58'), hx('ffd2d8')])}
for k, (f, pal) in LEG.items(): random.seed(1); scene(k, f, pal)
assert set(LEG) == {d['id'] for d in D('special') if d['cat'] == 'legend'}

# ---------------- Endlosbosse
def boss(f): M['b_'+f.__name__] = f; icon('b_'+f.__name__, RED, hx('ffb454')).save(f'{A}/boss_{f.__name__}.png')
def observer(p, a, b): _halo(p, RED); p.ell(C, C, 21, 13); p.fill(hx('1a0a26')); p.ell(C, C, 21, 13); p.stroke(BONE, 2); disc(p, C, C, 9.5, RED); disc(p, C, C, 5.6, INK, hx('ffb454'), 1.4); [disc(p, C+3.2*cos(q), C+3.2*sin(q), 1.1, hx('ffb454')) for q in (-pi/2, .52, 2.62)]; [(line(p, [(C+15*cos(q), C+11*sin(q)), (C+22*cos(q), C+20*sin(q))], RED, 1.8), disc(p, C+22*cos(q), C+20*sin(q), 2, BONE)) for q in (-2.3, -1.57, -.84, .84, 1.57, 2.3)]
def archivist(p, a, b): _halo(p, hx('ffb454')); [SH(p, x, 3, 7, 42, DGR, GRY, 1) for x in (2, 39)]; [SH(p, x+1.6, 6+i*7, 4, 4.4, [ORA, RED, CYA][i % 3]) for x in (2, 39) for i in range(5)]; shape(p, [(14, 45), (17, 21), (31, 21), (34, 45)], hx('3a1f63'), GRY); p.ell(C, 14, 7.5, 9); p.fill(BONE); SH(p, 17, 11, 14, 4.4, INK); [disc(p, x, 13.2, 1.8, RED) for x in (20.5, 27.5)]; [(p.c.save(), T(p, C, 38, r), SH(p, -4, -10, 8, 12, BONE, INK), SH(p, -2, -7, 4, 4, RED), p.c.restore()) for r in (-.5, 0, .5)]
def reflection(p, a, b):
    _halo(p, CYA); SH(p, 23, 2, 2, 44, WHT)
    for s, c, d in ((-1, BONE, RED), (1, CYA, INK)): shape(p, [(C+s*3, 42), (C+s*4, 27), (C+s*13, 26), (C+s*17, 42)], mix(c, INK, .45)); p.ell(C+s*10, 17, 6.4, 8.4); p.fill(c, 1 if s < 0 else .8); disc(p, C+s*8, 16, 1.7, d); disc(p, C+s*12.4, 16, 1.7, d); SH(p, C+s*10-2.6, 21, 5.2, 1.4, d)
    [line(p, [(26+i*4, 6+i*3), (30+i*4, 4+i*3)], WHT, 1) for i in range(4)]
def broken_system(p, a, b): _halo(p, RED); shape(p, [(4, 6), (25, 6), (20, 18), (26, 26), (19, 40), (4, 40)], LGR, INK); shape(p, [(29, 9), (45, 9), (45, 43), (23, 43), (30, 28), (24, 20)], GRY, INK); shape(p, [(7, 10), (21, 10), (16.5, 18), (22, 26), (18, 33), (7, 33)], hx('1a0408')); shape(p, [(31, 13), (42, 13), (42, 36), (28, 36), (33, 28), (28, 20)], hx('062018')); [SH(p, 9, 13+i*4, w, 2, RED) for i, w in enumerate((8, 5, 9, 6))]; [SH(p, 34, 16+i*4, w, 2, hx('7dff9b')) for i, w in enumerate((5, 7, 4, 6))]; line(p, [(27, 2), (22, 18), (28, 26), (21, 46)], hx('ffe04d'), 1.8)
def abyss(p, a, b): [(p.ell(C, 21+i*2.6, 23-i*3.6, 19-i*3.2), p.fill(mix(RED if i % 2 else hx('5a1f8a'), INK, .25+i*.13))) for i in range(6)]; disc(p, C, 35, 3.4, (0, 0, 0)); [shape(p, [(C+x, 47), (C+x*.62-2, 47-h), (C+x*.62+2, 47-h)], INK) for x, h in ((-21, 12), (-13, 17), (13, 16), (21, 12))]; [disc(p, x, y, 1.5, hx('ffe04d')) for x, y in ((20, 27), (28, 27), (15, 19), (33, 19))]; [disc(p, x, y, .7, INK) for x, y in ((20, 27), (28, 27), (15, 19), (33, 19))]
for f in (observer, archivist, reflection, broken_system, abyss): boss(f)

# ---------------- Rückseiten
def b_cursed(p): p.c.rectangle(0, 0, 50, 74); p.fill(hx('1a0b36')); p.glow(25, 37, 34, BL, .5); [(p.c.save(), T(p, 25, 37, i*pi/3), shape(p, [(0, -9), (4, -21), (0, -33), (-4, -21)], BL if i % 2 else hx('7a1f2e')), p.c.restore()) for i in range(6)]; disc(p, 25, 37, 9, INK, BL, 2); p.ell(25, 37, 6, 3.4); p.fill(BONE); disc(p, 25, 37, 2, BL); [line(p, [(x, 0), (x+3, 8), (x-2, 14), (x+2, 20)], BL, 1.4) for x in (7, 42)]; [line(p, [(x, 74), (x+3, 66), (x-2, 60), (x+2, 54)], BL, 1.4) for x in (7, 42)]
def b_glitch(p):
    p.c.rectangle(0, 0, 50, 74); p.fill(hx('1a0b36')); random.seed(12)
    for y in range(0, 74, 4): d = random.choice((0, 0, 0, -6, 5, 9)); [(SH(p, 11+d+k, y, 28, 4, c)) for k, c in ((-2.5, MAG), (2.5, CYA), (0, hx('24105a')))]; SH(p, 23+d, y, 4, 4, BONE) if 14 < y < 58 else None
    [SH(p, random.uniform(0, 40), random.uniform(0, 72), random.uniform(3, 12), 1.6, random.choice((MAG, CYA, hx('ffe04d')))) for _ in range(20)]
def b_zero(p): p.c.rectangle(0, 0, 50, 74); p.fill(INK); [(p.ell(25, 37, r*.72, r), p.stroke(mix(BONE, INK, .2+r/44), 1)) for r in (12, 18, 24, 30, 35)]; p.ell(25, 37, 7, 10.5); p.stroke(BONE, 3); line(p, [(19, 48), (31, 26)], CYA, 2.2); [line(p, q, CYA, 1) for q in ([(25, 0), (25, 14)], [(25, 60), (25, 74)], [(0, 37), (8, 37)], [(42, 37), (50, 37)])]
def b_abyss(p): p.c.rectangle(0, 0, 50, 74); p.fill(INK); [(p.poly([(25+(25-i*2.7)*cos(q+i*.16), 37+(37-i*4)*sin(q+i*.16)) for q in [k*pi/3 for k in range(6)]]), p.stroke(mix(hx('c04dff'), BL, i/8), 1.7)) for i in range(9)]; p.glow(25, 37, 9, BL, .9); disc(p, 25, 37, 2.6, WHT)
for n, c, f in (('cursed', 'ff3b4e', b_cursed), ('glitch', '2fe6ff', b_glitch), ('zero', 'd9cdf2', b_zero), ('abyss', 'c04dff', b_abyss)): back('back_'+n, c, f)

# ---------------- Startdecks: gestapelte Karten im Rahmen, Motiv obenauf
def deck(name, c, draw, pal):
    im = body(mix(c, INK, .85), c, None, mix(c, INK, .4)).copy(); p = Pix(W, 60)
    for i in range(3, -1, -1): SH(p, 7+i*2, 7+i*2.2, 30, 44, mix(c, INK, .72-.12*(3-i)), mix(c, INK, .2), 1)
    p.c.save(); p.c.rectangle(8, 8, 28, 42); p.c.clip(); p.c.translate(-2, 5); draw(p); p.c.restore(); im.alpha_composite(p.quant([INK, BONE, WHT]+ramp(c)+[x for q in pal for x in ramp(q)]), (6, 14)); im.save(f'{A}/deck_{name}.png')
def d_cursed(p): p.glow(24, 24, 20, BL, .7); shape(p, [(24, 5), (31, 20), (24, 42), (17, 20)], DBL, BL); p.ell(24, 22, 9, 5.4); p.fill(BONE); disc(p, 24, 22, 3.4, BL); disc(p, 24, 22, 1.4, INK); [line(p, [(x, 4), (x+2, 12), (x-2, 18)], BL, 1.6) for x in (12, 36)]
def d_glitch(p): random.seed(3); [SH(p, 12+random.choice((0, 0, -4, 5)), y, 23, 3, [MAG, CYA, BONE, hx('24105a')][(y//3) % 4]) for y in range(4, 42, 3)]; [SH(p, x, y, 6, 2, hx('ffe04d')) for x, y in ((11, 12), (28, 27), (17, 36))]; disc(p, 24, 23, 6, INK, WHT, 1.6); line(p, [(21, 23), (27, 23)], CYA, 1.8)
def d_zero(p): [(p.ell(24, 23, r*.8, r), p.stroke(mix(BONE, INK, r/30), 1)) for r in (13, 18, 23)]; p.ell(24, 23, 7, 10); p.stroke(BONE, 3.2); line(p, [(18, 34), (30, 12)], CYA, 2.2)
deck('cursed', BL, d_cursed, [DBL, hx('ffb454')]); deck('glitch', CYA, d_glitch, [MAG, hx('ffe04d')]); deck('zero_sector', LGR, d_zero, [CYA])
# ---------------- Signal-Kapsel
im = Image.open(f'{A}/pack_anomaly.png').convert('RGBA'); q = np.array(im).astype(float); g = q[..., :3].mean(-1, keepdims=True)/255; q[..., :3] = g*np.array(hx('ffb454'))*1.25*.62+q[..., :3]*.38; im = Image.fromarray(np.clip(q, 0, 255).astype(np.uint8))
p = Pix(36, 36); disc(p, 18, 18, 17, INK, hx('ffd84d'), 1.8); [(p.ell(18, 18, r, r, 0, a0, a0+1.1), p.stroke(hx('ffd84d'), 1.8)) for r in (6.5, 11) for a0 in (-.55, 2.6)]; disc(p, 18, 18, 2.8, WHT, BL); im.alpha_composite(p.quant([INK, WHT]+ramp(hx('ffd84d'))+ramp(BL)), (12, 24)); im.save(f'{A}/pack_legend.png')
# ---------------- Systemsymbole 32x32
def sysi(name, c, f): p = Pix(48, 48); disc(p, C, C, 22, INK, c, 2.4); f(p, c); p.quant([INK, BONE, WHT]+ramp(c)+ramp(BL)).save(f'{A}/sys_{name}.png')
sysi('interference', CYA, lambda p, c: ([disc(p, 9+i*10, 24, 3.4, c) for i in range(4)], line(p, [(12, 24), (16, 24)], WHT, 2.4), line(p, [(32, 24), (36, 24)], WHT, 2.4), line(p, [(21, 19), (27, 29)], BL, 2.6), line(p, [(27, 19), (21, 29)], BL, 2.6)))
sysi('gravity_shift', PUR, lambda p, c: (line(p, [(9, 31), (39, 19)], BONE, 2.6), shape(p, [(24, 26), (30, 38), (18, 38)], c), disc(p, 12, 23, 6.4, c, WHT), disc(p, 36, 15, 3.4, BONE)))
sysi('market_crash', hx('ffd84d'), lambda p, c: (line(p, [(9, 14), (17, 21), (23, 17), (31, 30), (38, 35)], BL, 3), shape(p, [(41, 38), (32, 36), (39, 29)], BL), [SH(p, 9+i*6, 40-h, 4, h, c) for i, h in enumerate((16, 12, 9, 4))]))
sysi('memory_corruption', hx('ff9a3c'), lambda p, c: (SH(p, 12, 13, 24, 22, DGR, c, 1.8), [SH(p, 14+i*6, 8, 3, 5, c) for i in range(4)], [SH(p, 14+i*6, 35, 3, 5, c) for i in range(4)], [SH(p, 15+(i*7) % 17, 16+i*3, 5, 2, (WHT, BL, c)[i % 3]) for i in range(6)]))
sysi('shortage', hx('5cf5c0'), lambda p, c: (SH(p, 11, 15, 24, 18, INK, c, 2.4), SH(p, 35, 20, 4, 8, c), SH(p, 14, 18, 5, 12, BL), line(p, [(28, 12), (22, 24), (28, 24), (22, 37)], WHT, 2.2)))
sysi('overload', BL, lambda p, c: (p.glow(C, C, 18, c, .8), [line(p, [(C+7*cos(q), C+7*sin(q)), (C+17*cos(q), C+17*sin(q))], hx('ff8a96'), 2.4) for q in [i*pi/4 for i in range(8)]], disc(p, C, C, 6.4, WHT, c)))
sysi('time_distortion', hx('4fd8ff'), lambda p, c: (loop_arrow(p, C, C, 15, c, -5.2, -.6, 3) if False else (p.ell(C, C, 14, 14, 0, -.9, 3.9), p.stroke(c, 3), shape(p, [(28, 8), (38, 13), (30, 21)], c)), line(p, [(C, C), (C, 15)], WHT, 2.4), line(p, [(C, C), (17, 27)], WHT, 2.4)))
sysi('blackout', hx('8f86a8'), lambda p, c: (p.ell(C, C, 12, 12, 0, -.9, 4.04), p.stroke(c, 3.4), line(p, [(C, 8), (C, 23)], WHT, 3.2)))
print('fertig')
