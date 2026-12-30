class_name Bot
extends RefCounted
## Automatische Spieler für Simulation und Tests.
## Strategien: random, score, economy, mult, resonance


static func run_one(strategy: String, deck: String, seed_text: String, max_rounds := 24) -> RunState:
	var r := RunState.create(deck, seed_text)
	r.quiet = true
	var rnd := SeedRng.new()
	rnd.setup("bot" + seed_text)
	var guard := 0
	while guard < 3000 and not r.phase in ["won", "lost"]:
		guard += 1
		match r.phase:
			"briefing":
				if (r.sector - 1) * 3 + r.stage >= max_rounds:
					break
				r.start_round()
			"round": _round(r, strategy, rnd)
			"reward": r.collect_reward()
			"event":
				if not r.event.done:
					var o: Array = Content.event[r.event.id].opts
					var i := rnd.below("event", o.size())
					Events.choose(r, i if Events.blocked(r, o[i]) == "" else o.size() - 1)
				Events.leave(r)
			"shop": _shop(r, strategy, rnd)
			"pack": _pack(r, strategy, rnd)
	assert(guard < 3000)
	return r


static func combos(hand: Array) -> Array:
	var out := []
	var n := hand.size()
	for mask in range(1, 1 << n):
		var k := 0
		var x := mask
		while x:
			x &= x - 1
			k += 1
			if k > 5: break
		if k > 5: continue
		var a := []
		for i in n:
			if mask & (1 << i): a.append(hand[i])
		out.append(a)
	return out


## Beste Auswahl: grob nach Basiswert sortiert, die besten Kandidaten exakt gewertet.
static func best_play(r: RunState) -> Dictionary:
	var cand := []
	for ids in combos(r.hand):
		var cs := []
		for id in ids:
			cs.append(r.cards[id])
		var e := Poker.evaluate(cs)
		var h: Dictionary = Content.hand[e.id]
		var l: int = r.levels[e.id]
		var p: float = h.p + (l - 1) * h.up[0]
		for i in e.idx:
			p += Poker.points_of(cs[i]) + (30 if cs[i].mat + cs[i].trait + cs[i].seal != "" else 0)
		cand.append([p * (h.m + (l - 1) * h.up[1]) - 0.01 * absf(ids.size() - e.idx.size()), ids])
	cand.sort_custom(func(a, b): return a[0] > b[0])
	var best := {}
	var bt := BigNumber.of(-1)
	var base := r.to_dict()
	for i in mini(5, cand.size()):
		var q := RunState.from_dict(base)
		q.preview = true
		var t: BigNumber = q.play(cand[i][1]).total
		if t.cmp(bt) > 0:
			bt = t
			best = {"ids": cand[i][1], "total": t}
	return best


static func _round(r: RunState, st: String, rnd: SeedRng) -> void:
	for i in range(r.consumables.size() - 1, -1, -1):
		_use(r, i, st, rnd)
	if r.phase != "round": return
	if st == "random":
		var n := 1 + rnd.below("effect", 5)
		var h := r.hand.duplicate()
		rnd.shuffle("effect", h)
		if r.discards_left > 0 and rnd.unit("effect") < 0.4:
			r.discard(h.slice(0, n))
		else:
			r.play(h.slice(0, n))
		return
	var b := best_play(r)
	var need := BigNumber.from_array(r.target).add(BigNumber.from_array(r.score).mulf(-1.0))
	var pace := need.copy().mulf(1.0 / r.hands_left)
	if r.discards_left > 0 and b.total.cmp(need) < 0 and b.total.cmp(pace.mulf(1.15)) < 0:
		var d := _junk(r, b.ids)
		if not d.is_empty():
			r.discard(d)
			return
	r.play(b.ids)


## Abwurf: hält Mehrfachkarten oder die längste Farbe, wirft den Rest.
static func _junk(r: RunState, _best: Array) -> Array:
	var ranks := {}
	var suits := {}
	for id in r.hand:
		var c: Dictionary = r.cards[id]
		ranks[c.r] = ranks.get(c.r, 0) + 1
		suits[c.s] = suits.get(c.s, 0) + 1
	var top := 0
	for s in suits:
		if suits[s] > suits.get(top, 0): top = s
	var by_suit: bool = suits.get(top, 0) >= 4
	var d := []
	for id in r.hand:
		var c: Dictionary = r.cards[id]
		if c.mat != "" or c.trait == "wild": continue
		if (by_suit and c.s != top) or (not by_suit and ranks[c.r] < 2):
			d.append(id)
	d.sort_custom(func(a, b): return r.cards[a].r < r.cards[b].r)
	return d.slice(0, 5)


static func _use(r: RunState, i: int, st: String, rnd: SeedRng) -> void:
	var c: Dictionary = Content.consumables[r.consumables[i]]
	if c.kind == "paradox" and st != "random" and not c.op in ["null_boss", "converge", "level_all"]:
		Shop.sell_consumable(r, i)
		return
	var n: int = c.get("targets", 0)
	var pool := Items.target_pool(r).duplicate()
	var t := []
	if n > 0:
		if pool.is_empty(): return
		if st == "random":
			rnd.shuffle("effect", pool)
		else:
			var low: bool = c.op in ["destroy", "suit", "rank"]
			pool.sort_custom(func(a, b): return r.cards[a].r < r.cards[b].r if low else r.cards[a].r > r.cards[b].r)
			pool = pool.filter(func(id): return r.cards[id].mat == "" or c.op != "material")
		t = pool.slice(0, n)
	if Items.can_use(r, i, t) == "":
		Items.use(r, i, t)
	elif r.phase == "shop" and r.consumables.size() >= r.stat("cons_slots"):
		Shop.sell_consumable(r, i)


static func worth(r: RunState, id: String, st: String) -> float:
	var d: Dictionary = Content.anomalies[id]
	var w: float = 1.0 + d.r * 1.2
	for f in d.fx:
		if f["do"] == "xmult": w += 2.5 if r.sector > 2 else 1.0
		if f["do"] == "mult": w += 1.5 if st != "mult" else 3.0
		if f["do"] == "money": w += (2.5 if st == "economy" else 0.7) if r.sector < 5 else 0.0
		if f["do"] == "points": w += 1.0 if r.sector < 4 else 0.3
	if st == "resonance":
		for a in r.anomalies:
			if Resonance.between(a.id, id) != "":
				w += 2.0
				break
	return w


static func _shop(r: RunState, st: String, rnd: SeedRng) -> void:
	for i in range(r.consumables.size() - 1, -1, -1):
		_use(r, i, st, rnd)
	var reserve := 0
	if st == "economy": reserve = 20
	elif r.sector > 1 and st != "random": reserve = 5
	for pass_n in 3:
		for i in r.shop_items.size():
			var it: Dictionary = r.shop_items[i]
			if it.sold: continue
			if st == "random":
				if rnd.unit("effect") < 0.5 and Shop.buy(r, i).ok and r.phase == "pack": return
				continue
			if it.kind == "anomaly":
				if r.anomalies.size() >= r.slots():
					var worst := -1
					var ww := worth(r, it.id, st) - 0.8
					for a in r.anomalies:
						var w: float = worth(r, a.id, st) + a.n * 0.2
						if w < ww:
							ww = w
							worst = a.uid
					if worst >= 0 and r.money + 2 >= it.price:
						Shop.sell_anomaly(r, worst)
				Shop.buy(r, i)
			elif r.money - it.price >= reserve:
				if it.kind == "consumable" and Content.consumables[it.id].kind in ["paradox"]: continue
				if Shop.buy(r, i).ok and r.phase == "pack": return
		for i in range(r.consumables.size() - 1, -1, -1):
			_use(r, i, st, rnd)
		if st == "random" or r.money - r.reroll_cost() < reserve + 6: break
		Shop.reroll(r)
	if st != "random": _arrange(r, st == "resonance")
	r.leave_shop()


## Multiplikative Anomalien nach rechts; Resonanzstrategie sucht zusätzlich die beste Reihenfolge.
static func _arrange(r: RunState, resonance: bool) -> void:
	var key := func(a) -> int:
		for f in Content.anomalies[a.id].fx:
			if f["do"] == "xmult" and f.on == "hand": return 1
		return 0
	var g := [[], []]
	for a in r.anomalies: g[key.call(a)].append(a)
	r.anomalies = g[0] + g[1]
	if not resonance:
		return
	for i in r.anomalies.size():
		for j in r.anomalies.size():
			var n := Resonance.links(r).count("")
			var keep := r.anomalies.duplicate()
			r.move_anomaly(i, j)
			if Resonance.links(r).count("") >= n:
				r.anomalies = keep


static func _pack(r: RunState, st: String, rnd: SeedRng) -> void:
	var o: Array = r.pack.options
	var order := range(o.size())
	if st != "random":
		order.sort_custom(func(a, b): return _opt(r, o[a], st) > _opt(r, o[b], st))
	for i in order:
		if Shop.pick(r, i).ok: return
	Shop.skip_pack(r)


static func _opt(r: RunState, o: Dictionary, st: String) -> float:
	match o.kind:
		"anomaly": return worth(r, o.id, st)
		"card": return (3 if o.card.mat != "" else 0) + (2 if o.card.trait != "" else 0) + o.card.r * 0.1
	var c: Dictionary = Content.consumables[o.id]
	if c.op == "level": return 1.0 + r.plays[c.v]
	return 1.0
