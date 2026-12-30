class_name ChallengeScreen
extends Control
## Langfristige Ziele, ihre Belohnungen und die Auswahl freigeschalteter Extras.

var main: Main


func _ready() -> void:
	_build()


func _build() -> void:
	for c in get_children(): c.queue_free()
	var v := Ui.vbox(10)
	v.set_anchors_preset(PRESET_FULL_RECT)
	add_child(v)
	var hd := Screens.header(main, T.t("challenges"))
	hd.add_child(Ui.label("%d / %d" % [Meta.done.size(), Content.challenges.size()], 28, Ui.AMBER, Ui.pixel))
	v.add_child(hd)
	var body := Ui.vbox(14)
	v.add_child(Ui.scroll(body))
	body.add_child(Ui.label(T.t("card_back"), 22, Ui.BONE, Ui.pixel))
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 14)
	body.add_child(row)
	for id in Unlocks.backs():
		var open := Unlocks.has_back(id)
		var b := Button.new()
		b.flat = true
		b.focus_mode = FOCUS_NONE
		b.mouse_filter = MOUSE_FILTER_PASS
		b.custom_minimum_size = Vector2(98, 136)
		var i := Ui.icon("back_" + id, Vector2(90, 126))
		i.position = Vector2(4, 5)
		i.size = Vector2(90, 126)
		i.modulate = Color.WHITE if open else Color(0.22, 0.18, 0.3)
		b.add_child(i)
		if Meta.settings.back == id:
			var f := Panel.new()
			f.size = Vector2(98, 136)
			f.mouse_filter = MOUSE_FILTER_IGNORE
			f.add_theme_stylebox_override("panel", Ui.box(Color.TRANSPARENT, Color("ffe04d"), 4, 8, 0))
			b.add_child(f)
		b.pressed.connect(func():
			if not open:
				var c := Unlocks.challenge_for("back:" + id)
				for d in Content.decks.values(): if d.get("back", "") == id: c = Unlocks.challenge_for("deck:" + d.id)
				if c.is_empty():
					main.toast(T.t("locked"))
					return
				main.toast("%s: %s" % [T.t("locked"), T.n(c)])
				Sound.play("error")
				return
			Meta.settings.back = id
			Meta.save()
			Sound.play("select")
			_build())
		row.add_child(b)
	body.add_child(Ui.label(T.t("goals"), 22, Ui.BONE, Ui.pixel))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 10)
	body.add_child(g)
	for c in Content.challenges:
		var ok: bool = c.id in Meta.done
		var p := Ui.panel(Ui.MINT if ok else Ui.LINE, Ui.PANEL2 if ok else Ui.PANEL, 12)
		p.size_flags_horizontal = SIZE_EXPAND_FILL
		p.mouse_filter = MOUSE_FILTER_PASS
		var q := Ui.vbox(4)
		p.add_child(q)
		q.add_child(Ui.label(T.n(c), 21, Ui.MINT if ok else Ui.BONE, Ui.bold))
		q.add_child(Ui.rich(T.desc(c), 18))
		q.add_child(Ui.label("%s: %s" % [T.t("reward"), T.reward(c.reward)], 17, Ui.AMBER if ok else Ui.DIM))
		g.add_child(p)
