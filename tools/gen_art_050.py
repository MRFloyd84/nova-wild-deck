#!/usr/bin/env python3
"""Grafiken der Version 0.5.0: Fusionen, Entwicklungen, verfluchte Anomalien, geheime Bosse, Ereignisse, Rückseite.
Nutzt Zeichenhilfen und Motive aus gen_art.py, ohne dessen Dateien neu zu schreiben. Aufruf: python3 tools/gen_art_050.py"""
import os, sys, tempfile, math, random
H = os.path.dirname(os.path.abspath(__file__)); src = open(os.path.join(H, 'gen_art.py')).read()
src = src[:src.index("for d in D('anomalies'):")].replace("A = os.path.join(R, 'assets/art')", "A = tempfile.mkdtemp()", 1).replace('os.path.dirname(__file__)', repr(H))
exec(compile(src, 'gen_art.py', 'exec'))
A = os.path.join(R, 'assets/art'); T = lambda p, x, y, r=0., s=1.: (p.c.translate(x, y), p.c.rotate(r), p.c.scale(s, s))
WHT, GRN, YEL, PUR = (255, 255, 255), hx('7dff9b'), hx('ffe04d'), hx('b06bff')
line = lambda p, pts, c, w=1.8, a=1.: (p.poly(pts, False), p.stroke(c, w, a))
shape = lambda p, pts, c, e=None, w=1.4: (p.poly(pts), p.fill(c), e and (p.poly(pts), p.stroke(e, w)))
disc = lambda p, x, y, r, c, e=None, w=1.4: (p.circ(x, y, r), p.fill(c), e and (p.circ(x, y, r), p.stroke(e, w)))
def out(name, cls, bg=None):
    a, b = CLS[cls[0]], CLS[cls[-1]]; ic = icon(name, a, b); im = (bg or BD[cls[0]]).copy(); al = np.array(ic)[..., 3] > 0; ol = np.zeros_like(al)
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)): ol |= np.roll(al, (dy, dx), (0, 1))
    o = np.zeros((W, W, 4), np.uint8); o[ol] = INK+(255,); im.alpha_composite(Image.fromarray(o)); im.alpha_composite(ic); return im
base = {d['id']: d for d in D('anomalies')}; sp = {d['id']: d for d in D('special')}
def sub(p, art, a, b, x, y, s): p.c.save(); T(p, x, y, 0, s); M[art](p, a, b); p.c.restore()
# ---------------- Fusionen: beide Vorbilder verschweißt, Naht aus Licht
for f in D('fusions'):
    A1, B1 = base[f['a']], base[f['b']]
    def fused(p, a, b, A1=A1, B1=B1):
        p.glow(C, C, 24, a, .55); p.glow(C, C, 15, WHT, .35)
        p.c.save(); p.poly([(0, 0), (48, 0), (0, 48)]); p.c.clip(); sub(p, A1['art'], CLS[A1['cls'][0]], CLS[A1['cls'][-1]], -2, -2, .82); p.c.restore()
        p.c.save(); p.poly([(48, 48), (48, 0), (0, 48)]); p.c.clip(); sub(p, B1['art'], CLS[B1['cls'][0]], CLS[B1['cls'][-1]], 11, 11, .82); p.c.restore()
        z = [(1+i*46/8+(2.2 if i % 2 else -2.2), 47-i*46/8+(2.2 if i % 2 else -2.2)) for i in range(9)]; line(p, z, MAG, 5, .8); line(p, z, CYA, 3); line(p, z, WHT, 1.3)
        [star(p, x, y, 4.2, WHT, 4, .3) for x, y in (z[2], z[4], z[6])]
    M['_f'] = fused; out('_f', sp[f['id']]['cls']).save(f"{A}/an_{f['id']}.png")
# ---------------- Entwicklungen: Vorbild vor Strahlenkranz, mit Aufstiegswinkeln
for e in D('evolutions'):
    B1 = base[e['base']]; cl = sp[e['id']]['cls']
    def evolved(p, a, b, B1=B1):
        for i in range(16):
            q = i*math.pi/8; shape(p, [(C, C), (C+34*math.cos(q-.1), C+34*math.sin(q-.1)), (C+34*math.cos(q+.1), C+34*math.sin(q+.1))], mix(b, INK, .35) if i % 2 else mix(a, INK, .5))
        disc(p, C, C, 18.5, INK, YEL, 1.6); p.glow(C, C, 18, a, .6); sub(p, B1['art'], mix(a, WHT, .18), mix(b, WHT, .18), 6.7, 6.7, .72)
        for y in (3.5, 7.5): line(p, [(C-7, y+4), (C, y), (C+7, y+4)], YEL if y < 5 else hx('5cf5c0'), 2.4)
        [star(p, x, y, 3.6, WHT, 4, .3) for x, y in ((5, 9), (43, 9), (5, 40), (43, 40))]
    M['_e'] = evolved; out('_e', cl).save(f"{A}/an_{e['id']}.png")
# ---------------- Verfluchte
BL = hx('ff3b4e'); DBL = hx('7a1f3e')
def blood_circuit(p, a, b):
    chip(p, BL, BL); [(p.c.move_to(x, y), p.c.curve_to(x+3.4, y+5, x+3, y+9, x, y+9), p.c.curve_to(x-3, y+9, x-3.4, y+5, x, y), p.fill(BL)) for x, y in ((10, 32), (24, 35), (38, 31))]
def dead_channel(p, a, b): crt_(p, 4, 6, 40, 34, GRY, DGR); random.seed(3); [SH(p, random.uniform(8, 36), 10+i*2.6, random.uniform(2, 7), 1.6, random.choice([GRY, LGR, INK])) for i in range(9)]; line(p, [(14, 14), (34, 32)], BL, 4); line(p, [(34, 14), (14, 32)], BL, 4)
def system_debt(p, a, b): SH(p, 11, 3, 26, 42, BONE, INK); [SH(p, 15, 9+i*5, w, 2, mix(BONE, INK, .6)) for i, w in enumerate((18, 12, 16, 9))]; line(p, [(15, 31), (33, 31)], BL, 2); disc(p, 28, 37, 6.5, BL); line(p, [(24.5, 37), (31.5, 37)], WHT, 2.4)
def broken_clock(p, a, b): disc(p, C, C, 19, hx('1a2c6a'), CYA, 2.4); [disc(p, C+15*math.cos(i*math.pi/6), C+15*math.sin(i*math.pi/6), 1.1, BONE) for i in range(12)]; line(p, [(C, C), (C, 12)], BONE, 2.4); line(p, [(C, C), (33, 30)], BONE, 2.4); line(p, [(36, 4), (28, 15), (34, 20), (23, 30), (28, 35), (20, 46)], INK, 4); line(p, [(36, 4), (28, 15), (34, 20), (23, 30), (28, 35), (20, 46)], BL, 1.8)
def black_cassette(p, a, b): tape_(p, 3, 12, 42, hx('151020'), hx('3a2a55')); [(disc(p, x, 25, 4.4, INK, BL, 1.6)) for x in (17, 31)]; line(p, [(8, 6), (12, 9), (17, 5), (24, 9), (31, 5), (36, 9), (40, 6)], BL, 2)
def parasite(p, a, b):
    p.glow(C, 22, 20, GRN, .5)
    for i in range(6): q = .35+i*.49; p.c.move_to(C, 26); p.c.curve_to(C+16*math.cos(q), 26+8*math.sin(q), C+22*math.cos(q), 28+10*math.sin(q), C+15*math.cos(q), 30+16*math.sin(q)); p.stroke(hx('3fae6a'), 3)
    p.ball(C, 19, 13, hx('3fae6a')); disc(p, C, 18, 7, BONE); disc(p, C, 18, 4, BL); disc(p, C, 18, 1.8, INK)
def glass_crown(p, a, b): shape(p, [(6, 38), (4, 13), (15, 24), (24, 7), (33, 24), (44, 13), (42, 38)], hx('9fdcf2'), WHT, 1.8); shape(p, [(24, 7), (33, 24), (24, 38)], hx('e8fbff')); SH(p, 6, 37, 36, 6, CYA, WHT); line(p, [(30, 12), (26, 22), (32, 27), (27, 42)], INK, 3); line(p, [(30, 12), (26, 22), (32, 27), (27, 42)], BL, 1.4)
def vampire_tape(p, a, b): tape_(p, 4, 6, 40, DBL); [shape(p, [(x, 30), (x+6, 30), (x+3, 43)], BONE) for x in (13, 29)]; disc(p, 16, 45, 1.8, BL); disc(p, 32, 45, 1.8, BL)
def tax_haven(p, a, b): sunset(p, C, 21, 15); p.ell(C, 42, 21, 7); p.fill(hx('ffcf4d')); line(p, [(25, 40), (27, 26), (31, 17)], hx('7a1f3e'), 3); [(p.c.move_to(31, 17), p.c.curve_to(31+6*math.cos(q), 17+6*math.sin(q), 31+11*math.cos(q), 17+11*math.sin(q)+2, 31+12*math.cos(q), 17+12*math.sin(q)+5), p.stroke(GRN, 2.8)) for q in (-2.9, -2.2, -.9, -.2, .4)]; disc(p, 14, 39, 4, YEL, INK)
def tunnel_vision(p, a, b): [(p.ell(C, C, r, r*.8), p.fill(mix(PUR if i % 2 else INK, INK, i*.05))) for i, r in enumerate((24, 20, 16, 12))]; p.ell(C, C, 8, 6.4); p.fill(BONE); disc(p, C, C, 4.6, BL); disc(p, C, C, 2, INK)
def overflow(p, a, b): SH(p, 12, 18, 24, 26, hx('1432d8'), CYA); [(p.c.move_to(x, 18), p.c.curve_to(x+d, 6, x+2*d, 8, x+2.4*d, 30), p.stroke(CYA, 3.4)) for x, d in ((15, -4), (33, 4), (20, -6), (28, 6))]; [SH(p, 16, 23+i*6, 16, 3, YEL if i == 0 else CYA) for i in range(3)]
def null_pointer(p, a, b): shape(p, [(10, 4), (10, 36), (19, 28), (25, 42), (31, 39), (25, 26), (36, 25)], INK, BL, 2.4); p.ell(34, 13, 8, 9); p.stroke(BONE, 2.6); line(p, [(28, 21), (40, 5)], BONE, 2.4)
def red_alert(p, a, b): [shape(p, [(C, 24), (C+40*math.cos(q-.22), 24+40*math.sin(q-.22)), (C+40*math.cos(q+.22), 24+40*math.sin(q+.22))], DBL) for q in (-2.7, -1.57, -.44)]; p.ell(C, 28, 13, 16, 0, math.pi, 2*math.pi); p.fill(BL); p.ell(20, 22, 3, 5); p.fill(WHT, .7); SH(p, 8, 28, 32, 7, LGR); SH(p, 5, 35, 38, 7, DGR, LGR)
CUR = [blood_circuit, dead_channel, system_debt, broken_clock, black_cassette, parasite, glass_crown, vampire_tape, tax_haven, tunnel_vision, overflow, null_pointer, red_alert]
def cursebg(c):
    im = BD[c].copy(); q = np.array(im).astype(float); q[..., :3] = q[..., :3]*.45+np.array(hx('3a0612'))*.55; return Image.fromarray(q.astype(np.uint8))
for f in CUR: M[f.__name__] = f; d = sp[f.__name__]; out(f.__name__, d['cls'], cursebg(d['cls'][0])).save(f"{A}/an_{d['id']}.png")
assert {f.__name__ for f in CUR} == {d['id'] for d in sp.values() if d['cat'] == 'cursed'}
# ---------------- Geheime Bosse
def b_architect(p, a, b): _halo(p, PUR); [line(p, [(C, 5), (x, 43)], BONE, 2.6) for x in (10, 38)]; disc(p, C, 6, 3.4, PUR, WHT); line(p, [(14, 32), (34, 32)], CYA, 1.6); p.ell(C, 21, 11, 6.5); p.fill(INK); p.ell(C, 21, 11, 6.5); p.stroke(CYA, 2); disc(p, C, 21, 4, PUR); disc(p, C, 21, 1.7, WHT)
def b_ghost_protocol(p, a, b):
    _halo(p, CYA)
    for dx, c in ((-3, MAG), (3, CYA), (0, BONE)): p.c.move_to(10+dx, 44); p.c.line_to(10+dx, 20); p.c.curve_to(10+dx, 2, 38+dx, 2, 38+dx, 20); p.c.line_to(38+dx, 44); [p.c.line_to(38+dx-i*4.67, 44-(5 if i % 2 else 0)) for i in range(1, 7)]; p.c.close_path(); p.fill(c, .75 if dx else 1)
    [SH(p, x, 17, 6, 8, INK) for x in (15, 27)]; SH(p, 13, 31, 22, 2, INK); [SH(p, 6+i*9, 12+i*7, 13, 1.8, MAG if i % 2 else CYA) for i in range(4)]
def b_collector(p, a, b): _halo(p, YEL); shape(p, [(13, 16), (24, 6), (35, 16), (43, 46), (5, 46)], DGR, YEL, 1.8); p.ell(C, 19, 7.5, 8.5); p.fill(INK); [disc(p, x, 18, 1.7, YEL) for x in (21, 27)]; [(p.c.save(), T(p, C, 44, r), SH(p, -4, -17, 8, 12, c, INK), p.c.restore()) for r, c in ((-.75, MAG), (-.38, CYA), (0, BONE), (.38, GRN), (.75, ORA))]
def b_zero_signal(p, a, b): crt_(p, 3, 5, 42, 36, GRY, INK); line(p, [(8, 23), (40, 23)], BONE, 1.6); p.ell(C, 22, 9, 12); p.stroke(BL, 3); line(p, [(17, 32), (31, 12)], BL, 3)
def b_machine(p, a, b):
    p.glow(C, C, 24, BL, .9); [(p.c.save(), T(p, C, C, i*math.pi/6), SH(p, -3, -23, 6, 8, LGR), p.c.restore()) for i in range(12)]; disc(p, C, C, 18, DGR, LGR, 2.4); disc(p, C, C, 12.5, INK, BL, 1.8); disc(p, C, C, 7, BL); disc(p, C, C, 3, hx('ffe04d')); [disc(p, C+15.2*math.cos(i*math.pi/3), C+15.2*math.sin(i*math.pi/3), 1.3, BONE) for i in range(6)]
for f in (b_architect, b_ghost_protocol, b_collector, b_zero_signal, b_machine): M[f.__name__] = f; icon(f.__name__, RED, hx('ffb454')).save(f"{A}/boss_{f.__name__[2:]}.png")
# ---------------- Ereignisse: 60x60 in dunklem Rahmen
EV = {}
def ev(f): EV[f.__name__] = f; return f
night = lambda p, y=40: (p.c.rectangle(0, 0, 48, 48), p.fill(hx('120627')), [disc(p, (i*17) % 48, (i*29) % 26, .7, BONE) for i in range(9)], SH(p, 0, y, 48, 48-y, hx('24105a')))
@ev
def unknown_signal(p): night(p); line(p, [(24, 42), (24, 18)], LGR, 2.4); line(p, [(17, 42), (24, 22), (31, 42)], LGR, 1.6); disc(p, 24, 16, 2.6, BL); [(p.ell(24, 16, r, r, 0, a0, a0+1.2), p.stroke(PUR, 2)) for r in (8, 13, 18) for a0 in (-.6, 2.54)]
@ev
def abandoned_arcade(p): night(p); cabinet(p, 13, MAG); line(p, [(17, 14), (24, 20), (21, 24)], BONE, 1); [line(p, [(38+i*2, 6), (40+i, 14), (46, 18-i*3)], GRY, .8) for i in range(3)]
@ev
def corrupted_terminal(p): crt_(p, 4, 4, 40, 34, GRN, hx('062018')); [SH(p, 9, 9+i*4.4, w, 2, GRN if i != 2 else BL) for i, w in enumerate((20, 13, 26, 9, 17))]; SH(p, 30, 22, 9, 3, MAG); SH(p, 27, 26, 10, 2, CYA); SH(p, 14, 40, 20, 4, DGR, LGR)
@ev
def trader(p): night(p); shape(p, [(12, 46), (15, 22), (33, 22), (36, 46)], DGR, GRY); disc(p, 24, 15, 7.5, hx('c9532d')); SH(p, 14, 6, 20, 4, INK); SH(p, 17, 2, 14, 6, INK); SH(p, 17, 13, 6, 3.4, CYA); SH(p, 25, 13, 6, 3.4, CYA); SH(p, 31, 33, 14, 10, hx('7a1f3e'), YEL)
@ev
def system_restore(p): floppy_disk(p, CYA, CYA); loop_arrow(p, 24, 24, 18, GRN, .4, 5.2, 3)
@ev
def black_market(p): night(p); SH(p, 6, 20, 36, 22, INK, GRY); [shape(p, [(4+i*8, 20), (12+i*8, 20), (10+i*8, 28), (6+i*8, 28)], BL if i % 2 else BONE) for i in range(5)]; star(p, 16, 36, 5, PUR); star(p, 32, 36, 5, YEL); SH(p, 22, 6, 4, 14, GRY); p.glow(24, 6, 9, YEL, .9)
@ev
def lost_frequency(p): SH(p, 4, 14, 40, 26, DGR, ORA); [disc(p, x, 30, 6, INK, LGR) for x in (14, 34)]; SH(p, 9, 18, 30, 5, INK); SH(p, 27, 17, 2, 7, BL); line(p, [(34, 14), (42, 2)], LGR, 1.8); [line(p, [(6+i*6, 8), (6+i*6, 8-3*abs(math.sin(i)))], CYA, 2) for i in range(5)]
@ev
def power_surge(p): night(p); p.glow(24, 24, 22, YEL, .7); shape(p, [(28, 2), (10, 27), (21, 27), (17, 46), (38, 19), (26, 19)], YEL, WHT)
@ev
def data_vault(p): SH(p, 4, 4, 40, 40, GRY, LGR, 2); disc(p, 24, 24, 13, DGR, LGR, 2); [line(p, [(24, 24), (24+12*math.cos(q), 24+12*math.sin(q))], LGR, 2.4) for q in (0, 2.09, 4.19)]; disc(p, 24, 24, 4, BL); [disc(p, 9, 10+i*7, 1.6, c) for i, c in enumerate((GRN, YEL, BL))]
@ev
def ghost_player(p): SH(p, 6, 30, 36, 14, DGR, LGR); disc(p, 16, 34, 3, MAG); line(p, [(16, 34), (16, 25)], LGR, 2); disc(p, 16, 24, 3, MAG); disc(p, 30, 37, 3, CYA); disc(p, 37, 34, 3, GRN); p.c.move_to(20, 27); p.c.line_to(20, 13); p.c.curve_to(20, 1, 42, 1, 42, 13); p.c.line_to(42, 27); p.c.line_to(36, 24); p.c.line_to(31, 27); p.c.line_to(26, 24); p.c.close_path(); p.fill(BONE, .8); [SH(p, x, 11, 3.4, 5, INK) for x in (26, 33)]
@ev
def night_bus(p): night(p, 36); SH(p, 5, 12, 38, 24, hx('1432d8'), CYA); [SH(p, 8+i*8.6, 16, 7, 8, YEL) for i in range(4)]; [disc(p, x, 37, 4.4, INK, LGR) for x in (14, 34)]; p.glow(43, 31, 8, YEL, .9); SH(p, 14, 7, 20, 5, INK, ORA)
@ev
def repair_drone(p): night(p); p.ell(24, 22, 12, 9); p.fill(LGR); disc(p, 24, 22, 5, INK, CYA, 1.8); disc(p, 24, 22, 2, CYA); [(line(p, [(24+s*10, 18), (24+s*18, 12)], GRY, 2.4), line(p, [(24+s*10, 11), (24+s*24, 11)], BONE, 1.8)) for s in (-1, 1)]; line(p, [(24, 31), (24, 38), (29, 42)], ORA, 2); star(p, 30, 43, 5, YEL)
@ev
def mirror_hall(p): [(SH(p, 24-r, 24-r, 2*r, 2*r, c, LGR, 1.2)) for r, c in ((22, hx('24105a')), (16, hx('1a2c6a')), (11, hx('2a55c9')), (6.5, CYA))]; line(p, [(5, 14), (14, 5)], WHT, 1.6); line(p, [(5, 20), (20, 5)], WHT, 1)
@ev
def mutagen_leak(p): night(p); flask(p, GRN, GRN); [p.glow(x, 41, 9, GRN, .7) for x in (8, 22, 38)]
@ev
def old_safe(p): SH(p, 8, 8, 32, 34, DGR, YEL, 1.8); SH(p, 14, 14, 20, 22, INK, GRY); shape(p, [(34, 10), (46, 5), (46, 45), (34, 40)], GRY, LGR); [disc(p, x, y, 3, YEL, INK) for x, y in ((19, 32), (25, 33), (22, 28))]; SH(p, 26, 17, 6, 8, BONE)
@ev
def neon_duel(p): sunset(p, 24, 16, 13); road(p, 48, 48, 24, VIO, 5); car(p, 13, 33, .8, MAG); car(p, 36, 33, .8, CYA)
@ev
def broken_elevator(p): SH(p, 0, 0, 48, 48, INK); [SH(p, x, 0, 3, 48, GRY) for x in (6, 39)]; line(p, [(24, 0), (24, 14)], LGR, 2); SH(p, 12, 14, 24, 22, DGR, ORA); SH(p, 15, 17, 8, 19, YEL); SH(p, 25, 17, 8, 19, hx('7a1f3e')); p.glow(24, 47, 14, GRN, .8)
@ev
def synth_monk(p): night(p); shape(p, [(9, 46), (16, 18), (32, 18), (39, 46)], hx('c9532d'), ORA); disc(p, 24, 14, 7, hx('ffb454')); SH(p, 5, 33, 38, 9, INK, LGR); [SH(p, 7+i*5, 35, 4, 6, BONE) for i in range(7)]; [SH(p, 10+i*5, 35, 2.4, 3.4, INK) for i in range(6)]
@ev
def satellite_dish(p): night(p); p.c.save(); T(p, 23, 20, -.6); p.ell(0, 0, 17, 9, 0, 0, math.pi); p.fill(LGR); p.ell(0, 0, 17, 3); p.fill(GRY); line(p, [(0, 0), (0, -12)], BONE, 1.8); disc(p, 0, -12, 2.2, BL); p.c.restore(); shape(p, [(20, 28), (28, 26), (32, 44), (16, 44)], GRY)
@ev
def virus_lab(p): SH(p, 9, 6, 30, 36, hx('062018'), LGR, 1.8); p.glow(24, 24, 15, PUR, .9); M['b_virus'](p, RED, RED) if 'b_virus' in M else None; SH(p, 7, 3, 34, 4, GRY); SH(p, 7, 41, 34, 5, GRY)
@ev
def last_train(p): night(p, 38); SH(p, 6, 9, 30, 27, DGR, MAG, 1.8); shape(p, [(36, 9), (45, 20), (45, 36), (36, 36)], DGR, MAG, 1.8); [SH(p, 9+i*9, 14, 7, 8, YEL) for i in range(3)]; SH(p, 38, 20, 5, 6, CYA); [disc(p, x, 38, 3.4, INK, LGR) for x in (12, 21, 30, 40)]; SH(p, 0, 43, 48, 2, GRY)
@ev
def the_watcher(p): SH(p, 0, 0, 48, 48, INK); p.glow(24, 20, 24, BL, .6); p.ell(24, 20, 18, 10); p.fill(BONE); disc(p, 24, 20, 8.4, BL); disc(p, 24, 20, 4, INK); disc(p, 21, 17, 1.8, WHT); [line(p, [(12+i*6, 48), (13+i*5.5, 38-(3 if i in (1, 2) else 0))], hx('c9532d'), 4) for i in range(4)]
for k, f in EV.items():
    p = Pix(W, W); p.c.rectangle(0, 0, W, W); p.fill(hx('120627')); f(p)
    im = p.quant([INK, hx('120627'), hx('24105a'), BONE, WHT, MAG, CYA, VIO, ORA, YEL, GRN, PUR, BL, DBL, GRY, DGR, LGR, hx('1a2c6a'), hx('2a55c9'), hx('1432d8'), hx('062018'), hx('c9532d'), hx('ffb454'), hx('ffcf4d'), hx('3fae6a'), hx('1c7a4a'), hx('ff5f6d'), mix(YEL, INK, .5), mix(GRN, INK, .6), mix(PUR, INK, .5), mix(BL, INK, .6)])
    o = Image.new('RGBA', (56, 56), PUR+(255,)); o.paste(Image.new('RGBA', (52, 52), INK+(255,)), (2, 2)); o.alpha_composite(im, (4, 4))
    for q in ((0, 0), (55, 0), (0, 55), (55, 55), (1, 0), (0, 1), (54, 0), (55, 1), (0, 54), (1, 55), (54, 55), (55, 54)): o.putpixel(q, (0, 0, 0, 0))
    o.save(f'{A}/ev_{k}.png')
assert set(EV) == {e['id'] for e in D('events')}
# ---------------- Verbrannt-Zeichen, Rückseite "Frequenz"
im = Image.new('RGBA', (11, 11)); [im.putpixel((x, y), INK+(255,)) for x in range(11) for y in range(11) if 1 <= x+y <= 19 and abs(x-y) < 10]
for y, r in enumerate(["....#....", "...##....", "..###.#..", "..####.#.", ".######..", ".###.###.", ".##...##.", "..#...#.."]): [im.putpixel((x+1, y+1), (BL if y > 3 else ORA)+(255,)) for x, c in enumerate(r) if c == '#']
im.save(f'{A}/trait_burned.png')
def b_sig(p):
    p.c.rectangle(0, 0, 50, 74); p.fill(hx('1a0b36'))
    [(p.circ(25, 37, r), p.stroke(mix(PUR, INK, r/40), 1.4)) for r in (8, 15, 22, 29, 36)]; line(p, [(x, 37+13*math.sin((x-25)*.42)*math.exp(-abs(x-25)/16)) for x in range(2, 49)], CYA, 2.4); disc(p, 25, 37, 4.5, MAG, WHT); [star(p, x, y, 4, YEL, 4, .3) for x, y in ((9, 10), (41, 64))]
back('back_signal', 'b06bff', b_sig)
print('fertig')
