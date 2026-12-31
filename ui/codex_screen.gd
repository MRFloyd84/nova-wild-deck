class_name CodexScreen
extends Control

var main: Main
var tab := "help"
var filter := -1
var query := ""
## Anomalie, deren Partner in der Sammlung leuchten
var focus := ""
const TABS := ["help", "hand_table", "anomalies", "resonances", "consumables", "materials", "bosses", "fusions", "evolved", "cursed", "legends", "synergies", "systems", "events", "secrets", "records"]
var body: Control
var tabs: GridContainer


func _ready() -> void:
	var v := Ui.vbox(9)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(v)
	v.add_child(Screens.header(main, T.t("codex")))
	tabs = GridContainer.new()
	tabs.columns = 8
	tabs.add_theme_constant_override("h_separation", 6)
	tabs.add_theme_constant_override("v_separation", 6)
	v.add_child(tabs)
	body = Ui.vbox(8)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(body)
	_show()


func _show() -> void:
	for c in tabs.get_children() + body.get_children(): c.queue_free()
	for k in TABS:
		var b := Ui.button(T.t(k), Ui.AMBER if k == tab else Ui.LINE.lightened(0.2), 16, Vector2(100, 44))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			tab = k
			filter = -1
			_show())
		tabs.add_child(b)
	match tab:
		"help":
			var lb := Ui.button("%s   %d/%d" % [T.t("tr_title"), Training.completed(), Training.MODULES.size()], Ui.MINT, 22, Vector2(300, 58))
			lb.pressed.connect(func(): main.go("learn"))
			body.add_child(lb)
			body.add_child(Ui.scroll(Ui.rich(T.help(), 23)))
		"hand_table": body.add_child(_grow(Screens.lexicon(main, main.run)))
		"anomalies":
			var f := Ui.hbox(8)
			for i in range(-1, 6):
				var n: String = T.t("all") if i < 0 else T.n(Content.shop.rarities[i])
				var c := Ui.BONE if i < 0 else Color(Content.shop.rarities[i].color)
				var b := Ui.button(n, c if i == filter else c.lerp(Ui.BG, 0.45), 17, Vector2(100, 48))
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				b.pressed.connect(func():
					filter = i
					_show())
				f.add_child(b)
			body.add_child(f)
			var e := LineEdit.new()
			e.placeholder_text = T.t("search")
			e.text = query
			e.custom_minimum_size.y = 44
			e.add_theme_font_override("font", Ui.text)
			e.add_theme_font_size_override("font_size", 20)
			for s in ["normal", "focus"]: e.add_theme_stylebox_override(s, Ui.box(Ui.BG, Ui.LINE if s == "normal" else Ui.AMBER, 2, 6, 8))
			e.text_changed.connect(func(t):
				query = t
				body.get_child(-1).queue_free()
				_grid("anomaly", _hits()))
			body.add_child(e)
			_grid("anomaly", _hits())
		"fusions", "evolved", "cursed", "legends", "synergies", "systems", "events", "secrets", "records": _special()
		"consumables": _grid("consumable", Content.consumables.keys())
		"bosses": _grid("boss", Content.bosses.keys().filter(func(b): return not b in Content.secret_bosses))
		"resonances":
			var v := Ui.vbox(12)
			v.add_child(Ui.label("Direkt benachbarte Anomalien mit diesen Klassen reagieren miteinander." if T.de() else "Directly adjacent anomalies of these classes react with each other.", 19, Ui.DIM))
			for r in Content.resonances:
				var h := Ui.hbox(16)
				var seen: bool = r.id in Meta.stats.resonances
				for k in 2:
					var cd: Dictionary = Content.shop.classes[r.pair[k]]
					var l := Ui.label(T.n(cd) + (" +" if k == 0 else ""), 21, Color(cd.color).lightened(0.15), Ui.bold)
					l.custom_minimum_size.x = 142
					h.add_child(l)
				var t := Ui.rich("[b]%s[/b]  %s" % [T.n(r), T.desc(r)], 20)
				t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				h.add_child(t)
				h.add_child(Ui.label(("entdeckt" if T.de() else "found") if seen else "", 16, Ui.MINT))
				v.add_child(h)
			body.add_child(Ui.scroll(v))
		"materials":
			var v := Ui.vbox(10)
			for k in ["material", "trait", "seal"]:
				for id in Content.mods[k]:
					var h := Ui.hbox(18)
					h.add_child(Ui.icon({"material": "card_", "trait": "trait_", "seal": "seal_"}[k] + id, Vector2(60, 60)))
					var t := Ui.rich("[b]%s[/b]\n%s" % [T.n(Content.mods[k][id]), T.desc(Content.mods[k][id])], 20)
					t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					h.add_child(t)
					v.add_child(h)
			body.add_child(Ui.scroll(v))


func _grow(c: Control) -> Control:
	c.size_flags_vertical = SIZE_EXPAND_FILL
	return c


## Treffer nach Seltenheit und Suchtext in Name, Text und Klassen.
func _hits() -> Array:
	var q := query.strip_edges().to_lower()
	return Content.anomaly_order.filter(func(a):
		var d: Dictionary = Content.anomalies[a]
		if filter >= 0 and d.r != filter: return false
		return q == "" or (T.n(d) + " " + T.full(d) + " " + " ".join(d.cls.map(func(k): return T.n(Content.shop.classes[k])))).to_lower().contains(q))


func _count(n: int, all: int) -> void:
	body.add_child(Ui.label("%s: %d / %d" % ["Entdeckt" if T.de() else "Found", n, all], 19, Ui.MINT))


## Zeilen mit Bild, Titel und Text; unentdeckte bleiben verhüllt.
func _rows(l: Array) -> void:
	var v := Ui.vbox(10)
	for x in l:
		var h := Ui.hbox(18)
		if x[0] != "":
			var i := Ui.icon(x[0], Vector2(64, 64))
			if not x[3]: i.modulate = Color(0.1, 0.05, 0.2)
			h.add_child(i)
		var t := Ui.rich("[b]%s[/b]\n%s" % [x[1], x[2]], 19)
		t.size_flags_horizontal = SIZE_EXPAND_FILL
		if not x[3]: t.modulate.a = 0.7
		h.add_child(t)
		v.add_child(h)
	body.add_child(Ui.scroll(v))


func _special() -> void:
	var f: Dictionary = Meta.found
	match tab:
		"fusions":
			_count(f.fusions.size(), Content.fusions.size())
			_rows(Content.fusions.map(func(r):
				var on: bool = r.id in f.fusions
				var parts := "%s + %s" % [T.n(Content.anomalies[r.a]), T.n(Content.anomalies[r.b])]
				return ["an_" + r.id, T.n(Content.anomalies[r.id]) if on else "???", "[color=#c9a2ff]%s[/color]  %s" % [parts, T.full(Content.anomalies[r.id]) + "\n[color=#ff5a6e]%s:[/color] %s" % [T.t("drawback"), T.n(r)] if on else T.t("undiscovered")], on]))
		"evolved":
			_count(f.evolved.size(), Content.evolutions.size())
			_rows(Content.evolutions.map(func(r):
				var on: bool = r.id in f.evolved
				return ["an_" + r.id, "%s  >  %s" % [T.n(Content.anomalies[r.base]), T.n(Content.anomalies[r.id]) if on else "???"], "[color=#a294c8]%s[/color]%s" % [T.rich(T.n(r)), "\n" + T.full(Content.anomalies[r.id]) if on else ""], on]))
		"cursed":
			_count(f.cursed.size(), Content.special.cursed.size())
			_grid("anomaly", Content.special.cursed)
		"legends":
			_count(f.legends.size(), Content.special.legend.size())
			var l := Ui.vbox(6)
			for id in Content.special.legend:
				if Unlocks.has_legend(id): continue
				var c := Unlocks.challenge_for("legend:" + id)
				l.add_child(Ui.rich("[color=#ff6aa8]%s:[/color] [b]%s[/b]  %s" % [T.t("locked"), T.n(Content.anomalies[id]), T.desc(c)], 17))
			body.add_child(l)
			_grid("anomaly", Content.special.legend)
		"systems":
			_count(f.systems.size(), Content.endless.systems.size())
			var rows := []
			for p in Content.endless.phases: rows.append(["", "[color=#%s]%s[/color]  %s %d+" % [p.color, T.n(p), T.t("sector"), p.from], T.pick(p.info), true])
			for s in Content.endless.systems: rows.append(["sys_" + s.id, T.n(s), "%s\n[color=#a294c8]%s: %s[/color]" % [EndlessPanel.desc(null, s.id), T.t("counter"), T.pick(s.tip)], true])
			_rows(rows)
		"synergies":
			_count(f.synergies.size(), Content.synergies.size())
			_rows(Content.synergies.map(func(s):
				var on: bool = s.id in f.synergies
				return ["", T.n(s) if on else "???", "[color=#c9a2ff]%s[/color]  %s" % [" + ".join(s.need.map(func(a): return T.n(Content.anomalies[a]))), T.desc(s)] if on else "%s" % T.pick(s.hint), on]))
		"events":
			_count(f.events.size(), Content.events.size())
			_rows(Content.events.map(func(e):
				var on: bool = e.id in f.events
				return ["ev_" + e.id, T.n(e) if on else "???", T.desc(e) + "\n[color=#a294c8]%s[/color]" % " · ".join(e.opts.slice(0, -1).map(func(o): return T.n(o))) if on else T.t("undiscovered"), on]))
		"secrets":
			_count(f.secrets.size(), Content.secret_bosses.size())
			_rows(Content.secret_bosses.map(func(b):
				var d: Dictionary = Content.bosses[b]
				var on: bool = b in f.secrets
				return ["boss_" + b, T.n(d) if on else "???", T.boss_desc(d, null) if on else "%s" % T.pick(d.hint), on]))
		"records":
			var all := []
			for k in Meta.scores: all.append_array(Meta.scores[k])
			all.sort_custom(func(a, b): return Scores.value(a).cmp(Scores.value(b)) > 0)
			var s := Meta.stats
			body.add_child(Ui.rich(T.rich("%s: <p>%s</>    %s: <m>%s</>    %s: <c>%d</>    %s: <c>%d</>" % [T.t("best_hand"), T.big_a(s.best_hand), T.t("best_mult"), T.big_a(s.best_mult, 1), T.t("s_sector"), s.best_sector, T.t("s_won"), s.won]), 22))
			if all.is_empty(): body.add_child(Ui.label(T.t("sc_none"), 20, Ui.DIM))
			else: body.add_child(Ui.scroll(ScoreScreen.table(all.slice(0, 20))))


func _grid(kind: String, ids: Array) -> void:
	var rel := {}
	if kind == "anomaly" and focus != "" and Meta.settings.syn > 0:
		for id in ids:
			var l := Interplay.pair(focus, id).filter(func(r): return r.key != "ghost" and r.key != "slot-" and (r.s > 0 or Meta.settings.syn_neg))
			for r in l: r["st"] = "can" if r.c.is_empty() else "if"
			if id != focus and not l.is_empty(): rel[id] = l
		var h := Ui.hbox(12)
		var t := Ui.rich(T.t("syn_codex") % ["[b]%s[/b]" % T.n(Content.anomalies[focus]), rel.size()], 18)
		t.size_flags_horizontal = SIZE_EXPAND_FILL
		t.size_flags_vertical = SIZE_SHRINK_CENTER
		h.add_child(t)
		var x := Ui.button(T.t("syn_off"), Ui.LINE.lightened(0.3), 16, Vector2(190, 42))
		x.pressed.connect(func():
			focus = ""
			_show())
		h.add_child(x)
		body.add_child(h)
	var g := HFlowContainer.new()
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 14)
	for id in ids:
		# Knopf statt Touch, damit Wischen zum Scrollen funktioniert
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.custom_minimum_size = ItemView.SIZE
		var i := ItemView.make(kind, id)
		i.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(i)
		b.pressed.connect(func():
			Sound.play("select")
			if rel.has(id): _why(id, rel[id])
			elif kind != "anomaly" or Meta.settings.syn <= 0: Screens.item_popup(main, kind, id)
			else: Screens.item_popup(main, kind, id, [[T.t("syn_links"), SynText.color("green"), func():
				focus = id
				_show()]]))
		if rel.has(id): SynMark.put(i, Interplay.lead(rel[id]), Interplay.way(rel[id]) if Dock.full() else "", true)
		if id == focus and kind == "anomaly": i.picked = true
		g.add_child(b)
	body.add_child(Ui.scroll(g))


func _why(id: String, l: Array) -> void:
	var o := []
	for r in l.slice(0, 5): o.append("%s%s" % [SynText.line(r, {"id": focus}, {"id": id}), "\n[color=#a294c8]%s[/color]" % SynText.conditions(r.c) if not r.c.is_empty() else ""])
	Screens.item_popup(main, "anomaly", id, [[T.t("syn_links"), SynText.color("green"), func():
		focus = id
		_show()]], null, {}, Ui.rich("[color=#6dff9e]%s + %s:[/color]\n%s" % [T.n(Content.anomalies[focus]), T.n(Content.anomalies[id]), "\n".join(o)], 19, 540))
