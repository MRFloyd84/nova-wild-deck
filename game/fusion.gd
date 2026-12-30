class_name Fusion
extends RefCounted
## Zwei Anomalien werden nach festem Rezept zu einer neuen. Nur in der Werkstatt, nur auf ausdrücklichen Wunsch.


## Entwickelte Formen zählen in Rezepten wie ihre Grundform.
static func base(id: String) -> String:
	return Content.anomalies[id].get("base", id)


static func recipe(a: String, b: String) -> Dictionary:
	for r in Content.fusions:
		if (base(a) == r.a and base(b) == r.b) or (base(a) == r.b and base(b) == r.a):
			return r
	return {}


## Rezepte, deren Zutaten der Spieler gerade besitzt: [{recipe, a, b, price}]
static func available(run: RunState) -> Array:
	var out := []
	for r in Content.fusions:
		var a := _find(run, r.a)
		var b := _find(run, r.b)
		if not a.is_empty() and not b.is_empty():
			out.append({"recipe": r, "a": a, "b": b, "price": Shop.price(run, r.cost)})
	return out


static func _find(run: RunState, id: String) -> Dictionary:
	for a in run.anomalies:
		if base(a.id) == id: return a
	return {}


## Wachstum, das die neue Anomalie übernimmt. Eine entwickelte Zutat bringt einen kleinen Vorsprung.
static func inherited(r: Dictionary, a: Dictionary, b: Dictionary) -> float:
	var n := 0.0
	n += float(a.n) * r.keep[0] + float(b.n) * r.keep[1]
	if Content.anomalies[r.id].fx.any(func(f): return f["do"] == "grow" and f.v > 0):
		var step := 0.0
		for f in Content.anomalies[r.id].fx:
			if f["do"] == "grow": step = maxf(step, f.v)
		for q in [a, b]:
			if Content.anomalies[q.id].get("cat", "") == "evolved": n += step * 2.0
	return minf(n, 45.0)


static func fuse(run: RunState, id: String) -> Dictionary:
	if run.phase != "shop" or not run.workshop.get("open", false) or run.workshop.get("fused", false):
		return RunState.fail()
	for o in available(run):
		if o.recipe.id != id: continue
		if run.money < o.price: return RunState.fail("money")
		run.money -= o.price
		var at := mini(run.anomaly_index(o.a.uid), run.anomaly_index(o.b.uid))
		var n := inherited(o.recipe, o.a, o.b)
		run.anomalies.erase(o.a)
		run.anomalies.erase(o.b)
		var made := run.make_anomaly(id)
		made.n = n
		made.val = int(o.a.val) + int(o.b.val)
		run.anomalies.insert(at, made)
		run.workshop["fused"] = true
		run.stats["fused"] = run.stats.get("fused", []) + [id]
		return {"ok": true, "events": [], "uid": made.uid, "id": id}
	return RunState.fail()
