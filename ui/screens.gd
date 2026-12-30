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
		var ev := T.evo_line(inst if not inst.is_empty() else {"id": id})
		if ev != "" and (run == null or run.era >= 5): v.add_child(Ui.rich(ev, 18, 470))
		for e in Content.evolutions:
			if e.id == id and run == null: v.add_child(Ui.rich("[color=#5cf5c0]%s[/color]  %s" % [T.n(Content.anomalies[e.base]), T.rich(T.n(e))], 18, 470))
		for f in Content.fusions:
			if f.id == id and run == null: v.add_child(Ui.rich("[color=#c9a2ff]%s + %s[/color]\n[color=#ff5a6e]%s:[/color] %s" % [T.n(Content.anomalies[f.a]), T.n(Content.anomalies[f.b]), T.t("drawback"), T.n(f)], 18, 470))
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


## Nachschlagewerk aller Kombinationen. Liest den Durchlauf nur für Stufen und Grundwerte.
static func lexicon(_main: Main, run: RunState, px := Vector2.ZERO) -> Control:
	var v := Ui.vbox(10)
	v.add_child(Ui.label(T.t("lexicon"), 26, Ui.AMBER, Ui.pixel))
	var l := Ui.vbox(12)
	for h in Content.hands:
		var p := Ui.panel(Ui.LINE, Ui.PANEL, 12)
		l.add_child(p)
		var row := Ui.hbox(20)
		p.add_child(row)
		var ex := Control.new()
		var k := 0.62
		ex.custom_minimum_size = Vector2(5 * 58 + 20, CardView.SIZE.y * k)
		for i in h.cards.size():
			var c := CardView.make({"id": -1 - i, "r": h.cards[i][0], "s": h.cards[i][1], "mat": "", "trait": "", "seal": "", "bonus": 0, "wear": 0, "guard": 0})
			c.pivot_offset = Vector2.ZERO
			c.home = Vector2(i * 58, 0)
			c.home_scale = k
			c.snap()
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
			c.set_process(false)
			ex.add_child(c)
		row.add_child(ex)
		var lv: int = run.levels[h.id] if run else 1
		var b := T.base_values(run, h.id)
		var s := "[b]%s[/b]  [color=#a294c8]%s[/color]\n%s\n[color=#a294c8]%s:[/color] %s" % [h.de, h.en, T.pick(h.desc), T.t("req"), T.pick(h.req)]
		if h.has("rule"): s += "\n[color=#ffd84d]%s:[/color] %s" % [T.t("special_rule"), T.pick(h.rule)]
		if run and run.phase == "round" and run.stage == 2 and ((run.has_rule("ban_hand") and run.bosses.hand == h.id) or (run.has_rule("unique") and h.id in run.round_types)): s += "\n[color=#ff6aa8]%s[/color]" % T.t("no_points")
		var t := Ui.rich(s, 21 if Meta.settings.big_help else 18)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(t)
		var q := Ui.vbox(4)
		q.custom_minimum_size.x = 170
		row.add_child(q)
		q.add_child(Ui.rich(T.rich("[right]<p>%s</> × <m>%s</>[/right]" % b), 26))
		q.add_child(Ui.rich("[right][color=#5cf5c0]%s %d[/color]\n[color=#a294c8]%s[/color][/right]" % [T.t("level"), lv, "%d× %s" % [run.plays[h.id] if run else Meta.stats.plays.get(h.id, 0), T.t("played")]], 17))
	var sc := Ui.scroll(l)
	if px != Vector2.ZERO: sc.custom_minimum_size = px - Vector2(40, 90)
	v.add_child(sc)
	return v
