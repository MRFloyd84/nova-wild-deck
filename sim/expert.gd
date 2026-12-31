class_name Expert
extends RefCounted
## Kompetenter automatischer Spieler, Maßstab für das Balancing.
##
## Er sieht nur, was auch ein Mensch sieht: Hand, Deckzusammensetzung, Shop, Boss.
## Er schätzt Abwürfe über Stichproben, bewertet Käufe an echten Probehänden, ordnet seine
## Anomalien, verbessert gezielt zwei Kombinationen und spart, solange sein Vorsprung reicht.
## style: "balanced", "economy", "mult", "resonance", "deck"

const TYPES := ["high", "pair", "two_pair", "three", "straight", "flush", "full_house", "four", "straight_flush"]
const EXAMPLE := {"high": [14], "pair": [13, 13], "two_pair": [13, 13, 9, 9], "three": [11, 11, 11], "straight": [8, 9, 10, 11, 12],
	"flush": [14, 12, 10, 7, 4], "full_house": [12, 12, 12, 8, 8], "four": [10, 10, 10, 10], "straight_flush": [7, 8, 9, 10, 11]}

const AIM := {"pairs": ["pair", "three"], "flush": ["flush", "straight"], "house": ["full_house", "three"]}

var r: RunState
var rnd := SeedRng.new()
var style := "balanced"
var boost := {}
var boost_key := ""
var track := []


## Ohne die Mechaniken aus 0.5.0 spielen (Vergleichsmessung)
static var classic := false
## Geheime Bosse herausfordern, sobald möglich
static var secrets := false
## Mechaniken, die der Bot nicht nutzt (Ausschlussmessung): routes, events, workshop, cursed, evo
static var without := []
## Nach dem Sieg im Endlosmodus weiterspielen, höchstens bis zu diesem Sektor (0 = aufhören)
static var endless_to := 0
var won := false
var tally := {"fused": 0, "events": 0, "routes": 0, "cursed": 0, "evolved": 0, "workshop": 0, "secret": 0, "legend": 0, "directives": 0}


static func run_one(st: String, deck: String, seed_text: String, max_rounds := 24, diff := "arcade") -> RunState:
	var b := Expert.new()
	b.style = st
	b.r = RunState.create(deck, seed_text, diff)
	b.r.quiet = true
	if classic:
		b.r.era = 0
		b.r.route_offer = {}
	if "legend" in without: b.r.legends = []
	b.rnd.setup("expert" + seed_text)
	var guard := 0
	while guard < 9000 and (not b.r.phase in ["won", "lost"] or (b.r.phase == "won" and endless_to > 0)):
		guard += 1
		if b.r.phase == "won":
			b.won = true
			b.r.continue_endless()
			continue
		if endless_to > 0 and b.r.sector > endless_to: break
		if OS.has_environment("DBG"): printerr(guard, " ", b.r.phase, " ", b.r.sector, ".", b.r.stage, " h", b.r.hands_left, " d", b.r.discards_left, " ", Time.get_ticks_msec())
		match b.r.phase:
			"briefing":
				if endless_to == 0 and (b.r.sector - 1) * 3 + b.r.stage >= max_rounds:
					break
				b.boost_key = ""
				b._route()
				b._system()
				b.r.start_round()
				b._measure()
			"round":
				var tg := [b.r.sector, b.r.stage]
				b._round()
				if b.r.phase != "round":
					b.track.append(tg + [snappedf(BigNumber.from_array(b.r.score).log10v() - log(maxi(1, b.r.hands_used)) / log(10.0), 0.01), b.r.hands_used, b.r.money, b.r.anomalies.size()])
			"reward":
				if b.r.reward.has("directive"): b.tally.directives += 1
				b.r.collect_reward()
			"event": b._event()
			"shop": b._shop()
			"pack": b._pack()
	b.r.stats["log"] = b.track
	b.tally.evolved = b.r.anomalies.filter(func(a): return Content.anomalies[a.id].get("cat", "") == "evolved").size()
	b.r.stats["tally"] = b.tally
	b.r.stats["won"] = b.won or b.r.phase == "won"
	return b.r


# ---------------------------------------------------------------- Wege, Ereignisse, Werkstatt

func _route() -> void:
	if secrets and SecretBoss.challenge(r).ok: tally.secret += 1
	var o := Routes.offered(r)
	if o.is_empty() or "routes" in without: return
	var l := lead()
	for q in [["risk", 0.4], ["unknown", 0.25], ["eco", 0.25]]:
		if q[0] in o and l > q[1]:
			Routes.choose(r, q[0])
			tally.routes += 1
			return


## Systemanomalie wählen: beide an der eigenen Aufstellung messen, soweit das messbar ist.
func _system() -> void:
	var o := Endless.offered(r)
	if o.is_empty(): return
	var best := 0
	var bv := -99.0
	for i in o.size():
		var v := 0.0
		for id in o[i].ids:
			match id:
				"shortage": v -= 0.05
				"market_crash": v += 0.02 if r.anomalies.size() >= r.slots() else -0.02
				"interference":
					var l := Resonance.links(r)
					for k in l.size(): if l[k] != "": v += 0.05 if k % 2 == 0 else -0.05
				"memory_corruption", "gravity_shift", "overload": v += 0.03
				"blackout": v -= 0.12
		if v > bv:
			bv = v
			best = i
	Endless.choose(r, best)


func _worth_ops(ops: Array) -> float:
	var v := 0.0
	var l := lead()
	for o in ops:
		match o[0]:
			"money": v += o[1] * 0.012
			"money_pct": v -= r.money * 0.006
			"if": v += (_worth_ops(o[3]) * o[1] + _worth_ops(o[4]) * (o[2] - o[1])) / o[2]
			"anomaly": v += 0.10 + 0.05 * o[2]
			"cursed": v += 0.12
			"trade": v += 0.05
			"lose": v -= 0.22
			"cons": v += 0.05 * o[2]
			"mod", "mat": v += 0.02 * o[2]
			"burn": v -= 0.02 * o[1]
			"destroy": v += 0.012 * o[1] if o[2] == "low" else -0.01 * o[1]
			"copy", "restore": v += 0.012 * o[1]
			"level": v += (0.05 if o[1] == "best" else 0.02) * o[2]
			"evolve": v += 0.05
			"next_target": v -= (o[1] - 1.0) * (0.25 if l > 0.3 else 0.9)
			"next_hands", "next_discards": v += 0.05 * o[1]
			"discount": v += 0.05
			"global": v += log(o[1]) / log(10.0)
			"extra": v += 0.05 * o[2]
	return v


func _event() -> void:
	if not r.event.done:
		tally.events += 1
		var opts: Array = Content.event[r.event.id].opts
		var best := opts.size() - 1
		var bv := 0.0
		for i in opts.size():
			if Events.blocked(r, opts[i]) != "" or "events" in without: continue
			var v := _worth_ops(opts[i].ops)
			if v > bv:
				bv = v
				best = i
		Events.choose(r, best)
	Events.leave(r)


func _workshop(reserve: int) -> void:
	if not r.workshop.get("open", false) or "workshop" in without: return
	var base := _value(r.anomalies)
	for o in Fusion.available(r):
		if r.money < o.price: continue
		var a: Array = r.anomalies.filter(func(x): return x.uid != o.a.uid and x.uid != o.b.uid)
		# Der frei werdende Platz ist etwas wert, solange noch Runden kommen
		if _place(a, {"uid": -5, "id": o.recipe.id, "n": Fusion.inherited(o.recipe, o.a, o.b), "val": 0}) + 0.10 * (8 - r.sector) / 8.0 > base + 0.02:
			if Fusion.fuse(r, o.recipe.id).ok:
				tally.fused += 1
				arrange()
				break
	for a in r.anomalies.duplicate():
		if r.money - Workshop.cost(r, "boost") >= reserve + 4 and Workshop.boost_kind(a) != "" and Workshop.boost(r, a.uid).ok: tally.workshop += 1
	for i in r.workshop.get("offers", []).size():
		if r.workshop.left <= 0 or r.workshop.offers[i].sold or r.money - r.workshop.offers[i].price < reserve + 5: continue
		var pool := r.probe.filter(func(q): return r.cards[q].mat == "" and r.cards[q].trait == "" and r.cards[q].seal == "")
		if pool.is_empty(): continue
		pool.sort_custom(func(x, y): return _worth(x) > _worth(y))
		if Workshop.install(r, i, pool[0]).ok: tally.workshop += 1


# ---------------------------------------------------------------- Bewertung

## Leichte Arbeitskopie für Probehände; Musterkarten liegen fertig bereit.
var _q: RunState
var _qk := []
var _qc := {}


func _bench_run() -> RunState:
	var k := [r.cards.size(), r.destroyed, r.levels.hash(), r.modules.size(), r.global_x]
	if _q == null or k != _qk:
		_qk = k
		_q = RunState.from_dict(r.to_dict())
		_q.quiet = true
		_qc = {}
		for h in TYPES:
			var a := []
			var i := 0
			for rank in EXAMPLE[h]:
				var c := _q.add_card(rank, 1 if h in ["flush", "straight_flush"] else (1 + i) % 4)
				a.append(c.id)
				i += 1
			_qc[h] = a
		_q.start_size += 34
		var held := []
		for id in _q.cards:
			if held.size() < 4: held.append(id)
		_q.hand = held
	_q.phase = "shop"
	_q.money = r.money
	_q.hands_left = 3
	_q.hands_used = 1
	return _q


func _bench(anoms: Array, ids: Array) -> float:
	var q := _bench_run()
	var t := 0.0
	q.anomalies = anoms
	for h in ids: t += maxf(0.0, Scoring.preview(q, _qc[h]).total.log10v())
	return t / ids.size()


func _measure() -> void:
	boost = {}
	var q := _bench_run()
	q.anomalies = r.anomalies
	for h in TYPES:
		var raw := 0.0
		for k in EXAMPLE[h]: raw += 11 if k == 14 else mini(k, 10)
		boost[h] = maxf(0.0, Scoring.preview(q, _qc[h]).total.log10v()) - _raw(h, raw)


func _raw(h: String, pts: float) -> float:
	var d: Dictionary = Content.hand[h]
	var l: int = r.levels[h] - 1
	return log((d.p + l * d.up[0] + pts) * (d.m + l * d.up[1])) / log(10.0)


## Beste Kartenauswahl je erreichbarer Kombination.
func _options(ids: Array) -> Dictionary:
	var by := {}
	var suits := [[], [], [], []]
	var wild := []
	for id in ids:
		var c: Dictionary = r.cards[id]
		if c.trait == "wild": wild.append(id)
		else:
			if not by.has(c.r): by[c.r] = []
			by[c.r].append(id)
		var s := Poker.suit_of(c)
		for k in 4:
			if s == k or s == Poker.ANY: suits[k].append(id)
	var out := {}
	var ranks: Array = by.keys()
	ranks.sort()
	ranks.reverse()
	if ranks.is_empty(): return {"high": [ids[0]]}
	out["high"] = [by[ranks[0]][0]]
	var pairs := []
	var trips := []
	for k in ranks:
		var n: int = by[k].size() + wild.size()
		if by[k].size() >= 2: pairs.append(k)
		if by[k].size() >= 3: trips.append(k)
		var g: Array = by[k] + wild
		if n >= 2 and not out.has("pair"): out["pair"] = g.slice(0, 2)
		if n >= 3 and not out.has("three"): out["three"] = g.slice(0, 3)
		if n >= 4 and not out.has("four"): out["four"] = g.slice(0, 4)
		if n >= 5 and not out.has("five"): out["five"] = g.slice(0, 5)
	if pairs.size() >= 2: out["two_pair"] = by[pairs[0]].slice(0, 2) + by[pairs[1]].slice(0, 2)
	if not trips.is_empty() and pairs.size() >= 2:
		for k in pairs:
			if k != trips[0]:
				out["full_house"] = by[trips[0]].slice(0, 3) + by[k].slice(0, 2)
				break
	for s in suits:
		if s.size() >= 5:
			var f: Array = s.duplicate()
			f.sort_custom(func(a, b): return _worth(a) > _worth(b))
			out["flush"] = f.slice(0, 5)
	for top in range(14, 4, -1):
		var st := []
		var gaps := 0
		for k in 5:
			var v := top - k
			if v == 1: v = 14
			if by.has(v): st.append(by[v][0])
			else: gaps += 1
		if gaps <= wild.size():
			out["straight"] = st + wild.slice(0, gaps)
			break
	return out


func _worth(id: int) -> float:
	var c: Dictionary = r.cards[id]
	return Poker.points_of(c) + c.bonus + (25 if c.mat != "" else 0) + (15 if c.trait != "" else 0) + (20 if c.seal != "" else 0)


func _estimate(ids: Array) -> float:
	var o := _options(ids)
	var best := 0.0
	for h in o:
		var p := 0.0
		for id in o[h]: p += _worth(id)
		best = maxf(best, _raw(h, p) + boost.get(h, boost.get("four", 0.0)))
	return best


func best_play() -> Dictionary:
	var o := _options(r.hand)
	var cand := []
	for h in o:
		cand.append(o[h])
		if o[h].size() < 5:
			var rest: Array = r.hand.filter(func(i): return not i in o[h])
			rest.sort_custom(func(a, b): return _keep(a) < _keep(b))
			cand.append(o[h] + rest.slice(0, 5 - o[h].size()))
			if o[h].size() < 4: cand.append(o[h] + rest.slice(0, 4 - o[h].size()))
	var best := {}
	var bt := BigNumber.of(-1)
	for ids in cand:
		var t: BigNumber = Scoring.preview(r, r.hand.filter(func(i): return i in ids)).total
		var c := t.cmp(bt)
		if c > 0 or (c == 0 and ids.size() > best.ids.size()):
			bt = t
			best = {"ids": ids, "total": t}
	return best


func _keep(id: int) -> float:
	var c: Dictionary = r.cards[id]
	return _worth(id) + (60 if c.mat == "titanium" else 0) + (12 * r.hand.filter(func(i): return r.cards[i].r == c.r).size())


# ---------------------------------------------------------------- Runde

func _round() -> void:
	for i in range(r.consumables.size() - 1, -1, -1): _use(i)
	if r.phase != "round": return
	var b := best_play()
	if style == "variety": b = _varied(b)
	var need := BigNumber.from_array(r.target).add(BigNumber.from_array(r.score).mulf(-1.0))
	if b.total.gte(need) or r.discards_left <= 0:
		r.play(b.ids)
		return
	var now: float = b.total.log10v()
	var pace := need.log10v() - log(r.hands_left) / log(10.0)
	if now > pace + 0.12:
		r.play(b.ids)
		return
	var d := _best_discard(now)
	if d.is_empty(): r.play(b.ids)
	else: r.discard(d)


## Andere Kombination als zuletzt, wenn sie das nötige Tempo hält.
func _varied(b: Dictionary) -> Dictionary:
	var need := BigNumber.from_array(r.target).add(BigNumber.from_array(r.score).mulf(-1.0)).mulf(1.0 / r.hands_left)
	var o := _options(r.hand)
	var out := b
	var bt := BigNumber.new()
	for h in o:
		if h in r.recent: continue
		var t: BigNumber = Scoring.preview(r, r.hand.filter(func(i): return i in o[h])).total
		if t.gte(need) and t.cmp(bt) > 0:
			bt = t
			out = {"ids": o[h], "total": t}
	return out


func _best_discard(now: float) -> Array:
	var holds := []
	var ranks := {}
	var suits := [[], [], [], []]
	for id in r.hand:
		var c: Dictionary = r.cards[id]
		ranks[c.r] = ranks.get(c.r, []) + [id]
		for s in 4:
			if Poker.suit_of(c) in [s, Poker.ANY]: suits[s].append(id)
	var multi := []
	var top := []
	for k in ranks:
		if ranks[k].size() >= 2: multi.append_array(ranks[k])
		if ranks[k].size() > top.size() or (ranks[k].size() == top.size() and k > r.cards[top[0]].r if not top.is_empty() else true): top = ranks[k]
	if not multi.is_empty(): holds.append(multi)
	holds.append(top)
	for s in suits:
		if s.size() >= 3: holds.append(s.slice(0, 5))
	for t in range(14, 5, -1):
		var st := []
		for k in 5:
			var v := t - k
			if ranks.has(v): st.append(ranks[v][0])
		if st.size() >= 4:
			holds.append(st)
			break
	var pool := r.draw.duplicate()
	var best := []
	var bv := now + 0.04
	for h in holds:
		var junk: Array = r.hand.filter(func(i): return not i in h)
		junk.sort_custom(func(a, b): return _keep(a) < _keep(b))
		junk = junk.slice(0, 5)
		if junk.is_empty(): continue
		var keep: Array = r.hand.filter(func(i): return not i in junk)
		var v := 0.0
		for k in 7:
			var s := keep.duplicate()
			for j in mini(junk.size(), pool.size()):
				var x: int = pool[rnd.below("deck", pool.size())]
				if not x in s: s.append(x)
			v += _estimate(s)
		v /= 7.0
		if v > bv:
			bv = v
			best = junk
	return best


# ---------------------------------------------------------------- Verbrauchskarten

func focus() -> Array:
	if AIM.has(style): return AIM[style]
	var l := TYPES.slice(0, 8)
	l.sort_custom(func(a, b): return r.plays[a] + r.levels[a] * 1.5 > r.plays[b] + r.levels[b] * 1.5)
	return l.slice(0, 2) if r.sector > 1 else ["pair", "two_pair", "flush"]


func _use(i: int) -> void:
	var c: Dictionary = Content.consumables[r.consumables[i]]
	var n: int = c.get("targets", 0)
	if c.op in ["sacrifice", "new_deck", "slot"] and r.sector < 6:
		if r.phase == "shop": Shop.sell_consumable(r, i)
		return
	if c.op in ["extra_hand", "extra_discard"] and r.phase == "shop" and r.stage != 2: return
	if c.op == "null_boss" and (r.stage != 2 or r.phase == "round"): return
	if c.op == "level_all" and r.money > 6: return
	if c.op == "money_double" and r.money < 10: return
	var t := []
	if n > 0:
		var pool := Items.target_pool(r).duplicate()
		var low: bool = c.op in ["destroy", "rank"]
		pool = pool.filter(func(id):
			var k: Dictionary = r.cards[id]
			if c.op == "material": return k.mat == ""
			if c.op == "suit": return k.s != c.v
			if c.op == "trait": return k.trait == ""
			if c.op == "seal": return k.seal == ""
			if c.op == "destroy": return k.mat == ""
			return true)
		if pool.is_empty(): return
		pool.sort_custom(func(a, b): return _worth(a) < _worth(b) if low else _worth(a) > _worth(b))
		t = pool.slice(0, n)
	if Items.can_use(r, i, t) == "": Items.use(r, i, t)
	elif r.phase == "shop" and r.consumables.size() >= r.stat("cons_slots"): Shop.sell_consumable(r, i)


# ---------------------------------------------------------------- Shop

## Vorsprung: erwartete Rundenpunkte gegen das nächste Ziel (Zehnerlogarithmus).
func lead() -> float:
	return _bench(r.anomalies, focus()) + 0.35 - r.target_for(r.sector, r.stage).log10v()


## Zusatzwert, den eine Musterhand nicht zeigt.
func _future(id: String) -> float:
	var d: Dictionary = Content.anomalies[id]
	var v := 0.0
	var left := (8 - r.sector) / 8.0
	for f in d.fx:
		match f["do"]:
			"grow": v += 0.22 * left + 0.05
			"money": v += (0.16 if style == "economy" else 0.09) * left
			"consumable", "random_material", "copy_played": v += 0.10 * left
			"retrigger": v += 0.03
	if not Evolution.rule(id).is_empty() and r.era >= 5: v += 0.07 * left
	if d.get("cat", "") == "cursed": v -= 0.07 + 0.012 * d.get("own_upkeep", 0)
	if d.get("dead_high", false): v -= 0.2
	var p: Dictionary = d.get("passive", {})
	v -= p.get("price", 0) * 0.004 + p.get("boss_target", 0) * 0.002
	v += p.get("hands", 0) * 0.09 + p.get("discards", 0) * 0.05 + p.get("hand_size", 0) * 0.055
	match style:
		"cursed": v += 0.16 if d.get("cat", "") == "cursed" else 0.0
		"legend": v += 0.18 if d.get("cat", "") == "legend" else 0.0
		"destroy": if d.fx.any(func(f): return f["do"] in ["destroy_card", "destroy_played"] or (f.v is Array and f.v.size() > 2 and f.v[2] in ["destroyed", "deck_missing"])): v += 0.14
		"variety": if d.fx.any(func(f): return (f.v is Array and f.v.size() > 2 and f.v[2] in ["unique_hands", "known"]) or f.get("if", []).any(func(c): return c[0] in ["fresh", "diff_hand", "hand_plays_max", "new_type_round"])): v += 0.14
		"fusion":
			for q in Content.fusions:
				if (q.a == id and r.anomalies.any(func(a): return a.id == q.b)) or (q.b == id and r.anomalies.any(func(a): return a.id == q.a)): v += 0.2
	return v


func _value(anoms: Array) -> float:
	var v := _bench(anoms, focus())
	for a in anoms: v += _future(a.id)
	if style == "resonance":
		for i in anoms.size() - 1:
			if Resonance.between(anoms[i].id, anoms[i + 1].id) != "": v += 0.05
	return v


func _shop() -> void:
	for round_ in 6:
		if r.phase != "shop": return
		for i in range(r.consumables.size() - 1, -1, -1): _use(i)
		var l := lead()
		var cap := r.stat("interest_cap") * int(Content.balance.interest_per)
		var reserve := 0
		if style == "economy": reserve = cap if l > 0.0 else (cap / 2 if l > -0.2 else 0)
		else: reserve = cap if l > 0.35 else (cap / 2 if l > 0.1 else 0)
		if r.sector in [7, 8]: reserve = 0
		if style == "legend": reserve = maxi(reserve, 14)
		if _buy_anomaly(reserve, l): continue
		if _buy_rest(reserve, l): continue
		if r.phase != "shop": return
		var c := r.reroll_cost()
		if c == 0 or (r.money - c >= reserve + 7 and (l < 0.25 or r.anomalies.size() < r.slots())):
			Shop.reroll(r)
			continue
		break
	if r.phase != "shop": return
	_workshop(0 if r.sector >= 7 else 8)
	arrange()
	r.leave_shop()


func _buy_anomaly(reserve: int, l: float) -> bool:
	var base := _value(r.anomalies)
	var best := -1
	var bg := 0.035
	var swap := -1
	for i in r.shop_items.size():
		var it: Dictionary = r.shop_items[i]
		if it.kind != "anomaly" or it.sold or (it.get("cursed", false) and "cursed" in without): continue
		var cand := {"uid": -5, "id": it.id, "n": 0.0, "val": 0}
		if r.anomalies.size() < r.slots():
			if r.money < it.price: continue
			var g: float = _place(r.anomalies, cand) - base - 0.006 * it.price
			if r.money - it.price < reserve and g < 0.12: continue
			if g > bg:
				bg = g
				best = i
				swap = -1
		else:
			for k in r.anomalies.size():
				if not r.can_sell(r.anomalies[k]) or r.money + r.sell_value(r.anomalies[k]) < it.price: continue
				var a := r.anomalies.duplicate()
				a.remove_at(k)
				var g: float = _place(a, cand) - base - 0.05 - 0.006 * it.price
				if g > bg:
					bg = g
					best = i
					swap = r.anomalies[k].uid
	if best < 0: return false
	if swap >= 0: Shop.sell_anomaly(r, swap)
	if r.shop_items[best].get("cursed", false): tally.cursed += 1
	if r.shop_items[best].get("legend", false): tally.legend += 1
	if not Shop.buy(r, best).ok: return false
	arrange()
	return true


## Neue Anomalie links oder rechts probieren.
func _place(a: Array, c: Dictionary) -> float:
	return maxf(_value(a + [c]), _value([c] + a) if a.size() > 0 else -9.0)


func arrange() -> void:
	if r.anomalies.size() < 2: return
	var best := _value(r.anomalies)
	for i in r.anomalies.size():
		for j in r.anomalies.size():
			if i == j: continue
			var a := r.anomalies.duplicate()
			var x = a[i]
			a.remove_at(i)
			a.insert(j, x)
			var v := _value(a)
			if v > best + 0.004:
				best = v
				r.anomalies = a


func _buy_rest(reserve: int, l: float) -> bool:
	var f := focus()
	for i in r.shop_items.size():
		var it: Dictionary = r.shop_items[i]
		if it.sold or r.money < it.price: continue
		var spare: int = r.money - it.price
		match it.kind:
			"module":
				if spare >= reserve * (0.4 if it.id in ["slot", "hand", "size"] else 0.8) and r.sector != 8 and Shop.buy(r, i).ok: return true
			"consumable":
				var c: Dictionary = Content.consumables[it.id]
				var want: bool = (c.op == "level" and c.v in f) or c.op in ["material", "seal", "trait", "level_best", "level_all", "null_boss"] \
					or (c.op == "destroy" and style in ["deck", "destroy"]) or (c.op == "anomaly" and r.anomalies.size() < r.slots())
				if want and spare >= reserve * (0.5 if c.op == "level" else 0.9) and Shop.buy(r, i).ok: return true
			"pack":
				var w: float = {"anomaly": 0.6, "evolution": 0.7, "transmutation": 0.9, "cards": 0.9, "paradox": 1.2}.get(it.id, 1.0)
				if style == "deck" and it.id in ["cards", "transmutation"]: w = 0.5
				if it.id == "anomaly" and r.anomalies.size() >= r.slots(): continue
				if spare >= reserve * w + 2 and (l < 0.6 or r.money > 20) and Shop.buy(r, i).ok: return true
	return false


func _pack() -> void:
	var o: Array = r.pack.options
	var best := -1
	var bv := 0.0
	var drop := -1
	var sell := -1
	for i in o.size():
		var v := 0.0
		drop = -1
		match o[i].kind:
			"anomaly":
				if r.pack.id == "legend" and r.anomalies.size() >= r.slots():
					# Für die Signal-Kapsel notfalls die schwächste verkaufen
					var base := _value(r.anomalies)
					for a in r.anomalies:
						if not r.can_sell(a): continue
						var rest: Array = r.anomalies.filter(func(x): return x != a)
						var g := _place(rest, {"uid": -5, "id": o[i].id, "n": 0.0, "val": 0}) - base
						if g > maxf(v, 0.02):
							v = g
							drop = a.uid
				elif r.anomalies.size() < r.slots(): v = _place(r.anomalies, {"uid": -5, "id": o[i].id, "n": 0.0, "val": 0}) - _value(r.anomalies)
			"card":
				var c: Dictionary = o[i].card
				v = (3.0 if c.mat != "" else 0.0) + (2.0 if c.trait != "" else 0.0) + (2.0 if c.seal != "" else 0.0) + c.r * 0.05
			"consumable":
				var c: Dictionary = Content.consumables[o[i].id]
				v = 1.0 + (r.plays[c.v] + 4.0 * r.levels[c.v] if c.op == "level" else 0.0)
				if c.op in ["material", "seal"]: v += 1.0
		if v > bv:
			bv = v
			best = i
			sell = drop
	if sell >= 0: Shop.sell_anomaly(r, sell)
	if best >= 0 and r.pack.id == "legend": tally.legend += 1
	if best < 0 or not Shop.pick(r, best).ok: Shop.skip_pack(r)
