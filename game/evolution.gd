class_name Evolution
extends RefCounted
## Anomalien, die sich im Durchlauf weiterentwickeln. Fortschritt liegt als "evo" an der Instanz,
## verwandelt wird ausschließlich beim Rundensieg. Jede Anomalie entwickelt sich höchstens einmal.


static func rule(id: String) -> Dictionary:
	return Content.evolution_from.get(id, {})


static func progress(a: Dictionary) -> float:
	var r := rule(a.id)
	return 0.0 if r.is_empty() else minf(float(a.get("evo", 0.0)), r.n)


static func add(a: Dictionary, n: float) -> void:
	var r := rule(a.id)
	if not r.is_empty() and n > 0.0:
		a["evo"] = minf(float(a.get("evo", 0.0)) + n, r.n)


## Nach einer echten (nicht geprobten) Wertung.
static func after_hand(run: RunState, x: Scoring.Ctx) -> void:
	if run.era < 5: return
	for a in run.anomalies:
		var r := rule(a.id)
		if r.is_empty(): continue
		match r.cond:
			"contains": if x.contains.get(r.arg, false): add(a, 1)
			"suit": add(a, x.scoring.filter(func(c): return Poker.suit_of(c) in [r.arg, Poker.ANY]).size())
			"low": add(a, x.scoring.filter(func(c): return c.trait == "wild" or c.r <= r.arg).size())
			"mult": a["evo"] = minf(r.n, maxf(float(a.get("evo", 0.0)), x.M.to_float()))
			"rare_hand": if Content.hand[x.hid].order >= Content.hand[r.arg].order: add(a, 1)


static func card_destroyed(run: RunState) -> void:
	if run.era < 5: return
	for a in run.anomalies:
		if rule(a.id).get("cond", "") == "destroyed": add(a, 1)


## Rundensieg: Bedingungen prüfen und verwandeln. Liefert Ereignisse für die Anzeige.
static func round_won(run: RunState, boss: bool) -> Array:
	var ev := []
	for a in run.anomalies: a["age"] = int(a.get("age", 0)) + 1
	if run.era < 5: return ev
	var l := Resonance.links(run)
	var active := l.size() - l.count("")
	for a in run.anomalies:
		var r := rule(a.id)
		if r.is_empty(): continue
		match r.cond:
			"bosses": if boss: add(a, 1)
			"rounds": add(a, 1)
			"money": a["evo"] = minf(r.n, maxf(float(a.get("evo", 0.0)), run.money))
			"resonances": if active >= r.arg: add(a, 1)
			"last_hand": if run.hands_left == 0: add(a, 1)
			"fast": if run.hands_left >= r.arg: add(a, 1)
		if progress(a) >= r.n:
			var old: String = a.id
			a.id = r.id
			a.erase("evo")
			run.note_classes(r.id)
			ev.append({"k": "evolve", "src": "a:%d" % a.uid, "from": old, "id": r.id, "uid": a.uid})
	return ev


## Schub in der Werkstatt oder durch ein Ereignis.
static func push(a: Dictionary, share: float) -> bool:
	var r := rule(a.id)
	if r.is_empty(): return false
	a["evo"] = minf(r.n, float(a.get("evo", 0.0)) + ceilf(r.n * share))
	return true
