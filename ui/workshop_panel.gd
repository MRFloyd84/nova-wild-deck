class_name WorkshopPanel
extends PanelContainer
## THE WORKSHOP: dunkles Reparaturterminal neben dem Shop.

const GREEN := Color("7dff9b")
static var term: Font = preload("res://assets/fonts/term.ttf")

var main: Main
var run: RunState
var on_change := Callable()
var tab := "fuse"
var part := -1
var body: Control


static func open(m: Main, r: RunState, cb: Callable) -> WorkshopPanel:
	var p := WorkshopPanel.new()
	p.main = m
	p.run = r
	p.on_change = cb
	p.custom_minimum_size = Vector2(minf(1160, m.layer.size.x - 40), minf(610, m.layer.size.y - 40))
	p.add_theme_stylebox_override("panel", Ui.box(Color("05100b"), GREEN.darkened(0.3), 2, 12, 16))
	p._fill()
	m.popup(p)
	Sound.play("anomaly", 0.7)
	return p


func _line(t: String, fs := 26, col := GREEN) -> Label:
	return Ui.label(t, fs, col, term)


func _fill() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var v := Ui.vbox(8)
	add_child(v)
	var top := Ui.hbox(18)
	v.add_child(top)
	var h := _line("THE WORKSHOP", 40)
	h.size_flags_horizontal = SIZE_EXPAND_FILL
	top.add_child(h)
	top.add_child(_line(T.t("ws_left") % run.workshop.left, 26, GREEN if run.workshop.left > 0 else Ui.CORAL))
	top.add_child(Ui.lumen(run.money, 28))
	var x := Ui.button(T.t("close"), GREEN, 20, Vector2(140, 50))
	x.pressed.connect(func(): main.close(main.popups[-1]))
	top.add_child(x)
	var tabs := Ui.hbox(8)
	v.add_child(tabs)
	for k in ["fuse", "boost", "cards", "parts"]:
		var b := Ui.button(T.t("ws_" + k), GREEN if k == tab else GREEN.darkened(0.55), 19, Vector2(120, 50))
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.pressed.connect(func():
			tab = k
			part = -1
			_fill())
		tabs.add_child(b)
	var l := Ui.vbox(12)
	v.add_child(Ui.scroll(l))
	match tab:
		"fuse": _fuse(l)
		"boost": _boost(l)
		"cards": _cards(l)
		"parts": _parts(l)


func _done(r: Dictionary, snd := "buy") -> void:
	if not r.ok:
		main.error(r.err)
		return
	Sound.play(snd)
	on_change.call()
	_fill()


func _mini(id: String, k := 0.72) -> Control:
	var o := Control.new()
	o.custom_minimum_size = ItemView.SIZE * k
	var i := ItemView.make("anomaly", id)
	i.pivot_offset = Vector2.ZERO
	i.home_scale = k
	i.scale = Vector2(k, k)
	i.mouse_filter = MOUSE_FILTER_IGNORE
	o.add_child(i)
	return o


func _fuse(l: Control) -> void:
	if run.workshop.fused:
		l.add_child(_line(T.t("ws_fused")))
		return
	var a := Fusion.available(run)
	if a.is_empty():
		l.add_child(Ui.rich(T.t("ws_nofuse"), 21, 900))
		return
	for o in a:
		var d: Dictionary = Content.anomalies[o.recipe.id]
		var h := Ui.hbox(12)
		l.add_child(h)
		h.add_child(_mini(o.a.id))
		h.add_child(_line("+", 40))
		h.add_child(_mini(o.b.id))
		h.add_child(_line(">", 40))
		h.add_child(_mini(o.recipe.id))
		var before := Resonance.links(run)
		var s := "[b]%s[/b]  %s\n%s" % [T.n(d), T.classes(d), T.full(d, run.passive("luck"))]
		var n := Fusion.inherited(o.recipe, o.a, o.b)
		if n > 0.0: s += "\n" + T.rich("<c>%s: +%s</>" % [T.t("ws_keep"), T.num(n)])
		s += "\n[color=#ff5a6e]%s:[/color] %s %s" % [T.t("drawback"), T.n(o.recipe), T.t("ws_reso") % [before.size() - before.count(""), _after(o)]]
		if Meta.settings.syn > 0: s += "\n[color=#6dff9e]%s[/color]" % fuse_effect(run, o)
		var t := Ui.rich(s, 18)
		t.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(t)
		var b := Ui.button("%s\n-%d" % [T.t("ws_dofuse"), o.price], GREEN, 19, Vector2(170, 84))
		b.disabled = run.money < o.price
		b.size_flags_vertical = SIZE_SHRINK_CENTER
		b.pressed.connect(func(): main.confirm(T.t("ws_ask") % [T.n(Content.anomalies[o.a.id]), T.n(Content.anomalies[o.b.id]), T.n(d)], func():
			var r := Fusion.fuse(run, o.recipe.id)
			if r.ok:
				Meta.discover("fusions", r.id)
				main.toast("%s: %s" % [T.t("ws_made"), T.n(d)])
			_done(r, "rare")))
		h.add_child(b)


## Mit welchen übrigen Anomalien die neue zusammenwirkt und welche Partner die Zutaten hatten. Resonanzen stehen eigens da.
static func fuse_effect(r: RunState, o: Dictionary) -> String:
	var rest: Array = r.anomalies.filter(func(a): return a.uid != o.a.uid and a.uid != o.b.uid)
	var with := func(id: String) -> Array:
		return rest.filter(func(a): return Interplay.pair(id, a.id).any(func(q): return q.s > 0 and q.key != "ghost")).map(func(a): return a.uid)
	var before: Array = with.call(o.a.id) + with.call(o.b.id)
	var after: Array = with.call(o.recipe.id)
	var names := func(l: Array) -> String:
		return T.t("syn_none") if l.is_empty() else ", ".join(l.map(func(u): return T.n(Content.anomalies[r.anomalies[r.anomaly_index(u)].id])))
	var lost := []
	for u in before: if not u in after and not u in lost: lost.append(u)
	return T.t("syn_fuse_eff") % [names.call(after.filter(func(u): return not u in before)), names.call(lost)]


## Resonanzen, die nach der Fusion übrig blieben.
func _after(o: Dictionary) -> int:
	var ids := []
	for a in run.anomalies:
		if a.uid == o.a.uid or a.uid == o.b.uid:
			if not o.recipe.id in ids: ids.append(o.recipe.id)
		else: ids.append(a.id)
	var n := 0
	for i in ids.size() - 1:
		if Resonance.between(ids[i], ids[i + 1]) != "": n += 1
	return n


func _boost(l: Control) -> void:
	l.add_child(Ui.rich(T.t("ws_boost_d"), 19, 900))
	var any := false
	for a in run.anomalies:
		var k := Workshop.boost_kind(a)
		if k == "": continue
		any = true
		var h := Ui.hbox(16)
		l.add_child(h)
		h.add_child(_mini(a.id, 0.6))
		var t := Ui.rich("[b]%s[/b]\n%s" % [T.n(Content.anomalies[a.id]), T.evo_line(a) if k == "evo" else T.current(run, a)], 19)
		t.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(t)
		var b := Ui.button("%s  -%d" % [T.t("ws_doboost"), Workshop.cost(run, "boost")], GREEN, 19, Vector2(200, 60))
		b.disabled = Workshop.can(run, "boost", a.uid) != ""
		b.size_flags_vertical = SIZE_SHRINK_CENTER
		b.pressed.connect(func(): _done(Workshop.boost(run, a.uid), "anomaly"))
		h.add_child(b)
	if not any: l.add_child(_line(T.t("ws_noboost")))


## Kartenreihe; tap(card_id)
func _row(l: Control, live: Callable, tap: Callable) -> void:
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", 12)
	f.add_theme_constant_override("v_separation", 12)
	l.add_child(f)
	for id in run.probe:
		if not run.cards.has(id): continue
		var b := Button.new()
		b.flat = true
		b.focus_mode = FOCUS_NONE
		b.mouse_filter = MOUSE_FILTER_PASS
		b.custom_minimum_size = CardView.SIZE
		var c := CardView.make(run.cards[id])
		c.mouse_filter = MOUSE_FILTER_IGNORE
		c.dim = not live.call(run.cards[id])
		if Meta.settings.syn > 0 and not c.dim: SynMark.target(c, true, true)
		b.add_child(c)
		b.disabled = c.dim
		b.pressed.connect(func(): tap.call(id))
		f.add_child(b)


func _cards(l: Control) -> void:
	l.add_child(Ui.rich(T.rich(T.t("ws_cards_d") % [Workshop.cost(run, "remod"), Workshop.cost(run, "cleanse")]), 19, 1000))
	_row(l, func(c): return run.workshop.left > 0 and (c.mat != "" or c.trait != "" or c.seal != ""), func(id):
		Screens.card_popup(main, run.cards[id])
		var pop: Control = main.popups[-1]
		var hold: Control = pop.get_child(1).get_child(0).get_child(0).get_child(1)
		for k in [["remod", "ws_remod"], ["cleanse", "ws_cleanse"]]:
			var b := Ui.button("%s  -%d" % [T.t(k[1]), Workshop.cost(run, k[0])], GREEN, 20, Vector2(240, 56))
			b.disabled = Workshop.can(run, k[0], id) != ""
			b.pressed.connect(func():
				main.close(pop)
				_done(Workshop.remod(run, id) if k[0] == "remod" else Workshop.cleanse(run, id), "anomaly"))
			hold.add_child(b))


func _parts(l: Control) -> void:
	l.add_child(Ui.rich(T.t("ws_parts_d"), 19, 900))
	for i in run.workshop.offers.size():
		var o: Dictionary = run.workshop.offers[i]
		var d: Dictionary = Content.mods[o.kind][o.id]
		var h := Ui.hbox(16)
		l.add_child(h)
		h.add_child(Ui.icon({"material": "card_", "trait": "trait_", "seal": "seal_"}[o.kind] + o.id, Vector2(58, 58)))
		var gain := ""
		if Meta.settings.syn > 0:
			var rel := Interplay.scan_offer(run, o.kind, o.id)
			var who: Array = rel.keys().filter(func(u): return rel[u].any(func(q): return q.s > 0)).map(func(u): return T.n(Content.anomalies[run.anomalies[run.anomaly_index(u)].id]))
			if not who.is_empty(): gain = "\n[color=#6dff9e]%s[/color]" % (T.t("syn_part") % ", ".join(who))
		var t := Ui.rich("[b]%s[/b]\n%s%s" % [T.n(d), T.desc(d), gain], 19)
		t.size_flags_horizontal = SIZE_EXPAND_FILL
		h.add_child(t)
		var b := Ui.button(T.t("sold") if o.sold else "%s  -%d" % [T.t("ws_pickpart"), o.price], GREEN if part != i else Ui.AMBER, 19, Vector2(210, 58))
		b.disabled = o.sold or run.money < o.price or run.workshop.left <= 0
		b.pressed.connect(func():
			part = i
			_fill())
		h.add_child(b)
	if part >= 0:
		l.add_child(_line(T.t("ws_where")))
		var pick: Dictionary = run.workshop.offers[part]
		_row(l, func(c): return Interplay.changes(c, pick.kind, pick.id), func(id):
			var i := part
			part = -1
			_done(Workshop.install(run, i, id), "rare"))
