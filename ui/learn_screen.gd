class_name LearnScreen
extends Control
## NOVA TRAINING PROTOCOL: Modulübersicht und Aufgaben. Übt auf Sandkasten-Durchläufen, die nie gespeichert werden,
## und prüft mit denselben Regeln wie im Spiel (Poker, Scoring, Resonance, Items, Fusion).

## Offenes Modul, -1 = Übersicht
static var module := -1
static var at := 0
var main: Main
var run: RunState
var ids := []
var views := []
var sel := []
var solved := false
var misses := 0
var body: Control
var note: RichTextLabel
var act: Button
var extra := []
var order := []


func leave() -> void:
	if module >= 0:
		module = -1
		_build()
	else: main.go("game" if main.run and not main.run.phase in ["won", "lost"] else "menu")


func _ready() -> void:
	module = -1
	_build()


func layout() -> void: _build()


func step() -> Dictionary: return Training.MODULES[module].steps[at]


func _clear() -> VBoxContainer:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	views = []
	sel = []
	solved = false
	misses = 0
	var v := Ui.vbox(10)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(v)
	return v


func _head(v: Control, title: String) -> HBoxContainer:
	var hd := Ui.hbox(18)
	var b0 := Ui.button(T.t("back"), Ui.MINT, 22, Vector2(130, 56))
	b0.pressed.connect(leave)
	hd.add_child(b0)
	var tl := Ui.label(title, 30, Ui.BONE, Ui.pixel)
	tl.size_flags_horizontal = SIZE_EXPAND_FILL
	tl.clip_text = true
	hd.add_child(tl)
	v.add_child(hd)
	return hd


func _build() -> void:
	if module < 0: _overview()
	else: _task()


## Alle Module frei wählbar, mit Fortschritt.
func _overview() -> void:
	var v := _clear()
	var hd := _head(v, T.t("tr_title"))
	var lab := Ui.button(T.t("lab"), Ui.CYAN, 21, Vector2(260, 56))
	lab.pressed.connect(func(): main.go("lab"))
	hd.add_child(lab)
	v.add_child(Ui.label(T.t("tr_sub"), 20, Ui.DIM))
	var g := GridContainer.new()
	g.columns = 3 if size.x > 1100 else 2
	for k in ["h_separation", "v_separation"]: g.add_theme_constant_override(k, 12)
	for i in Training.MODULES.size():
		var m: Dictionary = Training.MODULES[i]
		var n := Training.done(m)
		var full: bool = n == m.steps.size()
		var b := Ui.button("", Ui.MINT if full else (Ui.AMBER if n > 0 else Color("b06bff")), 20, Vector2(200, 116))
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.mouse_filter = MOUSE_FILTER_PASS
		var t := Ui.rich("[color=#a294c8]%02d[/color]  [b]%s[/b]\n[color=#%s]%s %d / %d[/color]" % [i + 1, m.de if T.de() else m.en, "5cf5c0" if full else "a294c8", T.t("module_done") if full else T.t("step"), n, m.steps.size()], 21)
		t.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 12)
		t.offset_left = 24
		t.fit_content = false
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.add_child(t)
		b.pressed.connect(func(): start(i))
		g.add_child(b)
	v.add_child(Ui.scroll(g))


func start(i: int) -> void:
	module = i
	at = 0
	# Bei angefangenen Modulen geht es bei der ersten offenen Aufgabe weiter
	for k in Training.MODULES[i].steps.size():
		if not Training.MODULES[i].steps[k].id in Meta.learned:
			at = k
			break
	_build()


func _task() -> void:
	var v := _clear()
	var m: Dictionary = Training.MODULES[module]
	var le := step()
	run = Sandbox.make(le.get("anoms", []), "LEARN")
	run.era = 0
	run.hand = []
	run.money = 8
	run.target = [float(le.target), 0] if le.has("target") else [9.0, 200]
	ids = []
	for c in le.get("cards", []):
		var n := run.add_card(c[0], c[1], c[3] if c.size() > 3 else "", c[2] if c.size() > 2 else "")
		ids.append(n.id)
		run.hand.append(n.id)
	if le.has("ban"):
		run.stage = 2
		run.bosses = {"id": "silence", "suit": le.ban, "hand": "pair", "uid": -1, "group": "even", "rules": {"debuff_suit": 1}}
	if le.has("used"):
		run.stage = 2
		run.bosses = {"id": "paradox", "suit": 0, "hand": "pair", "uid": -1, "group": "even", "rules": {"unique": 1}}
		run.round_types = le.used.duplicate()
	extra = []
	var hd := _head(v, "%02d  %s" % [module + 1, m.de if T.de() else m.en])
	hd.add_child(Ui.label("%s %d / %d" % [T.t("step"), at + 1, m.steps.size()], 21, Ui.DIM, Ui.bold))
	var dots := Ui.hbox(5)
	for i in m.steps.size():
		var r := ColorRect.new()
		r.color = Ui.AMBER if i == at else (Ui.MINT if m.steps[i].id in Meta.learned else Color("35214f"))
		r.custom_minimum_size = Vector2(10, 7)
		r.size_flags_horizontal = SIZE_EXPAND_FILL
		dots.add_child(r)
	v.add_child(dots)
	var tx: Array = le.de if T.de() else le.en
	v.add_child(Ui.label(tx[0], 28, Ui.AMBER, Ui.pixel))
	v.add_child(Ui.rich(T.rich(tx[1]), 26 if Meta.settings.big_help else 23))
	if le.kind in ["trigger", "use"]:
		var d: Dictionary = Content.consumables[le.item] if le.kind == "use" else {}
		for a in ([d] if le.kind == "use" else le.anoms.map(func(x): return Content.anomalies[x])): v.add_child(Ui.rich("[b]%s[/b]   %s" % [T.n(a), T.icons(T.desc(a))], 21))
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
	if le.kind != "choice" and le.kind != "level":
		var hb := Ui.button(T.t("show_me"), Color("b06bff"), 21, Vector2(190, 68))
		hb.pressed.connect(_hint)
		ft.add_child(hb)
		extra.append(hb)
	var sk := Ui.button(T.t("skip"), Ui.LINE.lightened(0.35), 21, Vector2(190, 68))
	sk.pressed.connect(_next)
	ft.add_child(sk)
	extra.append(sk)
	act.text = T.t({"cards": "check", "play": "play", "trigger": "play", "discard": "discard", "use": "use"}.get(le.kind, "next"))
	act.visible = le.kind in ["cards", "play", "discard", "trigger", "use"]
	# Erst nach dem Anordnen steht fest, wie viel Platz die Aufgabe hat
	await get_tree().process_frame
	if is_instance_valid(v) and v.is_inside_tree() and not v.is_queued_for_deletion(): _fill()


func _next() -> void:
	if at + 1 < Training.MODULES[module].steps.size():
		at += 1
		_build()
	else: leave()


func _place(n: int, w := 130.0, h := 168.0) -> Array:
	var x0 := body.size.x / 2 - w * (n - 1) / 2.0 - 60
	return range(n).map(func(i): return Vector2(x0 + i * w, maxf(4, (body.size.y - h) / 2)))


func _fill() -> void:
	if not is_inside_tree() or module < 0: return
	var le := step()
	match le.kind:
		"cards", "play", "discard", "trigger", "use": _deal()
		"choice":
			var h := Ui.hbox(20)
			h.alignment = BoxContainer.ALIGNMENT_CENTER
			h.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
			body.add_child(h)
			for i in le.options.size():
				var b := Ui.button("", Ui.CYAN, 24, Vector2(minf(400, size.x * 0.9 / le.options.size()), 120))
				b.size_flags_vertical = SIZE_SHRINK_CENTER
				var t := Ui.rich("[center]%s[/center]" % T.icons(T.rich(T.pick(le.options[i])), 20), 25)
				t.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 14)
				t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				t.fit_content = false
				b.add_child(t)
				b.pressed.connect(func():
					if solved: return
					if i == le.right: _win(T.pick(le.ok))
					else: _miss())
				h.add_child(b)
		"anomaly", "shop", "reso", "order", "fuse":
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
	if le.get("glow", false): _hint()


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
			note.text = "" if sel.is_empty() or not step().kind in ["cards", "play", "trigger"] or not (step().has("goal") or step().kind == "trigger") else T.n(Content.hand[Poker.evaluate(sel.map(func(k): return run.cards[k])).id]))
		c.held.connect(func(x): Screens.card_popup(main, x.card, x.debuffed))
		body.add_child(c)
		views.append(c)


func _items() -> void:
	for v in views: v.queue_free()
	views = []
	var le := step()
	var with_cards: bool = le.has("cards")
	var p := _place(order.size(), 190.0, 168.0)
	if with_cards:
		# Die gespielten Karten liegen links daneben
		for i in ids.size():
			var c := CardView.make(run.cards[ids[i]])
			c.home = Vector2(20 + i * 62, p[0].y + 14)
			c.home_scale = 0.8
			c.mouse_filter = MOUSE_FILTER_IGNORE
			c.snap()
			body.add_child(c)
			views.append(c)
		for q in p.size(): p[q].x += 90
	for i in order.size():
		var x := ItemView.make("anomaly", order[i])
		x.home = p[i]
		x.snap()
		x.tapped.connect(func(_v): _tap_item(i))
		x.held.connect(func(_v): Screens.item_popup(main, "anomaly", order[i]))
		x.picked = order[i] in sel
		body.add_child(x)
		views.append(x)
		if le.kind == "shop":
			var pr := Ui.lumen(_cost(order[i]), 26)
			x.add_child(pr)
			pr.position = Vector2(30, 174)
	if le.kind == "order": note.text = _total_text()


static func _compare(h: String, a: BigNumber, b: BigNumber) -> String:
	return T.rich(("%s: ohne Anomalie %s, mit Anomalie <c>%s</>." if T.de() else "%s: %s without, <c>%s</> with the anomaly.") % [T.n(Content.hand[h]), T.big(a), T.big(b)])


static func _cost(id: String) -> int:
	return int(Content.shop.rarities[Content.anomalies[id].r].price)


func _score_order(o: Array) -> Dictionary:
	run.anomalies = o.map(func(x): return run.make_anomaly(x))
	return Scoring.preview(run, ids)


func _total_text() -> String:
	return T.rich("%s: <c>%s</>" % [T.t("result"), T.big(_score_order(order).total)])


func _shift(i: int) -> void:
	var j := (i + 1) % order.size()
	var t = order[i]
	order[i] = order[j]
	order[j] = t
	Sound.play("click", 1.3)
	_items()


func _tap_item(i: int) -> void:
	if solved: return
	var le := step()
	match le.kind:
		"anomaly":
			run.anomalies = []
			var a: BigNumber = Scoring.preview(run, ids).total
			run.anomalies = [run.make_anomaly(order[i])]
			var b: BigNumber = Scoring.preview(run, ids).total
			var s := _compare("pair", a, b)
			if i == le.right: _win(s)
			else: _miss(s)
		"shop":
			if _cost(order[i]) <= run.money:
				run.money -= _cost(order[i])
				Sound.play("buy")
				_win(T.pick(le.ok))
			else: _miss(T.t("err_money"))
		"reso":
			_shift(i)
			var got := []
			for k in order.size() - 1:
				var r := Resonance.between(order[k], order[k + 1])
				if r != "": got.append([k, r])
			if got.size() >= int(le.get("want", 1)):
				for g in got: for q in [g[0], g[0] + 1]: views[q].punch(1.0)
				Sound.play("resonance")
				_win("   ".join(got.map(func(g): return "[b]%s[/b]  %s" % [T.n(Content.resonance[g[1]]), T.desc(Content.resonance[g[1]])])))
		"order":
			_shift(i)
			if _score_order(order).total.cmp(_best_order()[1]) == 0: _win("%s  %s" % [_total_text(), T.pick(le.ok)])
		"fuse":
			if order[i] in sel: sel.erase(order[i])
			else: sel.append(order[i])
			Sound.play("select")
			for v in views: v.picked = v.id in sel; v.queue_redraw()
			if sel.size() < 2: return
			var r := Fusion.recipe(sel[0], sel[1])
			if r.is_empty():
				sel = []
				_items()
				_miss("Diese beiden passen nicht zusammen." if T.de() else "These two do not match.")
				return
			sel = []
			order = order.filter(func(x): return x != r.a and x != r.b)
			order.push_front(r.id)
			_items()
			views[0].punch(1.0)
			Sound.play("rare")
			_win("[b]%s[/b]  %s" % [T.n(Content.anomalies[r.id]), T.desc(Content.anomalies[r.id])])


## Beste Anordnung durch Ausprobieren aller Reihenfolgen mit der echten Wertung: [Reihenfolge, Summe]
func _best_order() -> Array:
	var best := [order, BigNumber.new()]
	for p in _perms(step().items):
		var t: BigNumber = _score_order(p).total
		if t.cmp(best[1]) > 0: best = [p, t]
	return best


static func _perms(a: Array) -> Array:
	if a.size() <= 1: return [a]
	var o := []
	for i in a.size():
		var r := a.duplicate()
		var x = r.pop_at(i)
		for p in _perms(r): o.append([x] + p)
	return o


func _solution() -> Array:
	var le := step()
	if le.has("sol"): return le.sol.map(func(i): return ids[i])
	var a := PokerAssistant.new()
	a.update(run)
	a.finish()
	var l := a.variants(le.goal)
	return [] if l.is_empty() else l[0].ids


func _hint() -> void:
	if solved: return
	var le := step()
	match le.kind:
		"anomaly": _glow([le.items[le.right]])
		"shop": _glow(le.items.filter(func(x): return _cost(x) <= run.money))
		"fuse":
			for a in le.items:
				for b in le.items:
					if a != b and not Fusion.recipe(a, b).is_empty(): return _glow([a, b])
		"order":
			var b: Array = _best_order()[0]
			note.text = "%s: %s" % ["Von links nach rechts" if T.de() else "From left to right", ", ".join(b.map(func(x): return T.n(Content.anomalies[x])))]
		"reso":
			for p in _perms(le.items):
				if range(p.size() - 1).filter(func(k): return Resonance.between(p[k], p[k + 1]) != "").size() >= int(le.get("want", 1)):
					note.text = "%s: %s" % ["Von links nach rechts" if T.de() else "From left to right", ", ".join(p.map(func(x): return T.n(Content.anomalies[x])))]
					return
		_:
			var s := _solution()
			for v in views: v.hint = v.id in s


func _glow(names: Array) -> void:
	for v in views:
		if v is ItemView and v.id in names and v.get_node_or_null("Glow") == null:
			var f := HintFrame.new()
			f.name = "Glow"
			v.add_child(f)
			f.on = true


func _act() -> void:
	if solved:
		_next()
		return
	if sel.is_empty(): return
	var le := step()
	var picked := run.hand.filter(func(i): return i in sel)
	match le.kind:
		"discard":
			if le.keep.any(func(i): return ids[i] in sel) or sel.size() < 2: return _miss()
			Sound.play("discard")
			var k := 0
			for i in run.hand.size():
				if run.hand[i] in sel:
					run.hand[i] = run.add_card(le.draw[k][0], le.draw[k][1]).id
					k += 1
			sel = []
			_deal()
			return _win(T.pick(le.ok))
		"trigger":
			var with := Scoring.preview(run, picked)
			var keep := run.anomalies
			var all := true
			var some := false
			for a in keep:
				run.anomalies = keep.filter(func(x): return x != a)
				var works: bool = Scoring.preview(run, picked).total.cmp(with.total) != 0
				all = all and works
				some = some or works
			run.anomalies = []
			var bare := Scoring.preview(run, picked)
			run.anomalies = keep
			var n: int = Poker.evaluate(picked.map(func(i): return run.cards[i])).idx.size()
			if not (all if le.get("need_all", false) else some) or n < int(le.get("min_cards", 1)): return _miss()
			return _win(_compare(with.hand, bare.total, with.total))
		"use":
			run.consumables = [le.item]
			var c := run.clone()
			if not Items.use(c, 0, picked).ok: return _miss()
			var e := Poker.evaluate(c.hand.slice(0, 5).map(func(i): return c.cards[i]))
			if e.id != le.goal and not e.contains.get(le.goal, false): return _miss()
			Items.use(run, 0, picked)
			Sound.play("rare")
			sel = []
			_deal()
			return _win("%s: [b]%s[/b]" % ["Jetzt möglich" if T.de() else "Now possible", T.n(Content.hand[le.goal])])
	var good := false
	if le.has("goal"):
		var e := Poker.evaluate(picked.map(func(i): return run.cards[i]))
		good = e.id == le.goal and e.idx.size() == sel.size()
		if le.has("ban"): good = good and sel.all(func(i): return run.cards[i].s != le.ban)
	else:
		var a := _solution()
		good = a.size() == sel.size() and a.all(func(i): return i in sel)
	if not good: return _miss()
	var s := T.pick(le.ok) if le.has("ok") else ""
	if le.has("goal"):
		var r := Scoring.preview(run, picked)
		var b := T.base_values(run, le.goal)
		var pts := 0
		for i in sel: pts += Poker.points_of(run.cards[i])
		s = T.rich("%s: (<p>%s</> + %s <p>%d</>) × <m>%s</> = <c>%s</>" % [T.n(Content.hand[le.goal]), b[0], "Karten" if T.de() else "cards", pts, b[1], T.big(r.total)])
		if le.has("target"): s += "   [color=#5cf5c0]%s[/color]" % (("Ziel %d erreicht." if T.de() else "Target %d reached.") % le.target)
	_win(s)


func _miss(t := "") -> void:
	Sound.play("error")
	misses += 1
	note.text = "[color=#ff6aa8]%s[/color]  %s" % ["Noch nicht ganz." if T.de() else "Not quite.", t]
	# Nach dem ersten Fehlversuch leuchtet die Lösung dezent
	if misses >= 1 and step().kind in ["cards", "play", "discard", "trigger", "use", "anomaly", "shop", "fuse"]: _hint()


func _win(t: String) -> void:
	solved = true
	var m: Dictionary = Training.MODULES[module]
	var last: bool = at == m.steps.size() - 1
	Sound.play("unlock" if last else "rare", 1.0, 0.6)
	note.text = "[color=#5cf5c0][b]%s.[/b][/color]  %s" % [T.t("right"), T.icons(t)]
	if not step().id in Meta.learned:
		Meta.learned.append(step().id)
		Meta.save()
		if Training.completed() == Training.MODULES.size(): main.toast(T.t("learn_done"))
		elif Training.done(m) == m.steps.size(): main.toast("%s: %s" % [T.t("module_done"), m.de if T.de() else m.en])
	for v in views:
		if v is CardView: v.hint = false
		elif v.get_node_or_null("Glow"): v.get_node("Glow").queue_free()
	for b in extra: b.visible = false
	act.visible = true
	act.text = T.t("next")
