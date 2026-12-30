class_name Items
extends RefCounted
## Einsatz von Verbrauchskarten.


static func level_up(run: RunState, hand_id: String, n: int) -> void:
	run.levels[hand_id] += n


## Karten, die gerade als Ziel wählbar sind.
static func target_pool(run: RunState) -> Array:
	return run.hand if run.phase == "round" else run.probe


static func can_use(run: RunState, i: int, targets: Array) -> String:
	if i < 0 or i >= run.consumables.size() or not run.phase in ["round", "shop"]:
		return "invalid"
	var c: Dictionary = Content.consumables[run.consumables[i]]
	var n: int = c.get("targets", 0)
	if n > 0:
		if targets.is_empty() or targets.size() > n:
			return "targets"
		var seen := {}
		for t in targets:
			if not t in target_pool(run) or seen.has(t):
				return "invalid"
			seen[t] = true
	match c.op:
		"anomaly":
			if run.anomalies.size() >= run.slots():
				return "slots"
		"sacrifice":
			if run.anomalies.is_empty():
				return "no_anomaly"
		"level_best":
			if run.most_played() == "":
				return "no_hand"
		"null_boss":
			if run.boss_null:
				return "no_boss"
			if run.phase == "round" and run.stage == 2 and (run.has_rule("hands") or run.has_rule("collapse")):
				return "too_late"
		"duplicate":
			if run.sealed(): return "sealed"
		"destroy":
			if run.cards.size() - targets.size() < 10:
				return "deck_small"
	return ""


static func use(run: RunState, i: int, targets := []) -> Dictionary:
	var why := can_use(run, i, targets)
	if why != "":
		return RunState.fail(why)
	var id: String = run.consumables[i]
	var c: Dictionary = Content.consumables[id]
	run.consumables.remove_at(i)
	var ev := []
	var changed := targets.duplicate()
	match c.op:
		"level":
			level_up(run, c.v, 1)
		"material":
			for t in targets:
				run.cards[t].mat = c.v
				run.cards[t].wear = 0
		"rank":
			for t in targets:
				var r: int = run.cards[t].r + int(c.v)
				run.cards[t].r = 2 if r > 14 else (14 if r < 2 else r)
		"suit":
			for t in targets:
				run.cards[t].s = int(c.v)
		"duplicate":
			var o: Dictionary = run.cards[targets[0]]
			var n := run.add_card(o.r, o.s, o.mat, o.trait, o.seal)
			n.bonus = o.bonus
			if run.phase == "round":
				run.hand.append(n.id)
			changed = [n.id]
			ev.append({"k": "newcard", "card": n.id})
		"destroy":
			ev = Scoring.destroy(run, targets)
		"trait":
			var o: Dictionary = run.cards[targets[0]]
			o.trait = run.random_mod("trait", "effect") if c.v == "?" else c.v
			o.guard = 3 if o.trait == "anchored" else 0
		"seal":
			run.cards[targets[0]].seal = c.v
		"money_double":
			run.earn(mini(run.money, int(c.v)))
		"anomaly":
			var a := Shop.random_anomaly(run, "effect", Shop.owned_ids(run))
			if a != "":
				run.gain_anomaly(a)
		"mutate_deck":
			changed = _pick_cards(run, int(c.v))
			for t in changed:
				run.cards[t].mat = run.random_mod("material", "effect")
				run.cards[t].wear = 0
		"extra_hand":
			if run.phase == "round":
				run.hands_left += int(c.v)
			else:
				run.bonus_hands += int(c.v)
		"extra_discard":
			if run.phase == "round":
				run.discards_left += int(c.v)
			else:
				run.bonus_discards += int(c.v)
		"restore":
			for k in mini(int(c.v), run.graveyard.size()):
				var o: Dictionary = run.graveyard.pop_back()
				o.wear = 0
				run.cards[o.id] = o
				if run.phase == "round":
					run.draw.push_front(o.id)
			run.earn(4)
		"level_best":
			level_up(run, run.most_played(), int(c.v))
		"sacrifice":
			var a: Dictionary = run.rng.pick("effect", run.anomalies)
			run.lose_anomaly(a)
			run.global_x = minf(run.global_x * float(c.v), 1e12)
			ev.append({"k": "decay", "id": a.id})
		"new_deck":
			_new_deck(run, int(c.v))
		"converge":
			changed = _pick_cards(run, int(c.v))
			var s := run.rng.below("effect", 4)
			for t in changed:
				run.cards[t].s = s
		"null_boss":
			run.boss_null = true
			run.stasis_uid = -1
			run.hidden = []
		"level_all":
			for h in run.levels:
				level_up(run, h, 1)
			run.money = 0
		"slot":
			run.extra["slots"] = run.extra.get("slots", 0) + 1
			run.extra["hand_size"] = run.extra.get("hand_size", 0) - 1
		_:
			push_error("Unbekannte Verbrauchskarte: " + id)
	run.apply_sort()
	ev.append_array(Scoring.fire(run, "consumable", c.kind))
	return {"ok": true, "events": ev, "id": id, "changed": changed}


static func _pick_cards(run: RunState, n: int) -> Array:
	var ids: Array = run.cards.keys()
	run.rng.shuffle("effect", ids)
	return ids.slice(0, n)


static func _new_deck(run: RunState, mats: int) -> void:
	var hand_n := run.hand.size()
	run.cards = {}
	run.graveyard = []
	run.draw = []
	run.hand = []
	run.discard_pile = []
	run.glitch = {}
	run.temp = {}
	for i in (28 if run.sealed() else 52):
		run.add_card(run.rng.below("effect", 13) + 2, run.rng.below("effect", 4),
			run.random_mod("material", "effect") if i < mats else "")
	if run.phase == "round":
		run.draw = run.cards.keys()
		run.rng.shuffle("deck", run.draw)
		for i in hand_n:
			run.hand.append(run.draw.pop_back())
	else:
		run.new_probe()
