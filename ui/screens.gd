class_name Screens
extends RefCounted
## Gemeinsame Bausteine der Menübildschirme.


static func header(main: Main, title: String) -> HBoxContainer:
	var h := Ui.hbox(20)
	var b := Ui.button(T.t("back"), Ui.MINT, 22, Vector2(130, 56))
	b.pressed.connect(func():
		Sound.play("back")
		main.go("menu"))
	h.add_child(b)
	h.add_child(Ui.label(title, 38, Ui.BONE, Ui.pixel))
	return h


## Detailkarte für beliebige Inhalte; buttons: [[Text, Farbe, Callable, aktiv], ...]
static func item_popup(main: Main, kind: String, id: String, buttons := [], run: RunState = null, inst := {}, extra: Control = null) -> Control:
	var d := ItemView.data(kind, id)
	var col := ItemView.color(kind, id)
	var p := Ui.panel(col)
	var h := Ui.hbox(24)
	p.add_child(h)
	var holder := Control.new()
	holder.custom_minimum_size = ItemView.SIZE * 1.55
	var iv := ItemView.make(kind, id)
	iv.pivot_offset = Vector2.ZERO
	iv.home_scale = 1.55
	iv.scale = Vector2(1.55, 1.55)
	iv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(iv)
	h.add_child(holder)
	var v := Ui.vbox(10)
	v.custom_minimum_size.x = 470
	h.add_child(v)
	v.add_child(Ui.label(T.n(d), 32, Ui.BONE, Ui.bold))
	var sub := ItemView.subtitle(kind, id)
	if sub != "":
		v.add_child(Ui.label(sub, 18, col))
	var text := T.boss_desc(d, run) if kind == "boss" else T.desc(d, run.passive("luck") if run else 0)
	v.add_child(Ui.rich(text, 22, 470))
	if not inst.is_empty() and run:
		var c := T.current(run, inst)
		if d.get("copy", false):
			var s := Scoring._source(run, run.anomaly_index(inst.uid))
			c = "[color=#63d2a4]%s: %s[/color]" % [T.t("copy_ok"), T.n(Content.anomalies[s.id])] if not s.is_empty() else "[color=#ff7a6b]%s[/color]" % T.t("copy_no")
		if d.has("ghost"):
			var g: Array = inst.get("ghosts", []).map(func(x): return T.n(Content.anomalies[x.id]))
			c = "[color=#5cf5c0]%s: %s[/color]" % [T.t("ghosts"), ", ".join(g) if not g.is_empty() else T.t("none_yet")]
		if c != "":
			v.add_child(Ui.rich(c, 20, 470))
	if kind == "anomaly":
		var row := Ui.hbox(8)
		if d.get("retro", false):
			var rc := PanelContainer.new()
			rc.add_theme_stylebox_override("panel", Ui.box(Ui.CORAL.lerp(Ui.BG, 0.8), Ui.CORAL, 2, 6, 6))
			rc.add_child(Ui.label("Retro", 17, Ui.CORAL.lightened(0.25)))
			row.add_child(rc)
		for k in d.cls:
			var cd: Dictionary = Content.shop.classes[k]
			var chip := PanelContainer.new()
			chip.add_theme_stylebox_override("panel", Ui.box(Color(cd.color).lerp(Ui.BG, 0.8), Color(cd.color), 2, 6, 6))
			chip.add_child(Ui.label(T.n(cd), 17, Color(cd.color).lightened(0.25)))
			row.add_child(chip)
		v.add_child(row)
	if extra:
		v.add_child(extra)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	var br := Ui.hbox(12)
	v.add_child(br)
	var pop := main.popup(p)
	for b in buttons:
		var bt := Ui.button(b[0], b[1], 22, Vector2(150, 58))
		bt.disabled = b.size() > 3 and not b[3]
		bt.pressed.connect(func():
			main.close(pop)
			b[2].call())
		br.add_child(bt)
	var cb := Ui.button(T.t("close"), Ui.LINE.lightened(0.3), 22, Vector2(130, 58))
	cb.pressed.connect(func(): main.close(pop))
	br.add_child(cb)
	return pop


static func card_popup(main: Main, c: Dictionary, debuffed := false) -> void:
	var p := Ui.panel(Ui.LINE.lightened(0.3))
	var h := Ui.hbox(24)
	p.add_child(h)
	var holder := Control.new()
	holder.custom_minimum_size = CardView.SIZE * 1.6
	var cv := CardView.make(c)
	cv.pivot_offset = Vector2.ZERO
	cv.home_scale = 1.6
	cv.scale = Vector2(1.6, 1.6)
	cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(cv)
	h.add_child(holder)
	var v := Ui.vbox(10)
	v.custom_minimum_size.x = 440
	h.add_child(v)
	v.add_child(Ui.label("%s %s" % [T.suit(c.s), T.rank(c.r)], 32, Ui.BONE, Ui.bold))
	v.add_child(Ui.rich(T.rich("<p>+%d %s</>" % [Poker.points_of(c) + c.bonus, "Punkte" if T.de() else "points"]), 22, 440))
	for k in [["material", c.mat], ["trait", c.trait], ["seal", c.seal]]:
		if k[1] != "":
			var d: Dictionary = Content.mods[k[0]][k[1]]
			var extra := ""
			if k[1] == "crystal":
				extra = "\n[color=#8fa9ac]%s[/color]" % (T.t("wear") % (4 - int(c.wear)))
			v.add_child(Ui.rich("[b]%s[/b]\n%s%s" % [T.n(d), T.rich(d["de" if T.de() else "en"][1]), extra], 20, 440))
	if c.bonus > 0:
		v.add_child(Ui.rich(T.rich("%s: <p>+%d</>" % [T.t("bonus"), c.bonus]), 20, 440))
	if debuffed:
		v.add_child(Ui.label(T.t("debuffed"), 20, Ui.CORAL))
	main.popup(p)


static func hand_table(main: Main, run: RunState) -> Control:
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 34)
	g.add_theme_constant_override("v_separation", 7)
	for h in Content.hands:
		var known: bool = h.order < 10 or (run and run.plays[h.id] > 0) or Meta.stats.plays.get(h.id, 0) > 0
		var l: int = run.levels[h.id] if run else 1
		var c := Ui.BONE if known else Ui.DIM
		g.add_child(Ui.label(T.n(h) if known else "???", 21, c, Ui.bold))
		g.add_child(Ui.label("%s %d" % [T.t("level"), l] if known else "", 19, Ui.MINT if l > 1 else Ui.DIM))
		g.add_child(Ui.label("%d × %d" % [h.p + (l - 1) * h.up[0], h.m + (l - 1) * h.up[1]] if known else T.t("secret"), 21, Ui.CYAN if known else Ui.DIM, Ui.pixel if known else Ui.text))
		g.add_child(Ui.label(h.ex if known else "", 19, Ui.DIM))
		g.add_child(Ui.label("%d× %s" % [run.plays[h.id], T.t("played")] if run else "", 17, Ui.DIM))
	return g
