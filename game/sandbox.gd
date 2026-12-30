class_name Sandbox
extends RefCounted
## Übungsdurchläufe für Beispiele, Labor und Training. Sie laufen über dieselben Regeln wie das Spiel,
## werden aber nie gespeichert und berühren weder Statistik noch Freischaltungen oder Ranglisten.

## Vorbereitete Hände: [Karten], davon die ersten n ausgespielt. Karte = [Wert, Farbe]
const HANDS := {
	"high": [1, [[13, 0], [9, 2], [7, 3], [4, 1], [2, 0], [12, 2], [6, 3], [3, 1]]],
	"pair": [2, [[13, 1], [13, 0], [9, 2], [7, 3], [4, 1], [2, 0], [12, 3], [6, 2]]],
	"two_pair": [4, [[12, 1], [12, 0], [6, 2], [6, 3], [9, 1], [3, 0], [13, 3], [10, 2]]],
	"three": [3, [[7, 0], [7, 1], [7, 2], [12, 3], [9, 1], [4, 0], [2, 2], [13, 3]]],
	"straight": [5, [[5, 0], [6, 1], [7, 2], [8, 3], [9, 0], [13, 1], [12, 2], [2, 3]]],
	"flush": [5, [[2, 1], [5, 1], [8, 1], [11, 1], [13, 1], [12, 0], [9, 2], [4, 3]]],
	"full_house": [5, [[5, 0], [5, 1], [5, 2], [3, 3], [3, 0], [13, 1], [12, 2], [9, 3]]],
	"four": [4, [[4, 0], [4, 1], [4, 2], [4, 3], [13, 0], [12, 1], [9, 2], [6, 3]]],
	"straight_flush": [5, [[5, 3], [6, 3], [7, 3], [8, 3], [9, 3], [13, 1], [12, 2], [2, 0]]],
	"royal_flush": [5, [[10, 0], [11, 0], [12, 0], [13, 0], [14, 0], [9, 1], [6, 2], [3, 3]]]}
## Zusätzliche Hände nur für Beispiele: jede Farbe und ein Fibonacci-Paar
const EXTRA := {
	"flush_s": [5, [[2, 0], [5, 0], [8, 0], [11, 0], [13, 0], [12, 1], [9, 2], [4, 3]]],
	"flush_d": [5, [[2, 2], [5, 2], [8, 2], [11, 2], [13, 2], [12, 0], [9, 1], [4, 3]]],
	"flush_c": [5, [[2, 3], [5, 3], [8, 3], [11, 3], [13, 3], [12, 0], [9, 2], [4, 1]]],
	"faces": [3, [[13, 0], [13, 1], [13, 2], [12, 3], [9, 1], [4, 0], [2, 2], [7, 3]]]}


static func make(anoms: Array, seed_text := "LABOR") -> RunState:
	var r := RunState.create("standard", seed_text)
	for a in anoms: r.anomalies.append(r.make_anomaly(a))
	r.money = 20
	r.start_round()
	r.sort_mode = "manual"
	r.target = [9.0, 300]
	return r


## Legt eine vorbereitete Hand aus und liefert die auszuspielenden Karten.
static func deal(r: RunState, hand: String, mat := "") -> Array:
	var h: Array = HANDS.get(hand, EXTRA.get(hand, []))
	for id in r.hand + r.discard_pile: r.cards.erase(id)
	r.hand = []
	r.discard_pile = []
	for i in h[1].size():
		r.hand.append(r.add_card(h[1][i][0], h[1][i][1], mat if i < h[0] else "").id)
	return r.hand.slice(0, h[0])


static var _cache := {}


## Kleines Rechenbeispiel aus einer echten Wertung: {hand, first: [P, M, Summe], then: [P, M, Summe], lines}
## Leer, wenn die Anomalie in keiner Beispielhand etwas an der Wertung ändert.
static func example(id: String) -> Dictionary:
	if _cache.has(id): return _cache[id]
	_cache[id] = {}
	var d: Dictionary = Content.anomalies[id]
	if d.get("copy", false) or d.has("ghost"): return {}
	var need: bool = d.fx.any(func(f): return f.get("if", []).any(func(c): return c[0] in ["material", "modified"]))
	var last: bool = d.fx.any(func(f): return f.get("if", []).any(func(c): return c[0] == "last_hand" and f.on == "hand"))
	for seed_no in 6:
		for h in ["pair", "three", "flush", "flush_s", "flush_d", "flush_c", "straight", "high", "two_pair", "full_house", "four", "faces"]:
			var out := []
			for k in 2:
				var r := make([id] if k == 1 else [], "BSP%d" % seed_no)
				r.global_x = 1.0
				r.destroyed = 3
				# Mit etwas Wachstum, damit auch wachsende Anomalien etwas zeigen
				for a in r.anomalies: a.n = _step(id) * 2.0
				r.last_hand = h if h in HANDS else ""
				if last: r.hands_left = 1
				if d.get("fx", []).any(func(f): return f.get("if", []).any(func(c): return c[0] == "every")): r.cards_scored = 1
				var ids := deal(r, h, "holo" if need else "")
				var ctx := Analysis.context(r)
				var res := r.play(ids)
				out.append({"res": res, "log": Analysis.build(res, ctx), "uid": r.anomalies[0].uid if not r.anomalies.is_empty() else -1})
			if out[0].res.total.cmp(out[1].res.total) == 0: continue
			var a: Dictionary = out[0].log
			var b: Dictionary = out[1].log
			_cache[id] = {"hand": out[1].res.hand, "faces": h, "need": need, "last": last, "first": a.final, "then": b.final,
				"parts": Analysis.summary(b).filter(func(x): return x.src == "a:%d" % out[1].uid), "again": b.lines.filter(func(l): return l.k == "again").size(), "grown": _step(id) > 0.0, "destroyed": d.fx.any(func(f): return f.v is Array and f.v.size() > 2 and f.v[2] == "destroyed")}
			return _cache[id]
	return {}


static func _step(id: String) -> float:
	var s := 0.0
	for f in Content.anomalies[id].fx:
		if f["do"] in ["grow", "drain"]: s = maxf(s, float(f.v))
	return s
