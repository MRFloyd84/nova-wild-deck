class_name SettingsScreen
extends Control

var main: Main


func _ready() -> void:
	_build()


func _build() -> void:
	for c in get_children(): c.queue_free()
	var v := Ui.vbox(12)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(v)
	v.add_child(Screens.header(main, T.t("settings")))
	var g := GridContainer.new()
	v.add_child(Ui.scroll(rows(main, _build)))
	var h := Ui.hbox(14)
	v.add_child(h)
	g.queue_free()
	var o := Ui.button(T.t("backup_out"), Ui.CYAN, 20, Vector2(250, 56))
	o.pressed.connect(func():
		main.save_run()
		Meta.save()
		DisplayServer.clipboard_set(SaveStore.export_text([Meta.META_FILE, Meta.RUN_FILE]))
		main.toast(T.t("backup_ok")))
	h.add_child(o)
	var i := Ui.button(T.t("backup_in"), Ui.CYAN, 20, Vector2(250, 56))
	i.pressed.connect(_import)
	h.add_child(i)


func _import() -> void:
	var d := SaveStore.import_text(DisplayServer.clipboard_get())
	if not d.get(Meta.META_FILE) is Dictionary or d[Meta.META_FILE].is_empty():
		Sound.play("error")
		main.toast(T.t("backup_bad"))
		return
	main.confirm(T.t("backup_q"), func():
		Meta._absorb(d[Meta.META_FILE])
		Meta.save()
		var r: RunState = RunState.from_dict(d[Meta.RUN_FILE]) if d.get(Meta.RUN_FILE) is Dictionary and not d[Meta.RUN_FILE].is_empty() else null
		main.run = r
		if r: main.save_run()
		else: SaveStore.remove(Meta.RUN_FILE)
		main.apply_settings()
		main.toast(T.t("backup_done"))
		_build())


## Einstellungszeilen, auch im Pausenmenü verwendet.
static func rows(main: Main, rebuild: Callable) -> Control:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 40)
	g.add_theme_constant_override("v_separation", 10)
	var opt := func(key: String, label: String, values: Array, names: Array) -> void:
		g.add_child(Ui.label(T.t(label), 24, Ui.BONE))
		var h := Ui.hbox(8)
		g.add_child(h)
		for i in values.size():
			var on: bool = Meta.settings[key] == values[i] or (values[i] is float and is_equal_approx(Meta.settings[key], values[i]))
			var b := Ui.button(names[i], Ui.AMBER if on else Ui.LINE.lightened(0.15), 21, Vector2(maxf(74, 30 + names[i].length() * 14), 54))
			b.pressed.connect(func():
				Meta.settings[key] = values[i]
				Meta.save()
				main.apply_settings()
				if key == "haptics": Sound.buzz(30)
				rebuild.call())
			h.add_child(b)
	var onoff := [T.t("on"), T.t("off")]
	var pct := ["0", "20", "40", "60", "80", "100"]
	var pv := [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]
	opt.call("lang", "lang", ["de", "en"], ["Deutsch", "English"])
	opt.call("speed", "speed", [0.5, 1.0, 2.0, 4.0, 0.0], ["0,5×", "1×", "2×", "4×", T.t("instant")])
	opt.call("music", "music", pv, pct)
	opt.call("sfx", "sfx", pv, pct)
	opt.call("haptics", "haptics", [true, false], onoff)
	opt.call("preview", "preview_opt", [true, false], onoff)
	opt.call("crt", "crt", [0.0, 0.25, 0.5, 1.0], ["0", "25", "50", "100"])
	opt.call("shake", "shake", [true, false], onoff)
	opt.call("sci", "sci", [true, false], onoff)
	return g
