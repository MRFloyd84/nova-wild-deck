extends SceneTree
## Aufruf: godot --headless --path . -s tests/run_tests.gd [-- --full]

var passed := 0
var failed := 0
var group := ""


func ok(cond: bool, what: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		printerr("  FEHLER [", group, "] ", what)


func eq(a, b, what: String) -> void:
	ok(a == b, "%s: erwartet %s, war %s" % [what, str(b), str(a)])


func near(a: float, b: float, what: String) -> void:
	ok(absf(a - b) <= maxf(1e-6, absf(b) * 1e-6), "%s: erwartet %s, war %s" % [what, b, a])


func _init() -> void:
	Content.load_all()
	SaveStore.dir = "user://test_"
	var t0 := Time.get_ticks_msec()
	for m in get_method_list():
		if m.name.begins_with("test_"):
			group = m.name.substr(5)
			var before := failed
			var t := Time.get_ticks_msec()
			call(m.name)
			print("%s %s (%d ms)" % ["ok  " if failed == before else "FAIL", group, Time.get_ticks_msec() - t])
	print("\n%d Prüfungen bestanden, %d fehlgeschlagen, %.1f s" % [passed, failed, (Time.get_ticks_msec() - t0) / 1000.0])
	quit(1 if failed else 0)


# ------------------------------------------------------------ Hilfen

func c(t: String, more := {}) -> Dictionary:
	var ranks := {"T": 10, "J": 11, "Q": 12, "K": 13, "A": 14}
	var r: String = t[0]
	var d := {"id": 0, "r": ranks[r] if ranks.has(r) else int(r), "s": "shdc".find(t[1]), "mat": "", "trait": "",
		"seal": "", "bonus": 0, "wear": 0, "guard": 0}
	d.merge(more, true)
	return d


func cs(t: String) -> Array:
	var a := []
	for x in t.split(" "):
		a.append(c(x))
	return a


func hid(t: String) -> String:
	return Poker.evaluate(cs(t)).id


## Runde mit genau diesen Handkarten und Anomalien.
func setup(cards_text: String, anoms := [], more := {}) -> RunState:
	var r := RunState.create("standard", "TEST")
	r.start_round()
	r.sort_mode = "manual"
	r.hand = []
	for x in cards_text.split(" "):
		var k := c(x)
		var n := r.add_card(k.r, k.s)
		r.hand.append(n.id)
	for a in anoms:
		r.extra["slots"] = 50
		r.gain_anomaly(a)
	r.target = [9.0, 200]
	for k in more:
		r.set(k, more[k])
	return r


func total(r: RunState, n := -1) -> float:
	return r.play(r.hand.slice(0, n if n > 0 else mini(5, r.hand.size()))).total.to_float()


# ------------------------------------------------------------ Poker

func test_poker_kombinationen() -> void:
	eq(hid("As"), "high", "Einzelkarte")
	eq(hid("As Kd 9h 4c 2s"), "high", "High Card")
	eq(hid("As Ad 9h 4c 2s"), "pair", "Paar")
	eq(hid("As Ad 9h 9c 2s"), "two_pair", "Zwei Paare")
	eq(hid("7s 7d 7h 9c 2s"), "three", "Drilling")
	eq(hid("5s 6d 7h 8c 9s"), "straight", "Straße")
	eq(hid("As 2d 3h 4c 5s"), "straight", "Straße mit niedrigem Ass")
	eq(hid("Ts Jd Qh Kc As"), "straight", "Straße mit hohem Ass")
	eq(hid("Qs Kd Ah 2c 3s"), "high", "Kein Umlauf über das Ass")
	eq(hid("2h 5h 9h Jh Kh"), "flush", "Flush")
	eq(hid("Qs Qd Qh 3c 3s"), "full_house", "Full House")
	eq(hid("Js Jd Jh Jc 3s"), "four", "Vierling")
	eq(hid("4s 5s 6s 7s 8s"), "straight_flush", "Straight Flush")
	eq(hid("As 2s 3s 4s 5s"), "straight_flush", "Straight Flush mit niedrigem Ass")
	eq(hid("Th Jh Qh Kh Ah"), "royal_flush", "Royal Flush")
	eq(hid("9s 9d 9h 9c 9s"), "five", "Fünfling")
	eq(hid("9h 9h 9h 2h 2h"), "flush_house", "Flush House")
	eq(hid("9h 9h 9h 9h 9h"), "flush_five", "Flush Five")
	eq(hid("5s 6s 7s 8s"), "high", "Vier Karten sind keine Straße")
	eq(hid("5s 5d 7s 7c"), "two_pair", "Zwei Paare aus vier Karten")
	eq(Poker.evaluate([]).id, "", "Leere Hand")
	eq(Poker.evaluate(cs("2s 3s 4s 5s 6s 7s")).id, "", "Zu viele Karten")
	eq(Poker.evaluate(cs("2s Kd Kh 4c 9s")).idx, [1, 2], "Nur das Paar wird gewertet")
	eq(Poker.evaluate(cs("2s Ad Kh 4c 9s")).idx, [1], "Nur die höchste Karte wird gewertet")
	eq(Poker.evaluate(cs("2s Kd 9h Kc 9s")).idx, [1, 2, 3, 4], "Beide Paare werden gewertet")


func test_poker_joker_und_farben() -> void:
	var w := {"trait": "wild"}
	eq(Poker.evaluate([c("9s"), c("9d"), c("2h", w)]).id, "three", "Paar + Joker")
	eq(Poker.evaluate([c("5s"), c("6d"), c("8h"), c("9c"), c("2h", w)]).id, "straight", "Joker füllt Lücke")
	eq(Poker.evaluate([c("Th"), c("Jh"), c("Qh"), c("Kh"), c("2h", w)]).id, "royal_flush", "Joker im Royal Flush")
	eq(Poker.evaluate([c("9s"), c("9d"), c("4h"), c("4c"), c("2h", w)]).id, "full_house", "Zwei Paare + Joker")
	eq(Poker.evaluate([c("9s", w), c("9d", w), c("4h", w), c("4c", w), c("2h", w)]).id, "five", "Fünf Joker")
	eq(Poker.evaluate([c("2h"), c("5h"), c("9h"), c("Jh"), c("Ks", {"mat": "holo"})]).id, "flush", "Hologramm im Flush")
	eq(Poker.evaluate([c("2h"), c("5h"), c("9h"), c("Jh"), c("Kh", {"mat": "obsidian"})]).id, "high", "Obsidian bricht Flush")


## Unabhängige Gegenprobe: Joker werden durch alle 13 Werte ersetzt, das beste Ergebnis zählt.
func test_poker_gegenprobe() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 4711
	var bad := 0
	for t in 6000:
		var n := r.randi_range(1, 5)
		var hand := []
		var wild := []
		for i in n:
			var k := c("2s", {"r": r.randi_range(2, 14) if t % 2 else r.randi_range(5, 9), "s": r.randi_range(0, 3) if t % 3 else 1})
			if r.randf() < 0.12 and wild.size() < 2:
				k.trait = "wild"
				wild.append(i)
			if r.randf() < 0.08:
				k.mat = ["holo", "obsidian"][r.randi_range(0, 1)]
			hand.append(k)
		var best := -1
		for a in (13 if wild.size() > 0 else 1):
			for b in (13 if wild.size() > 1 else 1):
				var v := []
				for i in n:
					v.append(int(hand[i].r))
				if wild.size() > 0: v[wild[0]] = a + 2
				if wild.size() > 1: v[wild[1]] = b + 2
				best = maxi(best, _naive(v, hand))
		if Content.hand[Poker.evaluate(hand).id].order != best:
			bad += 1
			if bad < 4: printerr(hand, " -> ", Poker.evaluate(hand).id, " statt ", Content.hands[best].id)
	eq(bad, 0, "Abweichungen bei 6000 Zufallshänden")


func _naive(v: Array, hand: Array) -> int:
	var fl := false
	if v.size() == 5:
		for s in 4:
			var all := true
			for k in hand:
				if k.mat == "obsidian" or (k.mat != "holo" and k.s != s): all = false
			fl = fl or all
	var a := v.duplicate()
	a.sort()
	var cnt := []
	for x in range(2, 15):
		if a.count(x): cnt.append(a.count(x))
	cnt.sort()
	cnt.reverse()
	var st := 0
	if v.size() == 5:
		if a == [2, 3, 4, 5, 14]: st = 5
		elif a[1] == a[0] + 1 and a[2] == a[0] + 2 and a[3] == a[0] + 3 and a[4] == a[0] + 4: st = a[4]
	if cnt[0] == 5: return 12 if fl else 10
	if cnt == [3, 2]: return 11 if fl else 6
	if st and fl: return 9 if st == 14 else 8
	if cnt[0] == 4: return 7
	if fl: return 5
	if st: return 4
	if cnt[0] == 3: return 3
	if cnt.size() > 1 and cnt[0] == 2 and cnt[1] == 2: return 2
	return 1 if cnt[0] == 2 else 0


## Alle 2.598.960 Fünfkartenhände gegen die bekannten Häufigkeiten (nur mit --full).
func test_poker_vollstaendig() -> void:
	if not "--full" in OS.get_cmdline_user_args():
		return
	var deck := []
	for s in 4:
		for r in range(2, 15):
			deck.append(c("2s", {"r": r, "s": s}))
	var n := {}
	for a in 52:
		for b in range(a + 1, 52):
			for d in range(b + 1, 52):
				for e in range(d + 1, 52):
					for f in range(e + 1, 52):
						var id: String = Poker.evaluate([deck[a], deck[b], deck[d], deck[e], deck[f]]).id
						n[id] = n.get(id, 0) + 1
	var want := {"high": 1302540, "pair": 1098240, "two_pair": 123552, "three": 54912, "straight": 10200, "flush": 5108,
		"full_house": 3744, "four": 624, "straight_flush": 36, "royal_flush": 4}
	for k in want:
		eq(n.get(k, 0), want[k], "Häufigkeit " + k)


# ------------------------------------------------------------ Große Zahlen, Zufall

func test_grosse_zahlen() -> void:
	near(BigNumber.of(300).mulf(7).to_float(), 2100, "Multiplikation")
	near(BigNumber.of(1e10).addf(5).to_float(), 10000000005.0, "Addition")
	ok(BigNumber.of(1e10).cmp(BigNumber.of(1e9)) == 1, "Vergleich")
	ok(BigNumber.of(5).cmp(BigNumber.of(5)) == 0, "Gleichheit")
	ok(BigNumber.of(-5).cmp(BigNumber.of(3)) == -1, "Negativ")
	var b := BigNumber.of(9.99)
	for i in 3000:
		b.mul(b.copy())
	ok(b.e == BigNumber.MAX_E and not is_nan(b.m) and not is_inf(b.m), "Kein Überlauf bei Riesenpotenzen")
	b.addf(1).mulf(2)
	ok(not is_nan(b.m) and not is_inf(b.m), "Weiterrechnen am Limit")
	eq(BigNumber.of(NAN).to_float(), 0.0, "NaN wird 0")
	ok(BigNumber.of(INF).e == BigNumber.MAX_E, "INF wird gekappt")
	eq(BigNumber.of(1234567).fmt(), "1.234.567", "Format deutsch")
	eq(BigNumber.of(1234567).fmt(0, 0, false), "1,234,567", "Format englisch")
	eq(BigNumber.of(1.5).fmt(2), "1,5", "Nachkommastellen")
	eq(BigNumber.parts(1.234, 40).fmt(), "1,234e40", "Exponent")
	eq(BigNumber.of(2.5e10).fmt(), "25 Mrd", "Milliarden")
	for i in 200:
		var v := float(i * 7919 % 100000)
		near(BigNumber.of(v).floored().to_float(), v, "Ganzzahl bleibt exakt")
	eq(BigNumber.from_array(BigNumber.parts(3.25, 77).to_array()).fmt(), "3,25e77", "Speicherform")


func test_zufall() -> void:
	var a := SeedRng.new()
	var b := SeedRng.new()
	a.setup("ABC")
	b.setup("ABC")
	for i in 50:
		eq(a.next("deck"), b.next("deck"), "Gleicher Seed")
	for i in 20:
		b.next("shop")
	eq(a.next("deck"), b.next("deck"), "Ströme sind unabhängig")
	var ref := SeedRng.new()
	ref.state = {"deck": 0}
	eq(ref.next("deck"), -2152535657050944081, "SplitMix64-Referenzwert")
	var n := [0, 0, 0, 0, 0, 0]
	for i in 60000:
		n[a.below("effect", 6)] += 1
	for i in 6:
		ok(absi(n[i] - 10000) < 500, "Gleichverteilung %d: %d" % [i, n[i]])
	for i in 1000:
		var u := a.unit("effect")
		ok(u >= 0.0 and u < 1.0, "unit im Bereich")


# ------------------------------------------------------------ Wertung

func test_grundwertung() -> void:
	near(total(setup("As Ad")), (10 + 22) * 2, "Paar Asse")
	near(total(setup("Kh")), (5 + 10) * 1, "König allein")
	near(total(setup("2h 5h 9h Jh Kh")), (35 + 36) * 4, "Flush")
	var r := setup("As Ad")
	r.levels.pair = 3
	near(total(r), (10 + 30 + 22) * 4, "Stufe 3")
	r = setup("As Ad", ["background_noise", "supernova"])
	near(total(r), ((32 + 24) * 2) * (2 + 5 + 8), "Reihenfolge links nach rechts")
	r = setup("As Ad", ["binary_star", "tetrahedron"])
	near(total(r), 32 * 11, "Bedingung nicht erfüllt")


func test_modifikationen() -> void:
	var cases := {"crystal": 15 * 1.8, "plasma": 15 * 4, "obsidian": 75, "holo": 15 * 4, "antimatter": 45, "gold": 15, "titanium": 15}
	for m in cases:
		var r := setup("Kh")
		r.cards[r.hand[0]].mat = m
		near(total(r), floorf(cases[m] + 1e-6), "Material " + m)
	var t := {"charged": 40, "polarized": 15 * 6, "resonant": 18, "lucrative": 15, "anchored": 30, "evolving": 21}
	for m in t:
		var r := setup("Kh")
		r.cards[r.hand[0]].trait = m
		near(total(r), t[m], "Eigenschaft " + m)
	var r := setup("Kh")
	r.cards[r.hand[0]].seal = "time"
	near(total(r), 25, "Zeitsiegel wertet doppelt")
	r = setup("Kh 2s")
	r.cards[r.hand[1]].mat = "titanium"
	near(total(r, 1), floorf(15 * 1.3), "Titan auf der Hand")
	r = setup("Kh")
	var id: int = r.hand[0]
	r.cards[id].mat = "crystal"
	r.cards[id].wear = 3
	total(r)
	ok(not r.cards.has(id), "Kristall zerspringt nach 4 Wertungen")
	eq(r.destroyed, 1, "Zerstörung gezählt")
	r = setup("Kh")
	id = r.hand[0]
	r.cards[id].trait = "anchored"
	r.cards[id].guard = 3
	for i in 3: ok(not r.destroy_card(id), "Verankert schützt")
	ok(r.destroy_card(id), "Schutz verbraucht")
	r = setup("Kh")
	r.cards[r.hand[0]].seal = "gravity"
	id = r.hand[0]
	r.phase = "briefing"
	r.start_round()
	ok(id in r.hand, "Gravitationssiegel wird zuerst gezogen")
	r = setup("Kh")
	r.cards[r.hand[0]].seal = "energy"
	r.discard(r.hand.slice(0, 1))
	eq(r.consumables.size(), 1, "Energiesiegel erzeugt Karte")


## Jede Anomalie: definierter Aufbau, erwarteter Wert.
func test_anomalien_werte() -> void:
	var exp := {
		"quantum_core": ["7h", (5 + 7 + 49) * 8], "background_noise": ["Kh", 15 * 6], "regolith": ["Kh", 60],
		"binary_star": ["As Ad", 32 * 11], "three_body": ["2s 2d 2h", 36 * 18], "string_of_pearls": ["2s 3d 4h 5c 6h", 110 * 18],
		"monochrome": ["2h 5h 9h Jh Kh", 141 * 14], "redshift": ["Kh", 15 * 4], "moss_moon": ["Kc", 39], "night_side": ["Ks", 26 * 2.5],
		"lower_deck": ["4h", 25 * 3], "lone_planet": ["Kh", 95 * 15], "free_ticket": ["Kh", 35], "flotsam": ["Kh", 60],
		"protocol_chief": ["Kh", 15 * 5], "prime_sieve": ["5h", 10 * 6], "parity_check": ["9h 9s", floorf(28 * 2 * 1.7)],
		"golden_ratio": ["8h 8s 5h 5s", (20 + 26) * 15], "entropy": ["Kh", 15 * 3], "outsider": ["Kh", 27],
		"symbiosis": ["Kh", 45], "last_reserve": ["Kh", 15], "cold_start": ["Kh", 27], "salvage_team": ["Kh", 15],
		"unstable_core": ["Kh", 33], "double_helix": ["8h 8s 5h 5s", 46 * 6], "discipline": ["Kh", 37], "star_chart": ["Kh", 60],
		"overpopulation": ["Kh", 15 * 7], "tetrahedron": ["8h 8s 5h 5s", floorf(46 * 3.6)], "time_paradox": ["Kh", 25],
		"archive": ["Kh", 17], "dyson_sphere": ["Kh", floorf(15 * 3.4)], "chain_reaction": ["As Ad", 32 * 3.5],
		"scavenger": ["Kh", 18], "zero_point": ["Kh", 18], "solar_wind": ["Kh", 25], "small_moons": ["4h", 13],
		"black_hole": ["Kh", 22], "supernova": ["Kh", 30 * 9], "singularity": ["Kh", 30], "cosmic_eye": ["Kh", 25],
		"big_bang": ["Kh", 60], "world_weaver": ["Kh", 22], "economy_flame": ["Kh", 15 + 4 * 18]}
	for a in exp:
		var r := setup(exp[a][0], [a])
		if a == "vacuum_chamber": r.extra = {}
		near(total(r), exp[a][1], a)
	var r := setup("Kh", ["vacuum_chamber"], {"extra": {}})
	near(total(r), 45, "vacuum_chamber")
	r = setup("Kh 2s 3s", ["silent_observer"])
	near(total(r, 1), 15 * 5, "silent_observer")
	r = setup("Kh Qs", ["royal_guard"])
	near(total(r, 1), floorf(15 * 1.3), "royal_guard")
	r = setup("Kh", ["ballast"])
	r.discard(r.hand.slice(0, 1))
	eq(r.anomalies[0].n, 1.5, "ballast wächst")
	r = setup("Kh", ["shredder"])
	var n := r.cards.size()
	r.discard(r.hand.slice(0, 1))
	eq(r.cards.size(), n - 1, "shredder zerstört")
	r = setup("Kh", ["clone_lab"])
	n = r.cards.size()
	total(r)
	eq(r.cards.size(), n + 1, "clone_lab kopiert")
	r = setup("Kh", ["black_hole"])
	n = r.cards.size()
	total(r)
	eq(r.cards.size(), n - 1, "black_hole zerstört")
	near(r.anomalies[0].n, 0.4, "black_hole wächst")
	r = setup("Kh", ["scavenger", "regolith"])
	Shop.sell_anomaly(r, r.anomalies[1].uid)
	near(r.anomalies[0].n, 0.25, "scavenger wächst")
	r = setup("Kh Kh", ["star_chart"])
	r.gain_consumable("evo_pair")
	Items.use(r, 0)
	eq(r.anomalies[0].n, 3.0, "star_chart wächst")
	eq(r.levels.pair, 2, "Evolution wirkt")
	r = setup("Kd", ["amber_light", "probability_field"], {"money": 0})
	total(r)
	eq(r.money, 1, "amber_light mit verdoppelter Chance sicher")
	r = setup("Kh", ["schroedinger", "probability_field"])
	near(total(r), 15 * 19, "schroedinger mit verdoppelter Chance sicher")
	r = setup("Kh", ["stardust"], {"money": 0})
	r.cards[r.hand[0]].mat = "gold"
	total(r)
	eq(r.money, 1, "stardust")
	r = setup("Kh", ["crystal_farm"])
	r.cards[r.hand[0]].mat = "gold"
	near(total(r), 18, "crystal_farm")
	r = setup("Kh Kh Kh", ["echo"], {"cards_scored": 0})
	near(total(r, 3), (30 + 40) * 3, "echo: dritte Karte doppelt")
	r = setup("Kh", ["extra_shift"])
	eq(r.stat("hands"), 5, "extra_shift")
	r = setup("Kh", ["recycler"])
	eq(r.stat("discards"), 5, "recycler")
	r = setup("Kh", ["pocket_universe"])
	eq(r.hand_size(), 10, "pocket_universe")
	for a in ["freight_contract", "flotsam", "fabricator", "singularity"]:
		r = setup("Kh", [a], {"stage": 2, "boss_null": true, "target": [1.0, 0], "money": 0})
		total(r)
		eq(r.phase, "reward", "Runde gewonnen")
		match a:
			"freight_contract": eq(r.money, 4, a)
			"flotsam": eq(r.anomalies[0].val, 3, a)
			"fabricator": eq(r.consumables.size(), 1, a)
			"singularity": eq(r.anomalies[0].n, 0.5, a)
	r = setup("Kh", ["mutagen"])
	r.phase = "briefing"
	r.start_round()
	eq(r.cards.values().filter(func(k): return k.mat != "").size(), 1, "mutagen")
	for a in Content.anomalies:
		var d: Dictionary = Content.anomalies[a]
		ok(d.fx.size() > 0 or d.has("passive") or d.get("copy", false), a + " hat einen Effekt")


func test_doppelgaenger() -> void:
	near(total(setup("As Ad", ["doppelganger", "binary_star"])), 32 * 20, "Kopie rechts")
	near(total(setup("As Ad", ["binary_star", "doppelganger"])), 32 * 11, "Rechts nichts zu kopieren")
	near(total(setup("As Ad", ["doppelganger", "doppelganger", "binary_star"])), 32 * 29, "Kette")
	var r := setup("Kh", ["doppelganger", "discipline"])
	total(r)
	eq(r.anomalies[1].n, 1.5, "Wachstum wird nicht doppelt ausgelöst")


func test_resonanzen() -> void:
	var rs := {}
	for a in Content.anomalies:
		for b in Content.anomalies:
			if a != b:
				var l := Resonance.between(a, b)
				eq(l, Resonance.between(b, a), "Symmetrie") if l != Resonance.between(b, a) else null
				if l != "": rs[l] = true
	eq(rs.size(), Content.resonances.size(), "Jede Resonanz ist erreichbar")
	near(total(setup("Kh", ["quantum_core", "redshift"])), (15 + 12) * 4, "Fusion")
	var r := setup("Kh", ["night_side", "binary_star"])
	near(total(r), 15 * 4, "Akkretion")
	r = setup("Kh", ["time_paradox", "star_chart"])
	r.gain_consumable("evo_pair")
	Items.use(r, 0)
	eq(r.anomalies[1].n, 6.0, "Epoche verdoppelt Wachstum")
	r = setup("2h 5h 9h Jh Kd", ["quantum_core", "lower_deck"])
	near(total(r), (5 + 10) * 1, "Kristallgitter braucht fünf gewertete Karten")
	r = setup("2h 5h 9h Jh Kh", ["regolith", "protocol_chief"])
	near(total(r), (71 + 45) * (4 + 8 + 10), "Kristallgitter")
	r = setup("Kh", ["background_noise", "cold_start"])
	near(total(r), floorf(15 * (1 + 5 + 14) * 1.8), "Taktung wirkt zwischen den Nachbarn")
	r = setup("Kh 2s", ["parity_check", "binary_star"])
	near(total(r, 1), 27, "Umlaufbahn")
	r = setup("Kh", ["night_side", "extra_shift"], {"hands_left": 1})
	near(total(r), 24, "Ereignishorizont")
	r = setup("Kh", ["moss_moon", "regolith"])
	var id: int = r.hand[0]
	total(r)
	eq(r.cards[id].bonus, 3, "Nukleosynthese")
	r = setup("Kh", ["parity_check", "schroedinger"])
	var seen := {}
	for i in 30:
		var q := r.clone()
		q.rng.state.effect = i * 99991
		var v := total(q)
		seen[v] = true
		ok(v >= 12 and v <= 15 * 19 * 2, "Grenzzyklus im Rahmen")
	ok(seen.size() > 5, "Grenzzyklus variiert")
	r = setup("Kh", ["world_weaver", "quantum_core", "redshift"])
	near(total(r), (15 + 24) * 4 * 2.5, "Weltenweber verdoppelt Fusion")


## Boss-Runde mit festen Regeln.
func boss(rules: Dictionary, hand_text: String, anoms := [], more := {}) -> RunState:
	var r := setup(hand_text, anoms)
	r.stage = 2
	r.bosses = {"id": "silence", "suit": 1, "hand": "pair", "uid": -1, "group": "high", "rules": rules}
	r.bosses.merge(more, true)
	return r


func test_boss_regeln() -> void:
	near(total(boss({"debuff_suit": 1}, "Kh Ks")), (10 + 10) * 2, "Stille: Herz zählt nicht")
	near(total(boss({"debuff_face": 1}, "Kh")), 5, "Blende")
	near(total(boss({"ban_hand": 1}, "Kh Ks")), 0, "Zensor")
	near(total(boss({"first_zero": 1}, "Kh Ks")), 0, "Leere, erste Hand")
	var r := boss({"first_zero": 1}, "Kh Ks")
	r.hands_used = 1
	near(total(r), 60, "Leere, zweite Hand")
	r = boss({"unique": 1}, "Kh Ks 9d 9c")
	near(total(r, 2), 60, "Paradoxon, erstes Paar")
	r.hand = [r.add_card(9, 0).id, r.add_card(9, 1).id]
	near(total(r, 2), 0, "Paradoxon, zweites Paar")
	near(total(boss({"pulse": [0.6, 1.4]}, "Kh Ks")), 36, "Pulsar")
	near(total(boss({"halve_base": 0.5}, "Kh Ks")), 25, "Dämpfer")
	near(total(boss({"reverse": 0.5}, "Kh Ks")), 40, "Spiegel")
	near(total(boss({"reverse": 0.5}, "Kh", ["supernova", "regolith"])), (10 + 12 + 45) * 2 * 9, "Spiegel dreht Anomalien um")
	r = boss({"toll": 1}, "Kh Ks")
	r.money = 1
	total(r)
	eq(r.money, 0, "Zoll wird nie negativ")
	r = boss({"tax_discard": 1}, "Kh Ks")
	var d := r.discards_left
	total(r)
	eq(r.discards_left, d - 1, "Zeitwächter")
	r = boss({"rising": 0.12}, "Kh Ks")
	r.target = [1.0, 3]
	total(r)
	near(BigNumber.from_array(r.target).to_float(), 1120, "Ereignisdruck")
	eq(boss({"hand_size": -2}, "Kh").hand_size(), 6, "Magnet")
	r = boss({"stasis": 1}, "Kh", ["background_noise", "regolith"])
	r.stasis_uid = r.anomalies[0].uid
	near(total(r), 60, "Stasis schaltet Anomalie ab")


func test_neue_bosse() -> void:
	var r := boss({"sys_failure": 1}, "Kh", ["background_noise", "regolith"])
	r.phase = "briefing"
	r.prepare_boss()
	ok(r.anomaly_index(r.bosses.uid) >= 0, "System Failure zeigt sein Ziel vorher")
	var u: int = r.bosses.uid
	r.prepare_boss()
	eq(r.bosses.uid, u, "Ziel bleibt fest")
	r.phase = "round"
	r.bosses.uid = r.anomalies[1].uid
	near(total(r), 15 * 6, "System Failure")
	near(total(boss({"corrupted": 1}, "Kh", ["protocol_chief"])), 10, "Corrupted Data: halbe Punkte, kein Effekt")
	near(total(boss({"corrupted": 1}, "9h 9s", ["background_noise"])), 28 * 7, "Corrupted Data trifft nur die Gruppe")
	r = boss({"overheat": 0.5}, "Kh Ks 9d 9c")
	near(total(r, 2), 60, "Overheat, erste Hand")
	r.hand = [r.add_card(9, 0).id, r.add_card(9, 1).id]
	near(total(r, 2), 28, "Overheat, Wiederholung")
	r = boss({"leak": 5}, "Kh")
	var seen := []
	for i in 6:
		r.hands_used = i
		seen.append(r.hand_size())
	eq(seen, [8, 7, 6, 5, 5, 5], "Memory Leak mit Untergrenze")
	near(total(boss({"virus": 0.75}, "Kh Ks")), 45, "Virus 1984")
	r = boss({"blue_screen": 1}, "Kh", ["quantum_core", "redshift", "regolith"])
	eq(Resonance.links(r)[0], "", "Blue Screen kappt erste Verbindung")
	eq(Resonance.links(r)[1], "fusion", "Blue Screen lässt zweite stehen")
	r = RunState.create("standard", "BLACK")
	r.stage = 2
	r.bosses = {"id": "black_screen", "suit": 0, "hand": "pair", "uid": -1, "group": "low", "rules": {"black_screen": 1}}
	r.start_round()
	eq(r.hidden.size(), 0, "Black Screen: Starthand offen")
	r.discard(r.hand.slice(0, 3))
	eq(r.hidden.size(), 3, "Black Screen: nachgezogene Karten verdeckt")
	r.play(r.hidden.slice(0, 2))
	ok(r.hidden.all(func(i): return i in r.hand), "Verdeckte Karten sind Handkarten")


## Jeder Boss auf jeder Stufe: spielbar, beschrieben, Regel aufhebbar.
func test_bosse_auf_allen_stufen() -> void:
	for lang in ["de", "en"]:
		Meta.settings.lang = lang
		for df in Content.difficulties:
			for b in Content.bosses:
				for k in 3:
					var r := RunState.create("standard", "B%d" % k, df)
					r.gain_anomaly("regolith")
					r.stage = 2
					r.bosses.id = b
					r.bosses.rules = r._boss_rules(Content.bosses[b])
					if Content.bosses[b].has("combos"): eq(r.bosses.rules.size(), Content.difficulties[df].protocol, "Final Protocol kombiniert")
					for q in r.bosses.rules: ok(Content.rules.has(q), "Regeltext " + q)
					r.prepare_boss()
					var t := T.boss_desc(Content.bosses[b], r)
					ok(t.length() > 10 and not t.contains("{"), "%s/%s: %s" % [b, df, t])
					ok(not (r.bosses.rules.has("first_zero") and r.stat("hands") + int(r.bosses.rules.get("hands", 0)) < 3), "Leere lässt genug Hände")
					r.start_round()
					ok(r.hand.size() >= 4 and r.hands_left >= 2, "%s/%s ist spielbar" % [b, df])
					r.boss_null = true
					ok(not r.has_rule(r.bosses.rules.keys()[0]), "Regelbruch")
	Meta.settings.lang = "de"


func test_retro_anomalien() -> void:
	near(total(setup("Kh", ["turbo_button"])), 18, "turbo_button")
	var r := setup("Kh", ["turbo_button"], {"round_scored": 5})
	near(total(r), 15, "turbo_button verbraucht")
	near(total(setup("Kh", ["insert_coin"])), 15 * 17, "insert_coin")
	r = setup("Kh", ["insert_coin"])
	var m := r.money
	total(r)
	eq(r.money, m - 1, "insert_coin kostet 1 Lumen")
	near(total(setup("Kh", ["insert_coin"], {"money": 0})), 15, "insert_coin ohne Lumen")
	near(total(setup("6h", ["eight_bit"])), 11 * 7, "eight_bit")
	near(total(setup("Kh", ["overclock"])), floorf(15 * 2.6), "overclock kalt")
	near(total(setup("Kh", ["overclock"], {"hands_used": 2})), floorf(15 * 1.6), "overclock heiß")
	near(total(setup("Kh", ["analog_signal"])), 15 * 5, "analog_signal allein")
	r = setup("Kh", ["analog_signal", "insert_coin"])
	r.rng.state.effect = 1
	var amp := Scoring._amps(r)
	eq(amp[r.anomalies[1].uid], 1.5, "analog_signal verstärkt Nachbarn")
	near(total(setup("Kh", ["overclock", "analog_signal"])), floorf(15 * (1 + 0) * 3.4 + 15 * 4), "analog_signal verstärkt ×-Effekt")
	r = setup("Kh 9s 8s", ["floppy_disk"])
	near(total(r, 1), 15, "floppy_disk leer")
	near(r.anomalies[0].mem, 6, "floppy_disk speichert 40 %")
	r.hand = [r.add_card(13, 1).id]
	near(total(r, 1), 21, "floppy_disk gibt zurück")
	r.phase = "briefing"
	r.start_round()
	eq(r.anomalies[0].mem, 0.0, "floppy_disk löscht zur nächsten Runde")
	r = setup("Kh", ["high_score"])
	near(total(r), floorf(15 * 1.3), "high_score")
	near(r.anomalies[0].n, 0.07, "high_score wächst beim Rekord")
	r.hand = [r.add_card(2, 1).id]
	total(r)
	near(r.anomalies[0].n, 0.07, "high_score wächst nicht ohne Rekord")
	r = setup("Kh 9s 8s 7d 2c", ["rewind"])
	var d := r.discards_left
	r.discard(r.hand.slice(0, 3))
	eq(r.discards_left, d, "rewind: erster Abwurf frei")
	r.discard(r.hand.slice(0, 3))
	eq(r.discards_left, d - 1, "rewind: nur der erste")
	r = setup("Kh 9s 8s 7d 2c", ["rewind"])
	r.discard(r.hand.slice(0, 4))
	eq(r.discards_left, d - 1, "rewind: höchstens 3 Karten")
	r = setup("Kh Ks", ["synthesizer"], {"last_hand": "flush"})
	near(total(r), 30 * 5, "synthesizer wächst bei Wechsel")
	r.hand = [r.add_card(9, 0).id, r.add_card(9, 1).id]
	near(total(r), 28 * 2, "synthesizer fällt bei Wiederholung zurück")
	r = setup("Kh Ks", ["cassette_loop"], {"last_hand": "pair"})
	near(total(r), 50 * 2, "cassette_loop")
	near(total(setup("Kh Ks", ["cassette_loop"], {"last_hand": "flush"})), 60, "cassette_loop ohne Wiederholung")
	r = setup("Kh Ks", ["vhs_archive"])
	near(total(r), 30 * 4, "vhs_archive erste Hand")
	r.hand = [r.add_card(9, 0).id]
	total(r)
	near(r.anomalies[0].n, 3, "vhs_archive wächst ab der zweiten Hand")
	var win := {"target": [1.0, 0]}
	r = setup("Kh", ["arcade_master"], win.merged({"hands_left": 3}))
	total(r)
	near(r.anomalies[0].n, 0.15, "arcade_master")
	r = setup("Kh", ["arcade_master"], win.merged({"hands_left": 2}))
	total(r)
	eq(r.anomalies[0].n, 0.0, "arcade_master braucht zwei übrige Hände")
	r = setup("Kh", ["midnight_driver"], win)
	total(r)
	near(r.anomalies[0].n, 2.5, "midnight_driver")
	r = setup("Kh", ["midnight_driver"], win.merged({"hands_left": 1}))
	r.anomalies[0].n = 9.0
	total(r)
	eq(r.anomalies[0].n, 0.0, "midnight_driver beginnt von vorn")
	var res := {}
	for i in 60:
		r = setup("Kh", ["glitch"])
		r.rng.state.effect = i * 7919
		var v := roundf(total(r))
		res[v] = true
		ok(v in [30.0, 315.0, 115.0, 15.0, 10.0], "glitch-Ergebnis %s" % v)
	eq(res.size(), 5, "glitch: alle fünf Ergebnisse kommen vor")
	r = setup("Kh", ["ghost_machine", "background_noise", "regolith", "three_body"])
	near(total(r), (60 + 12) * 6.5, "ghost_machine ohne Geister")
	r = setup("Kh", ["ghost_machine", "background_noise", "regolith", "three_body"])
	for i in 3: Shop.sell_anomaly(r, r.anomalies[1].uid)
	eq(r.anomalies[0].ghosts.map(func(g): return g.id), ["regolith", "three_body"], "ghost_machine merkt sich zwei")
	near(total(r), floorf(60 * 1.5), "ghost_machine wertet Geister")


func test_schwierigkeit() -> void:
	var last := BigNumber.of(0)
	eq(Content.difficulties.size(), 8, "Acht Stufen")
	for d in Content.difficulties:
		var r := RunState.create("standard", "DIFF", d)
		eq(r.difficulty, d, "Stufe übernommen")
		for lang in ["de", "en"]:
			Meta.settings.lang = lang
			ok(T.diff_rules(Content.difficulties[d]).length() > 20, "Beschreibung " + d)
		ok(r.stat("hands") >= 3 and r.hand_size() >= 6 and r.money >= 0, "Startwerte " + d)
		var t := RunState.create("standard", "DIFF", d).target_for(8, 2)
		ok(t.cmp(BigNumber.of(1000)) > 0, "Ziel " + d)
		for s in range(1, 9): ok(r.target_for(s, 1).cmp(r.target_for(s, 0)) > 0 and r.target_for(s + 1, 0).cmp(r.target_for(s, 0)) > 0, "Ziele steigen")
	Meta.settings.lang = "de"
	ok(RunState.create("standard", "X", "vhs").target_for(8, 0).cmp(RunState.create("standard", "X", "arcade").target_for(8, 0)) > 0, "VHS steiler als Arcade")
	eq(RunState.create("standard", "X", "quatsch").difficulty, "arcade", "Unbekannte Stufe wird Arcade")
	last = last


func test_wirtschaft() -> void:
	var r := RunState.create("standard", "GELD")
	r.phase = "shop"
	var p1 := Shop.price(r, 10)
	r.sector = 7
	ok(Shop.price(r, 10) > p1, "Preise steigen mit dem Sektor")
	var costs := []
	r.money = 999
	for i in 5:
		costs.append(r.reroll_cost())
		Shop.reroll(r)
	eq(costs, [4, 5, 7, 10, 14], "Auswürfeln wird immer teurer")
	r = setup("Kh Kh Kh Kh Kh", ["cosmic_eye"], {"money": 0})
	for id in r.hand: r.cards[id].trait = "lucrative"
	for id in r.hand: r.cards[id].seal = "time"
	total(r)
	eq(r.money, int(Content.balance.round_income_cap), "Einnahmen aus Wertungen sind gedeckelt")
	# Termingeschäft
	r = setup("Kh", [], {"target": [1.0, 0], "money": 0})
	r.contracts = [{"id": "futures", "left": 1}]
	total(r)
	eq(r.reward.contracts, int(Content.invest.futures.pay), "Termingeschäft zahlt aus")
	r = setup("Kh", [], {"target": [1.0, 0], "money": 0, "hands_left": 1})
	r.contracts = [{"id": "futures", "left": 1}]
	total(r)
	eq(r.reward.contracts, 0, "Termingeschäft verfällt")
	# Kredit
	r = RunState.create("standard", "KREDIT")
	r.phase = "shop"
	r.money = 0
	r.shop_items = [{"kind": "invest", "id": "loan", "price": 0, "sold": false}]
	ok(Shop.buy(r, 0).ok, "Kredit")
	eq(r.money, int(Content.invest.loan.pay), "Kredit zahlt sofort")
	r.gain_anomaly("regolith")
	r.gain_anomaly("echo")
	for i in 3:
		r.money = 0
		r.phase = "round"
		r.hands_left = 0
		r._win_round([])
		if i < 2: ok(r.news.is_empty(), "Kredit läuft noch")
		r.reward.merge({"base": 0, "interest": 0}, true)
		r.collect_reward()
	eq(r.anomalies.size(), 1, "Pfändung bei fehlendem Geld")
	eq(r.anomalies[0].id, "regolith", "Die wertvollste geht")
	eq(r.money, 0, "Kein negatives Guthaben")
	var got := {}
	for i in 40:
		r = RunState.create("standard", "BOX%d" % i)
		r.phase = "shop"
		r.money = 50
		r.shop_items = [{"kind": "invest", "id": "blackbox", "price": 6, "sold": false}]
		got[Shop.buy(r, 0).result == "empty"] = true
	eq(got.size(), 2, "Black Box: beides kommt vor")
	r = RunState.create("standard", "UNTERHALT", "nightmare")
	for i in 5: r.gain_anomaly(Content.anomaly_order[i])
	r.phase = "round"
	r._win_round([])
	eq(r.reward.upkeep, 1, "Unterhalt ab der fünften Anomalie")


func test_herausforderungen() -> void:
	var r := RunState.create("standard", "ZIEL", "overdrive")
	eq(Challenges.fresh(r, []), [], "Zu Beginn nichts erreicht")
	r.phase = "won"
	r.track = {"max_r": 1, "rerolls": 0, "discards": 12, "low": 70, "scored": 100, "classes": ["time", "void"]}
	for h in r.plays: r.plays[h] = 1
	r.stats.bosses = ["virus", "leak", "final_protocol"]
	while r.cards.size() > 30: r.cards.erase(r.cards.keys()[0])
	var f := Challenges.fresh(r, [])
	for c in ["first_win", "no_rare", "thin_deck", "no_reroll", "low_cards", "combos", "few_discards", "one_class", "boss_hunter", "overdrive"]: ok(c in f, "erreicht: " + c)
	for c in ["nightmare", "failure", "endless12", "million"]: ok(not c in f, "nicht erreicht: " + c)
	eq(Challenges.fresh(r, f), [], "Nur einmal")
	r.difficulty = "cassette"
	ok(not "first_win" in Challenges.fresh(r, []), "Cassette zählt nicht als erster Sieg")
	Meta.done = []
	ok(not Unlocks.has_deck("neon"), "Neondeck gesperrt")
	Meta.done = ["combos"]
	ok(Unlocks.has_deck("neon") and Unlocks.has_deck("standard"), "Neondeck frei")
	for c in Content.challenges:
		ok(T.reward(c.reward).length() > 5, "Belohnungstext " + c.id)
		var q: PackedStringArray = c.reward.split(":")
		match q[0]:
			"deck": ok(Content.decks.has(q[1]), "Deck vorhanden")
			"back": ok(ResourceLoader.exists("res://assets/art/back_%s.png" % q[1]), "Rückseite vorhanden")
			"bg": ok(q[1] in Backdrop.SCENES, "Hintergrund vorhanden")
			"track": ok(Sound.TRACKS.has(q[1]), "Musik vorhanden")
	Meta.done = []


func test_soundtrack_profile() -> void:
	var old: String = Meta.settings.soundtrack
	eq(Sound.ORDER.size(), Sound.TRACKS.size(), "Jede Aufnahme steht in der Jukebox")
	for id in Sound.TRACKS: ok(id in Sound.ORDER, "Jukebox enthält " + id)
	for role in Sound.ROLES:
		for v in 9:
			Meta.settings.soundtrack = "retro"
			ok(not Sound.TRACKS[Sound.pick(role, v)].has("dark"), "Retrowave bleibt retro: " + role)
			Meta.settings.soundtrack = "dark"
			ok(Sound.TRACKS[Sound.pick(role, v)].has("dark"), "Dark Signal bleibt dunkel: " + role)
			for p in ["hybrid", "random"]:
				Meta.settings.soundtrack = p
				ok(Sound.TRACKS.has(Sound.pick(role, v)), p + " liefert ein Stück: " + role)
	Meta.settings.soundtrack = "hybrid"
	var seen := {}
	for role in Sound.ROLES:
		for v in 4: seen[Sound.TRACKS[Sound.pick(role, v)].has("dark")] = true
	eq(seen.size(), 2, "Hybrid mischt beide Seiten")
	Meta.settings.soundtrack = "dark"
	eq(Sound.round_tracks(), ["neon_abyss", "black_circuit", "infinite"], "Rundenstücke")
	# Alte Einstellungen kennen das Profil noch nicht: Standard bleibt DARK SIGNAL, alles andere bleibt erhalten
	var before := Meta.settings.duplicate(true)
	Meta._absorb({"settings": {"music": 0.4, "menu_track": "memories", "sfx": 0.6}})
	eq(Meta.settings.soundtrack, "dark", "Standard nach dem Update")
	eq(Meta.settings.music, 0.4, "Lautstärke übernommen")
	Meta.settings = before
	Meta.settings.soundtrack = old
	for f in DirAccess.get_files_at("res://assets/audio"):
		if f.ends_with(".wav"): ok(ResourceLoader.exists("res://assets/audio/dark/" + f), "Dunkle Fassung von " + f)
	for f in Sound.DARK_ONLY: ok(ResourceLoader.exists("res://assets/audio/dark/%s.wav" % f), "Effekt " + f)
	for f in ["ambience", "ambience_dark"]: ok(ResourceLoader.exists("res://assets/audio/%s.ogg" % f), f)


func test_ressourcen_vollstaendig() -> void:
	for id in Sound.TRACKS:
		var d: Dictionary = Sound.TRACKS[id]
		var n := -1.0
		ok(d.bpm > 50 and T.t("now") != "" and d.title != "", "Angaben zu " + id)
		for p in Sound.files(id):
			ok(ResourceLoader.exists(p), p)
			var l: float = load(p).get_length()
			ok(l > 50.0, "%s ist lang genug (%.0f s)" % [p, l])
			ok(n < 0.0 or absf(n - l) < 0.03, "Ebenen gleich lang: " + p)
			n = l
	for a in Content.anomalies:
		ok(ResourceLoader.exists("res://assets/art/an_%s.png" % a), "Bild " + a)
		for lang in ["de", "en"]:
			Meta.settings.lang = lang
			ok(not T.desc(Content.anomalies[a]).contains("{"), "Text " + a)
	Meta.settings.lang = "de"
	for b in Content.bosses: ok(ResourceLoader.exists("res://assets/art/boss_%s.png" % b), "Bild " + b)
	for b in Backdrop.SCENES: ok(ResourceLoader.exists("res://assets/shaders/bg_%s.gdshader" % b), "Shader " + b)
	for k in SettingsScreen.PROFILES: eq(SettingsScreen.PROFILES[k][1].size(), SettingsScreen.FX.size(), "Profil " + k)


## Spielstände, die mit der echten Version 0.3.0 geschrieben wurden.
func test_alte_spielstaende() -> void:
	var old := SaveStore.dir
	SaveStore.dir = "res://tests/fixtures/"
	var r := RunState.from_dict(SaveStore.read("run_runde_030.sav"))
	ok(r != null, "Laufende Runde ladbar")
	eq(r.difficulty, "cassette", "Alter Durchlauf behält leichtes Niveau")
	eq(r.anomalies.size(), 2, "Anomalien erhalten")
	ok(r.bosses.has("rules"), "Boss-Regeln ergänzt")
	ok(r.play(r.hand.slice(0, 2)).ok, "Weiterspielbar")
	var q := RunState.from_dict(SaveStore.read("run_shop_030.sav"))
	eq(q.phase, "shop", "Shop ladbar")
	ok(Shop.reroll(q).ok or q.money < q.reroll_cost(), "Shop bedienbar")
	ok(q.leave_shop().ok and q.start_round().ok, "Nächste Runde startet")
	q.phase = "won"
	ok(not "no_rare" in Challenges.fresh(q, []) and not "few_discards" in Challenges.fresh(q, []), "Alte Durchläufe erfüllen nichts rückwirkend")
	var keep := [Meta.settings.duplicate(true), Meta.stats.duplicate(true), Meta.history.duplicate(true)]
	Meta._absorb(SaveStore.read("meta_030.sav"))
	eq([Meta.stats.started, Meta.stats.won, Meta.settings.speed, Meta.history.size()], [9, 2, 2.0, 1], "Statistik und Einstellungen erhalten")
	eq(Meta.settings.profile, "classic", "Neue Einstellungen haben Vorgaben")
	Meta.settings = keep[0]
	Meta.stats = keep[1]
	Meta.history = keep[2]
	SaveStore.dir = old


# ------------------------------------------------------------ Shop und Verbrauchskarten

func test_shop() -> void:
	var r := RunState.create("standard", "SHOP")
	r.phase = "reward"
	r.reward = {"base": 4, "hands": 2, "gold": 0, "interest": 1, "boss": false}
	var m := r.money
	r.collect_reward()
	eq(r.money, m + 7, "Belohnung")
	ok(not r.collect_reward().ok, "Belohnung nur einmal")
	eq(r.phase, "shop", "Shop offen")
	r.money = 0
	eq(Shop.buy(r, 0).err, "money", "Ohne Geld kein Kauf")
	ok(not Shop.reroll(r).ok, "Ohne Geld kein Auswürfeln")
	r.money = 500
	ok(Shop.buy(r, 0).ok, "Kauf")
	eq(r.anomalies.size(), 1, "Anomalie erhalten")
	ok(not Shop.buy(r, 0).ok, "Nicht doppelt kaufbar")
	ok(not Shop.buy(r, 99).ok and not Shop.buy(r, -1).ok, "Ungültiger Index")
	var c1 := r.reroll_cost()
	Shop.reroll(r)
	ok(r.reroll_cost() > c1, "Auswürfeln wird teurer")
	m = r.money
	var v := r.sell_value(r.anomalies[0])
	ok(Shop.sell_anomaly(r, r.anomalies[0].uid).ok, "Verkauf")
	eq(r.money, m + v, "Verkaufserlös")
	ok(not Shop.sell_anomaly(r, 12345).ok, "Unbekannte Anomalie")
	for i in 5: r.gain_anomaly(Content.anomaly_order[i])
	ok(not r.gain_anomaly("echo"), "Slots begrenzt")
	for p in Content.packs:
		r.shop_items = [{"kind": "pack", "id": p, "price": 1, "sold": false}]
		r.anomalies = []
		r.consumables = []
		ok(Shop.buy(r, 0).ok, "Kapsel " + p)
		eq(r.phase, "pack", "Kapsel offen")
		ok(not r.leave_shop().ok, "Shop während Kapsel gesperrt")
		eq(r.pack.options.size(), Content.packs[p].n, "Optionen")
		ok(not Shop.pick(r, 9).ok, "Ungültige Wahl")
		ok(Shop.pick(r, 0).ok, "Auswahl")
		eq(r.phase, "shop", "Zurück im Shop")
	for q in Content.modules:
		r.modules = []
		r.shop_items = [{"kind": "module", "id": q, "price": 1, "sold": false}]
		ok(Shop.buy(r, 0).ok and q in r.modules, "Modul " + q)


func test_verbrauchskarten() -> void:
	for id in Content.consumables:
		var d: Dictionary = Content.consumables[id]
		for ph in ["round", "shop"]:
			var r := RunState.create("standard", "CONS" + id)
			r.start_round()
			r.gain_anomaly("regolith")
			r.plays.pair = 3
			r.graveyard.append(r.cards[r.draw[0]])
			r.destroy_card(r.draw[0])
			if ph == "shop":
				r.phase = "shop"
				r.draw = []
				r.hand = []
				r.new_probe()
			r.consumables = [id]
			var pool := Items.target_pool(r)
			var tg: Array = pool.slice(0, d.get("targets", 0))
			if tg.size() > 0:
				eq(Items.use(r, 0).err, "targets", id + ": braucht Ziel")
				eq(Items.use(r, 0, [987654]).err, "invalid", id + ": fremdes Ziel")
			var before := r.to_dict()
			var res := Items.use(r, 0, tg)
			ok(res.ok, "%s in %s: %s" % [id, ph, res.get("err", "")])
			eq(r.consumables.size(), 0, id + " verbraucht")
			ok(r.is_valid(), id + ": Zustand gültig")
			before.erase("consumables")
			var after := r.to_dict()
			after.erase("consumables")
			ok(before != after, id + " verändert etwas")


# ------------------------------------------------------------ Speichern

func test_speichern() -> void:
	SaveStore.remove("a.sav")
	var r := RunState.create("chaos", "SAVE")
	r.start_round()
	r.gain_anomaly("echo")
	r.play(r.hand.slice(0, 3))
	ok(SaveStore.write("a.sav", r.to_dict()), "Schreiben")
	var q := RunState.from_dict(SaveStore.read("a.sav"))
	eq(var_to_bytes(q.to_dict()), var_to_bytes(r.to_dict()), "Bytegleich nach Laden")
	r.play(r.hand.slice(0, 2))
	q.play(q.hand.slice(0, 2))
	eq(q.to_dict(), r.to_dict(), "Gleicher Verlauf nach Laden")
	SaveStore.write("a.sav", r.to_dict())
	var p := "user://test_a.sav"
	var b := FileAccess.get_file_as_bytes(p)
	b[b.size() / 2] = b[b.size() / 2] ^ 255
	_raw(p, b)
	ok(not SaveStore.read("a.sav").is_empty(), "Beschädigte Datei: Sicherung greift")
	_raw(p, b.slice(0, 100))
	ok(not SaveStore.read("a.sav").is_empty(), "Abgeschnittene Datei: Sicherung greift")
	_raw(p + ".bak", PackedByteArray([1, 2, 3]))
	ok(SaveStore.read("a.sav").is_empty(), "Alles beschädigt: leer statt Absturz")
	_raw(p + ".tmp", SaveStore.pack({"x": 5}))
	eq(SaveStore.read("a.sav"), {"x": 5}, "Abbruch zwischen Umbenennungen: Temp-Datei greift")
	SaveStore.write("a.sav", {"x": 6})
	eq(SaveStore.read("a.sav"), {"x": 6}, "Danach wieder normal")
	eq(SaveStore.migrate({"gold": 7, "cards": {1: {"trait": "anchored"}}}, 1), {"money": 7, "cards": {1: {"trait": "anchored", "guard": 3}}}, "Migration")
	var t := SaveStore.export_text(["a.sav"])
	eq(SaveStore.import_text(t), {"a.sav": {"x": 6}}, "Export und Import")
	for bad in ["", "NOVA1:", "NOVA1:%%%", "quatsch", t.left(40)]:
		eq(SaveStore.import_text(bad), {}, "Ungültiger Import")
	SaveStore.remove("a.sav")
	ok(RunState.from_dict({"phase": "round", "hand": [99]}) == null, "Ungültiger Zustand abgelehnt")


func _raw(p: String, b: PackedByteArray) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_buffer(b)


func test_shop_bleibt_nach_neustart() -> void:
	var r := RunState.create("standard", "NEUSTART")
	r.phase = "reward"
	r.reward = {"base": 50, "hands": 0, "gold": 0, "interest": 0, "boss": false}
	r.collect_reward()
	var q := r.clone()
	eq(q.shop_items, r.shop_items, "Gleiches Angebot")
	Shop.reroll(q)
	Shop.reroll(r)
	eq(q.shop_items, r.shop_items, "Gleiches Ergebnis beim Auswürfeln")


func test_statistik_nur_einmal() -> void:
	var r := RunState.create("standard", "STAT")
	r.give_up()
	var n: int = Meta.stats.lost
	Meta.record_end(r)
	Meta.record_end(r)
	r.recorded = false
	Meta.record_end(r)
	eq(Meta.stats.lost, n + 1, "Einmal verbucht")


# ------------------------------------------------------------ Eingaben, Determinismus, Last

func test_ungueltige_eingaben() -> void:
	var r := RunState.create("standard", "BAD")
	ok(not r.play([1]).ok, "Spielen im Briefing")
	r.start_round()
	ok(not r.start_round().ok, "Doppelter Rundenstart")
	ok(not r.play([]).ok, "Leere Auswahl")
	ok(not r.play(r.hand.slice(0, 6)).ok, "Sechs Karten")
	ok(not r.play([r.hand[0], r.hand[0]]).ok, "Doppelte Karte")
	ok(not r.play([99999]).ok, "Fremde Karte")
	ok(not r.reorder_hand([1, 2]), "Falsche Reihenfolge")
	ok(not r.move_anomaly(0, 5), "Verschieben ohne Anomalie")
	ok(not Shop.buy(r, 0).ok, "Kauf in der Runde")
	ok(not Items.use(r, 0).ok, "Leerer Platz")
	r.discards_left = 0
	ok(not r.discard([r.hand[0]]).ok, "Kein Abwurf übrig")
	eq(r.hands_left, 4, "Nichts verbraucht")


func test_vorschau_ohne_nebenwirkung() -> void:
	var r := setup("Kh Ks 7d 7c", ["quantum_core", "discipline", "background_noise"])
	r.cards[r.hand[2]].seal = "time"
	var before := r.to_dict()
	var v: float = Scoring.preview(r, r.hand.duplicate()).total.to_float()
	eq(r.to_dict(), before, "Zustand unverändert")
	near(total(r), v, "Vorschau stimmt mit Ergebnis überein")
	# Zufällige Bestände: Vorschau verändert nie etwas
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 99
	for i in 150:
		var q := RunState.create("chaos", "VOR%d" % i)
		q.extra["slots"] = 9
		for k in 7: q.gain_anomaly(Content.anomaly_order[rnd.randi() % Content.anomaly_order.size()])
		q.stage = 2 if i % 2 else 0
		q.prepare_boss()
		q.start_round()
		var was := var_to_bytes(q.to_dict())
		Scoring.preview(q, q.hand.slice(0, 1 + rnd.randi() % 5))
		if was != var_to_bytes(q.to_dict()):
			ok(false, "Vorschau verändert Zustand: %s" % str(q.anomalies.map(func(x): return x.id)))
			break


func test_gleicher_seed_gleicher_verlauf() -> void:
	for s in ["AAAA", "NOVA2026"]:
		var a := Expert.run_one("balanced", "chaos", s, 24, "vhs")
		var b := Expert.run_one("balanced", "chaos", s, 24, "vhs")
		a.started_at = 0
		b.started_at = 0
		eq(var_to_bytes(a.to_dict()), var_to_bytes(b.to_dict()), "Durchlauf " + s)


func test_belastung() -> void:
	var r := setup("Kh Kh Kh Kh Kh")
	r.extra["slots"] = 500
	for i in 300:
		r.gain_anomaly(["cosmic_eye", "echo", "crystal_farm", "chain_reaction", "big_bang", "doppelganger"][i % 6])
	for id in r.hand:
		r.cards[id].mat = "crystal"
	var t := Time.get_ticks_msec()
	var res := r.play(r.hand.slice(0, 5))
	var ms := Time.get_ticks_msec() - t
	print("     300 Anomalien: %d Ereignisse, %s Punkte, %d ms" % [res.events.size(), res.total.fmt(), ms])
	ok(res.events.size() <= Content.balance.event_cap, "Ereignisse gedeckelt")
	ok(res.total.e > 50 and not is_nan(res.total.m), "Riesiges Ergebnis bleibt gültig")
	ok(ms < 4000, "Wertung bleibt schnell")
	r = RunState.create("standard", "BIG")
	for i in 5000: r.add_card(i % 13 + 2, i % 4)
	r.start_round()
	t = Time.get_ticks_msec()
	SaveStore.write("big.sav", r.to_dict())
	print("     Deck mit 5052 Karten gespeichert in %d ms" % (Time.get_ticks_msec() - t))
	eq(RunState.from_dict(SaveStore.read("big.sav")).cards.size(), 5052, "Großes Deck")
	SaveStore.remove("big.sav")
	var last := BigNumber.new()
	for s in range(1, 400):
		var g := r.target_for(s, 0)
		ok(g.cmp(last) > 0, "Ziel wächst in Sektor %d" % s)
		last = g


func test_endlosmodus() -> void:
	var r := RunState.create("standard", "ENDE")
	r.sector = 8
	r.stage = 2
	r.phase = "reward"
	r.reward = {"base": 5, "hands": 0, "gold": 0, "interest": 0, "boss": true}
	r.collect_reward()
	eq(r.phase, "won", "Nach acht Sektoren gewonnen")
	ok(r.continue_endless().ok, "Endlosmodus")
	eq(r.sector, 9, "Sektor 9")
	r.leave_shop()
	ok(r.start_round().ok, "Runde in Sektor 9")
	for i in 60:
		r.sector += 1
		r._setup_sector()
		ok(Content.bosses.has(r.bosses.id), "Boss vorhanden")


# ------------------------------------------------------------ Poker-Assistent (0.5.0)

func tips(r: RunState) -> PokerAssistant:
	var a := PokerAssistant.new()
	a.update(r)
	a.finish()
	return a


func test_assistent_kombinationen() -> void:
	# Jede Kombination wird in einer Hand mit Störkarten gefunden
	var want := {"high": "Ks 2h 5d", "pair": "Kh Ks 2d 7c 9h", "two_pair": "Kh Ks 7d 7c 2h", "three": "Kh Ks Kd 2c 7h", "straight": "5h 6s 7d 8c 9h Kd", "flush": "2h 5h 9h Jh Kh 3s 3d",
		"full_house": "Kh Ks Kd 7c 7h 2s", "four": "Kh Ks Kd Kc 7h", "straight_flush": "5h 6h 7h 8h 9h Ks", "royal_flush": "Ts Js Qs Ks As 2h", "five": "Kh Ks Kd Kc Kh 2s", "flush_house": "Kh Kh Kh 7h 7h 2s", "flush_five": "Kh Kh Kh Kh Kh 2s"}
	eq(want.size(), Content.hands.size(), "Alle Kombinationen abgedeckt")
	for h in want:
		var r := setup(want[h])
		var a := tips(r)
		ok(h in a.hands(), "%s gefunden, war %s" % [h, a.hands()])
		for q in a.by_hand:
			for o in a.by_hand[q]:
				var e := Poker.evaluate(o.ids.map(func(i): return r.cards[i]))
				ok(e.id == q and e.idx.size() == o.ids.size(), "%s: Karten ergeben genau diese Kombination" % q)
	# Vollständigkeit gegen alle Teilmengen
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 5
	for i in 40:
		var r := RunState.create("chaos" if i % 2 else "standard", "ASSI%d" % i)
		for id in r.cards:
			if rnd.randf() < 0.2: r.cards[id].trait = "wild"
			elif rnd.randf() < 0.2: r.cards[id].mat = ["holo", "obsidian"][rnd.randi() % 2]
		r.start_round()
		var all := {}
		for ids in Bot.combos(r.hand):
			var e := Poker.evaluate(ids.map(func(x): return r.cards[x]))
			if e.idx.size() == ids.size(): all[e.id] = true
		var got := tips(r).hands()
		ok(got.size() == all.size() and got.all(func(h): return all.has(h)), "Vollständig: %s gegen %s" % [got, all.keys()])


func test_assistent_varianten_und_auswahl() -> void:
	var r := setup("Kh Ks Kd 7c 7h 4s 4d")
	var a := tips(r)
	eq(a.variants("pair").size(), 5, "Drei Königspaare, ein Siebener-, ein Viererpaar")
	eq(a.variants("full_house").size(), 2, "Zwei Full House")
	var l := a.variants("pair")
	ok(range(l.size() - 1).all(func(i): return l[i].total.cmp(l[i + 1].total) >= 0), "Nach Punkten sortiert")
	var sel := [r.hand[3]]
	ok(a.variants("pair", sel).size() == 1 and a.variants("pair", sel)[0].ids == [r.hand[3], r.hand[4]], "Auswahl einer 7 führt zum Siebenerpaar")
	ok(a.hands(sel).all(func(h): return a.variants(h, sel).all(func(o): return sel[0] in o.ids)), "Alle Vorschläge enthalten die Auswahl")
	ok(a.best([r.hand[0], r.hand[3], r.hand[5]]).is_empty(), "Unvereinbare Auswahl: keine Empfehlung")
	# Nicht nominell, sondern nach Punkten
	r = setup("Kh Ks 2h 5h 9h Jh", ["binary_star"])
	r.levels.pair = 40
	eq(tips(r).best().hand, "pair", "Hoch gestuftes Paar schlägt Flush")


func test_assistent_regeln() -> void:
	# Superposition und Holo zählen wie beim Ausspielen
	var r := setup("Kh 7s 2d")
	r.cards[r.hand[1]].trait = "wild"
	ok("pair" in tips(r).hands(), "Superposition ergibt ein Paar")
	r = setup("2h 5h 9h Jh Ks")
	r.cards[r.hand[4]].mat = "holo"
	ok("flush" in tips(r).hands(), "Holo-Karte schließt den Flush")
	r.cards[r.hand[4]].mat = ""
	r.cards[r.hand[0]].mat = "obsidian"
	ok(not "flush" in tips(r).hands(), "Obsidian hat keine Farbe")
	# Entwertete Karten: die wertvollere Variante gewinnt
	r = boss({"debuff_suit": 1}, "Kh Kd 7s 7c", [], {})
	r.bosses.suit = 1
	eq(tips(r).variants("pair")[0].ids, [r.hand[2], r.hand[3]], "Paar ohne gesperrte Farbe bevorzugt")
	# Gesperrte Kombinationen werden nie empfohlen
	for id in Content.bosses:
		var q := boss({}, "Kh Ks 7d 7c 2s 3s 9s Js", ["background_noise"], {"id": id})
		q.bosses.rules = q._boss_rules(Content.bosses[id])
		q.bosses.hand = "pair"
		q.round_types = ["two_pair"]
		q.last_hand = "two_pair"
		var a := tips(q)
		var b := a.best()
		if b.is_empty(): continue
		var s := q.clone()
		var res := s.play(b.ids)
		ok(res.ok and res.total.m > 0.0, "Boss %s: Empfehlung ist spielbar und zählt" % id)
	# Verdeckte Karten bleiben unbekannt
	r = boss({"black_screen": 1}, "Kh Ks 7d 2c")
	r.hidden = [r.hand[0]]
	var a := tips(r)
	ok(not "pair" in a.hands() and a.by_hand.values().all(func(l): return l.all(func(o): return not r.hidden[0] in o.ids)), "Kennt keine verdeckten Karten")
	r = setup("Kh Ks", [], {"hands_left": 0})
	ok(tips(r).best().is_empty(), "Ohne Hände keine Empfehlung")
	r.phase = "shop"
	ok(tips(r).best().is_empty(), "Außerhalb der Runde keine Empfehlung")


## Der Kern: Assistent verändert nie etwas, zieht keinen Zufall und stimmt mit dem echten Ergebnis überein.
func test_assistent_veraendert_nichts() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 50
	var exact := 0
	for i in 120:
		var r := RunState.create(["chaos", "standard", "crystal"][i % 3], "TIPP%d" % i, ["arcade", "nightmare", "failure"][i % 3])
		r.extra["slots"] = 9
		var ids: Array = Content.anomalies.keys()
		for k in 6: r.gain_anomaly(ids[rnd.randi() % ids.size()])
		r.stage = 2 if i % 2 else 0
		if i % 6 == 1:
			r.bosses = {"id": Content.secret_bosses[i % 5], "suit": 1, "hand": "pair", "uid": -1, "group": "even", "secret": true}
			r.bosses["rules"] = r._boss_rules(Content.bosses[r.bosses.id])
		r.prepare_boss()
		r.start_round()
		if r.phase != "round": continue
		r.target = [9.0, 200]
		if r.discards_left > 0: r.discard(r.hand.slice(0, 2))
		var was := var_to_bytes(r.to_dict())
		var a := tips(r)
		if was != var_to_bytes(r.to_dict()):
			ok(false, "Assistent verändert Zustand: %s %s" % [r.bosses.id, r.anomalies.map(func(x): return x.id)])
			continue
		passed += 1
		var b := tips(r)
		eq(b.best().get("ids", []), a.best().get("ids", []), "Deterministisch")
		var o := a.best()
		if o.is_empty(): continue
		var res := r.play(o.ids)
		ok(res.ok, "Empfehlung ist spielbar")
		if not o.uncertain:
			exact += 1
			# Unentdeckte Synergien verschweigt die Vorschau absichtlich
			var hid_syn := Synergy.active(r).any(func(s): return not s.id in Synergy.known)
			ok(res.total.cmp(o.total) == 0 or hid_syn, "Vorschau stimmt: %s gegen %s bei %s" % [o.total.fmt(), res.total.fmt(), r.anomalies.map(func(x): return x.id)])
	ok(exact > 20, "Genügend sichere Vorschauen verglichen (%d)" % exact)


func test_assistent_leistung() -> void:
	for n in [8, 10, 12]:
		var r := RunState.create("standard", "SCHNELL")
		r.extra["hand_size"] = n - 8
		r.start_round()
		var a := PokerAssistant.new()
		a.update(r)
		var worst := 0
		var steps := 0
		var t0 := Time.get_ticks_usec()
		while not a.done:
			var t := Time.get_ticks_usec()
			a.work(3000)
			worst = maxi(worst, Time.get_ticks_usec() - t)
			steps += 1
		print("     %d Handkarten: %.1f ms gesamt, %d Portionen, größte %.1f ms" % [n, (Time.get_ticks_usec() - t0) / 1000.0, steps, worst / 1000.0])
		ok(steps < 200, "Läuft in begrenzten Portionen")
		ok(not a.update(r), "Ohne Änderung keine neue Berechnung")
		r.levels.pair += 1
		ok(a.update(r), "Nach einer Änderung neu")


# ------------------------------------------------------------ Fusion, Entwicklung, Werkstatt, Flüche

func shop_run(anoms := [], money := 60) -> RunState:
	var r := RunState.create("standard", "LADEN")
	r.extra["slots"] = 9
	for a in anoms: r.gain_anomaly(a)
	r.phase = "shop"
	r.money = money
	r.new_probe()
	r.workshop = {"open": true, "left": 3, "fused": false, "offers": [{"kind": "trait", "id": "wild", "price": 9, "sold": false}]}
	return r


func test_neue_inhalte_vollstaendig() -> void:
	ok(Content.fusions.size() >= 12 and Content.special.cursed.size() >= 12 and Content.evolutions.size() >= 15 and Content.synergies.size() >= 15 and Content.events.size() >= 20 and Content.secret_bosses.size() >= 5, "Mindestumfang")
	for id in Content.special.fused + Content.special.evolved + Content.special.cursed:
		ok(not id in Content.anomaly_order, "%s taucht nicht zufällig im Shop auf" % id)
		ok(ResourceLoader.exists("res://assets/art/an_%s.png" % id), "Bild für " + id)
	for e in Content.events:
		ok(ResourceLoader.exists("res://assets/art/ev_%s.png" % e.id) and e.opts.size() >= 2 and e.opts[-1].ops.is_empty() and not e.opts[-1].has("need"), "%s: ablehnbar" % e.id)
	for b in Content.secret_bosses: ok(ResourceLoader.exists("res://assets/art/boss_%s.png" % b), "Bild für " + b)
	for s in Content.synergies: ok(s.need.all(func(x): return Content.anomalies.has(x)), "Zutaten für " + s.id)
	for l in ["de", "en"]:
		Meta.settings.lang = l
		for id in Content.special.cursed: ok(T.bad(Content.anomalies[id]) != "" and T.bad(Content.anomalies[id]) in T.full(Content.anomalies[id]), "%s nennt den Nachteil (%s)" % [id, l])
		for id in Content.anomalies: ok(not "{" in T.desc(Content.anomalies[id]), "%s ohne offene Platzhalter: %s" % [id, T.desc(Content.anomalies[id])])
		for s in Content.synergies: ok(not "{" in T.desc(s), "Synergietext %s" % s.id)
	Meta.settings.lang = "de"


func test_fusionen() -> void:
	for f in Content.fusions:
		var r := shop_run([f.b, "background_noise", f.a])
		var m := r.money
		var res := Fusion.fuse(r, f.id)
		ok(res.ok, "Rezept " + f.id)
		eq([r.anomalies.size(), r.anomalies[0].id, r.money], [2, f.id, m - f.cost], "Zutaten verbraucht, Preis bezahlt: " + f.id)
		ok(not Fusion.fuse(r, f.id).ok, "Nur eine Fusion je Besuch")
		ok(f.de != "" and f.en != "" and f.cost > 0, "Nachteil und Kosten: " + f.id)
	var r := shop_run(["cassette_loop", "synthesizer"], 2)
	eq(Fusion.fuse(r, "analog_echo").err, "money", "Zu teuer")
	r.money = 50
	r.workshop = {}
	ok(not Fusion.fuse(r, "analog_echo").ok and r.anomalies.size() == 2, "Ohne Werkstatt keine Fusion")
	r = shop_run(["binary_star", "three_body"])
	r.anomalies[0].id = "twin_pulsar"
	ok(Fusion.fuse(r, "trinary").ok, "Entwickelte Form zählt als Zutat")


func test_entwicklungen() -> void:
	for e in Content.evolutions:
		var r := setup("Kh Ks", [e.base])
		r.anomalies[0]["evo"] = float(e.n)
		r.target = [1.0, 0]
		r.play(r.hand.duplicate())
		eq(r.anomalies[0].id, e.id, "Entwickelt sich beim Rundensieg: " + e.base)
		ok(Evolution.rule(e.id).is_empty(), "Höchstens einmal: " + e.id)
		var q := setup("Kh Ks", [e.base])
		q.era = 0
		q.anomalies[0]["evo"] = float(e.n)
		q.target = [1.0, 0]
		q.play(q.hand.duplicate())
		eq(q.anomalies[0].id, e.base, "Alter Durchlauf bleibt unverändert")
	var r := setup("Kh Ks 7h 7s", ["binary_star"])
	Scoring.preview(r, r.hand.slice(0, 2))
	eq(Evolution.progress(r.anomalies[0]), 0.0, "Vorschau zählt nicht")
	r.play(r.hand.slice(0, 2))
	eq(Evolution.progress(r.anomalies[0]), 1.0, "Echte Hand zählt")
	# Entwickelte Fassung ist besser, aber höchstens gut doppelt so stark
	for e in Content.evolutions:
		var best := [0.0, 0.0]
		for k in 2:
			var t := setup("6s 6h 6d 6c Kh Kd 5h", [e.base if k == 0 else e.id])
			t.destroyed = 8
			t.hands_left = 1
			best[k] = tips(t).best().total.to_float()
		ok(best[1] >= best[0] * 0.999 and best[1] <= best[0] * 2.2, "%s bleibt im Rahmen: %s" % [e.id, best])


func test_werkstatt() -> void:
	var r := shop_run(["background_noise", "synthesizer"])
	ok(Workshop.boost(r, r.anomalies[0].uid).ok and Evolution.progress(r.anomalies[0]) == ceilf(Evolution.rule("background_noise").n * 0.34), "Entwicklung beschleunigt")
	ok(Workshop.boost(r, r.anomalies[1].uid).ok and r.anomalies[1].n > 0, "Wachstum beschleunigt")
	var id: int = r.probe[0]
	eq(Workshop.remod(r, id).err, "no_mod", "Karte ohne Modifikation")
	r.cards[id].mat = "gold"
	ok(Workshop.remod(r, id).ok and not r.cards[id].mat in ["", "gold"], "Umbau würfelt ein anderes Material")
	eq(r.workshop.left, 0, "Drei Arbeiten verbraucht")
	ok(not Workshop.cleanse(r, id).ok, "Danach ist Schluss")
	r = shop_run()
	id = r.probe[1]
	r.cards[id].trait = "burned"
	r.cards[id].mat = "gold"
	ok(Workshop.cleanse(r, id).ok and r.cards[id].trait == "" and r.cards[id].mat == "gold", "Reinigung entfernt nur Schaden")
	ok(Workshop.install(r, 0, id).ok and r.cards[id].trait == "wild" and not Workshop.install(r, 0, id).ok, "Seltenes Teil einmal einbaubar")
	var hits := 0
	for i in 400:
		var q := RunState.create("standard", "WS%d" % i)
		q.stage = i % 3
		Workshop.roll(q)
		if not q.workshop.is_empty(): hits += 1
	ok(hits > 40 and hits < 160, "Werkstatt nur gelegentlich: %d von 400" % hits)


func test_verfluchte() -> void:
	var r := setup("Kh Qs 9d 7c 2h", ["blood_circuit"])
	var last: int = r.hand[4]
	r.cards[r.hand[0]].s = 1
	for i in r.hand: r.cards[i].s = 1
	r.play(r.hand.duplicate())
	ok(not r.cards.has(last), "Blood Circuit zerstört die letzte von fünf")
	r = setup("Kh Ks", ["dead_channel"])
	eq(total(r), 20.0, "Dead Channel entwertet Bildkarten")
	r = shop_run()
	var m := r.money
	r.gain_anomaly("system_debt")
	eq(r.money, m + 14, "System Debt zahlt sofort")
	eq(r.contracts.size(), 1, "und läuft als Vertrag")
	r = setup("Kh Ks 2d 3c 4s 7h", ["broken_clock"], {"discards_left": 5, "hands_left": 2})
	r.discard([r.hand[2]])
	eq(r.hands_left, 2, "Broken Clock: erster Abwurf frei")
	r.discard([r.hand[2]])
	eq(r.hands_left, 1, "Zweiter kostet eine Hand")
	r.discard([r.hand[2]])
	eq([r.hands_left, r.phase], [1, "round"], "Letzte Hand bleibt")
	r = setup("Kh Ks", ["black_cassette", "background_noise"])
	ok(not r.is_disabled(r.anomalies[1]), "Black Cassette: erste Hand läuft")
	r.turn = 1
	ok(r.is_disabled(r.anomalies[1]), "zweite Hand fällt der Nachbar aus")
	r = setup("Kh Ks", ["parasite"], {"target": [1.0, 0], "money": 30})
	r.play(r.hand.duplicate())
	eq([int(r.reward.upkeep), r.anomalies[0].n > 0], [1, true], "Parasite wächst und kostet")
	r = setup("Kh Ks", ["glass_crown"], {"target": [1.0, 0], "hands_left": 1})
	r.play(r.hand.duplicate())
	eq(r.anomalies.size(), 0, "Glass Crown zerbricht in der letzten Hand")
	r = setup("Kh Ks", ["vampire_tape"])
	r.cards[r.hand[0]].mat = "gold"
	var id: int = r.hand[0]
	r.play(r.hand.duplicate())
	eq([r.cards[id].mat, r.anomalies[0].n], ["", 3.0], "Vampire Tape saugt aus")
	r = setup("Kh Ks", ["overflow"])
	r.phase = "briefing"
	r.start_round()
	eq([r.hands_left, r.hand.size()], [3, 10], "Overflow: mehr Karten, weniger Hände")
	r = setup("Kh Ks", ["tax_haven"])
	eq(r.stat("discards"), int(Content.balance.discards) + int(Content.decks.standard.mods.get("discards", 0)) - 1, "Tax Haven kostet einen Abwurf")
	r = shop_run()
	var p := Shop.price(r, 100)
	r.gain_anomaly("red_alert")
	ok(Shop.price(r, 100) > p, "Red Alert verteuert Preise")
	r = RunState.create("standard", "NP")
	r.stage = 2
	r.bosses.rules = {}
	var a := r.target_for(1, 2)
	r.gain_anomaly("null_pointer")
	near(r.target_for(1, 2).to_float(), a.to_float() * 1.3, "Null Pointer hebt Bossziele")
	# Keine unvermeidbare Niederlage: jede verfluchte lässt sich verkaufen, spielen bleibt möglich
	for c0 in Content.special.cursed:
		var q := setup("Kh Ks 7d 7c 2s", [c0])
		ok(q.hands_left >= 1 and tips(q).by_hand.size() > 0, "%s: Runde bleibt spielbar" % c0)
		var s := shop_run([c0])
		ok(Shop.sell_anomaly(s, s.anomalies[0].uid).ok, "%s verkäuflich" % c0)


# ------------------------------------------------------------ Ereignisse, Wege, Synergien, Bosse

func test_ereignisse() -> void:
	for e in Content.events:
		for i in e.opts.size():
			for k in 6:
				var r := shop_run(["background_noise", "synthesizer", "echo"], 40)
				r.extra["slots"] = 1
				r.sector = 5
				for id in r.cards.keys().slice(0, 6): r.cards[id].trait = "burned"
				r.destroy_card(r.cards.keys()[9])
				r.rng.setup("EV%d" % k)
				Events.start(r, e.id)
				var q := r.clone()
				ok(q != null, "%s speicherbar" % e.id)
				var why := Events.blocked(r, e.opts[i])
				var before := var_to_bytes(r.to_dict())
				var res := Events.choose(r, i)
				eq(res.ok, why == "", "%s/%d wählbar" % [e.id, i])
				if not res.ok:
					eq(var_to_bytes(r.to_dict()), before, "Gesperrte Option ändert nichts")
					Events.choose(r, e.opts.size() - 1)
				else:
					Events.choose(q, i)
					eq(var_to_bytes(q.to_dict()), var_to_bytes(r.to_dict()), "%s/%d: gleicher Seed, gleiches Ergebnis" % [e.id, i])
				ok(not Events.choose(r, 0).ok, "Nur eine Wahl")
				ok(r.money >= 0 and r.cards.size() >= 5 and r.is_valid(), "%s/%d hinterlässt gültigen Zustand" % [e.id, i])
				ok(Events.leave(r).ok and r.phase == "shop", "Weiter in den Shop")
		# Ablehnen ist folgenlos
		var n := shop_run(["echo"], 12)
		Events.start(n, e.id)
		Events.choose(n, e.opts.size() - 1)
		eq([n.money, n.anomalies.size(), n.cards.size(), n.next_target, n.global_x], [12, 1, 52, 1.0, 1.0], "%s ablehnen" % e.id)


func test_routen() -> void:
	var offered := 0
	for i in 300:
		var r := RunState.create("standard", "WEG%d" % i)
		eq(r.route, "std", "Standard ist vorausgewählt")
		if r.route_offer.is_empty(): continue
		offered += 1
		if offered > 40: continue
		r.stage = r.route_offer.stage
		var o := Routes.offered(r)
		ok(o[0] == "std" and o.size() == 3, "Klassischer Weg immer dabei")
		var base := r.target_for(1, r.stage).to_float()
		for id in o:
			ok(Routes.choose(r, id), "Wählbar: " + id)
			near(r.target_for(1, r.stage).to_float(), floorf(base * Routes.DATA[id].target), "Ziel auf Weg " + id)
		Routes.choose(r, "std")
		eq(r.target_for(1, r.stage).to_float(), base, "Zurück zum Standardziel")
		ok(not Routes.choose(r, "quatsch"), "Unbekannter Weg")
	ok(offered > 60 and offered < 150, "Angebote in gut einem Drittel der Sektoren: %d von 300" % offered)
	for id in ["risk", "eco", "unknown"]:
		var r := RunState.create("standard", "WEGLAUF")
		r.route_offer = {"stage": 0, "opts": [id], "event": "synth_monk"}
		Routes.choose(r, id)
		r.start_round()
		r.target = [1.0, 0]
		r.play([r.hand[0]])
		eq(int(r.reward.route), Routes.DATA[id].get("reward", 0), "Belohnung auf Weg " + id)
		r.collect_reward()
		eq(r.phase == "event", id == "unknown" or not r.event.is_empty(), "Unbekannter Weg führt zum Ereignis")
		eq(r.route, "std", "Danach wieder Standard")


func test_synergien() -> void:
	var keep := Synergy.known
	Synergy.known = []
	for s in Content.synergies:
		var r := setup("7h 7s 7d 7c 2h", s.need)
		eq(Synergy.active(r).map(func(x): return x.id).has(s.id), true, "Aktiv: " + s.id)
		r.anomalies.pop_back()
		ok(not Synergy.active(r).any(func(x): return x.id == s.id), "Fehlt eine Zutat, ruht " + s.id)
		var q := setup("7h 7s", s.need)
		q.era = 0
		eq(Synergy.active(q).size(), 0, "Alte Durchläufe ohne Synergien")
	var r := setup("Kh Ks", ["midnight_driver", "turbo_button"])
	var v: float = Scoring.preview(r, r.hand.duplicate()).total.to_float()
	var res := r.play(r.hand.duplicate())
	ok(res.events.any(func(e): return e.k == "synergy" and e.id == "night_drive") and res.total.to_float() > v, "Erste Auslösung wird gemeldet, Vorschau verrät nichts")
	Synergy.known = ["night_drive"]
	r = setup("Kh Ks", ["midnight_driver", "turbo_button"])
	v = Scoring.preview(r, r.hand.duplicate()).total.to_float()
	near(total(r), v, "Bekannte Synergie steckt in der Vorschau")
	Synergy.known = keep


func test_geheime_bosse() -> void:
	for id in Content.secret_bosses:
		for d in Content.difficulties:
			var r := RunState.create("standard", "GEHEIM" + id, d)
			r.sector = 8 if id == "machine" else 6
			r._setup_sector()
			r.stage = 2
			r.extra["slots"] = 9
			eq(SecretBoss.available(r), "", "Ohne Bedingung verborgen")
			var normal: String = r.bosses.id
			r.lost_anoms = 9 if id == "ghost_protocol" else 0
			r.destroyed = 30 if id == "zero_signal" else 0
			r.secrets = ["collector"] if id == "machine" else []
			if id == "collector":
				for c0 in r.cards.values().slice(0, 20): c0.mat = "gold"
			if id == "architect":
				for a in ["background_noise", "regolith", "background_noise", "regolith", "background_noise", "regolith"]: r.gain_anomaly(a)
			eq(SecretBoss.available(r), id, "Bedingung erfüllt: %s (%s)" % [id, d])
			ok(SecretBoss.challenge(r).ok and r.bosses.id == id, "Herausgefordert")
			ok(SecretBoss.back_out(r).ok and r.bosses.id == normal, "Rücktritt möglich")
			SecretBoss.challenge(r)
			ok(r.clone() != null, "Speicherbar")
			r.start_round()
			ok(r.phase == "round" and r.hands_left >= 1 and r.hand.size() >= 4, "Spielbar")
			ok(not tips(r).best().is_empty(), "%s (%s): Assistent findet eine zählende Hand" % [id, d])
			r.target = [1.0, 0]
			r.play(tips(r).best().ids)
			ok(id in r.secrets and int(r.reward.secret) == SecretBoss.REWARD, "Sieg zählt und zahlt")
	for i in 200:
		var r := RunState.create("standard", "NORMAL%d" % i)
		ok(not Content.bosses[r.bosses.id].get("secret", false), "Nie im normalen Bosspool")


func test_rangliste() -> void:
	var keep := Meta.scores
	Meta.scores = {}
	for i in 13:
		var r := RunState.create("standard", "", "vhs")
		r.points = [1.0 + i % 9, 3 + i % 4]
		r.assist_used = i % 3
		Scores.enter(r, "re%d" % i)
		eq(Scores.enter(r, "xx"), -1, "Kein doppelter Eintrag")
	var l := Scores.list("classic", "vhs")
	eq(l.size(), Scores.KEEP, "Höchstens zehn Einträge")
	ok(range(l.size() - 1).all(func(i): return Scores.value(l[i]).cmp(Scores.value(l[i + 1])) >= 0), "Sortiert")
	ok(["name", "points", "mult", "sector", "deck", "diff", "seed", "date", "time", "assist"].all(func(k): return l[0].has(k)), "Alle Angaben vorhanden")
	eq(Scores.list("classic", "arcade").size(), 0, "Stufen getrennt")
	var s := RunState.create("standard", "FEST", "vhs")
	eq(Scores.mode(s), "seed", "Eigener Seed eigene Liste")
	s.endless = true
	eq(Scores.mode(s), "endless", "Endlos eigene Liste")
	eq(Scores.clean("ä!r7xx"), "R7X", "Initialen bereinigt")
	Meta.save()
	Meta.scores = {}
	Meta._absorb(SaveStore.read(Meta.META_FILE))
	eq(Meta.scores.size(), 1, "Überlebt Neustart")
	Meta.scores = keep


## Assistent darf keine Freischaltung verhindern
func test_assistent_und_herausforderungen() -> void:
	var r := RunState.create("standard", "HA")
	r.phase = "won"
	var a := Challenges.fresh(r, [])
	r.assist_used = 2
	eq(Challenges.fresh(r, []), a, "Gleiche Herausforderungen mit und ohne Assistent")


## Echte Spielstände aus 0.4.1, dort 40 Schritte weitergespielt. Hier muss exakt dasselbe herauskommen.
func test_spielstaende_041() -> void:
	var old := SaveStore.dir
	SaveStore.dir = "res://tests/fixtures/"
	for n in ["runde", "shop", "boss"]:
		var r := RunState.from_dict(SaveStore.read("run_%s_041.sav" % n))
		ok(r != null and r.era == 0, "%s ladbar, alte Regeln" % n)
		LegacyPlay.advance(r, 40)
		var want := SaveStore.read("run_%s_041_danach.sav" % n)
		var got := LegacyPlay.digest(r)
		for f in want:
			var a = got[f]
			if f == "rng":
				a = {}
				for k in want.rng: a[k] = got.rng.get(k)
			eq(a, want[f], "%s nach 40 Schritten: %s" % [n, f])
		ok(r.workshop.is_empty() and r.seen_events.is_empty() and r.route_offer.is_empty(), "Keine neuen Mechaniken mitten im Lauf")
	var keep := [Meta.settings.duplicate(true), Meta.stats.duplicate(true), Meta.done.duplicate()]
	Meta._absorb(SaveStore.read("meta_041.sav"))
	eq([Meta.settings.assist, Meta.settings.soundtrack, Meta.settings.speed, Meta.stats.won, Meta.done], [-1, "hybrid", 2.0, 7, ["fast_win"]], "Fortschritt erhalten, Assistent fragt einmal nach")
	Meta.settings = keep[0]
	Meta.stats = keep[1]
	Meta.done = keep[2]
	SaveStore.dir = old


## Neue Zufallsströme dürfen Karten- und Shopfolge alter Seeds nicht verschieben
func test_neue_stroeme_getrennt() -> void:
	var a := RunState.create("standard", "STROM")
	var b := RunState.create("standard", "STROM")
	b.era = 0
	for q in [a, b]:
		for s in q.rng.state.keys(): if s in ["event", "route", "workshop"]: q.rng.state.erase(s)
		q.start_round()
	eq(a.draw, b.draw, "Gleiche Kartenfolge")
	for q in [a, b]:
		q.target = [1.0, 0]
		q.play([q.hand[0]])
		q.phase = "shop"
		Shop.stock(q, true)
	eq(a.shop_items.filter(func(i): return not i.has("cursed")), b.shop_items, "Gleiches Angebot")


# ------------------------------------------------------------ Beschreibungen, Analyse, Labor (0.5.1)

func plain(t: String) -> String:
	return RegEx.create_from_string("\\[img[^\\]]*\\][^\\[]*\\[/img\\] ?|\\[/?[a-z]+[^\\]]*\\]").sub(t, "", true)


## Jede Zahl der Regeldaten muss als Platzhalter im Text stehen, und zwar in der Farbe ihrer Wirkung.
## So kann ein additiver Wert nie als Faktor beschrieben sein und keine Wirkung unerwähnt bleiben.
func test_texte_passen_zu_regeln() -> void:
	var tag := {"points": "p", "card_bonus": "p", "mult": "m", "coin": "m", "xmult": "x", "money": "l"}
	for id in Content.anomalies:
		var d: Dictionary = Content.anomalies[id]
		for k in 2:
			var lang: String = ["de", "en"][k]
			var s: String = d[lang][1] + (" " + d.bad[k] if d.get("bad") is Array else "")
			var inside := func(token: String, col: String) -> bool:
				for m in RegEx.create_from_string("<%s>([^<]*)</>" % col).search_all(s):
					if token in m.get_string(1): return true
				return false
			for i in d.fx.size():
				var f: Dictionary = d.fx[i]
				var what := "%s/%s fx%d %s" % [id, lang, i, f["do"]]
				if tag.has(f["do"]):
					var c: String = tag[f["do"]]
					if f.v is Array:
						if f.v[2] in ["mem"]: ok("nächsten Hand" in s or "vorigen Hand" in s or "next hand" in s or "previous hand" in s, what + " Speicher")
						elif f.v[2] == "rank": ok("Kartenwert" in s or "rank" in s, what + " Kartenwert")
						else:
							if f.v[2] == "stack": ok(inside.call("{%db}" % i, c), what + " Startwert")
							else:
								ok(inside.call("{%d}" % i, c) or "{%da}" % i in s, what + " Wert je Einheit")
								ok(f.v[0] == 0 or inside.call("{%db}" % i, c), what + " Grundwert")
							ok(f.v.size() < 4 or "{%dc}" % i in s or (id == "scrap_reactor" and "{2c}" in s), what + " Obergrenze")
					else:
						ok(inside.call("{%d}" % i, c), what + " Wert in passender Farbe")
						if f["do"] == "xmult": ok("×{%d}" % i in s, what + " als Faktor geschrieben")
						elif f["do"] in ["points", "mult"]: ok("+{%d}" % i in s, what + " als Summe geschrieben")
				elif f["do"] in ["grow", "drain"] and f.v > 0: ok("{%d}" % i in s, what + " Wachstum")
				elif f["do"] in ["store_points"]: ok("{%d%%}" % i in s, what + " Anteil")
				elif f["do"] in ["destroy_card", "destroy_played", "destroy_last"]: ok("zerstört" in s or "destroy" in s, what)
				elif f["do"] in ["self_destroy"]: ok(d.get("bad") is Array, what + " als Nachteil")
				elif f["do"] == "retrigger": ok("erneut" in s or "trigger" in s, what)
				for q in f.get("if", []):
					if q[0] == "chance": ok("{c%d}" % i in s, what + " Chance genannt")
			for p in d.get("passive", {}):
				if d.passive[p] < 0 or p in ["price", "boss_target"]: ok(d.get("bad") is Array, "%s: %s als Nachteil" % [id, p])
			if d.get("cat", "") == "cursed": ok(d.get("bad") is Array, id + ": Nachteil vorhanden")


func test_texte_form() -> void:
	var all := []
	for id in Content.anomalies: all.append(["anomaly " + id, Content.anomalies[id]])
	for l in [Content.consumables, Content.decks, Content.resonance, Content.synergy, Content.modules, Content.packs, Content.invest, Content.mods.material, Content.mods.trait, Content.mods.seal]:
		for id in l: all.append([id, l[id]])
	for e in Content.events: for o in e.opts: all.append(["event " + e.id, o])
	for lang in ["de", "en"]:
		Meta.settings.lang = lang
		for x in all:
			var s := plain(T.desc(x[1]))
			var b := plain(T.bad(x[1]))
			ok(not "{" in s + b and not "<" in s + b, "%s (%s) ohne offene Platzhalter: %s %s" % [x[0], lang, s, b])
			ok(s.length() <= 215 and b.length() <= 150, "%s (%s) kurz genug: %d/%d" % [x[0], lang, s.length(), b.length()])
			for w in ["gelegentlich", "manchmal", "unter bestimmten", "eventuell", "sometimes", "occasionally", "Mult ", "Mult.", " mult "]: ok(not w in s + b + " ", "%s ohne „%s“" % [x[0], w])
			var tip := T.advice(x[1])
			ok(tip.length() <= 95, "%s Tipp kurz: %d" % [x[0], tip.length()])
			if lang == "en": ok(not "ß" in s and not " der " in s and not " und " in s, "%s ist übersetzt" % x[0])
		for b in Content.bosses.values(): ok(not "{" in T.boss_desc(b, null), "Bosstext " + b.id)
	Meta.settings.lang = "de"


## Aussagen in Texten und Tipps, die sich nicht aus einer Zahl ergeben
func test_aussagen_der_texte() -> void:
	var r := setup("Kh Ks", ["cassette_loop"], {"target": [1.0, 0]})
	r.play(r.hand.duplicate())
	r.phase = "briefing"
	r.start_round()
	eq(r.last_hand, "pair", "Letzte Hand der vorigen Runde zählt für Cassette Loop")
	r = setup("Kh Ks", ["quantum_core"])
	r.cards[r.hand[0]].trait = "wild"
	ok(total(r, 1) > 11.0, "Superposition löst Quantenkern aus")
	r = setup("4h 4s", ["parity_check"])
	eq(total(r), floorf(18.0 * 2 * 1.7), "Paar aus Zahlenkarten erfüllt den Paritätsprüfer")
	r = setup("Kh Ks", ["parity_check"])
	eq(total(r), 60.0, "Bildkarten nicht")
	r = setup("Kh Ks", ["regolith", "supernova"])
	eq(total(r), (30.0 + 24 + 45) * 2 * 10, "Supernova verdoppelt, was links davon kam (mit Fusion +24)")
	r = setup("Kh Ks", ["supernova", "regolith"])
	eq(total(r), ((30.0 + 24) * 2 + 45) * 10, "Punkte rechts davon nicht")
	r = setup("7h 7s 7d", [])
	for i in r.hand: r.cards[i].mat = "plasma"
	eq(total(r), 51.0 * 30, "Drei Plasmakarten geben +27")
	r = setup("Kh Ks", [])
	r.cards[r.hand[0]].mat = "crystal"
	r.cards[r.hand[0]].seal = "time"
	r.play(r.hand.duplicate())
	eq(r.cards.values().filter(func(c0): return c0.mat == "crystal")[0].wear, 1, "Wiederholung nutzt Kristall nicht zusätzlich ab")
	eq(int(Content.balance.interest_cap) + int(Content.decks.economy.mods.interest_cap), 7, "Sparbonus des Wirtschaftsdecks")
	r = setup("5h 5s 5d 3c 3h", ["prime_sieve"])
	ok(r.play(r.hand.duplicate()).events.filter(func(e): return e.k == "mult").size() == 5, "Primzahlsieb trifft fünfmal")
	r = setup("2h 5h 9h Jh Kh", ["chain_reaction"])
	eq(r.play(r.hand.duplicate()).events.filter(func(e): return e.k == "mult").reduce(func(a, e): return a + e.v, 0.0), 15.0, "Kettenreaktion: zehnmal 1,5")


func test_beispiele() -> void:
	var n := 0
	for id in Content.anomalies:
		var e := Sandbox.example(id)
		if e.is_empty(): continue
		n += 1
		ok(BigNumber.from_array(e.first[2]).cmp(BigNumber.from_array(e.then[2])) != 0, id + ": Beispiel zeigt einen Unterschied")
		for f in [e.first, e.then]:
			var t := BigNumber.from_array(f[0]).mul(BigNumber.from_array(f[1])).floored()
			ok(t.cmp(BigNumber.from_array(f[2])) == 0, id + ": Punkte × Multiplikator = Ergebnis")
		ok(CardInfo.example(id) != "", id + ": Beispieltext")
	ok(n >= 85, "Beispiele für %d Anomalien" % n)


## Die Analyse rechnet aus ihren eigenen Zeilen exakt auf das echte Ergebnis hoch und verändert nichts.
func test_wertungsanalyse() -> void:
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 77
	var checked := 0
	for i in 160:
		var r := RunState.create(["chaos", "standard", "crystal"][i % 3], "ANALYSE%d" % i, ["arcade", "nightmare"][i % 2])
		r.extra["slots"] = 9
		var pool: Array = Content.anomalies.keys()
		for k in 6: r.gain_anomaly(pool[rnd.randi() % pool.size()])
		r.stage = 2 if i % 3 == 0 else 0
		r.global_x = 1.5 if i % 4 == 0 else 1.0
		r.prepare_boss()
		r.start_round()
		if r.phase != "round": continue
		r.target = [9.0, 200]
		var twin := r.clone()
		var ids := r.hand.slice(0, 1 + i % 5)
		var ctx := Analysis.context(r)
		var res := r.play(ids)
		var log := Analysis.build(res, ctx)
		AnalysisPanel.overview(log)
		AnalysisPanel.sequence(log)
		twin.play(ids)
		eq(var_to_bytes(r.to_dict()), var_to_bytes(twin.to_dict()), "Analyse verändert den Zustand nicht")
		if res.blocked:
			ok(log.blocked, "Gesperrte Hand erkannt")
			continue
		var P := BigNumber.from_array(log.base[0])
		var M := BigNumber.from_array(log.base[1])
		var by_sum := Analysis.summary(log)
		for l in log.lines:
			match l.k:
				"points", "card_bonus": P.addf(l.v)
				"mult": M.addf(l.v)
				"xmult": M.mulf(l.v)
				"xpoints": P.mulf(l.v)
				"level":
					P = BigNumber.from_array(l.P)
					M = BigNumber.from_array(l.M)
			ok(absf(M.to_float() - BigNumber.from_array(l.M).to_float()) <= maxf(1e-6, absf(M.to_float()) * 1e-6), "Zwischenstand nach %s" % l.k)
		var got := P.floored().to_float() * maxf(0.0, M.to_float())
		ok(absf(got - res.total.to_float()) <= maxf(1.0, res.total.to_float() * 1e-5), "Nachgerechnet %s, echt %s" % [got, res.total.to_float()])
		ok(by_sum.all(func(s): return AnalysisPanel.source(s.src, -1, ctx) != "?"), "Alle Quellen benannt")
		checked += 1
	ok(checked > 100, "Genügend Hände geprüft: %d" % checked)


func test_kartenzustand() -> void:
	var r := setup("7h 7s 7d", ["echo", "turbo_button", "entropy", "black_hole"])
	var was := var_to_bytes(r.to_dict())
	for a in r.anomalies: CardInfo.state(r, a)
	CardInfo.synergies(r, "salvage_team")
	eq(var_to_bytes(r.to_dict()), was, "Anzeige verändert nichts")
	var txt := func(i: int) -> String: return plain("\n".join(CardInfo.state(r, r.anomalies[i])))
	ok("in 3 gewerteten Karten" in txt.call(0) and "Runde: 5" in txt.call(1), "Ausgangslage")
	r.play(r.hand.slice(0, 2))
	ok("nächste gewertete Karte" in txt.call(0), "Echo zählt mit: " + txt.call(0))
	ok("Runde: 3" in txt.call(1), "Turbo Button zählt herunter: " + txt.call(1))
	r.destroy_card(r.cards.keys()[0])
	ok("Zerstörte Karten: 1" in txt.call(2) and "+6 Multiplikator" in txt.call(2), "Entropie aktuell: " + txt.call(2))
	r.anomalies[3].n = 0.8
	ok("×2,3 Multiplikator" in txt.call(3), "Schwarzes Loch aktuell: " + txt.call(3))
	r.stasis_uid = r.anomalies[2].uid
	ok("durch den boss abgeschaltet" in txt.call(2).to_lower(), "Abgeschaltet durch Boss")
	var q := setup("Kh Ks", ["background_noise", "regolith"])
	ok("Resonanz aktiv: Fusion" in plain("\n".join(CardInfo.state(q, q.anomalies[0]))), "Resonanz angezeigt")


func test_synergiehinweise() -> void:
	var keep := Synergy.known
	Synergy.known = []
	var r := setup("Kh Ks", ["black_hole"])
	ok(CardInfo.synergies(r, "salvage_team").any(func(s): return "zerstört Karten" in s) and CardInfo.synergies(r, "entropy").any(func(s): return "Fusion" in s), "Schwarzes Loch stärkt Bergungsteam, fusioniert mit Entropie")
	r = setup("Kh Ks", ["midnight_driver"])
	ok(not CardInfo.synergies(r, "turbo_button").any(func(s): return "Night Drive" in s), "Unentdeckte Synergie bleibt geheim")
	Synergy.known = ["night_drive"]
	ok(CardInfo.synergies(r, "turbo_button").any(func(s): return "Night Drive" in s), "Entdeckte wird genannt")
	Synergy.known = keep
	eq(CardInfo.why("background_noise", "recycler"), "", "Kein erfundener Zusammenhang")
	ok(CardInfo.why("recycler", "economy_flame") != "" and CardInfo.why("solar_wind", "protocol_chief") != "" and CardInfo.why("small_moons", "protocol_chief") == "", "Zusammenhänge aus den Daten")
	# Behauptete Zerstörer zerstören wirklich, Nutznießer werden wirklich stärker
	for a in ["entropy", "salvage_team", "event_horizon", "scrap_reactor", "heat_death"]:
		var x := setup("Kh Ks", [a])
		var t: float = Scoring.preview(x, x.hand.duplicate()).total.to_float()
		x.destroyed = 5
		ok(Scoring.preview(x, x.hand.duplicate()).total.to_float() > t, a + " wächst mit zerstörten Karten")


func test_labor_und_training_ohne_folgen() -> void:
	var snap := func() -> PackedByteArray: return var_to_bytes([Meta.settings, Meta.stats, Meta.history, Meta.done, Meta.found, Meta.scores, Meta.learned])
	var before: PackedByteArray = snap.call()
	SaveStore.remove(Meta.RUN_FILE)
	for id in Content.anomalies:
		var r := Sandbox.make([id, "background_noise"])
		for h in Sandbox.HANDS:
			r.phase = "round"
			r.hands_left = 3
			var ids := Sandbox.deal(r, h)
			eq(Poker.evaluate(ids.map(func(i): return r.cards[i])).id, h, "Vorbereitete Hand " + h)
			ok(r.play(ids).ok, "Labor spielt " + h)
	eq(snap.call(), before, "Statistik, Freischaltungen und Rangliste unberührt")
	ok(SaveStore.read(Meta.RUN_FILE).is_empty(), "Kein Spielstand angelegt")
	eq(Training.MODULES.size(), 12, "Zwölf Module")
	var seen := {}
	for m in Training.MODULES:
		for s in m.steps:
			ok(not seen.has(s.id), "Aufgabe eindeutig: " + s.id)
			seen[s.id] = true
			for l in ["de", "en"]: ok(s[l][1].length() <= 175, "Aufgabentext kurz: %s %d" % [s.id, s[l][1].length()])
	for id in Hints.TEXT: ok(Hints.TEXT[id][0].length() <= 110 and Hints.TEXT[id][1].length() <= 110, "Hinweis kurz: " + id)
