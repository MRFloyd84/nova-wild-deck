class_name CodexScreen
extends Control

var main: Main
var tab := "help"
var filter := -1
var body: Control
var tabs: HBoxContainer


func _ready() -> void:
	var v := Ui.vbox(12)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(v)
	v.add_child(Screens.header(main, T.t("codex")))
	tabs = Ui.hbox(8)
	v.add_child(tabs)
	body = Ui.vbox(8)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(body)
	_show()


func _show() -> void:
	for c in tabs.get_children() + body.get_children(): c.queue_free()
	for k in ["help", "hand_table", "anomalies", "resonances", "consumables", "materials", "bosses"]:
		var b := Ui.button(T.t(k), Ui.AMBER if k == tab else Ui.LINE.lightened(0.2), 19, Vector2(100, 54))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			tab = k
			filter = -1
			_show())
		tabs.add_child(b)
	match tab:
		"help": body.add_child(Ui.scroll(Ui.rich(T.help(), 23)))
		"hand_table": body.add_child(Ui.scroll(Screens.hand_table(main, main.run)))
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
			_grid("anomaly", Content.anomaly_order.filter(func(a): return filter < 0 or Content.anomalies[a].r == filter))
		"consumables": _grid("consumable", Content.consumables.keys())
		"bosses": _grid("boss", Content.bosses.keys())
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


func _grid(kind: String, ids: Array) -> void:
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
			Screens.item_popup(main, kind, id))
		g.add_child(b)
	body.add_child(Ui.scroll(g))
