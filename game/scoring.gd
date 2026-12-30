class_name Scoring
extends RefCounted
## Wertung und Effektauflösung.
##
## Feste Reihenfolge beim Ausspielen:
##  1. Kombination, Stufe, Boss-Einfluss auf die Basis (The Broken System vertauscht hier)
##  2. "before"  – Wachstum vor der Wertung
##  3. je gewerteter Karte (links nach rechts, Spiegel umgekehrt), ggf. mehrfach:
##     Kartenwert, Material, Eigenschaft, Siegel, dann "card" je Anomalie; nach jeder
##     Anomalie folgt die Resonanz zu ihrem rechten Nachbarn, beim Bauplan zuerst seine Brücke.
##     Time Distortion kehrt Karten und Anomalien um und wiederholt die letzte Karte
##  4. "held"    – jede Karte, die auf der Hand bleibt
##  5. "hand"    – Anomalien und Resonanzen
##  6. Boss-Faktor, Fluchdeck und dauerhafter Faktor, dann Punkte x Mult, zuletzt die Deckelung (The Abyss)
##  7. "after"   – Zerstörung, Kopien, Wachstum
## Effekte lösen niemals neue Kartenwertungen aus (außer Schritt 3, dort gedeckelt),
## deshalb sind Endlosschleifen ausgeschlossen.
##
## Zentrale Grenzen: Wiederholungen je Karte (retrigger_cap), Ereignisse je Hand (event_cap), Kopien nur eine Ebene
## tief und nie von Kopierern (_source), Verstärker je Anomalie einmal je Hand berechnet (_boosts).


class Ctx:
	var run: RunState
	var hid := ""
	var contains := {}
	var P := BigNumber.new()
	var M := BigNumber.new()
	var ev := []
	var played := []
	var scoring := []
	var card := {}
	var ci := 0
	var before := 0
	var uncertain := false
	var links := []
	var resonances := 0
	var src := ""
	var kind := ""
	var discard_count := 0
	var to_destroy := []
	var prev := ""
	var amp := {}
	var total := BigNumber.new()
	var syn := []
	## Brücken des Bauplans: [{i, id}]
	var bridges := []
	## Vorbereitete Effektlisten je Auslöser, siehe _plan
	var plans := {}
	## Verstärkung je Platz: {uid: [für alles, nur für Vorteile]}
	var boosts := {}
	var f_all := 1.0
	var f_pos := 1.0
	var inst := {}
	var again := 0
	## Echte Kombination ohne Speicherabbild, zählt für Entwicklungen
	var raw := {}
	## Gemessener Beitrag je Quelle in dieser Hand (Zehnerlogarithmus)
	var gain := {}

	func log_ev(k: String, v = 0, more := {}) -> void:
		if run.quiet or run.preview or ev.size() >= int(Content.balance.event_cap):
			return
		var d := {"k": k, "v": v, "src": src, "card": card.get("id", -1), "P": P.to_array(), "M": M.to_array()}
		d.merge(more)
		ev.append(d)


## Diese Wirkungen verändern Bestand oder Wachstum und werden weder kopiert noch von Geistern ausgelöst.
const NO_COPY := ["grow", "value", "reset", "store_points", "clear_mem", "self_destroy", "copy_played", "destroy_played", "destroy_card", "destroy_last", "drain", "lose_hand", "learn", "curse", "slip", "set", "recharge"]
## Was eine Kombination enthält (Speicherabbild)
const HOLDS := {"pair": ["pair"], "two_pair": ["pair", "two_pair"], "three": ["pair", "three"], "straight": ["straight"], "flush": ["flush"], "full_house": ["pair", "two_pair", "three", "full_house"],
	"four": ["pair", "two_pair", "three", "four"], "straight_flush": ["straight", "flush"], "royal_flush": ["straight", "flush"], "five": ["pair", "two_pair", "three", "four", "full_house"],
	"flush_house": ["pair", "two_pair", "three", "full_house", "flush"], "flush_five": ["pair", "two_pair", "three", "four", "full_house", "flush"]}
const _SCALARS := ["hands_left", "hands_used", "discards_left", "cards_scored", "money", "round_income", "round_scored", "last_hand", "best_mult"]


## Probewertung ohne Folgen: rechnet auf dem echten Zustand und setzt danach alles zurück.
static func preview(run: RunState, ids: Array) -> Dictionary:
	var keep := []
	for f in _SCALARS: keep.append(run.get(f))
	var ns := []
	for a in run.anomalies: ns.append(a.n)
	var cb := []
	for id in ids: cb.append([run.cards[id].bonus, run.cards[id].wear])
	var earned: int = run.stats.earned
	var was := run.preview
	run.preview = true
	var res := play_hand(run, ids)
	run.preview = was
	for i in _SCALARS.size():
		if keep[i] != null: run.set(_SCALARS[i], keep[i])
	for i in run.anomalies.size(): run.anomalies[i].n = ns[i]
	for i in ids.size():
		run.cards[ids[i]].bonus = cb[i][0]
		run.cards[ids[i]].wear = cb[i][1]
	run.stats.earned = earned
	run.plays[res.hand] -= 1
	run.round_types.pop_back()
	return res


static func play_hand(run: RunState, ids: Array) -> Dictionary:
	var x := Ctx.new()
	x.run = run
	for id in ids:
		x.played.append(run.cards[id])
	var res := Poker.evaluate(x.played)
	x.hid = res.id
	x.contains = res.contains
	x.raw = res.contains
	x.links = Resonance.links(run)
	x.bridges = Resonance.bridges(run)
	x.resonances = x.links.size() - x.links.count("") + x.bridges.size()
	x.boosts = _boosts(run)
	if not run.round_types.is_empty():
		for a in run.anomalies:
			if not Content.anomalies[a.id].has("recall") or run.is_disabled(a): continue
			x.contains = res.contains.duplicate()
			for h in run.round_types:
				for k in HOLDS.get(h, []): x.contains[k] = true
			break
	x.prev = run.last_hand
	x.amp = _amps(run)
	for s in Synergy.active(run):
		# Unentdecktes bleibt in Vorschauen außen vor: eine Vorschau verspricht nie zu viel und verrät nichts
		if run.preview and not Synergy.is_known(run, s.id): continue
		x.syn.append(s)
	for i in res.idx:
		x.scoring.append(x.played[i])
	run.hands_left -= 1
	run.hands_used += 1
	run.plays[x.hid] += 1
	run.last_hand = x.hid
	var repeats := run.round_types.count(x.hid)
	var rev := run.has_rule("reverse")
	var twist := run.sys_on("time_distortion")
	var blocked: bool = (run.has_rule("first_zero") and run.hands_used == 1) or (run.has_rule("ban_hand") and x.hid == run.bosses.hand) \
		or (run.has_rule("unique") and repeats > 0)
	run.round_types.append(x.hid)
	if not run.preview:
		for l in x.links:
			if l != "" and not l in run.seen_resonances:
				run.seen_resonances.append(l)
		for s in x.syn:
			if not s.id in run.seen_syn:
				run.seen_syn.append(s.id)
				x.src = "syn"
				x.log_ev("synergy", 0, {"id": s.id})

	var lvl: int = run.levels[x.hid]
	var base := base_of(run, x.hid)
	x.P = base[0]
	x.M = base[1]
	x.log_ev("base", 0, {"hand": x.hid, "lvl": lvl})

	if run.has_rule("tax_discard") and run.discards_left > 0:
		run.discards_left -= 1
		x.src = "boss"
		x.log_ev("tax", 1)
	if run.has_rule("toll"):
		var pay := mini(run.money, int(run.rule("toll")) * x.played.size())
		if pay > 0:
			run.earn(-pay)
			x.src = "boss"
			x.log_ev("money", -pay)
	if blocked:
		x.src = "boss"
		x.P = BigNumber.new()
		x.log_ev("blocked")
		return {"ok": true, "events": x.ev, "total": BigNumber.new(), "hand": x.hid, "uncertain": false, "blocked": true,
			"mult": x.M}

	_all(x, "before")
	var order := x.scoring.duplicate()
	if rev or twist:
		order.reverse()
	for i in order.size():
		x.card = order[i]
		x.ci = i
		x.src = ""
		if run.card_debuffed(x.card):
			x.log_ev("debuffed")
			continue
		run.cards_scored += 1
		run.round_scored += 1
		if not run.preview:
			run.track.scored += 1
			if x.card.r <= 7: run.track.low += 1
		if run.card_corrupted(x.card):
			_op(x, "points", (Poker.points_of(x.card) + int(x.card.bonus)) * 0.5 * (float(run.rule("reverse")) if rev else 1.0))
			continue
		var reps := mini(1 + _retriggers(x) + (1 if twist and i == order.size() - 1 else 0), int(Content.balance.retrigger_cap))
		for rep in reps:
			if rep > 0:
				x.src = ""
				x.again += 1
				x.log_ev("again")
			_score_card(x, float(run.rule("reverse")) if rev else 1.0)
			_all(x, "card")
			x.before += 1
		if run.has_rule("virus") and Poker.suit_of(x.card) == run.bosses.suit:
			x.src = "boss"
			_op(x, "xmult", run.rule("virus"))
		if x.card.mat == "crystal":
			x.card.wear += 1
			if x.card.wear >= 4:
				x.to_destroy.append(x.card.id)
		elif x.card.mat == "antimatter":
			x.to_destroy.append(x.card.id)
	var played_ids := {}
	for c in x.played:
		played_ids[c.id] = true
	for id in run.hand:
		if played_ids.has(id):
			continue
		if run.preview and id in run.hidden:
			# Verdeckte Karten darf keine Vorschau kennen
			x.uncertain = true
			continue
		x.card = run.cards[id]
		if run.card_debuffed(x.card):
			continue
		if x.card.mat == "titanium":
			x.src = ""
			_op(x, "xmult", 1.3)
		_all(x, "held")
	x.card = {}
	_all(x, "hand")
	x.src = "boss"
	if run.has_rule("pulse"):
		_op(x, "xmult", run.rule("pulse")[(run.hands_used - 1) % 2])
	if run.has_rule("overheat") and repeats > 0:
		_op(x, "xmult", pow(run.rule("overheat"), repeats))
	if run.has_rule("observe"):
		var o: Array = run.rule("observe")
		_op(x, "xmult", o[0] if x.hid in run.recent else o[1])
	var cx := float(Content.decks[run.deck_id].get("curse_x", 1.0))
	if cx != 1.0:
		x.src = "deck"
		_op(x, "xmult", pow(cx, counter(run, "cursed", {})))
	x.src = "global"
	if run.global_x != 1.0:
		_op(x, "xmult", run.global_x)
	x.P = x.P.floored()
	if x.M.m < 0.0:
		x.M = BigNumber.new()
	var total := x.P.copy().mul(x.M).floored()
	if run.has_rule("cap"):
		var top := BigNumber.from_array(run.round_target).mulf(float(run.rule("cap"))).floored()
		if total.cmp(top) > 0:
			total = top
			x.src = "boss"
			x.log_ev("capped", float(run.rule("cap")))
	x.total = total
	x.src = ""
	x.log_ev("total", 0, {"total": total.to_array()})
	if x.M.cmp(BigNumber.from_array(run.best_mult)) > 0:
		run.best_mult = x.M.to_array()
	if not run.preview:
		Evolution.after_hand(run, x)
		_all(x, "after")
		_destroy_marked(x)
		_book(run, x)
	return {"ok": true, "events": x.ev, "total": total, "hand": x.hid, "uncertain": x.uncertain, "blocked": false, "mult": x.M, "again": x.again}


## Grundwerte einer Kombination mit Stufe und geltenden Boss-Regeln: [Punkte, Multiplikator]
static func base_of(run: RunState, hid: String) -> Array:
	var def: Dictionary = Content.hand[hid]
	var up: int = run.levels[hid] - 1
	var half: float = run.rule("halve_base") if run.has_rule("halve_base") else 1.0
	var p := BigNumber.of(ceilf((def.p + up * def.up[0]) * half))
	var m := BigNumber.of(maxf(1.0, (def.m + up * def.up[1]) * half))
	return [m, p] if run.has_rule("swap_base") else [p, m]


static func _score_card(x: Ctx, f: float) -> void:
	var c := x.card
	x.src = ""
	if x.run.has_rule("zero_signal"): _op(x, "mult", float(x.run.rule("zero_signal")))
	else: _op(x, "points", (Poker.points_of(c) + int(c.bonus)) * f)
	match c.mat:
		"crystal": _op(x, "xmult", 1.8)
		"plasma":
			var n := 0
			for o in x.played:
				if o.mat == "plasma":
					n += 1
			_op(x, "mult", 3.0 * n)
		"obsidian": _op(x, "points", 60)
		"holo": _op(x, "mult", 3)
		"antimatter": _op(x, "xmult", 3)
	match c.trait:
		"charged": _op(x, "points", 25)
		"polarized": _op(x, "mult", 5)
		"resonant": _op(x, "xmult", 1.25)
		"lucrative": _op(x, "money", 1)
		"anchored": _op(x, "points", 15)
		"evolving": _op(x, "card_bonus", 6)
	match c.seal:
		"gravity": _op(x, "mult", 2)
		"chaos":
			if x.run.preview:
				x.uncertain = true
			else:
				match x.run.rng.below("effect", 4):
					0: _op(x, "points", 50)
					1: _op(x, "mult", 9)
					2: _op(x, "money", 2)
					3: _op(x, "xmult", 1.5)
		"quantum":
			if _chance(x, 1, 5):
				x.run.levels[x.hid] += 1
				var up: Array = Content.hand[x.hid].up
				x.P.addf(up[0])
				x.M.addf(up[1])
				x.log_ev("level", 1, {"hand": x.hid})


static func _retriggers(x: Ctx) -> int:
	var t := 1 if x.card.seal == "time" else 0
	for p in _plan(x, "retrigger"):
		x.src = p[0]
		x.f_all = p[3]
		x.f_pos = p[4]
		if _conditions(x, p[1], p[2]): t += int(value(x.run, p[1].v, p[2], x))
	return t


## Ruft cb für jeden Effekt des Auslösers in fester Reihenfolge auf, dessen Bedingungen erfüllt sind.
static func _each(x: Ctx, trigger: String, cb: Callable) -> void:
	_walk(x, trigger, func(fx, inst):
		if _conditions(x, fx, inst): cb.call(fx, inst))


static func _walk(x: Ctx, trigger: String, cb: Callable) -> void:
	var run := x.run
	var n := run.anomalies.size()
	var rev := run.has_rule("reverse") or run.sys_on("time_distortion")
	var twice := run.passive("resonance_twice") > 0 or run.sys_on("interference")
	for step in n:
		var i := n - 1 - step if rev else step
		if i < run.anomalies.size():
			var own: Dictionary = run.anomalies[i]
			var inst := _source(run, i)
			if not inst.is_empty():
				var copied: bool = inst.uid != own.uid
				var b: Array = x.boosts.get(own.uid, _ONE)
				x.f_all = b[0]
				x.f_pos = b[1] if not copied else 1.0
				for fx in Content.anomalies[inst.id].fx:
					if fx.on != trigger or (copied and (fx["do"] in NO_COPY or fx.get("nocopy", false))):
						continue
					x.src = "a:%d" % own.uid
					cb.call(fx, inst)
				for g in inst.get("ghosts", []):
					for fx in Content.anomalies[g.id].fx:
						if fx.on != trigger or fx["do"] in NO_COPY or fx.get("nocopy", false): continue
						x.src = "a:%d" % own.uid
						cb.call(fx, g)
			x.f_all = 1.0
			x.f_pos = 1.0
			for q in x.bridges:
				if q.i == i: _reso(x, trigger, q.id, "b:%d" % own.uid, 2 if twice else 1, cb)
		var l := i - 1 if rev else i
		if l >= 0 and l < x.links.size() and x.links[l] != "":
			_reso(x, trigger, x.links[l], "r:%d" % l, 2 if twice or _boosted(run, l) else 1, cb)
	for s in x.syn:
		for fx in s.fx:
			if fx.on != trigger: continue
			x.src = "s:" + s.id
			cb.call(fx, {})


static func _reso(x: Ctx, trigger: String, id: String, src: String, times: int, cb: Callable) -> void:
	for fx in Content.resonance[id].fx:
		if fx.on != trigger: continue
		for rep in times:
			x.src = src
			cb.call(fx, {})


const _ONE := [1.0, 1.0]


## Verstärker aus Ghost Core, Schwarzer Sonne und Systemanomalien: {uid: [für alles, nur für Vorteile]}
static func _boosts(run: RunState) -> Dictionary:
	var out := {}
	if run.era < 6: return out
	var n := run.anomalies.size()
	var sun := 1.0
	var shift := run.phase == "round" and run.sys_on("gravity_shift") and n > 1
	var dark := run.phase == "round" and run.sys.has("cls")
	for a in run.anomalies:
		if Content.anomalies[a.id].has("sun") and not run.is_disabled(a): sun = maxf(sun, float(Content.anomalies[a.id].sun))
	for i in n:
		var a: Dictionary = run.anomalies[i]
		var d: Dictionary = Content.anomalies[a.id]
		var f := float(d.get("alt_boost", 1.0))
		if shift: f *= 1.5 if i == 0 else (0.7 if i == n - 1 else 1.0)
		if dark: f *= 1.25
		var p := sun if d.get("cat", "") == "cursed" else 1.0
		if f != 1.0 or p != 1.0: out[a.uid] = [f, p]
	return out


## Schreibt die gemessenen Beiträge dieser Hand in die Durchlaufstatistik.
static func _book(run: RunState, x: Ctx) -> void:
	var by: Dictionary = run.stats.get("contrib", {})
	var seen := {}
	for s in x.gain:
		var key: String = s
		if s.begins_with("a:"):
			var i := run.anomaly_index(int(s.substr(2)))
			if i < 0: continue
			key = "a:" + run.anomalies[i].id
		elif s.begins_with("r:"): key = "r:" + x.links[int(s.substr(2))]
		elif s.begins_with("b:"):
			for q in x.bridges: key = "r:" + q.id
		elif s == "": key = "cards"
		var e: Array = by.get(key, [0.0, 0])
		by[key] = [e[0] + x.gain[s], e[1] + (0 if seen.has(key) else 1)]
		seen[key] = true
	run.stats["contrib"] = by
	var t: Dictionary = run.stats.get("hand_points", {})
	t[x.hid] = BigNumber.from_array(t.get(x.hid, [0.0, 0])).add(x.total).to_array()
	run.stats["hand_points"] = t
	run.stats["again"] = int(run.stats.get("again", 0)) + x.again


## Event Horizon verdoppelt die Resonanzen direkt neben sich.
static func _boosted(run: RunState, l: int) -> bool:
	# Während der Abrechnung kann eine Anomalie zerfallen sein, die beim Aufbau der Verbindungen noch da war
	if l + 1 >= run.anomalies.size(): return false
	return Content.anomalies[run.anomalies[l].id].get("reso_boost", false) or Content.anomalies[run.anomalies[l + 1].id].get("reso_boost", false)


## Wessen Effekte wirken auf diesem Platz? Kopien reichen genau eine Ebene tief: Ghost Core übernimmt nie einen
## Kopierer, und kein Kopierer übernimmt Ghost Core. Damit kann keine Schleife entstehen.
static func _source(run: RunState, i: int) -> Dictionary:
	var start := i
	while i < run.anomalies.size():
		var a: Dictionary = run.anomalies[i]
		if run.is_disabled(a):
			return {}
		var d: Dictionary = Content.anomalies[a.id]
		if (d.get("copy", false) or d.get("alt", false)) and run.has_rule("reflect"): return {}
		if d.get("alt", false):
			var j := i - 1 if run.turn % 2 == 0 else i + 1
			if i != start or j < 0 or j >= run.anomalies.size() or run.is_disabled(run.anomalies[j]): return {}
			var e: Dictionary = Content.anomalies[run.anomalies[j].id]
			return {} if e.get("copy", false) or e.get("alt", false) else run.anomalies[j]
		if not d.get("copy", false):
			return a
		i += 1
	return {}


## Auslöser, während derer sich die Anomalienreihe nicht ändern kann. Ihre Effektliste steht für die ganze Hand fest
## und wird nur einmal aufgestellt; geprüft in test_effektlisten.
const STEADY := ["before", "retrigger", "card", "held", "hand"]


## Alle Effekte eines Auslösers in Wertungsreihenfolge: [[Quelle, Effekt, Anomalie, Verstärkung, Verstärkung nur für Vorteile]]
static func _plan(x: Ctx, trigger: String) -> Array:
	if x.plans.has(trigger): return x.plans[trigger]
	var out := []
	_walk(x, trigger, func(fx, inst): out.append([x.src, fx, inst, x.f_all, x.f_pos]))
	x.f_all = 1.0
	x.f_pos = 1.0
	x.plans[trigger] = out
	return out


static func _all(x: Ctx, trigger: String) -> void:
	if trigger in STEADY and x.hid != "":
		for p in _plan(x, trigger):
			x.src = p[0]
			x.f_all = p[3]
			x.f_pos = p[4]
			if _conditions(x, p[1], p[2]): _apply(x, p[1], p[2])
		x.f_all = 1.0
		x.f_pos = 1.0
		return
	_each(x, trigger, func(fx: Dictionary, inst: Dictionary): _apply(x, fx, inst))


## Verstärkung durch Analog Signal: {uid: Faktor}
static func _amps(run: RunState) -> Dictionary:
	var out := {}
	for i in run.anomalies.size():
		var d: Dictionary = Content.anomalies[run.anomalies[i].id]
		if not d.has("amp") or run.is_disabled(run.anomalies[i]): continue
		for j in [i - 1, i + 1]:
			if j >= 0 and j < run.anomalies.size() and Content.anomalies[run.anomalies[j].id].get("retro", false):
				out[run.anomalies[j].uid] = out.get(run.anomalies[j].uid, 1.0) * float(d.amp)
	return out


static func _chance(x: Ctx, num: int, den: int) -> bool:
	num = mini(den, num << x.run.passive("luck"))
	if num >= den:
		return true
	if x.run.preview:
		x.uncertain = true
		return false
	return x.run.rng.below("effect", den) < num


static func _conditions(x: Ctx, fx: Dictionary, inst: Dictionary) -> bool:
	x.inst = inst
	for c in fx.get("if", []):
		if not _cond(x, c):
			return false
	return true


static func _cond(x: Ctx, c: Array) -> bool:
	var run := x.run
	match c[0]:
		"rank", "rank_in":
			return x.card.trait == "wild" or int(x.card.r) in c.slice(1)
		"face":
			return x.card.trait == "wild" or (x.card.r >= 11 and x.card.r <= 13)
		"suit":
			var s := Poker.suit_of(x.card)
			return s == Poker.ANY or s == c[1]
		"modified":
			return x.card.mat != "" or x.card.trait != "" or x.card.seal != ""
		"material": return x.card.mat != ""
		"hands_used_max": return run.hands_used <= c[1]
		"hands_used_min": return run.hands_used >= c[1]
		"discards_used_min": return run.discards_used >= c[1]
		"favorite":
			var top := true
			for h in run.plays: top = top and run.plays[h] <= run.plays[x.hid]
			return top == (c[1] == 1)
		"same_hand": return x.prev == x.hid
		"diff_hand": return x.prev != "" and x.prev != x.hid
		"index_max": return x.ci < c[1]
		"round_card_max": return run.round_scored <= c[1]
		"hands_left_min": return run.hands_left >= c[1]
		"money_min": return run.money >= c[1]
		"record": return x.total.cmp(BigNumber.from_array(run.best_hand)) > 0
		"new_type_round": return run.hands_used > 1 and run.round_types.count(x.hid) == 1
		"first": return x.ci == 0
		"stack_min": return float(x.inst.get("n", 0.0)) >= c[1]
		"stack_max": return float(x.inst.get("n", 0.0)) <= c[1]
		"deck_min": return run.cards.size() >= c[1]
		"played_max": return x.played.size() <= c[1]
		"fresh": return not x.hid in run.recent.slice(-2)
		"behind": return BigNumber.from_array(run.score).cmp(BigNumber.from_array(run.target).mulf(c[1])) < 0
		"every": return run.cards_scored % int(c[1]) == 0
		"contains": return x.contains.get(c[1], false)
		"played_count": return x.played.size() == c[1]
		"scored_count": return x.scoring.size() == c[1]
		"discard_count": return x.discard_count == c[1]
		"first_hand": return run.hands_used == 1
		"last_hand": return run.hands_left == 0
		"no_discards_used": return run.discards_used == 0
		"first_discard": return run.discards_used == 0
		"hand_plays_max": return run.plays[x.hid] - 1 <= c[1]
		"kind": return x.kind == c[1]
		"chance": return _chance(x, c[1], c[2])
		"same_parity":
			var odd := 0
			for k in x.scoring:
				if k.r >= 11 and k.r <= 13:
					return false
				if k.r % 2 == 1 or k.r == 14:
					odd += 1
			return odd == 0 or odd == x.scoring.size()
	push_error("Unbekannte Bedingung: " + str(c))
	return false


static func counter(run: RunState, name: String, inst: Dictionary, x: Ctx = null) -> float:
	match name:
		"stack": return inst.get("n", 0.0)
		"mem": return inst.get("mem", 0.0)
		"rank": return x.card.r if x and not x.card.is_empty() else 0
		"hands_before": return maxi(0, run.hands_used - 1) if x else run.hands_used
		"destroyed": return run.destroyed
		"known": return inst.get("known", []).size()
		"cursed": return run.anomalies.filter(func(a): return Content.anomalies[a.id].get("cat", "") == "cursed" and not run.is_disabled(a)).size()
		"offline": return run.anomalies.filter(func(a): return run.is_disabled(a)).size()
		"reso_kinds":
			var kinds := {}
			for k in (x.links if x else Resonance.links(run)): if k != "": kinds[k] = true
			for q in (x.bridges if x else Resonance.bridges(run)): kinds[q.id] = true
			return kinds.size()
		"round_types":
			# Während der Wertung steht die laufende Hand schon in der Liste
			var types := {}
			for h in (run.round_types.slice(0, -1) if x else run.round_types): types[h] = true
			return types.size()
		"money": return run.money
		"discards_left": return run.discards_left
		"free_slots": return maxi(0, run.slots() - run.anomalies.size())
		"unique_hands":
			var n := 0
			for h in run.plays:
				if run.plays[h] > 0:
					n += 1
			return n
		"deck_extra": return maxi(0, run.cards.size() - run.start_size)
		"deck_missing": return maxi(0, run.start_size - run.cards.size())
		"resonances":
			if x:
				return x.resonances
			var l := Resonance.links(run)
			return l.size() - l.count("") + Resonance.bridges(run).size()
		"scored_before": return x.before if x else 0
		"fib_pairs":
			if x == null:
				return 0
			var f := {14: 1, 2: 2, 3: 3, 5: 4, 8: 5, 13: 6}
			var t := 0
			for i in range(1, x.played.size()):
				var a: int = f.get(int(x.played[i - 1].r), 0)
				var b: int = f.get(int(x.played[i].r), 0)
				if a > 0 and b > 0 and absi(a - b) == 1:
					t += 1
			return t
	push_error("Unbekannter Zähler: " + name)
	return 0.0


## Wert eines Effekts: Zahl oder [Basis, je Einheit, Zähler, Obergrenze].
static func value(run: RunState, v, inst: Dictionary, x: Ctx = null) -> float:
	if v is Array and v.size() >= 3:
		var n := counter(run, v[2], inst, x)
		if v.size() > 3:
			n = minf(n, v[3])
		return float(v[0]) + float(v[1]) * n
	return 0.0 if v is Array else float(v)


static func _apply(x: Ctx, fx: Dictionary, inst: Dictionary) -> void:
	var run := x.run
	match fx["do"]:
		"points", "mult", "xmult", "xpoints", "money", "card_bonus":
			var v := value(run, fx.v, inst, x)
			var f: float = x.amp.get(inst.get("uid", -9), 1.0) * x.f_all
			if x.f_pos != 1.0 and v > (1.0 if fx["do"] in ["xmult", "xpoints"] else 0.0): f *= x.f_pos
			if f != 1.0:
				v = 1.0 + (v - 1.0) * f if fx["do"] in ["xmult", "xpoints"] else v * f
			_op(x, fx["do"], v)
		"coin":
			run.earn(-1)
			x.log_ev("money", -1)
			_op(x, "mult", float(fx.v) * x.amp.get(inst.get("uid", -9), 1.0) * x.f_all * x.f_pos)
		"glitch":
			if run.preview:
				x.uncertain = true
				_op(x, "xmult", 0.7)
			else:
				match run.rng.below("effect", 5):
					0: _op(x, "xmult", 2.0)
					1: _op(x, "mult", 20)
					2: _op(x, "points", 100)
					3: _op(x, "money", 2)
					4: _op(x, "xmult", 0.7)
		"reset":
			if inst.n > 0.0:
				inst.n = 0.0
				x.log_ev("reset")
		"store_points":
			inst["mem"] = minf(floorf(x.P.to_float() * float(fx.v)), 1e12)
			x.log_ev("grow", 0)
		"clear_mem": inst["mem"] = 0.0
		"xmult_random":
			if run.preview:
				x.uncertain = true
				_op(x, "xmult", fx.v[0])
			else:
				_op(x, "xmult", snappedf(lerpf(fx.v[0], fx.v[1], run.rng.unit("effect")), 0.01))
		"grow":
			var f := 1.0
			var i := run.anomaly_index(inst.uid)
			for l in [i - 1, i]:
				if l >= 0 and l < x.links.size() and x.links[l] != "":
					f = maxf(f, Content.resonance[x.links[l]].get("growth", 1))
			for q in x.bridges:
				if absi(q.i - i) == 1: f = maxf(f, Content.resonance[q.id].get("growth", 1))
			inst.n += float(fx.v) * f
			x.log_ev("grow", float(fx.v) * f)
		"learn":
			var k: Array = inst.get("known", [])
			if not x.hid in k:
				inst["known"] = k + [x.hid]
				x.log_ev("learn", 0, {"hand": x.hid})
		"slip":
			if inst.n > 0.0:
				inst.n = maxf(0.0, inst.n - float(fx.v))
				x.log_ev("reset")
		"set":
			inst.n = float(fx.v)
			x.log_ev("discharged")
		"recharge": inst.n = maxf(0.0, inst.n - 1.0)
		"curse":
			var pool: Array = Content.special.cursed.filter(func(id): return not run.anomalies.any(func(a): return a.id == id))
			if not pool.is_empty() and run.anomalies.size() < run.slots():
				var id: String = run.rng.pick("legend", pool)
				if run.gain_anomaly(id): x.log_ev("cursed", 0, {"id": id})
		"value":
			inst.val += int(fx.v)
			x.log_ev("grow", 0)
		"self_destroy":
			run.lose_anomaly(inst)
			x.log_ev("decay", 0, {"id": inst.id})
		"destroy_card":
			x.to_destroy.append(x.card.id)
		"destroy_last":
			if not x.scoring.is_empty(): x.to_destroy.append(x.scoring[-1].id)
		"drain":
			for c in x.scoring:
				if c.mat != "" or c.seal != "" or not c.trait in ["", "burned"]:
					c.mat = ""
					c.seal = ""
					c.trait = ""
					c.guard = 0
					c.wear = 0
					inst.n += float(fx.v)
					x.card = c
					x.log_ev("grow", float(fx.v))
			x.card = {}
		"lose_hand":
			if run.hands_left > 1:
				run.hands_left -= 1
				x.log_ev("lose_hand", 1)
		"destroy_played":
			for c in x.played:
				x.to_destroy.append(c.id)
		"copy_played":
			for c in x.played:
				var n := run.accept_card(c)
				if n.is_empty(): continue
				run.discard_pile.append(n.id)
				x.log_ev("copy", 0, {"new": n.id})
		"random_material":
			var ids: Array = run.cards.keys().filter(func(id): return run.cards[id].mat == "")
			if not ids.is_empty():
				var c: Dictionary = run.cards[run.rng.pick("effect", ids)]
				c.mat = run.random_mod("material", "effect")
				x.log_ev("mutate", 0, {"new": c.id})
		"consumable":
			var id := Shop.random_consumable(run, "effect", fx.get("kind", ""))
			if run.gain_consumable(id):
				x.log_ev("consumable", 0, {"id": id})
		_:
			push_error("Unbekannter Effekt: " + str(fx))


static func _op(x: Ctx, op: String, v: float) -> void:
	if not x.run.preview and op != "money":
		var was := _size(x)
		_op_raw(x, op, v)
		var d := _size(x) - was
		if d != 0.0: x.gain[x.src] = x.gain.get(x.src, 0.0) + d
	else: _op_raw(x, op, v)


## Größenordnung des Zwischenstands
static func _size(x: Ctx) -> float:
	return maxf(0.0, x.P.log10v()) + (x.M.log10v() if x.M.m > 0.0 else 0.0)


static func _op_raw(x: Ctx, op: String, v: float) -> void:
	match op:
		"points":
			if v == 0.0: return
			x.P.addf(v)
		"mult":
			if v == 0.0: return
			x.M.addf(v)
		"xmult":
			if v == 1.0: return
			x.M.mulf(v)
		"xpoints":
			x.P.mulf(v)
		"money":
			if v == 0.0: return
			var got := x.run.earn_scored(int(v)) if x.hid != "" else int(v)
			if x.hid == "": x.run.earn(got)
			v = got
			if got == 0: return
		"card_bonus":
			x.card.bonus = mini(int(x.card.bonus) + int(v), 1_000_000)
			x.P.addf(v)
	x.log_ev(op, v)


static func _destroy_marked(x: Ctx) -> void:
	var done := {}
	for id in x.to_destroy:
		if done.has(id):
			continue
		done[id] = true
		x.card = {"id": id}
		x.src = ""
		if x.run.destroy_card(id):
			x.log_ev("destroy")
			x.card = {}
			_all(x, "card_destroyed")
	x.to_destroy = []


# ---------------------------------------------------------------- Ereignisse außerhalb der Wertung

static func _ctx(run: RunState) -> Ctx:
	var x := Ctx.new()
	x.run = run
	x.links = Resonance.links(run)
	x.bridges = Resonance.bridges(run)
	x.resonances = x.links.size() - x.links.count("") + x.bridges.size()
	return x


static func fire(run: RunState, trigger: String, kind := "") -> Array:
	var x := _ctx(run)
	x.kind = kind
	_all(x, trigger)
	return x.ev


static func destroy(run: RunState, ids: Array) -> Array:
	var x := _ctx(run)
	x.to_destroy = ids.duplicate()
	_destroy_marked(x)
	return x.ev


static func discard_cards(run: RunState, ids: Array) -> Array:
	var x := _ctx(run)
	x.discard_count = ids.size()
	for i in ids.size():
		x.ci = i
		x.card = run.cards[ids[i]]
		_all(x, "discard_card")
		if x.card.seal == "energy":
			var c := Shop.random_consumable(run, "effect", "transmutation")
			if run.gain_consumable(c):
				x.src = ""
				x.log_ev("consumable", 0, {"id": c})
	_destroy_marked(x)
	return x.ev
