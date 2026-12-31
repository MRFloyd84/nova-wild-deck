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
	var more: Button = null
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
	var v := Ui.vbox(8)
	var w := 540.0
	var fs := 23 if Meta.settings.big_help else 21
	v.custom_minimum_size.x = w
	h.add_child(v)
	item_body(v, kind, id, run, inst, w, fs)
	# Rechenbeispiel erst auf Wunsch
	if kind == "anomaly":
		var sample := CardInfo.example(id)
		if sample != "":
			var xb := Ui.button(T.t("example"), Ui.CYAN, 22, Vector2(130, 58))
			xb.pressed.connect(func():
				var q := Ui.panel(Ui.CYAN)
				var qv := Ui.vbox(14)
				q.add_child(qv)
				qv.add_child(Ui.label("%s: %s" % [T.t("example"), T.n(d)], 26, Ui.CYAN, Ui.bold))
				qv.add_child(Ui.rich(T.icons(sample), 23, 620))
				var qb := Ui.button(T.t("close"), Ui.LINE.lightened(0.3), 22, Vector2(150, 58))
				qv.add_child(qb)
				var qp := main.popup(q)
				qb.pressed.connect(func(): main.close(qp)))
			more = xb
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
	if more: br.add_child(more)
	var cb := Ui.button(T.t("close"), Ui.LINE.lightened(0.3), 22, Vector2(130, 58))
	cb.pressed.connect(func(): main.close(pop))
	br.add_child(cb)
	return pop


## Name, Werte, Zustand und Tipp eines Inhalts. short: ohne Synergiezeilen, die übernimmt der Assistent daneben.
static func item_body(v: Control, kind: String, id: String, run: RunState, inst: Dictionary, w: float, fs: int, short := false) -> void:
	var d := ItemView.data(kind, id)
	var col := ItemView.color(kind, id)
	v.add_child(Ui.label(T.n(d), 26 if short else 30, Ui.BONE, Ui.bold))
	var sub := ItemView.subtitle(kind, id)
	if kind == "anomaly": sub += "   " + "  ".join(d.cls.map(func(k): return "[color=#%s]%s[/color]" % [Color(Content.shop.classes[k].color).lightened(0.2).to_html(false), T.n(Content.shop.classes[k])]))
	if kind == "boss" and d.get("endless", false): sub = "[color=#ff8a96]%s %d+[/color]" % [T.t("sector"), d.min]
	if d.get("retro", false): sub += "   [color=#ff8fc0]Retro[/color]"
	if sub != "": v.add_child(Ui.rich("[color=#%s]%s[/color]" % [col.to_html(false), sub], 17, w))
	var luck := run.passive("luck") if run else 0
	v.add_child(Ui.rich(T.icons(T.boss_desc(d, run) if kind == "boss" else T.desc(d, luck)), fs, w))
	if d.get("bad") is Array: v.add_child(Ui.rich("%s[color=#ff5a6e]%s:[/color] %s" % [T.sym("bad"), T.t("drawback"), T.bad(d, luck)], fs - 1, w))
	if kind == "anomaly":
		var tr := CardInfo.trigger(d)
		if tr != "": v.add_child(Ui.rich("[color=#a294c8]%s: %s[/color]" % [T.t("trigger"), tr], 17, w))
	if inst.is_empty() or run == null:
		if d.has("steps"): v.add_child(Ui.rich("\n".join(d.steps.map(func(s): return T.icons(T.rich("<g>%s</> %s" % [("Ab %d Masse:" if T.de() else "From %d mass:") % s[0], T.fill(s[1 if T.de() else 2], d)]), 15))), 17, w))
		if d.has("stages"): v.add_child(Ui.rich("\n".join(d.stages.map(func(s): return T.rich("<g>%s</> %s" % [("Ab %d Schritten:" if T.de() else "From %d steps:") % s.n, s["de" if T.de() else "en"]]))), 17, w))
	if not inst.is_empty() and run:
		var st := CardInfo.state(run, inst)
		if not st.is_empty():
			var bx := PanelContainer.new()
			bx.add_theme_stylebox_override("panel", Ui.box(Color(0.03, 0.015, 0.07), Ui.LINE.darkened(0.2), 1, 6, 8))
			bx.add_child(Ui.rich("\n".join(st), 18, maxf(0.0, w - 20)))
			v.add_child(bx)
	if kind == "anomaly":
		var ev := T.evo_line(inst if not inst.is_empty() else {"id": id})
		if ev != "" and (run == null or run.era >= 5): v.add_child(Ui.rich(ev, 17, w))
		for e in Content.evolutions:
			if e.id == id and run == null: v.add_child(Ui.rich("[color=#5cf5c0]%s[/color]  %s" % [T.n(Content.anomalies[e.base]), T.rich(T.n(e))], 17, w))
		for f in Content.fusions:
			if f.id == id and run == null: v.add_child(Ui.rich("[color=#c9a2ff]%s + %s[/color]\n[color=#ff5a5e]%s:[/color] %s" % [T.n(Content.anomalies[f.a]), T.n(Content.anomalies[f.b]), T.t("drawback"), T.n(f)], 17, w))
		if run and not short:
			for y in CardInfo.synergies(run, id, inst.get("uid", -1)).slice(0, 1 if d.has("steps") else 2): v.add_child(Ui.rich(y, 17, w))
	var tip := T.advice(d) if Meta.settings.tips else ""
	if tip != "": v.add_child(Ui.rich("%s[color=#fff3b0]%s:[/color] [color=#cfc4ea]%s[/color]" % [T.sym("tip"), T.t("tip"), tip], 17, w))


static func card_popup(main: Main, c: Dictionary, debuffed := false, next := []) -> void:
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
	v.add_child(Ui.rich(T.icons(T.rich("<p>+%d %s</>, %s" % [Poker.points_of(c) + c.bonus, "Punkte" if T.de() else "points", "wenn sie gewertet wird" if T.de() else "when scored"])), 22, 440))
	for k in [["material", c.mat], ["trait", c.trait], ["seal", c.seal]]:
		if k[1] != "":
			var d: Dictionary = Content.mods[k[0]][k[1]]
			var extra := ""
			if k[1] == "crystal":
				extra = "\n[color=#8fa9ac]%s[/color]" % (T.t("wear") % (4 - int(c.wear)))
			v.add_child(Ui.rich("[b]%s[/b]\n%s%s" % [T.n(d), T.icons(T.desc(d)), extra], 20, 440))
	if c.bonus > 0:
		v.add_child(Ui.rich(T.rich("%s: <p>+%d</>" % [T.t("bonus"), c.bonus]), 20, 440))
	if main.run and Meta.settings.syn > 0 and c.get("id", -1) >= 0 and main.run.cards.has(c.id) and main.screen is GameScreen:
		var on := Interplay.for_card(main.run, c)
		if not on.is_empty(): v.add_child(Ui.rich("[color=#6dff9e]%s:[/color] %s" % [T.t("syn_react"), ", ".join(on.map(func(a): return T.n(Content.anomalies[a.id])))], 19, 440))
	if not next.is_empty():
		v.add_child(Ui.rich("[color=#2fe6ff]%s[/color]" % (T.t("becomes") % [T.suit(next[0][1]), T.rank(next[0][0])]), 20, 440))
	if debuffed:
		v.add_child(Ui.rich(T.sym("off") + "[color=#8f86a8]%s[/color]" % T.t("debuffed"), 20, 440))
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
