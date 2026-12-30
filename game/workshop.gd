class_name Workshop
extends RefCounted
## THE WORKSHOP: gelegentliche Werkstatt neben dem Shop. Drei Arbeiten und eine Fusion je Besuch.

const JOBS := 3
const COST := {"boost": 9, "remod": 5, "cleanse": 4}
const RARE := [["seal", "quantum", 11], ["seal", "time", 12], ["seal", "gravity", 8], ["material", "holo", 9], ["material", "titanium", 10], ["trait", "resonant", 10], ["trait", "wild", 12], ["trait", "evolving", 9]]


## Nach einem Boss oft, sonst selten. Eigener Zufallsstrom.
static func roll(run: RunState) -> void:
	run.workshop = {}
	if run.era < 5: return
	var u := run.rng.unit("workshop")
	if u > (0.4 if run.stage == 0 else 0.12): return
	var o := RARE.duplicate()
	run.rng.shuffle("workshop", o)
	run.workshop = {"open": true, "left": JOBS, "fused": false, "offers": o.slice(0, 3).map(func(x): return {"kind": x[0], "id": x[1], "price": Shop.price(run, x[2]), "sold": false})}


static func cost(run: RunState, job: String) -> int:
	return Shop.price(run, COST[job])


static func _ready(run: RunState) -> bool:
	return run.phase == "shop" and run.workshop.get("open", false) and run.workshop.left > 0


## Was "Verbessern" bei dieser Anomalie bewirkt: "evo", "grow" oder "".
static func boost_kind(a: Dictionary) -> String:
	var r := Evolution.rule(a.id)
	if not r.is_empty(): return "evo" if Evolution.progress(a) < r.n else ""
	return "grow" if grow_step(a.id) > 0.0 else ""


static func grow_step(id: String) -> float:
	var s := 0.0
	for f in Content.anomalies[id].fx:
		if f["do"] == "grow": s = maxf(s, f.v)
	return s


static func can(run: RunState, job: String, target: int) -> String:
	if not _ready(run): return "invalid"
	if run.money < cost(run, job): return "money"
	if job == "boost":
		var i := run.anomaly_index(target)
		return "invalid" if i < 0 or boost_kind(run.anomalies[i]) == "" else ""
	if not target in run.probe: return "invalid"
	var c: Dictionary = run.cards[target]
	if job == "remod": return "" if c.mat != "" or c.seal != "" or not c.trait in ["", "burned"] else "no_mod"
	return "" if c.mat != "" or c.trait != "" or c.seal != "" else "no_mod"


static func boost(run: RunState, uid: int) -> Dictionary:
	var why := can(run, "boost", uid)
	if why != "": return RunState.fail(why)
	_pay(run, cost(run, "boost"))
	var a: Dictionary = run.anomalies[run.anomaly_index(uid)]
	if boost_kind(a) == "evo": Evolution.push(a, 0.34)
	else: a.n += grow_step(a.id) * 2.0
	return {"ok": true, "events": []}


## Würfelt jede vorhandene Modifikation neu aus, garantiert zu einer anderen derselben Art.
static func remod(run: RunState, id: int) -> Dictionary:
	var why := can(run, "remod", id)
	if why != "": return RunState.fail(why)
	_pay(run, cost(run, "remod"))
	var c: Dictionary = run.cards[id]
	for k in [["material", "mat"], ["trait", "trait"], ["seal", "seal"]]:
		var old: String = c[k[1]]
		if old in ["", "burned"]: continue
		var ids: Array = run.mod_ids(k[0]).filter(func(x): return x != old)
		Events.apply_mod(c, k[0], run.rng.pick("workshop", ids))
	return {"ok": true, "events": [], "card": id}


## Entfernt Verbrennung und Risse; gibt es beides nicht, alle Modifikationen.
static func cleanse(run: RunState, id: int) -> Dictionary:
	var why := can(run, "cleanse", id)
	if why != "": return RunState.fail(why)
	_pay(run, cost(run, "cleanse"))
	var c: Dictionary = run.cards[id]
	if c.trait == "burned" or c.wear > 0:
		if c.trait == "burned": c.trait = ""
		c.wear = 0
	else:
		c.mat = ""
		c.trait = ""
		c.seal = ""
		c.guard = 0
	return {"ok": true, "events": [], "card": id}


static func install(run: RunState, i: int, id: int) -> Dictionary:
	if not _ready(run) or i < 0 or i >= run.workshop.offers.size() or not id in run.probe: return RunState.fail()
	var o: Dictionary = run.workshop.offers[i]
	if o.sold: return RunState.fail()
	if run.money < o.price: return RunState.fail("money")
	_pay(run, o.price)
	o.sold = true
	Events.apply_mod(run.cards[id], o.kind, o.id)
	return {"ok": true, "events": [], "card": id}


static func _pay(run: RunState, n: int) -> void:
	run.money -= n
	run.workshop.left -= 1
