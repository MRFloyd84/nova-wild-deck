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
	near(total(r), ((32 + 24) * 2) * (2 + 5 + 10), "Reihenfolge links nach rechts")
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
		"quantum_core": ["7h", (5 + 7 + 49) * 8], "background_noise": ["Kh", 15 * 6], "regolith": ["Kh", 70],
		"binary_star": ["As Ad", 32 * 11], "three_body": ["2s 2d 2h", 36 * 18], "string_of_pearls": ["2s 3d 4h 5c 6h", 110 * 18],
		"monochrome": ["2h 5h 9h Jh Kh", 141 * 14], "redshift": ["Kh", 15 * 4], "moss_moon": ["Kc", 39], "night_side": ["Ks", 26 * 2.5],
		"lower_deck": ["4h", 25 * 3], "lone_planet": ["Kh", 95 * 15], "free_ticket": ["Kh", 35], "flotsam": ["Kh", 60],
		"protocol_chief": ["Kh", 15 * 5], "prime_sieve": ["5h", 10 * 6], "parity_check": ["9h 9s", floorf(28 * 2 * 1.7)],
		"golden_ratio": ["8h 8s 5h 5s", (20 + 26) * 15], "entropy": ["Kh", 15 * 3], "outsider": ["Kh", 27],
		"symbiosis": ["Kh", 60], "last_reserve": ["Kh", 15], "cold_start": ["Kh", 27], "salvage_team": ["Kh", 15],
		"unstable_core": ["Kh", 33], "double_helix": ["8h 8s 5h 5s", 46 * 6], "discipline": ["Kh", 45], "star_chart": ["Kh", 60],
		"overpopulation": ["Kh", 15 * 7], "tetrahedron": ["8h 8s 5h 5s", floorf(46 * 3.6)], "time_paradox": ["Kh", 25],
		"archive": ["Kh", 18], "dyson_sphere": ["Kh", floorf(15 * 4.5)], "chain_reaction": ["As Ad", 32 * 3.5],
		"scavenger": ["Kh", 18], "zero_point": ["Kh", 18], "solar_wind": ["Kh", 25], "small_moons": ["4h", 13],
		"black_hole": ["Kh", 22], "supernova": ["Kh", 30 * 11], "singularity": ["Kh", 30], "cosmic_eye": ["Kh", 25],
		"big_bang": ["Kh", 60], "world_weaver": ["Kh", 22], "economy_flame": ["Kh", 15 + 4 * 30]}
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
	eq(r.anomalies[0].n, 2.5, "ballast wächst")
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
	near(r.anomalies[0].n, 0.35, "scavenger wächst")
	r = setup("Kh Kh", ["star_chart"])
	r.gain_consumable("evo_pair")
	Items.use(r, 0)
	eq(r.anomalies[0].n, 4.0, "star_chart wächst")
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
	eq(r.anomalies[1].n, 2.0, "Wachstum wird nicht doppelt ausgelöst")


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
	eq(r.anomalies[1].n, 8.0, "Epoche verdoppelt Wachstum")
	r = setup("2h 5h 9h Jh Kd", ["quantum_core", "lower_deck"])
	near(total(r), (5 + 10) * 1, "Kristallgitter braucht fünf gewertete Karten")
	r = setup("2h 5h 9h Jh Kh", ["regolith", "protocol_chief"])
	near(total(r), (71 + 55) * (4 + 8 + 10), "Kristallgitter")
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


func test_bosse() -> void:
	var mk := func(b: String, hand_text: String, anoms := []) -> RunState:
		var r := setup(hand_text, anoms)
		r.stage = 2
		r.bosses = {"id": b, "suit": 1, "hand": "pair"}
		return r
	near(total(mk.call("silence", "Kh Ks")), (10 + 10) * 2, "Stille: Herz zählt nicht")
	near(total(mk.call("blind", "Kh")), 5, "Blende")
	near(total(mk.call("censor", "Kh Ks")), 0, "Zensor")
	near(total(mk.call("void", "Kh Ks")), 0, "Leere, erste Hand")
	var r: RunState = mk.call("void", "Kh Ks")
	r.hands_used = 1
	near(total(r), 60, "Leere, zweite Hand")
	r = mk.call("paradox", "Kh Ks 9d 9c")
	near(total(r, 2), 60, "Paradoxon, erstes Paar")
	r.hand = [r.add_card(9, 0).id, r.add_card(9, 1).id]
	near(total(r, 2), 0, "Paradoxon, zweites Paar")
	near(total(mk.call("pulsar", "Kh Ks")), floorf(30 * 2 * 0.6), "Pulsar")
	near(total(mk.call("damper", "Kh Ks")), 25, "Dämpfer")
	near(total(mk.call("mirror", "Kh Ks")), 40, "Spiegel")
	near(total(mk.call("mirror", "Kh", ["supernova", "regolith"])), (10 + 12 + 55) * 2 * 11, "Spiegel dreht Anomalien um")
	r = mk.call("toll", "Kh Ks")
	r.money = 1
	total(r)
	eq(r.money, 0, "Zoll wird nie negativ")
	r = mk.call("timekeeper", "Kh Ks")
	var d := r.discards_left
	total(r)
	eq(r.discards_left, d - 1, "Zeitwächter")
	r = mk.call("rising", "Kh Ks")
	r.target = [1.0, 3]
	total(r)
	near(BigNumber.from_array(r.target).to_float(), 1120, "Ereignisdruck")
	r = mk.call("magnet", "Kh Ks")
	eq(r.hand_size(), 6, "Magnet")
	r = mk.call("stasis", "Kh", ["background_noise", "regolith"])
	r.stasis_uid = r.anomalies[0].uid
	near(total(r), 70, "Stasis schaltet Anomalie ab")
	for b in Content.bosses:
		r = RunState.create("standard", "BOSS" + b)
		r.stage = 2
		r.bosses = {"id": b, "suit": 2, "hand": "pair"}
		r.start_round()
		ok(r.hand.size() >= 5 and r.hands_left >= 1, b + ": Runde ist spielbar")
		if b == "warden": eq(r.hands_left, 3, "Wächter")
		if b == "collapse": ok(r.draw.size() + r.hand.size() < 40, "Kollaps")
		r.boss_null = true
		eq(r.boss(), {}, "Regelbruch hebt Regel auf")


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
	var p := r.clone()
	p.preview = true
	var v: float = p.play(r.hand.duplicate()).total.to_float()
	eq(r.to_dict(), before, "Zustand unverändert")
	near(total(r), v, "Vorschau stimmt mit Ergebnis überein")


func test_gleicher_seed_gleicher_verlauf() -> void:
	for s in ["AAAA", "NOVA2026"]:
		var a := Bot.run_one("score", "chaos", s, 24)
		var b := Bot.run_one("score", "chaos", s, 24)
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
