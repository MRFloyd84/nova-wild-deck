class_name Content
extends RefCounted
## Lädt alle Spieldaten aus res://data. Einzige Quelle für Regeln, Werte und Texte.

static var hands := []
static var hand := {}
static var anomalies := {}
static var anomaly_order := []
static var consumables := {}
static var resonances := []
static var resonance := {}
static var bosses := {}
static var decks := {}
static var mods := {"material": {}, "trait": {}, "seal": {}}
static var shop := {}
static var balance := {}
static var modules := {}
static var packs := {}
static var difficulties := {}
static var rules := {}
static var challenges := []
static var invest := {}
## Fusionen, Entwicklungen, verfluchte Anomalien, Synergien, Ereignisse (ab 0.5.0)
static var special := {"fused": [], "evolved": [], "cursed": [], "legend": []}
static var endless := {}
static var fusions := []
static var evolutions := []
static var evolution_from := {}
static var synergies := []
static var synergy := {}
static var events := []
static var event := {}
static var secret_bosses := []
static var ready := false


static func _json(path: String):
	var t := FileAccess.get_file_as_string("res://data/" + path + ".json")
	return _ints(JSON.parse_string(t))


## JSON kennt nur float; ganze Zahlen werden wieder zu int.
static func _ints(v):
	if v is float and v == floorf(v) and absf(v) < 1e15:
		return int(v)
	if v is Array:
		for i in v.size():
			v[i] = _ints(v[i])
	elif v is Dictionary:
		for k in v:
			v[k] = _ints(v[k])
	return v


static func load_all() -> void:
	if ready:
		return
	hands = _json("hands")
	for i in hands.size():
		hands[i].order = i
		hand[hands[i].id] = hands[i]
	for a in _json("anomalies"):
		anomalies[a.id] = a
		anomaly_order.append(a.id)
	# Sonderformen stehen bewusst nicht in anomaly_order: Shop und Kapseln ziehen nur aus dem alten Bestand
	for a in _json("special"):
		anomalies[a.id] = a
		special[a.cat].append(a.id)
	fusions = _json("fusions")
	evolutions = _json("evolutions")
	for e in evolutions: evolution_from[e.base] = e
	synergies = _json("synergies")
	for s in synergies: synergy[s.id] = s
	events = _json("events")
	for e in events: event[e.id] = e
	for c in _json("consumables"):
		consumables[c.id] = c
	resonances = _json("resonances")
	for r in resonances:
		resonance[r.id] = r
	for b in _json("bosses"):
		bosses[b.id] = b
		if b.get("secret", false): secret_bosses.append(b.id)
	for d in _json("decks"):
		decks[d.id] = d
	var m: Dictionary = _json("mods")
	for k in m:
		for x in m[k]:
			mods[k][x.id] = x
	shop = _json("shop")
	for x in shop.modules:
		modules[x.id] = x
	for x in shop.packs:
		packs[x.id] = x
	packs[shop.signal.id] = shop.signal
	for x in shop.invest:
		invest[x.id] = x
	for x in _json("difficulties"):
		x.order = difficulties.size()
		difficulties[x.id] = x
	rules = _json("rules")
	challenges = _json("challenges")
	endless = _json("endless")
	balance = _json("balance")
	ready = true
