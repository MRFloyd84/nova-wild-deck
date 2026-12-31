class_name Interplay
extends RefCounted
## Zentrale Erkennung von Wechselwirkungen. Liest nur, verändert nie etwas und verbraucht keinen Zufall.
##
## Es gibt keine Liste von Kartenpaaren. Jede Karte wird einmal in Eigenschaften zerlegt (facts): was sie ins Spiel bringt
## (give), was sie nutzt (want) und unter welchen Bedingungen. Neue Karten in data/ sind damit von selbst dabei.
## Sonderregeln, die sich nicht so ausdrücken lassen (Kopierer, Verstärker, Resonanz), stehen in _special.
##
## Eine Beziehung: {k: Art, s: +1/-1, from: 0 = a wirkt auf b, 1 = b wirkt auf a, 2 = gemeinsam, 3 = gegenseitig,
##   key: Textschlüssel, c: Bedingungen, pos: Lagebedingung, st: Zustand, args}
## Zustände: "on" aktiv, "can" möglich, "if" bedingt, "no" blockiert

const KILL := ["destroy_card", "destroy_played", "destroy_last"]
const SCORE := ["points", "mult", "xmult", "xpoints", "money", "card_bonus", "coin"]
## Wirkungen, die für den Spieler ein Nachteil sind
const DRAWBACK := ["self_destroy", "reset", "slip", "lose_hand", "destroy_last"]
const CARD_CONDS := ["rank", "rank_in", "face", "suit", "modified", "material"]
const FACES := [11, 12, 13]

static var _facts := {}
static var _pairs := {}


# ---------------------------------------------------------------- Zerlegung einer Karte

static func facts(id: String) -> Dictionary:
	if not _facts.has(id): _facts[id] = _read(Content.anomalies[id])
	return _facts[id]


static func _read(d: Dictionary) -> Dictionary:
	var give := {"slot": [-1, []]}
	var want := {}
	var tags := {}
	var add := func(to: Dictionary, k: String, s: float, c := []) -> void:
		if not to.has(k): to[k] = [s, c]
	for k in ["discards", "hands", "hand_size", "luck"]:
		if d.get("passive", {}).get(k, 0) != 0: add.call(give, k, d.passive[k])
	if d.get("passive", {}).get("interest_cap", 0) > 0: add.call(give, "money", 1)
	if d.get("cat", "") == "cursed": add.call(give, "cursed", 1)
	if d.get("jam", false): add.call(give, "offline", 1)
	if d.has("own_upkeep"): add.call(give, "money", -1)
	for f in d.get("fx", []):
		var c: Array = f.get("if", [])
		var act: String = f["do"]
		var bad: bool = act in DRAWBACK
		if act in KILL: add.call(give, "destroy", 1, c)
		match act:
			"random_material": add.call(give, "material", 1)
			"drain":
				add.call(give, "strip", 1)
				add.call(want, "material", 1)
			"money": add.call(give, "money", 1, c)
			"coin": add.call(give, "money", -1)
			"copy_played": add.call(give, "copies", 1, c)
			"store_points": add.call(want, "points", 1)
		if act in ["points", "xpoints", "card_bonus"] and f.on in ["card", "hand", "held"]: add.call(give, "points", 1, c)
		if f.on == "retrigger": add.call(give, "points", 1, c)
		if f.on == "card_destroyed": add.call(want, "destroy", 1)
		if f.on == "item_sold": tags["sale"] = []
		if f.on == "held": add.call(want, "hand_size", 1, c)
		if f.on == "discard_card" and not _has(c, "first_discard"): add.call(want, "discards", 1)
		if f.on == "discard_card": tags["discarding"] = []
		if f.on == "consumable": add.call(want, "kind:" + str(_arg(c, "kind")), 1)
		var v = f.get("v")
		if v is Array and v.size() > 2:
			match v[2]:
				"destroyed":
					add.call(want, "destroy", 1)
					tags["destroyed"] = []
				"deck_missing":
					add.call(want, "destroy", 1)
					add.call(want, "copies", -1)
				"deck_extra":
					add.call(want, "copies", 1)
					add.call(want, "destroy", -1)
				"money": add.call(want, "money", 1)
				"discards_left":
					add.call(want, "discards", 1)
					tags["saving"] = []
				"hands_before": if v[1] > 0: add.call(want, "hands", 1)
				"free_slots": add.call(want, "slot", 1)
				"offline": add.call(want, "offline", 1)
				"cursed": add.call(want, "cursed", 1)
				"unique_hands", "round_types": tags["variety"] = []
				"resonances", "reso_kinds": tags["resonances"] = []
		for q in c:
			match q[0]:
				"chance": add.call(want, "luck", -1 if bad else 1)
				"money_min": add.call(want, "money", 1)
				"material", "modified":
					add.call(want, "material", 1)
					add.call(want, "strip", -1)
					tags["modified"] = []
				"hands_left_min":
					add.call(want, "hands", 1, c)
					tags["early"] = [q]
				"no_discards_used": tags["saving"] = []
				"same_hand": tags["no_repeat" if bad else "repeat"] = [q]
				"diff_hand", "new_type_round": tags["variety"] = []
				"fresh":
					tags["variety"] = []
					tags["no_repeat"] = []
				"favorite": if q[1] == 1: tags["repeat"] = [q]
				"hand_plays_max": tags["no_repeat"] = []
				"first_hand": if f.on == "hand": tags["first_hand"] = [q]
				"last_hand": tags["last_bad" if bad else "last_hand"] = [q]
				"scored_count", "played_count":
					if q[1] == 1: tags["single"] = [[ "played_count", 1]]
					elif q[1] == 5 and not bad: tags["five"] = [q]
	if d.get("dead_high", false): tags["dead_high"] = []
	return {"give": give, "want": want, "tags": tags}


static func _has(c: Array, name: String) -> bool:
	return c.any(func(q): return q[0] == name)


static func _arg(c: Array, name: String):
	for q in c: if q[0] == name: return q[1]
	return null


## Kartenwerte, auf die diese Bedingungen passen; leer = alle
static func ranks(c: Array) -> Array:
	for q in c:
		match q[0]:
			"rank", "rank_in": return q.slice(1)
			"face": return FACES
	return []


static func _filter(c: Array) -> Array:
	return c.filter(func(q): return q[0] in CARD_CONDS)


# ---------------------------------------------------------------- Paare

## Alle Beziehungen zweier Anomalien ohne Blick auf den Spielzustand. Ergebnis wird behalten.
static func pair(a: String, b: String) -> Array:
	var key := a + "|" + b
	if not _pairs.has(key):
		var o := []
		var once := _same_kill(a, b)
		_tokens(o, facts(a).give, facts(b).want, 0, once)
		_tokens(o, facts(b).give, facts(a).want, 1, once)
		_special(o, a, b, 0)
		_special(o, b, a, 1)
		_shared(o, a, b)
		_clash(o, a, b, 0)
		_clash(o, b, a, 1)
		_mutual(o)
		_pairs[key] = o
	return _pairs[key].duplicate(true)


static func _rel(o: Array, k: String, s: int, from: int, key: String, c := [], more := {}) -> void:
	if o.any(func(r): return r.key == key and r.from == from): return
	var r := {"k": k, "s": s, "from": from, "key": key, "c": c, "pos": "", "args": []}
	r.merge(more, true)
	o.append(r)


const TOKEN_KIND := {"destroy": "kill", "material": "mods", "strip": "mods", "money": "econ"}


static func _tokens(o: Array, give: Dictionary, want: Dictionary, from: int, once := false) -> void:
	for t in give:
		if not want.has(t): continue
		if t == "destroy" and once: continue
		var s := int(signf(give[t][0] * want[t][0]))
		var c: Array = give[t][1].duplicate()
		for q in want[t][1]: if not q in c and not q[0] == "hands_left_min": c.append(q)
		_rel(o, TOKEN_KIND.get(t, "boost"), s, from, t + ("+" if s > 0 else "-"), c, {"args": [absf(give[t][0])], "less": give[t][0] < 0})


## Zerstören beide genau dieselbe Karte, bringt das keine zusätzliche Zerstörung.
static func _same_kill(a: String, b: String) -> bool:
	for f in Content.anomalies[a].fx:
		for g in Content.anomalies[b].fx:
			if f["do"] in KILL and g["do"] in KILL and f.on == g.on:
				for n in ["first_discard", "first_hand"]: if _has(f.get("if", []), n) and _has(g.get("if", []), n): return true
	return false


static func copyable(id: String) -> bool:
	var d: Dictionary = Content.anomalies[id]
	if d.get("copy", false) or d.get("alt", false): return false
	return d.fx.any(func(f): return not f["do"] in Scoring.NO_COPY and not f.get("nocopy", false))


static func grows(id: String) -> bool:
	return Content.anomalies[id].fx.any(func(f): return f["do"] == "grow" and f.v > 0)


## Regeln, bei denen a auf b wirkt und die mehr als eine Eigenschaft brauchen
static func _special(o: Array, a: String, b: String, from: int) -> void:
	var x: Dictionary = Content.anomalies[a]
	var y: Dictionary = Content.anomalies[b]
	if x.has("amp") and y.get("retro", false) and y.fx.any(func(f): return f["do"] in SCORE):
		_rel(o, "boost", 1, from, "amp", [], {"pos": "adj", "args": [roundi((x.amp - 1.0) * 100)]})
	if x.has("sun") and y.get("cat", "") == "cursed" and y.fx.any(func(f): return f["do"] in SCORE and _positive(f)):
		_rel(o, "boost", 1, from, "sun", [], {"args": [roundi((x.sun - 1.0) * 100)]})
	# Kopierer: die Wirkung kommt vom Nachbarn
	if copyable(b):
		if x.get("copy", false): _rel(o, "copy", 1, 1 - from, "copy", [], {"pos": "right"})
		if x.get("alt", false): _rel(o, "copy", 1, 1 - from, "alt", [], {"pos": "adj", "args": [roundi((x.alt_boost - 1.0) * 100)]})
		if x.has("ghost"): _rel(o, "copy", 1, 1 - from, "ghost", [["sold"]])
	if x.has("recall"):
		for f in y.fx:
			var h = _arg(f.get("if", []), "contains")
			if h != null:
				_rel(o, "boost", 1, from, "recall", [["earlier", h]])
				break
	for f in x.fx:
		if f.on != "retrigger": continue
		for g in y.fx:
			if g.on != "card" or not g["do"] in SCORE or not meet(f.get("if", []), g.get("if", [])): continue
			_rel(o, "again", 1, from, "again", f.get("if", []) + _filter(g.get("if", [])))
	var need: Dictionary = Evolution.rule(b)
	if not need.is_empty():
		var g: Dictionary = facts(a).give
		var t: String = {"destroyed": "destroy", "money": "money", "fast": "hands"}.get(need.cond, "")
		if t != "" and g.has(t) and g[t][0] > 0: _rel(o, "evo", 1, from, "evo_" + t, g[t][1])


## Gibt es eine Spielkarte, auf die beide Bedingungen zugleich passen?
static func meet(c: Array, e: Array) -> bool:
	var ra := ranks(c)
	var rb := ranks(e)
	if not ra.is_empty() and not rb.is_empty() and not ra.any(func(v): return v in rb): return false
	var sa = _arg(c, "suit")
	var sb = _arg(e, "suit")
	return sa == null or sb == null or sa == sb


static func _positive(f: Dictionary) -> bool:
	var one := 1.0 if f["do"] in ["xmult", "xpoints"] else 0.0
	return (f.v[0] + maxf(0.0, f.v[1]) if f.v is Array else float(f.v)) > one


## Beide belohnen dieselbe Spielweise
static func _shared(o: Array, a: String, b: String) -> void:
	if a == b: return
	var ta: Dictionary = facts(a).tags
	var tb: Dictionary = facts(b).tags
	for t in ["destroyed", "modified", "first_hand", "last_hand", "single", "variety", "repeat", "early", "saving"]:
		if ta.has(t) and tb.has(t): _rel(o, "shared", 1, 2, "sh_" + t, ta[t] if not ta[t].is_empty() else [{"destroyed": ["destroying"], "modified": ["modified"], "variety": ["diff_hand"], "saving": ["no_discards_used"]}[t]])
	for q in [[ta, b], [tb, a]]:
		if q[0].has("five"):
			for f in Content.anomalies[q[1]].fx:
				if _arg(f.get("if", []), "contains") in ["straight", "flush", "full_house"]: _rel(o, "shared", 1, 2, "sh_hand", [["contains", _arg(f["if"], "contains")]])
	if (ta.has("sale") and Content.anomalies[b].has("ghost")) or (tb.has("sale") and Content.anomalies[a].has("ghost")): _rel(o, "shared", 1, 2, "sh_sale", [["sold"]])
	for f in Content.anomalies[a].fx:
		for g in Content.anomalies[b].fx:
			if f["do"] in DRAWBACK or g["do"] in DRAWBACK: continue
			var c: Array = f.get("if", [])
			var e: Array = g.get("if", [])
			var ha = _arg(c, "contains")
			var hb = _arg(e, "contains")
			if ha != null and hb != null:
				for h in [ha, hb]: if ha in Scoring.HOLDS[h] and hb in Scoring.HOLDS[h]: _rel(o, "shared", 1, 2, "sh_hand", [["contains", h]])
			if not f.on in ["card", "retrigger"] or not g.on in ["card", "retrigger"]:
				# Ein Flush in der passenden Farbe löst beide aus
				for q in [[c, hb, f.on], [e, ha, g.on]]:
					if q[2] == "card" and q[1] == "flush" and _arg(q[0], "suit") != null: _rel(o, "shared", 1, 2, "sh_flush", [["suit", _arg(q[0], "suit")], ["contains", "flush"]])
				continue
			if f.on != g.on: continue
			if _arg(c, "suit") != null and _arg(c, "suit") == _arg(e, "suit"): _rel(o, "shared", 1, 2, "sh_card", [["suit", _arg(c, "suit")]])
			var ra := ranks(c)
			var both := ra.filter(func(v): return v in ranks(e))
			if not both.is_empty(): _rel(o, "shared", 1, 2, "sh_card", [["face"]] if both == FACES else [["rank_in"] + both])


## a stört b
static func _clash(o: Array, a: String, b: String, from: int) -> void:
	var ta: Dictionary = facts(a).tags
	var tb: Dictionary = facts(b).tags
	var fb: Array = Content.anomalies[b].fx
	if ta.has("dead_high") and fb.any(func(f): return f.on in ["card", "retrigger", "held"] and not ranks(f.get("if", [])).is_empty() and ranks(f["if"]).all(func(v): return v >= 11)):
		_rel(o, "bad", -1, from, "bad_high")
	if Content.anomalies[a].fx.any(func(f): return _has(f.get("if", []), "same_parity")) and fb.any(func(f): return f.on in ["card", "retrigger"] and ranks(f.get("if", [])) == FACES):
		_rel(o, "bad", -1, 2, "bad_parity")
	if ta.has("repeat") and tb.has("no_repeat") and not tb.has("repeat"): _rel(o, "bad", -1, 2, "bad_repeat")
	if ta.has("discarding") and tb.has("saving"): _rel(o, "bad", -1, 2, "bad_discard")
	if ta.has("last_hand") and (tb.has("last_bad") or tb.has("early")) and not tb.has("last_hand"): _rel(o, "bad", -1, 2, "bad_last")


## Wirken zwei Karten in beide Richtungen verstärkend, wird das eigens vermerkt.
static func _mutual(o: Array) -> void:
	var out: bool = o.any(func(r): return r.from == 0 and r.s > 0)
	var back: bool = o.any(func(r): return r.from == 1 and r.s > 0)
	if out and back:
		for r in o: r["mutual"] = r.s > 0 and r.from < 2


# ---------------------------------------------------------------- Zustand

## Beziehungen zwischen zwei Anomalien im Durchlauf. a und b sind {id, uid}; uid -1 = noch nicht im Besitz.
static func between(run: RunState, a: Dictionary, b: Dictionary) -> Array:
	var o := pair(a.id, b.id)
	var ia := run.anomaly_index(a.uid)
	var ib := run.anomaly_index(b.uid)
	if run.era < 5: o = o.filter(func(r): return r.k != "evo")
	else:
		for r in o.duplicate():
			if r.k == "evo":
				var y: Dictionary = [b, a][r.from]
				if Evolution.progress(y) >= Evolution.rule(y.id).n: o.erase(r)
	if run.era >= 5:
		var f := Fusion.recipe(a.id, b.id)
		if not f.is_empty(): _rel(o, "fusion", 1, 2, "fusion", [["workshop"]], {"args": [f.id]})
		for s in Content.synergies:
			# Nur Entdecktes: ein Hinweis auf Unbekanntes würde das Geheimnis verraten
			if s.get("era", 5) > run.era or not Synergy.is_known(run, s.id): continue
			if Fusion.base(a.id) in s.need and Fusion.base(b.id) in s.need and Fusion.base(a.id) != Fusion.base(b.id): _rel(o, "boost", 1, 2, "secret", [], {"args": [s.id]})
	for r in o: _state(run, r, a, b, ia, ib)
	_position(run, o, a, b, ia, ib)
	_reso(run, o, a, b, ia, ib)
	# Klar vor bedingt, stark vor schwach
	var rank := func(r): return (0 if r.s < 0 else 1) * 10 + ["on", "can", "if", "no"].find(r.st) * 2 + (1 if r.k == "shared" else 0)
	o.sort_custom(func(p, q): return rank.call(p) < rank.call(q) if rank.call(p) != rank.call(q) else p.key < q.key)
	return o


static func _state(run: RunState, r: Dictionary, a: Dictionary, b: Dictionary, ia: int, ib: int) -> void:
	r["st"] = "if" if not r.c.is_empty() else ("on" if ia >= 0 and ib >= 0 else "can")
	if r.k == "fusion":
		r.st = "can" if ia < 0 or ib < 0 or not run.workshop.get("open", false) or run.workshop.get("fused", false) else "on"
		return
	if r.pos == "adj" and (ia < 0 or ib < 0 or absi(ia - ib) != 1): r.st = "can"
	if r.key == "copy":
		var c := [ib, ia] if r.from == 1 else [ia, ib]
		# c = [Quelle, Kopierer]
		r.st = "can"
		if c[0] >= 0 and c[1] >= 0:
			var s := Scoring._source(run, c[1])
			if not s.is_empty() and s.uid == run.anomalies[c[0]].uid: r.st = "on"
	var why := _blocked(run, r, a, b, ia, ib)
	if why != "":
		r.st = "no"
		r["why"] = why


## Grund, warum diese Beziehung gerade nicht wirken kann, oder ""
static func _blocked(run: RunState, r: Dictionary, a: Dictionary, b: Dictionary, ia: int, ib: int) -> String:
	if r.s < 0: return ""
	var need := [a, b]
	for q in need:
		var i: int = ia if q == a else ib
		if i < 0: continue
		if muted(run.anomalies, i): return "mute"
		if run.is_disabled(run.anomalies[i]): return "off"
	if r.k == "copy" and run.phase == "round" and run.has_rule("reflect") and r.key != "ghost": return "boss"
	if run.phase == "round" or run.stage == 2:
		if run.has_rule("debuff_face") and not ranks(r.c).is_empty() and ranks(r.c).all(func(v): return v in FACES): return "boss"
		if run.has_rule("debuff_suit") and _arg(r.c, "suit") == run.bosses.suit: return "boss"
	return ""


## Schaltet eine Tote Frequenz diesen Platz ab? Gilt unabhängig davon, ob gerade eine Runde läuft.
static func muted(l: Array, i: int) -> bool:
	return i > 0 and Content.anomalies[l[i - 1].id].get("mute", false) and not muted(l, i - 1)


## Störungen durch die Lage gelten nur, wenn die Karten wirklich so liegen oder nach dem Kauf so lägen.
static func _position(run: RunState, o: Array, a: Dictionary, b: Dictionary, ia: int, ib: int) -> void:
	for q in [[a, ia, ib, 0], [b, ib, ia, 1]]:
		var d: Dictionary = Content.anomalies[q[0].id]
		if not d.get("mute", false) and not d.get("jam", false) or q[1] < 0: continue
		var next: bool = q[2] == q[1] + 1 or (q[2] < 0 and q[1] == run.anomalies.size() - 1)
		if next: _rel(o, "bad", -1, q[3], "bad_mute" if d.get("mute", false) else "bad_jam", [], {"pos": "right", "st": "on" if q[2] >= 0 else "can"})


static func _reso(run: RunState, o: Array, a: Dictionary, b: Dictionary, ia: int, ib: int) -> void:
	var id := Resonance.between(a.id, b.id)
	if id == "": return
	var st := "can"
	var why := ""
	var via := false
	if ia >= 0 and ib >= 0:
		var i := mini(ia, ib)
		if absi(ia - ib) == 1:
			st = "on" if Resonance.links(run)[i] != "" and not muted(run.anomalies, ia) and not muted(run.anomalies, ib) else "no"
			if st == "no": why = "mute" if muted(run.anomalies, ia) or muted(run.anomalies, ib) else ("off" if run.is_disabled(run.anomalies[ia]) or run.is_disabled(run.anomalies[ib]) else ("system" if run.sys_on("interference") and i % 2 == 1 else "boss"))
		elif absi(ia - ib) == 2:
			for q in Resonance.bridges(run): if q.i == i + 1:
				st = "on"
				via = true
	var now: bool = st == "can" and not run.anomalies.is_empty() and ((ia < 0 and ib == run.anomalies.size() - 1) or (ib < 0 and ia == run.anomalies.size() - 1))
	var more := {"pos": "" if via else "adj", "st": st, "args": [id], "why": why, "via": via, "now": now}
	_rel(o, "reso", 1, 2, "reso", [], more)
	if st == "no": return
	# Wer von einer Resonanz zusätzlich etwas hat
	for q in [[a, 0, b], [b, 1, a]]:
		var y: Dictionary = Content.anomalies[q[0].id]
		var f := {"pos": "adj", "st": st}
		if facts(q[0].id).tags.has("resonances"): _rel(o, "boost", 1, 1 - q[1], "reso_count", [], f)
		if not Content.resonance[id].fx.is_empty() and (y.get("passive", {}).get("resonance_twice", 0) > 0 or y.get("reso_boost", false)): _rel(o, "boost", 1, q[1], "reso_twice", [], f)
		if Content.resonance[id].has("growth") and grows(q[0].id): _rel(o, "boost", 1, 1 - q[1], "reso_grow", [], f)
		if run.era >= 5 and Evolution.rule(q[0].id).get("cond", "") == "resonances": _rel(o, "evo", 1, 1 - q[1], "evo_reso", [["active", int(Evolution.rule(q[0].id).arg)]], {"pos": "adj", "st": "if"})


## Alle Partner einer Anomalie: {uid: [Beziehungen]}. uid -1 = Angebot.
static func scan(run: RunState, id: String, uid := -1) -> Dictionary:
	var me := {"id": id, "uid": uid}
	var i := run.anomaly_index(uid)
	if i >= 0: me = run.anomalies[i]
	var out := {}
	for b in run.anomalies:
		if b.uid == uid: continue
		var l := between(run, me, b)
		if not l.is_empty(): out[b.uid] = l
	return out


# ---------------------------------------------------------------- Verbrauchskarten, Module, Modifikationen

## Was ein Angebot ins Spiel bringt, in denselben Begriffen wie bei Anomalien.
static func offer(kind: String, id: String) -> Dictionary:
	var g := {}
	match kind:
		"module":
			var m: Dictionary = Content.modules[id].mods
			for k in ["discards", "hands", "hand_size"]: if m.has(k): g[k] = [m[k], []]
			if m.has("slots"): g["slot"] = [m.slots, []]
			if m.has("interest_cap"): g["money"] = [1, []]
		"material", "trait", "seal":
			g["material"] = [1, []]
			if id == "burned": g = {}
		"consumable":
			var c: Dictionary = Content.consumables[id]
			g["kind:" + c.kind] = [1, []]
			match c.op:
				"material", "seal", "mutate_deck": g["material"] = [1, []]
				"trait": g["material"] = [1, []]
				"destroy": g["destroy"] = [1, []]
				"duplicate": g["copies"] = [1, []]
				"extra_discard": g["discards"] = [c.v, []]
				"extra_hand": g["hands"] = [c.v, []]
				"money_double": g["money"] = [1, []]
				"level_all": g["money"] = [-1, []]
				"slot":
					g["slot"] = [1, []]
					g["hand_size"] = [-1, []]
				"anomaly": g["slot"] = [-1, []]
	return g


## Nur ein Teil der Bedingungen aus "material" passt auch auf Eigenschaften und Siegel.
static func _takes(id: String, kind: String) -> bool:
	return kind == "material" or Content.anomalies[id].fx.any(func(f): return _has(f.get("if", []), "modified") or f["do"] == "drain")


## Eigene Anomalien, die von einer Verbrauchskarte, einem Modul oder einer Modifikation etwas haben: {uid: [Beziehungen]}
static func scan_offer(run: RunState, kind: String, id: String) -> Dictionary:
	var out := {}
	var g := offer(kind, id)
	var c: Dictionary = Content.consumables[id] if kind == "consumable" else {}
	var mod := kind
	if kind == "consumable": mod = {"trait": "trait", "seal": "seal"}.get(c.op, "material")
	for i in run.anomalies.size():
		var a: Dictionary = run.anomalies[i]
		var o := []
		_tokens(o, g, facts(a.id).want, 0)
		if g.has("material") and not _takes(a.id, mod): o = o.filter(func(r): return r.key != "material+")
		for f in Content.anomalies[a.id].fx:
			var q: Array = f.get("if", [])
			if f["do"] in DRAWBACK: continue
			var h = _arg(q, "contains")
			if c.get("op", "") == "level" and h != null and h in Scoring.HOLDS.get(c.v, []): _rel(o, "shared", 1, 2, "level", [["contains", c.v]])
			if c.get("op", "") == "suit":
				if _arg(q, "suit") == c.v and f.on == "card": _rel(o, "boost", 1, 0, "suit", [["suit", c.v]])
				elif h == "flush": _rel(o, "boost", 1, 0, "to_flush", [["contains", "flush"]])
			if (c.get("v") is String and c.get("v", "") == "holo") or id == "holo":
				if _arg(q, "suit") != null and f.on == "card": _rel(o, "boost", 1, 0, "holo_suit", [["suit", _arg(q, "suit")]])
				elif h == "flush": _rel(o, "boost", 1, 0, "to_flush", [["contains", "flush"]])
			if (c.get("v") is String and c.get("v", "") == "wild") or id == "wild":
				if not ranks(q).is_empty() and f.on in ["card", "retrigger", "held"]: _rel(o, "boost", 1, 0, "wild_rank", _filter(q))
		if o.is_empty(): continue
		for r in o:
			r["st"] = "if" if not r.c.is_empty() else "can"
			if r.s > 0 and (run.is_disabled(a) or muted(run.anomalies, i)):
				r.st = "no"
				r["why"] = "mute" if muted(run.anomalies, i) else "off"
		out[a.uid] = o
	return out


## Karten, auf die eine Verbrauchskarte gerade sinnvoll wirken kann. Wirkungslose Ziele fehlen.
static func targets(run: RunState, id: String) -> Array:
	var c: Dictionary = Content.consumables[id]
	if int(c.get("targets", 0)) <= 0 or not run.phase in ["round", "shop"]: return []
	if c.op == "duplicate" and run.sealed(): return []
	if c.op == "destroy" and run.cards.size() <= 10: return []
	return Items.target_pool(run).filter(func(i): return run.cards.has(i) and not i in run.hidden and changes(run.cards[i], c.op, c.v))


## Würde diese Wirkung die Karte überhaupt verändern?
static func changes(k: Dictionary, op: String, v) -> bool:
	match op:
		"material": return k.mat != v or k.wear > 0
		"suit": return k.s != v
		"trait": return v is String and (v == "?" or k.trait != v)
		"seal": return k.seal != v
		"destroy": return k.mat != "titanium"
	return true


# ---------------------------------------------------------------- Spielkarten

## Wirkungen dieser Anomalie, die nur auf bestimmte Karten zielen und auf diese passen.
static func hits(id: String, card: Dictionary) -> Array:
	var x := Scoring.Ctx.new()
	x.card = card
	return Content.anomalies[id].fx.filter(func(f):
		var c := _filter(f.get("if", []))
		return f.on in ["card", "retrigger", "held"] and not c.is_empty() and c.all(func(q): return Scoring._cond(x, q)))


static func picky(id: String) -> bool:
	return Content.anomalies[id].fx.any(func(f): return f.on in ["card", "retrigger", "held"] and not _filter(f.get("if", [])).is_empty())


static func matching(run: RunState, id: String, ids: Array) -> Array:
	if not picky(id): return []
	return ids.filter(func(i): return run.cards.has(i) and not i in run.hidden and not hits(id, run.cards[i]).is_empty())


## Eigene Anomalien, die auf genau diese Karte ansprechen
static func for_card(run: RunState, card: Dictionary) -> Array:
	return run.anomalies.filter(func(a): return not hits(a.id, card).is_empty())


# ---------------------------------------------------------------- Lage

## Alles, was von der Reihenfolge abhängt: {Schlüssel: Beschreibung}. Ändert den Durchlauf nicht.
static func layout(run: RunState, order: Array) -> Dictionary:
	var out := {}
	var keep := run.anomalies
	run.anomalies = order
	var l := Resonance.links(run)
	for i in l.size():
		if l[i] != "" and not muted(order, i) and not muted(order, i + 1): out["r:%d:%d" % [mini(order[i].uid, order[i + 1].uid), maxi(order[i].uid, order[i + 1].uid)]] = {"k": "reso", "id": l[i], "i": i}
	for q in Resonance.bridges(run): out["b:%d:%d" % [mini(order[q.i - 1].uid, order[q.i + 1].uid), maxi(order[q.i - 1].uid, order[q.i + 1].uid)]] = {"k": "reso", "id": q.id, "i": q.i, "via": true}
	var amp := Scoring._amps(run)
	for u in amp:
		if Content.anomalies[order[run.anomaly_index(u)].id].fx.any(func(f): return f["do"] in SCORE): out["amp:%d:%s" % [u, amp[u]]] = {"k": "amp", "id": order[run.anomaly_index(u)].id, "v": amp[u]}
	for i in order.size():
		var d: Dictionary = Content.anomalies[order[i].id]
		if d.get("copy", false):
			var s := Scoring._source(run, i)
			if not s.is_empty() and copyable(s.id): out["c:%d:%d" % [order[i].uid, s.uid]] = {"k": "copy", "id": order[i].id, "of": s.id}
		if d.get("alt", false):
			for j in [i - 1, i + 1]:
				if j >= 0 and j < order.size() and copyable(order[j].id) and not muted(order, j) and not muted(order, i): out["c:%d:%d" % [order[i].uid, order[j].uid]] = {"k": "copy", "id": order[i].id, "of": order[j].id}
		if muted(order, i): out["m:%d" % order[i].uid] = {"k": "mute", "id": order[i].id, "s": -1}
		elif i > 0 and Content.anomalies[order[i - 1].id].get("jam", false): out["j:%d" % order[i].uid] = {"k": "jam", "id": order[i].id, "s": -1}
	run.anomalies = keep
	return out


## Unterschied zweier Anordnungen: {gain: [...], lose: [...]}
static func diff(run: RunState, order: Array) -> Dictionary:
	var a := layout(run, run.anomalies)
	var b := layout(run, order)
	return {"gain": b.keys().filter(func(k): return not a.has(k)).map(func(k): return b[k]), "lose": a.keys().filter(func(k): return not b.has(k)).map(func(k): return a[k])}


static func moved(run: RunState, from: int, to: int) -> Array:
	var o := run.anomalies.duplicate()
	if from < 0 or from >= o.size(): return o
	var a = o.pop_at(from)
	o.insert(clampi(to, 0, o.size()), a)
	return o


## Was ein Verkauf an aktiven Wechselwirkungen kostet.
static func sale(run: RunState, uid: int) -> Dictionary:
	var i := run.anomaly_index(uid)
	if i < 0: return {"lose": [], "gain": [], "active": [], "fusion": []}
	var d := diff(run, run.anomalies.filter(func(a): return a.uid != uid))
	var act := []
	var fus := []
	var s := scan(run, run.anomalies[i].id, uid)
	for u in s:
		for r in s[u]:
			if r.k == "fusion": fus.append(u)
			elif r.st == "on" and r.s > 0 and not r.k in ["reso", "copy"] and r.pos == "": act.append(u)
	# Rücken die Nachbarn zusammen und bilden dieselbe Resonanz neu, geht unter dem Strich nichts verloren
	for q in d.gain.duplicate():
		for p in d.lose:
			if q.k == "reso" and p.k == "reso" and p.id == q.id:
				d.lose.erase(p)
				d.gain.erase(q)
				break
	return {"lose": d.lose, "gain": d.gain, "active": act, "fusion": fus}


## Zählt Partner je Gruppe: {syn, reso, bad, fusion}. Ein Partner zählt je Gruppe einmal, blockierte nicht.
static func count(rel: Dictionary) -> Dictionary:
	var o := {"syn": 0, "reso": 0, "bad": 0, "fusion": 0}
	for u in rel:
		var g := {}
		for r in rel[u]:
			if r.st == "no": continue
			g["bad" if r.s < 0 else ("reso" if r.k == "reso" else ("fusion" if r.k == "fusion" else "syn"))] = true
		for k in g: o[k] += 1
	return o


## Partner mit einer nicht blockierten Synergie oder Fusion, jeder einmal gezählt
static func partners(rel: Dictionary) -> int:
	return rel.values().filter(func(l): return l.any(func(r): return r.s > 0 and r.st != "no" and r.k != "reso")).size()


## Was außer anderen Anomalien noch mitspielt: Startdeck, Deckinhalt, Boss. [[Vorzeichen, Schlüssel, Werte]]
static func context(run: RunState, id: String) -> Array:
	var o := []
	var d: Dictionary = Content.anomalies[id]
	var deck: Dictionary = Content.decks[run.deck_id]
	if picky(id):
		var n := matching(run, id, run.cards.keys()).size()
		o.append([1 if n > 0 else -1, "reach", [n, run.cards.size()]])
	if deck.has("curse_x") and d.get("cat", "") == "cursed": o.append([1, "deck_curse", [deck.curse_x]])
	if run.sealed() and facts(id).give.has("copies"): o.append([-1, "deck_sealed", []])
	if run.stage == 2 and not run.boss_null and run.phase in ["round", "shop", "pack", "briefing"]:
		if run.has_rule("debuff_face") and d.fx.any(func(f): return ranks(f.get("if", [])) == FACES): o.append([-1, "boss_face", []])
		if run.has_rule("debuff_suit") and d.fx.any(func(f): return _arg(f.get("if", []), "suit") == run.bosses.suit): o.append([-1, "boss_suit", [run.bosses.suit]])
		if run.has_rule("no_reso") and facts(id).tags.has("resonances"): o.append([-1, "boss_reso", []])
		if run.has_rule("reflect") and (d.get("copy", false) or d.get("alt", false)): o.append([-1, "boss_copy", []])
	return o


# ---------------------------------------------------------------- Darstellung

## Bestimmende Beziehung für die eine Markierung einer Karte. Reihenfolge: Konflikt, Fusion, feste, bedingte Verstärkung, Resonanz, blockiert.
static func lead(l: Array) -> Dictionary:
	var best := {}
	var top := 99
	for r in l:
		var p: int = 6 if r.st == "no" else (0 if r.s < 0 else ({"fusion": 1, "reso": 5, "evo": 4}.get(r.k, 2 if r.st in ["on", "can"] else 3)))
		if p < top:
			top = p
			best = r
	return best


static func tone(r: Dictionary) -> String:
	if r.st == "no": return "grey"
	if r.s < 0: return "red"
	if r.k in ["reso", "fusion"]: return r.k
	return "gold" if r.k == "evo" or r.st == "if" else "green"


## Richtung aus Sicht von a: "out" a wirkt auf b, "in" b wirkt auf a, "both", "same" gemeinsame Bedingung
static func way(l: Array, a_first := true) -> String:
	var out := false
	var back := false
	for r in l:
		if r.st == "no" or r.from > 1: continue
		if r.from == 0: out = true
		else: back = true
	if not a_first:
		var t := out
		out = back
		back = t
	return "both" if out and back else ("out" if out else ("in" if back else "same"))
