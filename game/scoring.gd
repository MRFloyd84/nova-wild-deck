class_name Scoring
extends RefCounted
## Wertung und Effektauflösung.
##
## Feste Reihenfolge beim Ausspielen:
##  1. Kombination, Stufe, Boss-Einfluss auf die Basis
##  2. "before"  – Wachstum vor der Wertung
##  3. je gewerteter Karte (links nach rechts, Spiegel umgekehrt), ggf. mehrfach:
##     Kartenwert, Material, Eigenschaft, Siegel, dann "card" je Anomalie; nach jeder
##     Anomalie folgt die Resonanz zu ihrem rechten Nachbarn
##  4. "held"    – jede Karte, die auf der Hand bleibt
##  5. "hand"    – Anomalien und Resonanzen
##  6. Boss-Faktor und dauerhafter Faktor, dann Punkte x Mult
##  7. "after"   – Zerstörung, Kopien, Wachstum
## Effekte lösen niemals neue Kartenwertungen aus (außer Schritt 3, dort gedeckelt),
## deshalb sind Endlosschleifen ausgeschlossen.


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

	func log_ev(k: String, v = 0, more := {}) -> void:
		if run.quiet or run.preview or ev.size() >= int(Content.balance.event_cap):
			return
		var d := {"k": k, "v": v, "src": src, "card": card.get("id", -1), "P": P.to_array(), "M": M.to_array()}
		d.merge(more)
		ev.append(d)


## Diese Wirkungen verändern Bestand oder Wachstum und werden weder kopiert noch von Geistern ausgelöst.
const NO_COPY := ["grow", "value", "reset", "store_points", "clear_mem", "self_destroy", "copy_played", "destroy_played", "destroy_card", "destroy_last", "drain", "lose_hand"]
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
	x.links = Resonance.links(run)
	x.resonances = x.links.size() - x.links.count("")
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

	var def: Dictionary = Content.hand[x.hid]
	var lvl: int = run.levels[x.hid]
	var half: float = run.rule("halve_base") if run.has_rule("halve_base") else 1.0
	x.P = BigNumber.of(ceilf((def.p + (lvl - 1) * def.up[0]) * half))
	x.M = BigNumber.of(maxf(1.0, (def.m + (lvl - 1) * def.up[1]) * half))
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
	if rev:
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
		var reps := mini(1 + _retriggers(x), int(Content.balance.retrigger_cap))
		for rep in reps:
			if rep > 0:
				x.src = ""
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
	x.src = "global"
	if run.global_x != 1.0:
		_op(x, "xmult", run.global_x)
	x.P = x.P.floored()
	if x.M.m < 0.0:
		x.M = BigNumber.new()
	var total := x.P.copy().mul(x.M).floored()
	x.total = total
	x.src = ""
	x.log_ev("total", 0, {"total": total.to_array()})
	if x.M.cmp(BigNumber.from_array(run.best_mult)) > 0:
		run.best_mult = x.M.to_array()
	if not run.preview:
		Evolution.after_hand(run, x)
		_all(x, "after")
		_destroy_marked(x)
	return {"ok": true, "events": x.ev, "total": total, "hand": x.hid, "uncertain": x.uncertain, "blocked": false, "mult": x.M}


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
	var hit := [t]
	_each(x, "retrigger", func(fx: Dictionary, _inst): hit[0] += int(fx.v))
	return hit[0]


## Ruft cb für jeden passenden Effekt in fester Reihenfolge auf.
static func _each(x: Ctx, trigger: String, cb: Callable) -> void:
	var run := x.run
	var n := run.anomalies.size()
	var rev := run.has_rule("reverse")
	var twice := run.passive("resonance_twice") > 0
	for step in n:
		var i := n - 1 - step if rev else step
		if i < run.anomalies.size():
			var own: Dictionary = run.anomalies[i]
			var inst := _source(run, i)
			if not inst.is_empty():
				var copied: bool = inst.uid != own.uid
				for fx in Content.anomalies[inst.id].fx:
					if fx.on != trigger or (copied and fx["do"] in NO_COPY):
						continue
					x.src = "a:%d" % own.uid
					if _conditions(x, fx, inst):
						cb.call(fx, inst)
				for g in inst.get("ghosts", []):
					for fx in Content.anomalies[g.id].fx:
						if fx.on != trigger or fx["do"] in NO_COPY: continue
						x.src = "a:%d" % own.uid
						if _conditions(x, fx, g):
							cb.call(fx, g)
		var l := i - 1 if rev else i
		if l >= 0 and l < x.links.size() and x.links[l] != "":
			for fx in Content.resonance[x.links[l]].fx:
				if fx.on != trigger:
					continue
				for rep in (2 if twice or _boosted(run, l) else 1):
					x.src = "r:%d" % l
					if _conditions(x, fx, {}):
						cb.call(fx, {})
	for s in x.syn:
		for fx in s.fx:
			if fx.on != trigger: continue
			x.src = "s:" + s.id
			if _conditions(x, fx, {}): cb.call(fx, {})


## Event Horizon verdoppelt die Resonanzen direkt neben sich.
static func _boosted(run: RunState, l: int) -> bool:
	return Content.anomalies[run.anomalies[l].id].get("reso_boost", false) or Content.anomalies[run.anomalies[l + 1].id].get("reso_boost", false)


static func _source(run: RunState, i: int) -> Dictionary:
	while i < run.anomalies.size():
		var a: Dictionary = run.anomalies[i]
		if run.is_disabled(a):
			return {}
		if not Content.anomalies[a.id].get("copy", false):
			return a
		i += 1
	return {}


static func _all(x: Ctx, trigger: String) -> void:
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


static func _conditions(x: Ctx, fx: Dictionary, _inst: Dictionary) -> bool:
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
			return l.size() - l.count("")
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
			var f: float = x.amp.get(inst.get("uid", -9), 1.0)
			if f != 1.0:
				v = 1.0 + (v - 1.0) * f if fx["do"] in ["xmult", "xpoints"] else v * f
			_op(x, fx["do"], v)
		"coin":
			run.earn(-1)
			x.log_ev("money", -1)
			_op(x, "mult", float(fx.v) * x.amp.get(inst.get("uid", -9), 1.0))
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
			inst.n += float(fx.v) * f
			x.log_ev("grow", float(fx.v) * f)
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
				var n := run.add_card(c.r, c.s, c.mat, c.trait, c.seal)
				n.bonus = c.bonus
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
	x.resonances = x.links.size() - x.links.count("")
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
	for id in ids:
		x.card = run.cards[id]
		_all(x, "discard_card")
		if x.card.seal == "energy":
			var c := Shop.random_consumable(run, "effect", "transmutation")
			if run.gain_consumable(c):
				x.src = ""
				x.log_ev("consumable", 0, {"id": c})
	_destroy_marked(x)
	return x.ev
