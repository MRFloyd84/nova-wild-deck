class_name Analysis
extends RefCounted
## Bereitet die Ereignisliste einer echten Wertung lesbar auf. Liest nur, rechnet nichts neu aus und verändert nichts.


## Vor dem Ausspielen aufnehmen: Danach können Karten und Anomalien verschwunden oder verschoben sein.
static func context(run: RunState) -> Dictionary:
	var c := {"anoms": {}, "links": Resonance.links(run), "cards": {}, "boss": run.bosses.get("id", ""), "bridges": {}, "deck": run.deck_id}
	for q in Resonance.bridges(run): c.bridges[run.anomalies[q.i].uid] = q.id
	for a in run.anomalies: c.anoms[a.uid] = a.id
	for id in run.hand: c.cards[id] = run.cards[id].duplicate()
	return c


## {hand, lvl, blocked, base: [P, M], lines: [{src, k, v, n, card, P, M}], final: [P, M, Summe]}
static func build(res: Dictionary, ctx: Dictionary) -> Dictionary:
	var out := {"hand": res.hand, "lvl": 1, "blocked": res.blocked, "base": [[0.0, 0], [0.0, 0]], "lines": [], "final": [[0.0, 0], [0.0, 0], res.total.to_array()], "ctx": ctx}
	for e in res.events:
		match e.k:
			"base":
				out.lvl = e.lvl
				out.base = [e.P, e.M]
				out.final = [e.P, e.M, out.final[2]]
			"total": out.final = [e.P, e.M, e.total]
			"points", "card_bonus", "xpoints", "mult", "xmult", "money", "again", "debuffed", "level", "grow", "reset", "tax", "blocked", "capped":
				var l: Array = out.lines
				var v: float = e.v if e.v is float or e.v is int else 0.0
				# Aufeinanderfolgende gleiche Beiträge zusammenfassen
				if not l.is_empty() and l[-1].src == e.src and l[-1].k == e.k and e.k in ["points", "mult", "xmult", "money", "card_bonus"] and (e.src != "" or l[-1].card == e.card or e.k == "points"):
					l[-1].v = l[-1].v * v if e.k == "xmult" else l[-1].v + v
					l[-1].n += 1
					if l[-1].card != e.card: l[-1].card = -1
					l[-1].P = e.P
					l[-1].M = e.M
				else: l.append({"src": e.src, "k": e.k, "v": v, "n": 1, "card": e.card, "P": e.P, "M": e.M})
	return out


## Beiträge je Quelle, in der Reihenfolge ihres ersten Auftretens: [{src, points, mult, x, money, again}]
static func summary(log: Dictionary) -> Array:
	var by := {}
	for l in log.lines:
		if not by.has(l.src): by[l.src] = {"src": l.src, "points": 0.0, "mult": 0.0, "x": 1.0, "xp": 1.0, "money": 0.0, "again": 0, "grow": 0.0}
		var s: Dictionary = by[l.src]
		match l.k:
			"points", "card_bonus": s.points += l.v
			"mult": s.mult += l.v
			"xmult": s.x *= l.v
			"xpoints": s.xp *= l.v
			"money": s.money += l.v
			"again": s.again += l.n
			"grow": s.grow += l.v
	return by.values().filter(func(s): return s.points != 0.0 or s.mult != 0.0 or s.x != 1.0 or s.xp != 1.0 or s.money != 0.0 or s.again > 0 or s.grow != 0.0)
