class_name Endless
extends RefCounted
## Endlosmodus INFINITE SIGNAL: Phasen, Systemanomalien, Boss-Zusatzregeln und Direktiven.
##
## Alles wird beim Betreten eines Sektors aus dem eigenen Zufallsstrom "endless" bestimmt und steht im Spielstand.
## Unverträgliche Regeln sind in data/endless.json hinterlegt und werden schon bei der Auswahl ausgeschlossen.


static func on(run: RunState) -> bool:
	return run.endless and run.era >= 6


## Phase des Sektors oder {} im normalen Spiel.
static func phase(run: RunState) -> Dictionary:
	return at(run.sector) if on(run) else {}


static func at(sector: int) -> Dictionary:
	var out := {}
	for p in Content.endless.phases:
		if sector >= p.from: out = p
	return out


static func index(sector: int) -> int:
	var n := 0
	for p in Content.endless.phases:
		if sector >= p.from: n += 1
	return n


static func system(id: String) -> Dictionary:
	for s in Content.endless.systems:
		if s.id == id: return s
	return {}


# ---------------------------------------------------------------- Auswürfeln

## Beim Betreten eines Sektors, nachdem der Boss feststeht.
static func roll(run: RunState) -> void:
	var last: Array = run.sys.get("ids", [])
	run.sys = {}
	run.sys_offer = []
	run.directive = {}
	run.temp = {}
	if not on(run): return
	var p := phase(run)
	_extra_rules(run, int(p.extra))
	var pool: Array = Content.endless.systems.filter(func(s): return s.pool <= p.pool and not s.no.any(func(r): return _boss_has(run, r)) and (s.id != "blackout" or not _classes(run).is_empty()))
	var ids: Array = pool.map(func(s): return s.id)
	run.rng.shuffle("endless", ids)
	# Reihenfolge der Wünsche: noch nicht angeboten, dann nicht im letzten Sektor aktiv
	var used := []
	for k in 2:
		var rank := func(x): return (2 if x in used else 0) + (1 if x in last else 0)
		var l := ids.duplicate()
		l.sort_custom(func(a, b): return rank.call(a) < rank.call(b) if rank.call(a) != rank.call(b) else ids.find(a) < ids.find(b))
		var o := _combo(l, int(p.systems), run.sys_offer)
		if o.is_empty(): break
		used.append_array(o)
		var d := {"ids": o}
		if "blackout" in o: d["cls"] = run.rng.pick("endless", _classes(run))
		run.sys_offer.append(d)
	if not run.sys_offer.is_empty(): run.sys = run.sys_offer[0].duplicate(true)
	run.directive = {"id": run.rng.pick("endless", Content.endless.directives).id, "rew": run.rng.pick("endless", Content.endless.rewards).id}


## Erste verträgliche Auswahl aus n Systemanomalien, die noch nicht angeboten wurde.
static func _combo(l: Array, n: int, taken: Array) -> Array:
	var is_new := func(o: Array) -> bool: return not taken.any(func(t): return t.ids.size() == o.size() and o.all(func(x): return x in t.ids))
	if n == 1:
		for x in l: if is_new.call([x]): return [x]
		return []
	for sum in range(1, 2 * l.size()):
		for a in l.size():
			var b := sum - a
			if b > a and b < l.size() and not _clash(l[a], l[b]) and is_new.call([l[a], l[b]]): return [l[a], l[b]]
	return []


static func _boss_has(run: RunState, r: String) -> bool:
	return run.bosses.rules.has(r) or run.bosses.rules.get("rotate", []).any(func(q): return q[0] == r) or run.bosses.rules.get("depth", []).any(func(q): return q[0] == r)


static func _clash(a: String, b: String) -> bool:
	return a == b or Content.endless.clash.any(func(c): return a in c and b in c)


## Klassen, deren Ausfall höchstens zwei, aber mindestens eine Anomalie trifft.
static func _classes(run: RunState) -> Array:
	var n := {}
	for a in run.anomalies:
		for c in Content.anomalies[a.id].cls: n[c] = n.get(c, 0) + 1
	return n.keys().filter(func(c): return n[c] <= 2 and run.anomalies.size() - n[c] >= 2)


static func _extra_rules(run: RunState, n: int) -> void:
	var no: Dictionary = Content.endless.extra_no
	var pool: Array = Content.endless.extra.filter(func(e): return not _boss_has(run, e[0]) and not no[e[0]].any(func(r): return _boss_has(run, r)))
	run.rng.shuffle("endless", pool)
	var left := n
	for e in pool:
		if left <= 0: return
		if no[e[0]].any(func(r): return _boss_has(run, r)): continue
		run.bosses.rules[e[0]] = e[1]
		left -= 1


## Systemanomalie des Sektors wählen. Möglich, bis die erste Herausforderung beginnt.
static func offered(run: RunState) -> Array:
	return run.sys_offer if run.phase == "briefing" and run.stage == 0 and run.sys_offer.size() > 1 else []


static func choose(run: RunState, i: int) -> bool:
	if i < 0 or i >= offered(run).size(): return false
	run.sys = run.sys_offer[i].duplicate(true)
	return true


# ---------------------------------------------------------------- Systemanomalien, die Karten berühren

## Memory Corruption: verändert Karten für genau eine Runde und merkt sich ihren alten Zustand.
static func round_start(run: RunState) -> void:
	run.temp = {}
	if not run.sys_on("memory_corruption"): return
	var ids: Array = run.cards.keys().filter(func(i): return run.cards[i].mat == "" and run.cards[i].trait == "")
	run.rng.shuffle("endless", ids)
	for k in mini(12, ids.size()):
		var c: Dictionary = run.cards[ids[k]]
		if k < 8: c.mat = run.rng.pick("endless", ["gold", "plasma", "obsidian", "titanium", "holo"])
		else: c.trait = "burned"
		run.temp[c.id] = [c.mat, c.trait]


## Nimmt nur zurück, was die Störung selbst eingetragen hat.
static func round_end(run: RunState) -> void:
	for id in run.temp:
		if not run.cards.has(id): continue
		var c: Dictionary = run.cards[id]
		if run.temp[id][0] != "" and c.mat == run.temp[id][0]: c.mat = ""
		if run.temp[id][1] != "" and c.trait == run.temp[id][1]: c.trait = ""
	run.temp = {}


# ---------------------------------------------------------------- Direktiven

static func directive(id: String) -> Dictionary:
	for d in Content.endless.directives:
		if d.id == id: return d
	return {}


static func reward_def(id: String) -> Dictionary:
	for r in Content.endless.rewards:
		if r.id == id: return r
	return {}


## Die Direktive gilt in der zweiten Herausforderung jedes Endlossektors und ist freiwillig.
static func has_directive(run: RunState) -> bool:
	return run.stage == 1 and not run.directive.is_empty()


static func met(run: RunState) -> bool:
	match run.directive.id:
		"fast": return run.hands_left >= 2
		"no_discard": return run.discards_used == 0
		"variety":
			var t := {}
			for h in run.round_types: t[h] = true
			return t.size() >= 3
		"line": return run.round_types.any(func(h): return h in ["straight", "flush", "straight_flush", "royal_flush", "flush_house", "flush_five"])
		"small": return run.round_cards <= 10
		"one_shot": return run.hands_used == 1
	return false


## Nach einem Rundensieg auswerten. Liefert die Kennung der Belohnung oder "".
static func settle(run: RunState) -> String:
	if not has_directive(run) or not met(run): return ""
	var r := reward_def(run.directive.rew)
	match r.id:
		"lumen": run.earn(int(r.v))
		"level":
			var h := run.most_played()
			if h != "": Items.level_up(run, h, int(r.v))
		"legend": run.legend_due = float(r.v)
		"global": run.global_x = minf(run.global_x * float(r.v), 1e12)
	return r.id
