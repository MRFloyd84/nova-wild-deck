"""Zeichnet die Textsymbole (Punkte, Multiplikatoren, Nachteil, Tipp …) als Pixelraster. Aufruf: python3 tools/gen_symbols.py"""
from PIL import Image, ImageColor

# Name: (Vergrößerung, Farben a, b, …, Raster; Punkt = durchsichtig)
SYMBOLS = {
    "bad": (4, ['#ff5a6eff'], [
        "...aaa...",
        "...aaa...",
        "...aaa...",
        "...aaa...",
        "aaaaaaaaa",
        ".aaaaaaa.",
        "..aaaaa..",
        "...aaa...",
        "....a....",
    ]),
    "good": (4, ['#5cf5c0ff'], [
        "....a....",
        "...aaa...",
        "..aaaaa..",
        ".aaaaaaa.",
        "aaaaaaaaa",
        "...aaa...",
        "...aaa...",
        "...aaa...",
        "...aaa...",
    ]),
    "link": (4, ['#c9a2ffff'], [
        ".........",
        ".aaa.aaa.",
        "a...a...a",
        "a.aaaaa.a",
        "a...a...a",
        ".aaa.aaa.",
        ".........",
        ".........",
        ".........",
    ]),
    "m": (6, ['#ff9a3cff'], [
        "..aa..",
        "..aa..",
        "aaaaaa",
        "aaaaaa",
        "..aa..",
        "..aa..",
    ]),
    "now": (4, ['#f6ecffff'], [
        "..aaaaa..",
        ".a.....a.",
        "a...a...a",
        "a...a...a",
        "a...aaa.a",
        "a.......a",
        "a.......a",
        ".a.....a.",
        "..aaaaa..",
    ]),
    "off": (4, ['#8f86a8ff'], [
        "..aaaaa..",
        ".a.....a.",
        "a....a..a",
        "a...a...a",
        "a..a....a",
        "a.a.....a",
        "aa......a",
        ".a.....a.",
        "..aaaaa..",
    ]),
    "p": (4, ['#2fe6ffff'], [
        "....a....",
        "...aaa...",
        "..aa.aa..",
        ".aa...aa.",
        "aa.....aa",
        ".aa...aa.",
        "..aa.aa..",
        "...aaa...",
        "....a....",
    ]),
    "tip": (4, ['#fff3b0ff'], [
        "..aaaaa..",
        ".aaaaaaa.",
        ".aaaaaaa.",
        ".aaaaaaa.",
        "..aaaaa..",
        "...aaa...",
        ".........",
        "...aaa...",
        "...aaa...",
    ]),
    "x": (4, ['#c77dffff'], [
        "aa.....aa",
        "aaa...aaa",
        ".aaa.aaa.",
        "..aaaaa..",
        "...aaa...",
        "..aaaaa..",
        ".aaa.aaa.",
        "aaa...aaa",
        "aa.....aa",
    ]),
}

for name, (scale, colors, rows) in SYMBOLS.items():
    im = Image.new("RGBA", (len(rows[0]), len(rows)))
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c != ".":
                im.putpixel((x, y), ImageColor.getcolor(colors["abcdefghij".index(c)], "RGBA"))
    im.resize((im.width * scale, im.height * scale), Image.NEAREST).save(f"assets/art/sy_{name}.png")
