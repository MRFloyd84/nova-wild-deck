extends SceneTree
## Wahrheitsprobe für den Synergie-Assistenten: spielt jedes Paar von Anomalien mit den echten Regeln durch und misst,
## ob sich der Beitrag der einen durch die andere ändert. Verglichen wird mit einer wirkungslosen Karte am selben Platz.
## Aufruf: godot --headless --path . -s tools/check_interplay.gd [-- alle]

const PLAN := [
	[1, ["pair", "pair", "flush", "straight"], ""],
	[0, ["high", "three", "three", "full_house"], ""],
	[2, ["faces", "flush_s", "two_pair", "four"], ""],
	[0, ["straight", "flush_d", "flush_c", "pair"], "holo"],
	[1, ["high", "flush_s", "straight_flush", "faces"], "gold"]]


func _init() -> void:
	Content.load_all()
	Content.anomalies["null"] = {"id": "null", "cls": [], "r": 0, "fx": [], "de": ["-", ""], "en": ["-", ""]}
	var ids: Array = Content.anomalies.keys().filter(func(x): return x != "null")
	var alone := {}
	for y in ids:
		# Freie Plätze zählen: dort ist die Vergleichsreihe eine Karte kürzer
		var solo: bool = y == "vacuum_chamber"
		alone[y + "<"] = measure([y] if solo else ["null", y], 0 if solo else 1)
		alone[y + ">"] = measure([y] if solo else [y, "null"], 0)
	var wrong := []
	var missed := []
	var good := 0
	var claims := 0
	var part := OS.get_cmdline_user_args()
	for x in ids:
		if not part.is_empty() and ids.find(x) % 2 != int(part[0]): continue
		for y in ids:
			if x == y: continue
			var a := measure([x, y], 1)
			var b := measure([y, x], 0)
			var da: Array = changed(alone[y + "<"], a)
			var db: Array = changed(alone[y + ">"], b)
			var seen: Array = da + db.filter(func(k): return not k in da)
			# Behauptet das System, dass x auf y wirkt?
			var r := Interplay.pair(x, y).filter(func(q): return (q.from == 0 or (q.from == 2 and q.k == "bad")) and q.k != "evo")
			var only_reso := r.is_empty()
			var res := Resonance.between(x, y)
			if res != "" and (Interplay.facts(y).tags.has("resonances") or (Content.resonance[res].has("growth") and Interplay.grows(y)) or res in ["dilation", "fusion", "nucleosynthesis", "orbit"] and Interplay.facts(y).want.has("points") or res == "dilation" or Content.anomalies[x].get("jam", false) or Content.anomalies[x].get("mute", false)): r.append({"key": "reso", "k": "boost"})
			# Resonanzen werden im Spiel eigens gezeigt. Hier erklären sie nur eine gemessene Wirkung.
			if only_reso and not r.is_empty(): continue
			if not r.is_empty():
				claims += 1
				if seen.is_empty(): wrong.append([x, y, r.map(func(q): return q.key)])
				else: good += 1
			elif not seen.is_empty() and not Interplay.facts(y).want.has("luck") and not y in ["glitch", "high_score"]: missed.append([x, y, seen])
	print("Behauptungen %d, bestätigt %d" % [claims, good])
	var g := {}
	for w in wrong: for k in w[2]: g[k] = g.get(k, []) + ["%s>%s" % [w[0], w[1]]]
	for k in g: print("OHNE BELEG ", k, " ", g[k].size(), " ", g[k].slice(0, 14))
	var m := {}
	for w in missed:
		var k := "%s" % w[0]
		m[k] = m.get(k, []) + [w[1] + ":" + ",".join(w[2])]
	for k in m: print("NICHT GENANNT ", k, " ", m[k].size(), " ", m[k].slice(0, 7))
	quit()


## Beitrag der Anomalie an Platz at: Summe je Wirkung, dazu ihr Wachstum
func measure(l: Array, at: int) -> Dictionary:
	var out := {}
	for p in PLAN:
		var r := Sandbox.make([], "PROBE")
		r.deck_id = "standard"
		r.extra["slots"] = 0
		r.levels.pair = 1
		for id in l: r.anomalies.append(r.make_anomaly(id))
		r.phase = "round"
		r.money = 0 if p[1][0] == "pair" else 12
		r.start_size = r.cards.size()
		if p[1][0] == "straight": r.start_size += 3
		r.destroyed = 1
		r.hands_left = 4 + r.passive("hands")
		r.discards_left = 3 + r.passive("discards")
		var uid: int = r.anomalies[at].uid
		var ev := []
		ev.append_array(Scoring.fire(r, "round_start"))
		for h in p[1].size():
			var was := r.cards.size()
			var ids := Sandbox.deal(r, p[1][h], p[2])
			if h > 0: r.start_size += r.cards.size() - was
			if h == 2 and p[0] > 0:
				for i in p[0]:
					if r.discards_left > 0: ev.append_array(r.discard([r.hand[-1]]).get("events", []))
				ids = Sandbox.deal(r, p[1][h], p[2])
			for i in absi(r.passive("hand_size")):
				if r.passive("hand_size") > 0: r.hand.append(r.add_card(12, i).id)
				elif r.hand.size() > ids.size(): r.hand.pop_back()
			if h == p[1].size() - 1: r.hands_left = 1
			var res := r.play(ids)
			ev.append_array(res.get("events", []))
		if p[0] == 2: r.hands_left = 2
		r.quiet = false
		r.discards_used = 0
		ev.append_array(Scoring.discard_cards(r, [r.hand[0]] if not r.hand.is_empty() else []))
		if p[1][0] == "pair": r.hands_left = r.passive("hands") + 1
		ev.append_array(Scoring.fire(r, "boss_defeated"))
		ev.append_array(Scoring.fire(r, "consumable", "evolution"))
		ev.append_array(Scoring.fire(r, "round_won"))
		if p[1][0] == "faces" and r.anomalies.size() == 2 and r.anomaly_index(uid) >= 0:
			# Verkauf der anderen Karte, danach eine weitere Hand
			r.phase = "round"
			for q in r.anomalies.duplicate(): if q.uid != uid: ev.append_array(Shop.sell_anomaly(r, q.uid).get("events", []))
			r.hands_left = 3
			ev.append_array(r.play(Sandbox.deal(r, "faces")).get("events", []))
			ev.append_array(r.play(Sandbox.deal(r, "flush")).get("events", []))
		var i := r.anomaly_index(uid)
		for e in ev:
			if e.get("src", "") != "a:%d" % uid or not (e.v is float or e.v is int): continue
			out[e.k] = snappedf(out.get(e.k, 0.0) + float(e.v), 0.001)
			out["#" + e.k] = out.get("#" + e.k, 0) + 1
		out["n"] = out.get("n", 0.0) + (r.anomalies[i].n if i >= 0 else -99.0)
	return out


func changed(a: Dictionary, b: Dictionary) -> Array:
	var o := []
	for k in a: if absf(float(a[k]) - float(b.get(k, 0.0))) > 0.0005: o.append(k)
	for k in b: if not a.has(k) and absf(float(b[k])) > 0.0005: o.append(k)
	return o
