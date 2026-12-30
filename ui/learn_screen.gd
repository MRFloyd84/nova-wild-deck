class_name LearnScreen
extends Control
## Interaktiver Lernmodus: kurze Aufgaben auf einem Übungsdurchlauf, der nie gespeichert wird.
## Geprüft wird mit denselben Regeln wie im Spiel (Poker, Scoring, Resonance).

const LESSONS := [
	{"id": "ranks", "kind": "cards", "de": ["Kartenwerte", "2 ist die niedrigste Karte, dann geht es hoch über 10, Bube, Dame, König bis zum Ass. Tippe die [b]höchste[/b] Karte an."], "en": ["Ranks", "2 is lowest, then up through 10, jack, queen, king to the ace. Tap the [b]highest[/b] card."],
		"cards": [[9, 0], [13, 1], [4, 2], [14, 3], [11, 0]], "sol": [3], "ok": ["Das Ass bringt 11 Punkte, Bildkarten 10, alle anderen ihren Wert.", "The ace gives 11 points, faces 10, all others their rank."]},
	{"id": "suits", "kind": "cards", "de": ["Farben", "Jede Karte hat eine von vier Farben: Pik, Herz, Karo, Kreuz. Wähle [b]alle Herzkarten[/b]."], "en": ["Suits", "Every card has one of four suits: spades, hearts, diamonds, clubs. Select [b]all hearts[/b]."],
		"cards": [[5, 1], [12, 0], [8, 1], [3, 3], [10, 2], [13, 1]], "sol": [0, 2, 5], "ok": ["Fünf Karten einer Farbe ergeben einen Flush.", "Five cards of one suit make a flush."]},
	{"id": "pair", "kind": "cards", "goal": "pair", "de": ["Ein Paar", "Bilde ein Paar: zwei Karten mit [b]demselben Wert[/b]."], "en": ["A pair", "Make a pair: two cards of the [b]same rank[/b]."], "cards": [[13, 0], [8, 1], [5, 2], [8, 3], [2, 0], [11, 1]]},
	{"id": "two_pair", "kind": "cards", "goal": "two_pair", "de": ["Zwei Paare", "Bilde zwei verschiedene Paare in einer Hand."], "en": ["Two pair", "Make two different pairs in one hand."], "cards": [[12, 0], [6, 1], [12, 2], [3, 3], [6, 0], [9, 1]]},
	{"id": "three", "kind": "cards", "goal": "three", "de": ["Drilling", "Drei Karten mit demselben Wert."], "en": ["Three of a kind", "Three cards of the same rank."], "cards": [[7, 0], [13, 1], [7, 2], [4, 3], [7, 3], [13, 0]]},
	{"id": "straight", "kind": "cards", "goal": "straight", "de": ["Straße", "Fünf Werte [b]lückenlos hintereinander[/b]. Die Farben sind egal."], "en": ["Straight", "Five ranks [b]in a row[/b]. Suits do not matter."], "cards": [[9, 0], [5, 1], [7, 2], [13, 3], [6, 0], [8, 1], [2, 2]]},
	{"id": "flush", "kind": "cards", "goal": "flush", "de": ["Flush", "Fünf Karten [b]derselben Farbe[/b]. Die Werte sind egal."], "en": ["Flush", "Five cards of the [b]same suit[/b]. Ranks do not matter."], "cards": [[13, 2], [4, 2], [9, 0], [10, 2], [7, 2], [12, 1], [2, 2]]},
	{"id": "full_house", "kind": "cards", "goal": "full_house", "de": ["Full House", "Ein Drilling [b]und[/b] ein Paar zusammen."], "en": ["Full house", "Three of a kind [b]and[/b] a pair together."], "cards": [[14, 0], [13, 1], [13, 2], [7, 0], [7, 1], [7, 3], [3, 2], [9, 0]]},
	{"id": "mult", "kind": "choice", "de": ["Punkte und Mult", "Jede Hand ergibt <p>Punkte</> × <m>Mult</>. Welche Hand ist mehr wert?"], "en": ["Points and mult", "Every hand gives <p>points</> × <m>mult</>. Which hand is worth more?"],
		"options": [["<p>100 Punkte</> × <m>2 Mult</>", "<p>100 points</> × <m>2 mult</>"], ["<p>40 Punkte</> × <m>8 Mult</>", "<p>40 points</> × <m>8 mult</>"]], "right": 1, "ok": ["200 gegen 320. Wachsen beide Seiten, wird das Ergebnis schnell groß.", "200 against 320. When both sides grow, the result climbs fast."]},
	{"id": "play", "kind": "play", "goal": "three", "de": ["Ausspielen", "Wähle den Drilling und spiele ihn aus. Jede Runde hast du nur wenige Hände."], "en": ["Playing", "Select the three of a kind and play it. You only have a few hands each round."], "cards": [[10, 0], [3, 1], [10, 2], [6, 3], [10, 1], [12, 0]]},
	{"id": "discard", "kind": "discard", "de": ["Abwerfen", "Abwerfen tauscht Karten gegen neue und kostet keine Hand. [b]Behalte die beiden Neunen[/b] und wirf mindestens zwei andere ab."], "en": ["Discarding", "Discarding swaps cards for new ones and costs no hand. [b]Keep both nines[/b] and discard at least two others."],
		"cards": [[9, 0], [2, 1], [9, 3], [4, 2], [12, 0], [6, 1]], "keep": [0, 2], "sol": [1, 3, 5], "draw": [[9, 1], [13, 2], [5, 0], [11, 3], [7, 2]], "ok": ["Eine dritte Neun kam nach. Aus dem Paar wurde ein Drilling.", "A third nine arrived. The pair became three of a kind."]},
	{"id": "anomaly", "kind": "anomaly", "de": ["Anomalien", "Anomalien verändern deine Wertung. Du spielst gleich ein [b]Paar[/b]. Welche hilft dabei?"], "en": ["Anomalies", "Anomalies change your scoring. You are about to play a [b]pair[/b]. Which one helps?"], "cards": [[13, 0], [13, 2]], "items": ["string_of_pearls", "binary_star", "monochrome"], "right": 1},
	{"id": "resonance", "kind": "reso", "de": ["Resonanz", "Manche Klassen reagieren, wenn sie [b]direkt nebeneinander[/b] liegen. Hier passen Energie und Materie. Tippe eine Anomalie an, um sie nach rechts zu schieben."], "en": ["Resonance", "Some classes react when they sit [b]right next to each other[/b]. Here energy and matter match. Tap an anomaly to move it right."], "items": ["background_noise", "night_side", "regolith"]},
	{"id": "mods", "kind": "cards", "goal": "three", "de": ["Modifikationen", "Karten können umgebaut sein. Die Karte mit dem [b]?[/b] zählt als jeder Wert. Bilde mit ihr einen Drilling."], "en": ["Modifications", "Cards can be modified. The card with the [b]?[/b] counts as every rank. Use it to make three of a kind."], "cards": [[11, 0], [5, 1], [11, 3], [8, 2, "wild"], [2, 0]]},
	{"id": "level", "kind": "level", "de": ["Kombinationen verbessern", "Evolutionskarten heben eine Kombination dauerhaft um eine Stufe. Tippe die Karte an."], "en": ["Improving hands", "Evolution cards permanently raise a hand type by one level. Tap the card."]},
	{"id": "shop", "kind": "shop", "de": ["Shop", "Zwischen den Runden kaufst du mit <l>Lumen</> ein. Du hast <l>8</>. Kaufe etwas, das du bezahlen kannst."], "en": ["Shop", "Between rounds you spend <l>lumen</>. You have <l>8</>. Buy something you can afford."], "items": ["black_hole", "binary_star", "echo"], "ok": ["Für je 5 gesparte Lumen gibt es nach der Runde eins dazu. Alles auszugeben ist nicht immer klug.", "Every 5 lumen you save earn one more after the round. Spending it all is not always wise."]},
	{"id": "boss", "kind": "cards", "goal": "pair", "ban": 1, "de": ["Boss-Regeln", "Jeder dritte Gegner ist ein Boss mit eigener Regel, die du vorher siehst. Hier gilt: [b]Herz wird nicht gewertet.[/b] Bilde ein Paar, das voll zählt."], "en": ["Boss rules", "Every third opponent is a boss with its own rule, shown beforehand. Here: [b]hearts do not score.[/b] Make a pair that counts fully."], "cards": [[12, 1], [12, 0], [9, 0], [9, 3], [4, 1], [7, 1]], "sol": [2, 3]}]

static var at := 0
var main: Main
var run: RunState
var ids := []
var views := []
var sel := []
var solved := false
var body: Control
var note: RichTextLabel
var act: Button
var order := []


func back_to() -> String:
	return "game" if main.run and not main.run.phase in ["won", "lost"] else "codex"


func _ready() -> void:
	for i in LESSONS.size():
		if not LESSONS[i].id in Meta.learned:
			at = i
			break
	_build()


func layout() -> void: _build()


func _build() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	views = []
	sel = []
	solved = false
	var le: Dictionary = LESSONS[at]
	run = RunState.create("standard", "LEARN")
	run.start_round()
	run.sort_mode = "manual"
	run.hand = []
	run.target = [9.0, 200]
	ids = []
	for c in le.get("cards", []):
		var n := run.add_card(c[0], c[1], "", c[2] if c.size() > 2 else "")
		ids.append(n.id)
		run.hand.append(n.id)
	if le.has("ban"):
		run.stage = 2
		run.bosses = {"id": "silence", "suit": le.ban, "hand": "pair", "uid": -1, "group": "even", "rules": {"debuff_suit": 1}}
	var v := Ui.vbox(12)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(v)
	var hd := Ui.hbox(18)
	var b0 := Ui.button(T.t("back"), Ui.MINT, 22, Vector2(130, 56))
	b0.pressed.connect(func(): main.go(back_to()))
	hd.add_child(b0)
	var tl := Ui.label("%s  %d/%d" % [T.t("learn"), at + 1, LESSONS.size()], 32, Ui.BONE, Ui.pixel)
	tl.size_flags_horizontal = SIZE_EXPAND_FILL
	hd.add_child(tl)
	for d in [-1, 1]:
		var b := Ui.button("<" if d < 0 else ">", Ui.LINE.lightened(0.35), 24, Vector2(70, 56))
		b.pressed.connect(func(): _go(at + d))
		hd.add_child(b)
	v.add_child(hd)
	var dots := Ui.hbox(5)
	for i in LESSONS.size():
		var r := ColorRect.new()
		r.color = Ui.AMBER if i == at else (Ui.MINT if LESSONS[i].id in Meta.learned else Color("35214f"))
		r.custom_minimum_size = Vector2(10, 7)
		r.size_flags_horizontal = SIZE_EXPAND_FILL
		dots.add_child(r)
	v.add_child(dots)
	var tx: Array = le.de if T.de() else le.en
	v.add_child(Ui.label(tx[0], 30, Ui.AMBER, Ui.pixel))
	v.add_child(Ui.rich(T.rich(tx[1]), 26 if Meta.settings.big_help else 23))
	body = Control.new()
	body.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(body)
	note = Ui.rich("", 23)
	note.custom_minimum_size.y = 34
	v.add_child(note)
	var ft := Ui.hbox(12)
	v.add_child(ft)
	act = Ui.button("", Ui.AMBER, 24, Vector2(240, 68))
	act.pressed.connect(_act)
	ft.add_child(act)
	if le.has("cards") and le.kind != "anomaly":
		var hb := Ui.button(T.t("show_me"), Color("b06bff"), 21, Vector2(190, 68))
		hb.pressed.connect(_hint)
		ft.add_child(hb)
	var sk := Ui.button(T.t("skip"), Ui.LINE.lightened(0.35), 21, Vector2(190, 68))
	sk.pressed.connect(func(): _go(at + 1))
	ft.add_child(sk)
	act.text = T.t({"cards": "check", "play": "play", "discard": "discard"}.get(le.kind, "next"))
	act.visible = le.kind in ["cards", "play", "discard"]
	_fill.call_deferred()


func _go(i: int) -> void:
	at = posmod(i, LESSONS.size())
	_build()


func _place(n: int, w := 130.0) -> Array:
	var x0 := body.size.x / 2 - w * (n - 1) / 2.0 - 60
	return range(n).map(func(i): return Vector2(x0 + i * w, maxf(4, (body.size.y - 168) / 2)))


func _fill() -> void:
	var le: Dictionary = LESSONS[at]
	match le.kind:
		"cards", "play", "discard": _deal()
		"choice":
			var h := Ui.hbox(24)
			h.alignment = BoxContainer.ALIGNMENT_CENTER
			h.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
			body.add_child(h)
			for i in le.options.size():
				var b := Ui.button("", Ui.CYAN, 24, Vector2(minf(420, size.x * 0.4), 120))
				b.size_flags_vertical = SIZE_SHRINK_CENTER
				var t := Ui.rich("[center]%s[/center]" % T.rich(T.pick(le.options[i])), 27)
				t.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
				t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				t.fit_content = false
				b.add_child(t)
				b.pressed.connect(func(): _win(T.pick(le.ok)) if i == le.right else _miss())
				h.add_child(b)
		"anomaly", "shop", "reso":
			order = le.items.duplicate()
			_items()
		"level":
			var i := ItemView.make("consumable", "evo_pair")
			i.home = _place(1)[0]
			i.snap()
			i.float_amp = 3.0
			i.tapped.connect(func(x):
				if solved: return
				var a := T.base_values(run, "pair")
				Items.level_up(run, "pair", 1)
				var b := T.base_values(run, "pair")
				x.punch(1.0)
				_win(T.rich("%s: <p>%s</> × <m>%s</>  >  <p>%s</> × <m>%s</>" % [T.n(Content.hand.pair), a[0], a[1], b[0], b[1]])))
			body.add_child(i)


func _deal() -> void:
	for v in views: v.queue_free()
	views = []
	var p := _place(run.hand.size(), minf(130.0, (body.size.x - 130) / maxf(1, run.hand.size() - 1)))
	for i in run.hand.size():
		var c := CardView.make(run.cards[run.hand[i]])
		c.debuffed = run.card_debuffed(c.card)
		c.home = p[i]
		c.position = Vector2(size.x, 0)
		c.delay = i * 0.04
		c.tapped.connect(func(x):
			if solved: return
			if x.id in sel: sel.erase(x.id)
			elif sel.size() < 5: sel.append(x.id)
			x.selected = x.id in sel
			x.home.y = p[0].y - (24 if x.selected else 0)
			Sound.play("select" if x.selected else "deselect")
			note.text = "" if sel.is_empty() or not LESSONS[at].has("goal") else T.n(Content.hand[Poker.evaluate(sel.map(func(k): return run.cards[k])).id]))
		body.add_child(c)
		views.append(c)


func _items() -> void:
	for v in views: v.queue_free()
	views = []
	var le: Dictionary = LESSONS[at]
	var p := _place(order.size(), 190.0)
	for i in order.size():
		var x := ItemView.make("anomaly", order[i])
		x.home = p[i]
		x.snap()
		x.tapped.connect(func(_v): _tap_item(i))
		x.held.connect(func(_v): Screens.item_popup(main, "anomaly", order[i]))
		body.add_child(x)
		views.append(x)
		if le.kind == "shop":
			var pr := Ui.lumen(int(Content.shop.rarities[Content.anomalies[order[i]].r].price), 26)
			pr.position = p[i] + Vector2(30, 174)
			x.add_child(pr)
			pr.position = Vector2(30, 174)


func _tap_item(i: int) -> void:
	if solved: return
	var le: Dictionary = LESSONS[at]
	match le.kind:
		"anomaly":
			var a: BigNumber = Scoring.preview(run, ids).total
			run.anomalies = [run.make_anomaly(order[i])]
			var b: BigNumber = Scoring.preview(run, ids).total
			var s := "%s: %s  >  %s" % [T.n(Content.hand.pair), T.big(a), T.big(b)]
			if i == le.right: _win(s)
			else: _miss(s)
		"shop":
			if int(Content.shop.rarities[Content.anomalies[order[i]].r].price) <= 8:
				Sound.play("buy")
				_win(T.pick(le.ok))
			else: _miss(T.t("err_money"))
		"reso":
			var j := (i + 1) % order.size()
			var t = order[i]
			order[i] = order[j]
			order[j] = t
			Sound.play("click", 1.3)
			_items()
			for k in order.size() - 1:
				var r := Resonance.between(order[k], order[k + 1])
				if r != "":
					for q in [k, k + 1]: views[q].punch(1.0)
					Sound.play("resonance")
					_win("[b]%s[/b]  %s" % [T.n(Content.resonance[r]), T.desc(Content.resonance[r])])
					return


func _solution() -> Array:
	var le: Dictionary = LESSONS[at]
	if le.has("sol"): return le.sol.map(func(i): return ids[i])
	var a := PokerAssistant.new()
	a.update(run)
	a.finish()
	var l := a.variants(le.goal)
	return [] if l.is_empty() else l[0].ids


func _hint() -> void:
	if solved: return
	var s := _solution()
	for v in views: v.hint = v.id in s


func _act() -> void:
	if solved:
		_go(at + 1)
		return
	if sel.is_empty(): return
	var le: Dictionary = LESSONS[at]
	if le.kind == "discard":
		if le.keep.any(func(i): return ids[i] in sel) or sel.size() < 2:
			_miss()
			return
		Sound.play("discard")
		var k := 0
		for i in run.hand.size():
			if run.hand[i] in sel:
				run.hand[i] = run.add_card(le.draw[k][0], le.draw[k][1]).id
				k += 1
		sel = []
		_deal()
		_win(T.pick(le.ok))
		return
	var good := false
	if le.has("goal"):
		var e := Poker.evaluate(run.hand.filter(func(i): return i in sel).map(func(i): return run.cards[i]))
		good = e.id == le.goal and e.idx.size() == sel.size()
		if le.has("ban"): good = good and sel.all(func(i): return run.cards[i].s != le.ban)
	else:
		var a := _solution()
		good = a.size() == sel.size() and a.all(func(i): return i in sel)
	if not good:
		_miss()
		return
	var s := T.pick(le.ok) if le.has("ok") else ""
	if le.kind == "play" or le.has("goal"):
		var r := Scoring.preview(run, run.hand.filter(func(i): return i in sel))
		var b := T.base_values(run, le.goal)
		var pts := 0
		for i in sel: pts += Poker.points_of(run.cards[i])
		s = T.rich("%s <p>%s</> + %s <p>%d</>, × <m>%s</> = <c>%s</>" % [T.n(Content.hand[le.goal]), b[0], "Karten" if T.de() else "cards", pts, b[1], T.big(r.total)])
	_win(s)


func _miss(t := "") -> void:
	Sound.play("error")
	note.text = "[color=#ff6aa8]%s[/color]  %s" % ["Noch nicht ganz." if T.de() else "Not quite.", t]


func _win(t: String) -> void:
	solved = true
	Sound.play("unlock" if at == LESSONS.size() - 1 else "rare", 1.0, 0.6)
	note.text = "[color=#5cf5c0][b]%s.[/b][/color]  %s" % [T.t("right"), t]
	if not LESSONS[at].id in Meta.learned:
		Meta.learned.append(LESSONS[at].id)
		Meta.save()
		if Meta.learned.size() == LESSONS.size(): main.toast(T.t("learn_done"))
	for v in views:
		if v is CardView: v.hint = false
	act.visible = true
	act.text = T.t("next")
