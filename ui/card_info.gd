class_name CardInfo
extends RefCounted
## Baut die Detailinformationen einer Karte: Auslöser, aktueller Zustand, Synergien und Rechenbeispiel.
## Alles wird aus Regeldaten und Spielzustand abgeleitet, nichts ist hier als Zahl hinterlegt.

const TRIGGERS := {
	"card": ["Je gewerteter Karte", "Per scored card"], "retrigger": ["Je gewerteter Karte", "Per scored card"], "hand": ["Beim Ausspielen", "When you play"],
	"before": ["Beim Ausspielen", "When you play"], "after": ["Nach der Wertung", "After scoring"], "held": ["Karten auf der Hand", "Cards kept in hand"],
	"round_won": ["Nach Rundensieg", "After winning a round"], "boss_defeated": ["Nach Boss-Sieg", "After beating a boss"], "round_start": ["Zu Rundenbeginn", "At round start"],
	"discard_card": ["Beim Abwerfen", "When discarding"], "discard_done": ["Beim Abwerfen", "When discarding"], "card_destroyed": ["Bei Zerstörung einer Karte", "When a card is destroyed"],
	"consumable": ["Beim Einsatz von Verbrauchskarten", "When using consumables"], "item_sold": ["Beim Verkauf", "When selling"]}


static func trigger(d: Dictionary) -> String:
	var o := []
	for f in d.get("fx", []):
		if f["do"] in ["clear_mem", "store_points"] or (f["do"] == "grow" and f.v is int and f.v == 0): continue
		var s := T.pick(TRIGGERS[f.on]) if TRIGGERS.has(f.on) else ""
		if s != "" and not s in o: o.append(s)
	if not d.get("passive", {}).is_empty() or d.has("amp") or d.has("dead_high") or d.get("copy", false) or d.get("alt", false) or d.has("mute") or d.has("bridge") or d.has("recall") or d.has("sun"): o.append("Solange im Besitz" if T.de() else "While you own it")
	return "  ·  ".join(o)


## Zustandszeilen einer eigenen Anomalie, wichtigste zuerst.
static func state(run: RunState, a: Dictionary) -> Array:
	var de := T.de()
	var d: Dictionary = Content.anomalies[a.id]
	var o := []
	var add := func(s: String) -> void:
		if s != "" and not s in o: o.append(s)
	var rnd := run.phase == "round"
	if run.is_disabled(a):
		var boss: bool = a.uid == run.stasis_uid or (run.has_rule("sys_failure") and a.uid == run.bosses.get("uid", -1))
		add.call(T.sym("off") + T.rich("<o>%s</>" % (("Durch den Boss abgeschaltet" if de else "Switched off by the boss") if boss else _off_reason(run, a) if _off_reason(run, a) != "" else ("In dieser Hand durch Black Cassette ausgefallen" if de else "Switched off this hand by Black Cassette"))))
	add.call(T.current(run, a))
	if d.get("copy", false):
		var s := Scoring._source(run, run.anomaly_index(a.uid))
		add.call("[color=#5cf5c0]%s: %s[/color]" % [T.t("copy_ok"), T.n(Content.anomalies[s.id])] if not s.is_empty() else "[color=#ff5a6e]%s[/color]" % T.t("copy_no"))
	if d.get("alt", false):
		if rnd:
			var s := Scoring._source(run, run.anomaly_index(a.uid))
			add.call("[color=#5cf5c0]%s: %s[/color]" % ["Nächste Hand" if de else "Next hand", T.n(Content.anomalies[s.id])] if not s.is_empty() else "[color=#ff5a6e]%s[/color]" % ("In der nächsten Hand steht dort keine kopierbare Anomalie" if de else "No anomaly to copy there on the next hand"))
	if d.has("steps"): o.append_array(_steps(d, a))
	if d.has("stages"):
		add.call(("Schritte: %d von 16" if de else "Steps: %d of 16") % int(a.n))
		for s in d.stages:
			add.call(("<g>%s  %s</>" if a.n >= s.n else "<o>%s  %s</>") % [("Ab %d Schritten:" if de else "From %d steps:") % s.n, s["de" if de else "en"]])
		for k in o.size(): o[k] = T.rich(o[k])
	if d.has("learns"):
		var kn: Array = a.get("known", []).map(func(h): return T.n(Content.hand[h]))
		add.call(("Gelernt (%d): %s" if de else "Learned (%d): %s") % [kn.size(), ", ".join(kn) if not kn.is_empty() else T.t("none_yet")])
		if not run.recent.is_empty(): add.call(("Gerade gesperrt: %s" if de else "Currently blocked: %s") % ", ".join(_uniq(run.recent.slice(-2)).map(func(h): return T.n(Content.hand[h]))))
	if d.has("charge"): add.call(("<g>Bereit</>" if de else "<g>Ready</>") if a.n <= 0.0 else ("<o>Lädt: noch %d Rundensiege</>" if de else "<o>Charging: %d more round wins</>") % int(a.n))
	if d.id == "chrono_break": add.call(("Echos: %d von 2" if de else "Echoes: %d of 2") % int(minf(a.n, 2)))
	if d.has("recall") and rnd: add.call(("Im Speicher: %s" if de else "In memory: %s") % (", ".join(_uniq(run.round_types).map(func(h): return T.n(Content.hand[h]))) if not run.round_types.is_empty() else T.t("none_yet")))
	for k in o.size(): o[k] = T.rich(o[k])
	if d.has("ghost"):
		var g: Array = a.get("ghosts", []).map(func(x): return T.n(Content.anomalies[x.id]))
		add.call("[color=#5cf5c0]%s: %s[/color]" % [T.t("ghosts"), ", ".join(g) if not g.is_empty() else T.t("none_yet")])
	for f in d.fx:
		if f.v is Array and f.v.size() > 2:
			match f.v[2]:
				"destroyed": add.call(("Zerstörte Karten: %d" if de else "Destroyed cards: %d") % run.destroyed)
				"resonances": add.call(("Aktive Resonanzen: %d" if de else "Active resonances: %d") % int(Scoring.counter(run, "resonances", a)))
				"offline": if rnd: add.call(("Abgeschaltete Anomalien: %d" if de else "Switched-off anomalies: %d") % int(Scoring.counter(run, "offline", a)))
				"cursed": add.call(("Aktive verfluchte Anomalien: %d" if de else "Active cursed anomalies: %d") % int(Scoring.counter(run, "cursed", a)))
				"reso_kinds": add.call(("Verschiedene Resonanzen: %d" if de else "Different resonances: %d") % int(Scoring.counter(run, "reso_kinds", a)))
				"unique_hands": add.call(("Verschiedene Kombinationen: %d" if de else "Different hand types: %d") % int(Scoring.counter(run, "unique_hands", a)))
				"deck_extra", "deck_missing": add.call(("Deck: %d Karten, Start: %d" if de else "Deck: %d cards, start: %d") % [run.cards.size(), run.start_size])
				"mem": if rnd: add.call(T.rich(("Gespeichert: <p>%s Punkte</>" if de else "Stored: <p>%s points</>") % T.num(a.get("mem", 0.0))))
				"discards_left": if rnd: add.call(("Verbleibende Abwürfe: %d" if de else "Discards left: %d") % run.discards_left)
		for c in f.get("if", []):
			match c[0]:
				"every":
					var left: int = c[1] - run.cards_scored % int(c[1])
					add.call((("Nächste Auslösung: nächste gewertete Karte" if left == 1 else "Nächste Auslösung: in %d gewerteten Karten" % left) if de else ("Next trigger: next scored card" if left == 1 else "Next trigger: in %d scored cards" % left)))
				"round_card_max": if rnd: add.call(("Verbleibende Karten in dieser Runde: %d" if de else "Cards left this round: %d") % maxi(0, c[1] - run.round_scored))
				"hands_used_max": if rnd: add.call(("Verbleibende starke Hände: %d" if de else "Strong hands left: %d") % maxi(0, c[1] - run.hands_used))
				"first_hand": if rnd and f.on != "round_won": add.call(("Erste Hand: noch offen" if de else "First hand: still open") if run.hands_used == 0 else ("Erste Hand: in dieser Runde vorbei" if de else "First hand: over for this round"))
				"last_hand":
					if rnd: add.call(("Die nächste Hand ist deine letzte" if de else "Your next hand is the final one") if run.hands_left == 1 else (("Letzte Hand: noch %d davor" if de else "Final hand: %d before it") % maxi(0, run.hands_left - 1)))
				"same_hand", "diff_hand": if run.last_hand != "": add.call(("Zuletzt gespielt: %s" if de else "Last played: %s") % T.n(Content.hand[run.last_hand]))
				"first_discard", "no_discards_used":
					if rnd: add.call((("In dieser Runde noch nichts abgeworfen" if de else "Nothing discarded yet this round") if run.discards_used == 0 else ("In dieser Runde schon abgeworfen" if de else "Already discarded this round")))
				"discards_used_min": if rnd: add.call(("Abwürfe in dieser Runde: %d" if de else "Discards this round: %d") % run.discards_used)
				"favorite": if run.most_played() != "": add.call(("Meistgespielt: %s (%d-mal)" if de else "Most played: %s (%d times)") % [T.n(Content.hand[run.most_played()]), run.plays[run.most_played()]])
				"record": add.call(("Punkterekord: %s" if de else "Score record: %s") % T.big_a(run.best_hand))
		if f["do"] == "money" and f.on in ["card", "hand"] and rnd:
			add.call(T.rich(("Lumen aus Wertungen in dieser Runde: <l>%d von %d</>" if de else "Lumen from scoring this round: <l>%d of %d</>") % [run.round_income, Content.balance.round_income_cap]))
		if f["do"] == "value": add.call(T.rich(("Verkaufswert: <l>%d Lumen</>" if de else "Sale value: <l>%d lumen</>") % run.sell_value(a)))
	if d.has("own_upkeep"): add.call(T.rich(("Nächster Unterhalt: <l>%d Lumen</>" if de else "Next upkeep: <l>%d lumen</>") % mini(int(d.own_upkeep), 1 + int(a.get("age", 0)) / 2)))
	if d.has("debt"):
		for c in run.contracts:
			if c.id == "debt":
				add.call(("Noch %d Zahlungen offen" if de else "%d payments left") % c.left)
				break
	var amp: float = Scoring._amps(run).get(a.uid, 1.0)
	var bo: Array = Scoring._boosts(run).get(a.uid, [1.0, 1.0])
	if bo[0] != 1.0 and not d.get("alt", false): add.call(T.rich(("<%s>Durch die Systemanomalie: %+d %%</>" if de else "<%s>System anomaly: %+d%%</>") % ["g" if bo[0] > 1.0 else "b", roundi((bo[0] - 1.0) * 100)]))
	if bo[1] != 1.0: add.call(T.rich(("<g>Schwarze Sonne: Vorteile %+d %%</>" if de else "<g>Black Sun: benefits %+d%%</>") % roundi((bo[1] - 1.0) * 100)))
	if amp > 1.0: add.call(T.rich(("<g>Durch Analog Signal um %d %% verstärkt</>" if de else "<g>Boosted %d%% by Analog Signal</>") % roundi((amp - 1.0) * 100)))
	var li := Resonance.links(run)
	var i := run.anomaly_index(a.uid)
	var act := []
	for k in [i - 1, i]:
		if k >= 0 and k < li.size() and li[k] != "": act.append(T.n(Content.resonance[li[k]]))
	for q in Resonance.bridges(run):
		if absi(q.i - i) <= 1: act.append(T.n(Content.resonance[q.id]) + (" (Brücke)" if de else " (bridge)"))
	if run.anomalies.size() > 1: add.call(T.sym("link") + (("Resonanz aktiv: " if de else "Resonance active: ") + ", ".join(act) if not act.is_empty() else ("Resonanz: keine" if de else "Resonance: none")))
	return o


static func _uniq(l: Array) -> Array:
	var o := []
	for x in l: if not x in o: o.append(x)
	return o


## Grund einer Abschaltung, die nicht vom Boss kommt.
static func _off_reason(run: RunState, a: Dictionary) -> String:
	var de := T.de()
	if a.uid == run.over_uid: return "Signal Overload: in dieser Hand ausgefallen" if de else "Signal Overload: down this hand"
	if run.sys.has("cls") and run.sys.cls in Content.anomalies[a.id].cls: return "Blackout: Klasse abgeschaltet" if de else "Blackout: class switched off"
	var i := run.anomaly_index(a.uid)
	if i > 0 and Content.anomalies[run.anomalies[i - 1].id].get("mute", false): return "Von der Toten Frequenz abgeschaltet" if de else "Switched off by Dead Frequency"
	return ""


## Entwicklungsstufen des Kollapsars; die aktuelle ist hervorgehoben.
static func _steps(d: Dictionary, a: Dictionary) -> Array:
	var o := [("Masse: %d von 12" if T.de() else "Mass: %d of 12") % int(minf(a.n, 12))]
	for i in d.steps.size():
		var s: Array = d.steps[i]
		var last: bool = i == d.steps.size() - 1
		var on: bool = a.n >= s[0] and (last or i == 1 or a.n < d.steps[i + 1][0])
		o.append(("<g>%s</> %s" if on else "<o>%s</> %s") % [("Ab %d:" if T.de() else "From %d:") % s[0], T.fill(s[1 if T.de() else 2], d)])
	return o.map(func(x): return T.rich(x))


## Kurzanzeige auf der Karte für Legendäre ohne einfachen Zahlenwert.
static func badge(a: Dictionary, note: String) -> String:
	var d: Dictionary = Content.anomalies[a.id]
	if d.has("series"):
		for s in d.stages: if a.n < s.n: return "%d/%d" % [int(a.n), s.n]
		return note
	if d.id == "chrono_break": return "%d/2" % int(minf(a.n, 2))
	if d.has("charge"): return "OK" if a.n <= 0.0 else "-%d" % int(a.n)
	return note


# ---------------------------------------------------------------- Synergien

static func _ranks(cond: Array) -> Array:
	for c in cond:
		match c[0]:
			"rank", "rank_in": return c.slice(1)
			"face": return [11, 12, 13]
	return []


static func _find(d: Dictionary, f: Callable) -> bool:
	return d.get("fx", []).any(f)


static func _has(f: Dictionary, name: String) -> bool:
	return f.get("if", []).any(func(c): return c[0] == name)


static func _counts(d: Dictionary, name: String) -> bool:
	return _find(d, func(f): return f.v is Array and f.v.size() > 2 and f.v[2] == name)


## Begründung, warum zwei Anomalien zusammenpassen, oder "". Folgt allein aus ihren Regeldaten.
static func why(a: String, b: String) -> String:
	var de := T.de()
	for q in [[a, b], [b, a]]:
		var x: Dictionary = Content.anomalies[q[0]]
		var y: Dictionary = Content.anomalies[q[1]]
		var nx := T.n(x)
		var ny := T.n(y)
		var kills := _find(x, func(f): return f["do"] in ["destroy_card", "destroy_played", "destroy_last"])
		if kills and (_counts(y, "destroyed") or _find(y, func(f): return f.on == "card_destroyed") or _counts(y, "deck_missing")):
			return ("%s zerstört Karten, das stärkt %s." if de else "%s destroys cards, which strengthens %s.") % [nx, ny]
		if _find(x, func(f): return f["do"] == "random_material") and _find(y, func(f): return _has(f, "material") or _has(f, "modified")):
			return ("%s gibt Karten Material, das %s belohnt." if de else "%s gives cards materials that %s rewards.") % [nx, ny]
		if x.has("amp") and y.get("retro", false) and _find(y, func(f): return f.on in ["card", "hand", "held"] and f["do"] in ["points", "mult", "xmult", "coin"]):
			return ("%s verstärkt %s, wenn beide nebeneinander liegen." if de else "%s boosts %s if they sit next to each other.") % [nx, ny]
		if _counts(y, "resonances") and Resonance.between(q[0], q[1]) != "" and q[0] != q[1]:
			return ("Nebeneinander entsteht eine Resonanz, die %s stärkt." if de else "Side by side they form a resonance that strengthens %s.") % ny
		if x.get("passive", {}).get("resonance_twice", 0) > 0 and Resonance.between(q[0], q[1]) != "":
			return ("Nebeneinander entsteht eine Resonanz, die %s verdoppelt." if de else "Side by side they form a resonance that %s doubles.") % nx
		if x.get("passive", {}).get("discards", 0) > 0 and _counts(y, "discards_left"):
			return ("Zusätzliche Abwürfe stärken %s." if de else "Extra discards strengthen %s.") % ny
		if x.get("passive", {}).get("luck", 0) > 0 and _find(y, func(f): return _has(f, "chance") and f["do"] != "self_destroy"):
			return ("%s verdoppelt die Chance von %s." if de else "%s doubles the odds of %s.") % [nx, ny]
		if _counts(y, "money") and _find(x, func(f): return f["do"] == "money"):
			return ("%s bringt Lumen, die %s stärken." if de else "%s earns lumen that strengthen %s.") % [nx, ny]
		if _counts(y, "deck_extra") and _find(x, func(f): return f["do"] == "copy_played"):
			return ("Kopien von %s stärken %s." if de else "Copies made by %s strengthen %s.") % [nx, ny]
		for f in x.fx:
			if f.on != "retrigger": continue
			var rx := _ranks(f.get("if", []))
			for g in y.fx:
				if g.on != "card" or not g["do"] in ["points", "mult", "xmult"]: continue
				var ry := _ranks(g.get("if", []))
				if not rx.is_empty() and not ry.is_empty() and rx.any(func(v): return v in ry):
					return ("%s löst Karten erneut aus, die %s belohnt." if de else "%s retriggers cards that %s rewards.") % [nx, ny]
				if rx.is_empty() != ry.is_empty() or (rx.is_empty() and ry.is_empty()):
					return ("Erneut ausgelöste Karten lösen auch %s erneut aus." if de else "Retriggered cards trigger %s again as well.") % ny
	var da: Dictionary = Content.anomalies[a]
	var db: Dictionary = Content.anomalies[b]
	if a == b: return ""
	for f in da.fx:
		for g in db.fx:
			for c in f.get("if", []):
				for e in g.get("if", []):
					if c[0] == "contains" and c == e: return ("Beide belohnen dieselbe Kombination: %s." if de else "Both reward the same hand type: %s.") % T.n(Content.hand[c[1]])
					if c[0] == "suit" and c == e: return ("Beide belohnen dieselbe Farbe: %s." if de else "Both reward the same suit: %s.") % T.suit(c[1])
					if c[0] == "last_hand" and c == e and f.on == "hand" and g.on == "hand": return "Beide wirken in der letzten Hand." if de else "Both work on the final hand."
					if c[0] == "first_hand" and c == e and f.on == "hand" and g.on == "hand": return "Beide wirken in der ersten Hand." if de else "Both work on the first hand."
	if _counts(da, "destroyed") and _counts(db, "destroyed"): return "Beide profitieren von zerstörten Karten." if de else "Both benefit from destroyed cards."
	return ""


## Höchstens zwei Hinweise zu Anomalien, die der Spieler bereits besitzt.
static func synergies(run: RunState, id: String, uid := -1) -> Array:
	var o := []
	var own: Array = run.anomalies.filter(func(a): return a.uid != uid and a.id != id)
	if own.is_empty(): return o
	var me := Fusion.base(id)
	if run.era >= 5:
		for s in Content.synergies:
			# Geheime Synergien nur nennen, wenn sie schon entdeckt sind
			if not Synergy.is_known(run, s.id) or not me in s.need: continue
			for a in own:
				if Fusion.base(a.id) in s.need and Fusion.base(a.id) != me: o.append([a.id, "%s: %s" % [T.n(s), T.desc(s)]])
	for a in own:
		var w := why(id, a.id)
		if w != "" and not o.any(func(x): return x[0] == a.id): o.append([a.id, w])
	if run.era >= 5:
		for a in own:
			var r := Fusion.recipe(id, a.id)
			if not r.is_empty():
				o = o.filter(func(x): return x[0] != a.id)
				o.push_front([a.id, "In der Werkstatt zu einer Fusion verschmelzbar." if T.de() else "Can be fused in the workshop."])
	if o.is_empty():
		# Bereits aktive Resonanzen stehen schon im Zustandskasten
		var pos := range(run.anomalies.size()).filter(func(i): return run.anomalies[i].uid == uid)
		for a in own:
			var r := Resonance.between(id, a.id)
			if r != "" and (pos.is_empty() or absi(run.anomalies.find(a) - pos[0]) != 1):
				o.append([a.id, ("Nebeneinander entsteht die Resonanz %s." if T.de() else "Side by side they form the resonance %s.") % T.n(Content.resonance[r])])
				break
	return o.slice(0, 2).map(func(x): return "%s[color=#c9a2ff]%s %s:[/color] %s" % [T.sym("link"), T.t("synergy"), T.n(Content.anomalies[x[0]]), x[1]])


# ---------------------------------------------------------------- Beispiel

static func example(id: String) -> String:
	var e := Sandbox.example(id)
	if e.is_empty(): return ""
	var de := T.de()
	var h: String = e.hand
	var suits := {"flush": 1, "flush_s": 0, "flush_d": 2, "flush_c": 3}
	var s := "[b]%s%s[/b]" % [T.n(Content.hand[h]), " (%s)" % T.suit(suits[e.faces]) if suits.has(e.faces) else ""]
	var note := []
	if e.need: note.append("Karten mit Material Holografisch" if de else "holographic cards")
	if e.last: note.append("letzte Hand der Runde" if de else "final hand of the round")
	if e.destroyed: note.append("3 zerstörte Karten" if de else "3 destroyed cards")
	if e.grown: note.append("zweimal gewachsen" if de else "after growing twice")
	if not note.is_empty(): s += "\n[color=#a294c8]%s: %s[/color]" % ["Angenommen" if de else "Assuming", ", ".join(note)]
	var row := func(t: String, f: Array) -> String:
		return "\n%s: <p>%s</> × <m>%s</> = <c>%s</>" % [t, T.big_a(f[0]), T.big_a(f[1], 2), T.big_a(f[2])]
	s += row.call("Ohne diese Anomalie" if de else "Without this anomaly", e.first)
	var parts := []
	for x in e.parts: parts.append(AnalysisPanel.parts(x))
	if e.again > 0: parts.append("<g>%s</>" % (T.t("an_again") % e.again))
	if not parts.is_empty(): s += "\n%s: %s" % ["Ihr Beitrag" if de else "It adds", ", ".join(parts)]
	s += row.call("Mit dieser Anomalie" if de else "With this anomaly", e.then)
	return T.rich(s)
