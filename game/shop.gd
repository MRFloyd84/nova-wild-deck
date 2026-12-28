class_name Shop
extends RefCounted
## Angebot, Käufe, Verkäufe und Kapseln.


static func random_anomaly(run: RunState, stream: String, taken: Array) -> String:
	var rare := 1 + run.stat("rare")
	var w := []
	for i in Content.shop.rarities.size():
		w.append(float(Content.shop.rarities[i].w) * (rare if i >= 2 else 1))
	for attempt in 8:
		var r := run.rng.weighted(stream, w)
		var pool := []
		for id in Content.anomaly_order:
			if Content.anomalies[id].r == r and not id in taken:
				pool.append(id)
		if not pool.is_empty():
			return run.rng.pick(stream, pool)
	return ""


static func random_consumable(run: RunState, stream: String, kind := "", taken := []) -> String:
	if kind == "":
		var kinds: Array = Content.shop.consumable_weights.keys()
		kind = kinds[run.rng.weighted(stream, Content.shop.consumable_weights.values())]
	var ids := []
	var w := []
	for id in Content.consumables:
		var c: Dictionary = Content.consumables[id]
		if c.kind != kind or id in taken:
			continue
		if c.get("secret", false) and run.plays[c.v] == 0:
			continue
		ids.append(id)
		w.append(0.4 if c.get("rare", false) else 1.0)
	return "" if ids.is_empty() else ids[run.rng.weighted(stream, w)]


static func owned_ids(run: RunState) -> Array:
	var t := []
	for a in run.anomalies:
		t.append(a.id)
	for i in run.shop_items:
		if i.kind == "anomaly":
			t.append(i.id)
	return t


static func _anomaly_item(run: RunState) -> Dictionary:
	var id := random_anomaly(run, "shop", owned_ids(run))
	if id == "":
		return {}
	return {"kind": "anomaly", "id": id, "price": Content.shop.rarities[Content.anomalies[id].r].price, "sold": false}


static func _consumable_item(run: RunState) -> Dictionary:
	var taken := run.consumables.duplicate()
	for i in run.shop_items:
		taken.append(i.id)
	var id := random_consumable(run, "shop", "", taken)
	if id == "":
		return {}
	return {"kind": "consumable", "id": id, "price": Content.consumables[id].price, "sold": false}


static func stock(run: RunState, full: bool) -> void:
	var keep := []
	if not full:
		for i in run.shop_items:
			if i.kind in ["pack", "module"]:
				keep.append(i)
	run.shop_items = []
	run.shop_items.append(_anomaly_item(run))
	run.shop_items.append(_anomaly_item(run) if run.rng.unit("shop") < 0.75 else _consumable_item(run))
	for i in 1 + run.stat("shop"):
		run.shop_items.append(_consumable_item(run) if run.rng.unit("shop") < 0.65 else _anomaly_item(run))
	if full:
		var w := []
		for p in Content.shop.packs:
			w.append(p.w)
		for i in 2:
			var p: Dictionary = Content.shop.packs[run.rng.weighted("shop", w)]
			run.shop_items.append({"kind": "pack", "id": p.id, "price": p.price, "sold": false})
		if run.module_offer != "":
			run.shop_items.append({"kind": "module", "id": run.module_offer,
				"price": Content.modules[run.module_offer].price, "sold": false})
	else:
		run.shop_items.append_array(keep)
	run.shop_items = run.shop_items.filter(func(i): return not i.is_empty())


static func can_buy(run: RunState, i: int) -> String:
	if run.phase != "shop" or i < 0 or i >= run.shop_items.size() or run.shop_items[i].sold:
		return "invalid"
	var it: Dictionary = run.shop_items[i]
	if run.money < it.price:
		return "money"
	if it.kind == "anomaly" and run.anomalies.size() >= run.slots():
		return "slots"
	if it.kind == "consumable" and run.consumables.size() >= run.stat("cons_slots"):
		return "slots"
	return ""


static func buy(run: RunState, i: int) -> Dictionary:
	var why := can_buy(run, i)
	if why != "":
		return RunState.fail(why)
	var it: Dictionary = run.shop_items[i]
	run.money -= it.price
	it.sold = true
	match it.kind:
		"anomaly": run.gain_anomaly(it.id)
		"consumable": run.gain_consumable(it.id)
		"module":
			run.modules.append(it.id)
			run.module_offer = ""
		"pack": _open(run, it.id)
	return {"ok": true, "events": Scoring.fire(run, "item_bought")}


static func reroll(run: RunState) -> Dictionary:
	if run.phase != "shop":
		return RunState.fail()
	var c := run.reroll_cost()
	if run.money < c:
		return RunState.fail("money")
	run.money -= c
	run.rerolls += 1
	stock(run, false)
	return {"ok": true, "events": []}


static func sell_anomaly(run: RunState, uid: int) -> Dictionary:
	var i := run.anomaly_index(uid)
	if i < 0 or run.phase in ["won", "lost"]:
		return RunState.fail()
	var v := run.sell_value(run.anomalies[i])
	run.anomalies.remove_at(i)
	run.earn(v)
	return {"ok": true, "events": Scoring.fire(run, "item_sold"), "value": v}


static func sell_consumable(run: RunState, i: int) -> Dictionary:
	if i < 0 or i >= run.consumables.size() or run.phase in ["won", "lost"]:
		return RunState.fail()
	var v := maxi(1, int(Content.consumables[run.consumables[i]].price) / 2)
	run.consumables.remove_at(i)
	run.earn(v)
	return {"ok": true, "events": [], "value": v}


# ---------------------------------------------------------------- Kapseln

static func _open(run: RunState, id: String) -> void:
	var o := []
	var taken := owned_ids(run)
	var tc := run.consumables.duplicate()
	for k in Content.packs[id].n:
		match id:
			"anomaly":
				var a := random_anomaly(run, "pack", taken)
				if a != "":
					taken.append(a)
					o.append({"kind": "anomaly", "id": a})
			"cards":
				var c := {"id": -1 - k, "r": run.rng.below("pack", 13) + 2, "s": run.rng.below("pack", 4), "mat": "",
					"trait": "", "seal": "", "bonus": 0, "wear": 0, "guard": 0}
				var roll := run.rng.unit("pack")
				if roll < 0.55:
					c.mat = run.random_mod("material", "pack")
				if roll > 0.4 and roll < 0.85:
					c.trait = run.random_mod("trait", "pack")
				if roll > 0.8:
					c.seal = run.random_mod("seal", "pack")
				if c.trait == "anchored":
					c.guard = 3
				o.append({"kind": "card", "card": c})
			_:
				var x := random_consumable(run, "pack", id, tc)
				if x != "":
					tc.append(x)
					o.append({"kind": "consumable", "id": x})
	run.pack = {"id": id, "options": o}
	run.phase = "pack"


static func pick(run: RunState, i: int) -> Dictionary:
	if run.phase != "pack" or i < 0 or i >= run.pack.options.size():
		return RunState.fail()
	var o: Dictionary = run.pack.options[i]
	var ev := []
	match o.kind:
		"anomaly":
			if not run.gain_anomaly(o.id):
				return RunState.fail("slots")
		"card":
			var c: Dictionary = o.card
			var n := run.add_card(c.r, c.s, c.mat, c.trait, c.seal)
			ev.append({"k": "newcard", "card": n.id})
		"consumable":
			if run.pack.id == "evolution":
				Items.level_up(run, Content.consumables[o.id].v, 1)
				ev = Scoring.fire(run, "consumable", "evolution")
			elif not run.gain_consumable(o.id):
				return RunState.fail("slots")
	run.pack = {}
	run.phase = "shop"
	return {"ok": true, "events": ev}


static func skip_pack(run: RunState) -> Dictionary:
	if run.phase != "pack":
		return RunState.fail()
	run.pack = {}
	run.phase = "shop"
	return {"ok": true, "events": []}
