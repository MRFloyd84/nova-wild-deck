class_name Events
extends RefCounted
## Ereignisse zwischen zwei Herausforderungen. Daten in data/events.json, alle Zufälle aus dem Strom "event".

const CHANCE := 0.07


static func pool(run: RunState, rare: bool) -> Array:
	return Content.events.filter(func(e): return run.sector >= e.min and not e.id in run.seen_events and (not rare or e.risk > 0))


static func roll(run: RunState, stream: String, rare := false) -> String:
	var p := pool(run, rare)
	if p.is_empty(): p = Content.events.filter(func(e): return run.sector >= e.min)
	return run.rng.pick(stream, p).id


static func start(run: RunState, id: String) -> void:
	run.event = {"id": id, "done": false, "log": [], "pick": -1}
	run.seen_events.append(id)
	run.phase = "event"


## Leerer Text, wenn die Option wählbar ist, sonst der Grund.
static func blocked(run: RunState, o: Dictionary) -> String:
	for n in o.get("need", []):
		match n[0]:
			"money": if run.money < n[1]: return "money"
			"slot": if run.anomalies.size() >= run.slots(): return "slots"
			"cons_slot": if run.consumables.size() >= run.stat("cons_slots"): return "slots"
			"cons_slots": if run.stat("cons_slots") < n[1]: return "slots"
			"anomaly": if run.anomalies.size() < n[1]: return "no_anomaly"
			"cards": if run.cards.size() < n[1]: return "deck_small"
			"graveyard": if run.graveyard.is_empty(): return "no_grave"
			"evolvable": if not run.anomalies.any(func(a): return not Evolution.rule(a.id).is_empty()): return "no_evolve"
			"damaged": if not run.cards.values().any(func(c): return c.trait == "burned" or c.wear > 0): return "no_damage"
	return ""


static func choose(run: RunState, i: int) -> Dictionary:
	if run.phase != "event" or run.event.done: return RunState.fail()
	var opts: Array = Content.event[run.event.id].opts
	if i < 0 or i >= opts.size(): return RunState.fail()
	var why := blocked(run, opts[i])
	if why != "": return RunState.fail(why)
	run.event.done = true
	run.event.pick = i
	run.event.log = []
	_run(run, opts[i].ops, run.event.log)
	return {"ok": true, "events": [], "log": run.event.log}


static func leave(run: RunState) -> Dictionary:
	if run.phase != "event" or not run.event.done: return RunState.fail()
	run.event = {}
	run._enter_shop()
	return {"ok": true, "events": []}


static func _cards(run: RunState, ok: Callable) -> Array:
	var ids: Array = run.cards.keys().filter(func(i): return ok.call(run.cards[i]))
	run.rng.shuffle("event", ids)
	return ids


## Kartenwert fürs Sortieren: Modifikationen zählen mehr als der Rang.
static func worth(c: Dictionary) -> float:
	return c.r + c.bonus * 0.2 + (20 if c.mat != "" else 0) + (15 if c.seal != "" else 0) + (12 if not c.trait in ["", "burned"] else 0)


static func _run(run: RunState, ops: Array, log: Array) -> void:
	for o in ops:
		match o[0]:
			"money":
				run.earn(o[1])
				log.append(["money", o[1]])
			"money_pct":
				var n := -ceili(run.money * -o[1] / 100.0)
				run.earn(n)
				log.append(["money", n])
			"if": _run(run, o[3] if run.rng.below("event", o[2]) < o[1] else o[4], log)
			"anomaly":
				var ids: Array = Content.anomaly_order.filter(func(a): return Content.anomalies[a].r >= o[1] and Content.anomalies[a].r <= o[2] and not a in Shop.owned_ids(run))
				_gain(run, ids, log)
			"cursed": _gain(run, Content.special.cursed.filter(func(a): return not a in Shop.owned_ids(run)), log)
			"trade":
				var low: Dictionary = run.anomalies[0]
				for a in run.anomalies:
					if run.sell_value(a) < run.sell_value(low): low = a
				var r := mini(3, int(Content.anomalies[low.id].r) + 1)
				var ids: Array = Content.anomaly_order.filter(func(a): return Content.anomalies[a].r == r and not a in Shop.owned_ids(run))
				run.lose_anomaly(low)
				log.append(["lost", low.id])
				_gain(run, ids, log)
			"lose":
				var a: Dictionary = run.rng.pick("event", run.anomalies)
				run.lose_anomaly(a)
				log.append(["lost", a.id])
			"cons":
				for k in o[2]:
					var id := Shop.random_consumable(run, "event", o[1], run.consumables)
					if id != "" and run.gain_consumable(id): log.append(["cons", id])
					else: log.append(["full"])
			"mod":
				for id in _cards(run, func(c): return c[{"material": "mat"}.get(o[1], o[1])] == "").slice(0, o[2]):
					apply_mod(run.cards[id], o[1], run.random_mod(o[1], "event"))
					log.append(["card", id])
			"mat":
				for id in _cards(run, func(c): return c.mat == "").slice(0, o[2]):
					apply_mod(run.cards[id], "material", o[1])
					log.append(["card", id])
			"burn":
				for id in _cards(run, func(c): return c.trait == "").slice(0, o[1]):
					run.cards[id].trait = "burned"
					log.append(["card", id])
			"destroy":
				var ids: Array = _cards(run, func(_c): return true)
				if o[2] == "low": ids.sort_custom(func(a, b): return worth(run.cards[a]) * 1000 + a < worth(run.cards[b]) * 1000 + b)
				for id in ids.slice(0, o[1]):
					var c: Dictionary = run.cards[id]
					if run.destroy_card(id): log.append(["gone", c.r, c.s])
			"copy":
				var ids: Array = run.cards.keys()
				ids.sort_custom(func(a, b): return worth(run.cards[a]) * 1000 + a > worth(run.cards[b]) * 1000 + b)
				for k in o[1]:
					var c: Dictionary = run.cards[ids[0]]
					var n := run.add_card(c.r, c.s, c.mat, c.trait, c.seal)
					n.bonus = c.bonus
					log.append(["card", n.id])
			"restore":
				for k in mini(o[1], run.graveyard.size()):
					var c: Dictionary = run.graveyard.pop_back()
					c.wear = 0
					run.cards[c.id] = c
					log.append(["card", c.id])
			"level":
				var h := run.most_played()
				if o[1] == "random" or h == "": h = run.rng.pick("event", Content.hands.slice(0, 8)).id
				if o[1] == "rare":
					h = "pair"
					for q in Content.hands.slice(1, 8):
						if run.plays[q.id] < run.plays[h]: h = q.id
				Items.level_up(run, h, o[2])
				log.append(["level", h, run.levels[h]])
			"evolve":
				for a in run.anomalies:
					if Evolution.push(a, o[1]): log.append(["evolve", a.id])
			"next_target": run.next_target *= o[1]
			"next_hands": run.bonus_hands += o[1]
			"next_discards": run.bonus_discards += o[1]
			"extra": run.extra[o[1]] = run.extra.get(o[1], 0) + o[2]
			"discount": run.next_discount = minf(run.next_discount, o[1])
			"global":
				run.global_x = minf(run.global_x * o[1], 1e12)
				log.append(["global", run.global_x])
			"cleanse":
				for id in run.cards:
					var c: Dictionary = run.cards[id]
					if c.trait == "burned" or c.wear > 0:
						if c.trait == "burned": c.trait = ""
						c.wear = 0
						log.append(["card", id])
			"unlock": log.append(["unlock", o[1], o[2]])
			_: push_error("Unbekannte Ereigniswirkung: " + str(o))


static func _gain(run: RunState, ids: Array, log: Array) -> void:
	if ids.is_empty() or run.anomalies.size() >= run.slots():
		log.append(["full"])
		return
	var id: String = run.rng.pick("event", ids)
	run.gain_anomaly(id)
	log.append(["got", id])


static func apply_mod(c: Dictionary, kind: String, id: String) -> void:
	match kind:
		"material":
			c.mat = id
			c.wear = 0
		"trait":
			c.trait = id
			c.guard = 3 if id == "anchored" else 0
		"seal": c.seal = id
