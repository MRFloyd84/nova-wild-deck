#!/usr/bin/env python3
"""Eigene Pixelziffern mit klar unterscheidbaren Formen. Aufruf: python3 tools/gen_font.py (braucht fonttools)"""
import os
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
G = {
'0': ".###.|#...#|#..##|#.#.#|##..#|#...#|.###.", '1': "..#..|.##..|#.#..|..#..|..#..|..#..|#####", '2': ".###.|#...#|....#|...#.|..#..|.#...|#####",
'3': "#####|...#.|..#..|...#.|....#|#...#|.###.", '4': "...#.|..##.|.#.#.|#..#.|#####|...#.|...#.", '5': "#####|#....|####.|....#|....#|#...#|.###.",
'6': "..##.|.#...|#....|####.|#...#|#...#|.###.", '7': "#####|....#|...#.|..#..|..#..|.#...|.#...", '8': ".###.|#...#|#...#|.###.|#...#|#...#|.###.",
'9': ".###.|#...#|#...#|.####|....#|...#.|.##..", '+': ".....|..#..|..#..|#####|..#..|..#..|.....", '-': ".....|.....|.....|#####|.....|.....|.....",
'×': ".....|#...#|.#.#.|..#..|.#.#.|#...#|.....", '/': "....#|....#|...#.|..#..|.#...|#....|#....", '%': "##..#|##..#|...#.|..#..|.#...|#..##|#..##",
'.': "..|..|..|..|..|##|##", ',': "..|..|..|..|##|##|.#|#.", ':': "..|##|##|..|##|##|..", 'e': ".....|.....|.###.|#...#|#####|#....|.###.",
'A': ".###.|#...#|#...#|#####|#...#|#...#|#...#", 'K': "#...#|#..#.|#.#..|##...|#.#..|#..#.|#...#", 'Q': ".###.|#...#|#...#|#...#|#.#.#|#..#.|.##.#",
'J': "..###|...#.|...#.|...#.|...#.|#..#.|.##..", 'D': "###..|#..#.|#...#|#...#|#...#|#..#.|###..", 'B': "####.|#...#|#...#|####.|#...#|#...#|####.",
'?': ".###.|#...#|....#|...#.|..#..|.....|..#..", ' ': "...|...|...|...|...|...|..."}
C = 105
import sys
def build(G, out, fat):
 names = ['.notdef'] + ['g%d' % i for i in range(len(G))]; gl = {}; adv = {}; cmap = {}
 def draw(rows):
     p = TTGlyphPen(None); rows = rows.split('|')
     for y, r in enumerate(rows):
         x = 0
         while x < len(r):
             if r[x] == '#':
                 e = x
                 while e < len(r) and r[e] == '#': e += 1
                 x0, x1, y1 = x*C+C//2, e*C+C//2+fat, (7-y)*C; y0 = y1-C-fat//2
                 p.moveTo((x0, y0)); p.lineTo((x0, y1)); p.lineTo((x1, y1)); p.lineTo((x1, y0)); p.closePath(); x = e
             else: x += 1
     return p.glyph(), (len(rows[0])+1)*C
 gl['.notdef'], adv['.notdef'] = draw("#####|#...#|#...#|#...#|#...#|#...#|#####")
 for n, (ch, r) in zip(names[1:], G.items()): gl[n], adv[n] = draw(r); cmap[ord(ch)] = n
 fb = FontBuilder(1000, isTTF=True); fb.setupGlyphOrder(names); fb.setupCharacterMap(cmap); fb.setupGlyf(gl)
 fb.setupHorizontalMetrics({n: (adv[n], 0) for n in names}); fb.setupHorizontalHeader(ascent=950, descent=-250)
 fb.setupNameTable({'familyName': out[:-4], 'styleName': 'Regular'}); fb.setupOS2(sTypoAscender=950, sTypoDescender=-250, usWinAscent=950, usWinDescent=250); fb.setupPost()
 fb.save(os.path.join(os.path.dirname(__file__), '../assets/fonts/'+out))
 
L = 'AKQJDB? '
build({k: v for k, v in G.items() if k not in L}, 'digits.ttf', 34)
build({k: v for k, v in G.items() if k in L or k.isdigit()}, 'ranks.ttf', 26)
