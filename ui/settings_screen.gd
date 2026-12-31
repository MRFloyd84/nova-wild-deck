class_name SettingsScreen
extends Control

const FX := ["scan", "curve", "ca", "phos", "bloom", "noise", "vhs", "glitch", "shift", "pixel"]
## Grafikprofile. Reihenfolge wie FX.
const PROFILES := {
	"clean": ["Clean Retro", [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]],
	"classic": ["Classic CRT", [0.5, 0.4, 0.2, 0.3, 0.25, 0, 0, 0, 0, 0]],
	"vhs": ["VHS 1984", [0.35, 0.2, 0.6, 0, 0.25, 0.6, 0.6, 0.5, 0.6, 0]],
	"arcade": ["Arcade Authentic", [0.9, 0.7, 0.3, 0.8, 0.4, 0.15, 0, 0, 0, 0]],
	"neon": ["Neon Overdrive", [0.3, 0.3, 0.5, 0.2, 1.0, 0.1, 0, 0.5, 0.2, 0]]}

static var tab := "play"
var main: Main


static func fx_value(k: String) -> float:
	if Meta.settings.profile == "custom": return float(Meta.settings.fx.get(k, 0.0))
	return float(PROFILES.get(Meta.settings.profile, PROFILES.classic)[1][FX.find(k)])


func _ready() -> void:
	_build()


func _build() -> void:
	for c in get_children(): c.queue_free()
	var v := Ui.vbox(12)
	v.set_anchors_preset(PRESET_FULL_RECT)
	add_child(v)
	v.add_child(Screens.header(main, T.t("settings")))
	v.add_child(tabs(_build))
	v.add_child(Ui.scroll(rows(main, _build)))
	if tab == "play":
		var h := Ui.hbox(14)
		v.add_child(h)
		var o := Ui.button(T.t("backup_out"), Ui.CYAN, 20, Vector2(260, 56))
		o.pressed.connect(func():
			main.save_run()
			Meta.save()
			DisplayServer.clipboard_set(SaveStore.export_text([Meta.META_FILE, Meta.RUN_FILE]))
			main.toast(T.t("backup_ok")))
		h.add_child(o)
		var i := Ui.button(T.t("backup_in"), Ui.CYAN, 20, Vector2(260, 56))
		i.pressed.connect(_import)
		h.add_child(i)
		var l := Ui.button(T.t("legal"), Ui.LINE.lightened(0.3), 20, Vector2(260, 56))
		l.pressed.connect(func(): legal(main))
		h.add_child(l)


## Lizenzhinweise und Datenschutz. Der MIT-Text der Engine, die Hinweise ihrer Bibliotheken und die Schriftlizenzen
## müssen mit dem Spiel ausgeliefert werden; sie kommen aus der Engine und den Dateien im Paket.
static func legal(m: Main) -> void:
	var p := Ui.panel(Ui.CYAN)
	var v := Ui.vbox(10)
	p.add_child(v)
	v.add_child(Ui.label(T.t("legal"), 28, Ui.CYAN, Ui.pixel))
	var box := Ui.vbox(14)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sc := Ui.scroll(box)
	sc.custom_minimum_size = Vector2(minf(1080.0, m.layer.size.x - 90), minf(520, m.layer.size.y - 190))
	v.add_child(sc)
	var parts := [T.t("privacy"), T.t("legal_own"), "Godot Engine\n\n" + Engine.get_license_text()]
	var libs := []
	for c in Engine.get_copyright_info():
		for q in c.parts: libs.append("%s: %s (%s)" % [c.name, "; ".join(q.copyright), q.license])
	parts.append("\n".join(libs))
	for f in ["ChakraPetch-OFL", "Audiowide-OFL", "VT323-OFL", "Yellowtail-LICENSE"]:
		parts.append(f.get_slice("-", 0) + "\n\n" + FileAccess.get_file_as_string("res://assets/fonts/%s.txt" % f))
	for t in parts:
		var l := Ui.label(t, 16, Ui.BONE)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(l)
	var b := Ui.button(T.t("close"), Ui.LINE.lightened(0.3), 22, Vector2(150, 58))
	v.add_child(b)
	var pop := m.popup(p)
	b.pressed.connect(func(): m.close(pop))


static func tabs(rebuild: Callable) -> Control:
	var h := Ui.hbox(8)
	for k in ["play", "assist", "syn", "image", "effects", "audio"]:
		var b := Ui.button(T.t("tab_" + k), Ui.AMBER if tab == k else Ui.LINE.lightened(0.3), 20, Vector2(120, 52))
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.pressed.connect(func():
			tab = k
			rebuild.call())
		h.add_child(b)
	return h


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


## Einstellungszeilen des offenen Reiters, auch im Pausenmenü verwendet.
static func rows(main: Main, rebuild: Callable) -> Control:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 34)
	g.add_theme_constant_override("v_separation", 9)
	var opt := func(key: String, label: String, values: Array, names: Array, setter := Callable(), getter := Callable()) -> void:
		var l := Ui.label(T.t(label), 22, Ui.BONE)
		l.custom_minimum_size.x = 250
		g.add_child(l)
		var h := HFlowContainer.new()
		h.size_flags_horizontal = SIZE_EXPAND_FILL
		h.custom_minimum_size.x = 560
		h.add_theme_constant_override("h_separation", 8)
		h.add_theme_constant_override("v_separation", 8)
		g.add_child(h)
		var cur = getter.call() if getter.is_valid() else Meta.settings[key]
		for i in values.size():
			var on: bool = is_equal_approx(cur, values[i]) if values[i] is float else cur == values[i]
			var b := Ui.button(names[i], Ui.AMBER if on else Ui.LINE.lightened(0.2), 19, Vector2(maxf(72, 34 + names[i].length() * 12), 50))
			b.mouse_filter = MOUSE_FILTER_PASS
			b.pressed.connect(func():
				if setter.is_valid(): setter.call(values[i])
				else: Meta.settings[key] = values[i]
				Meta.save()
				main.apply_settings()
				if key == "haptics": Sound.buzz(30)
				rebuild.call())
			h.add_child(b)
	var onoff := [T.t("on"), T.t("off")]
	var tf := [true, false]
	var pct := ["0", "20", "40", "60", "80", "100"]
	var pv := [0.0, 0.2, 0.4, 0.6, 0.8, 1.0]
	match tab:
		"play":
			opt.call("lang", "lang", ["de", "en"], ["Deutsch", "English"])
			opt.call("speed", "speed", [0.5, 1.0, 2.0, 4.0, 0.0], ["0,5×", "1×", "2×", "4×", T.t("instant")])
			opt.call("preview", "preview_opt", tf, onoff)
			opt.call("haptics", "haptics", tf, onoff)
			opt.call("shake", "shake", tf, onoff)
			opt.call("sci", "sci", tf, onoff)
			opt.call("boot", "boot_opt", tf, onoff)
		"assist":
			opt.call("assist", "assist", [0, 1, 2], [T.t("as_off"), T.t("as_soft"), T.t("as_full")], Callable(), func(): return maxi(0, Meta.settings.assist))
			opt.call("hint_power", "hint_power", [0.5, 1.0, 1.6], [T.t("weak"), T.t("mid"), T.t("strong")])
			opt.call("hint_pulse", "hint_pulse", tf, onoff)
			opt.call("hint_mark", "hint_mark", tf, onoff)
			opt.call("hint_symbol", "hint_symbol", tf, onoff)
			opt.call("hint_color", "hint_color", HintFrame.COLORS.keys(), HintFrame.COLORS.keys().map(func(x): return T.t(x)))
			opt.call("tips", "tips", tf, onoff)
			opt.call("analysis", "analysis_opt", tf, onoff)
			opt.call("hints", "hints", tf, onoff)
			opt.call("hints_reset", "hints_reset", [1], [T.t("reset_btn")], func(_x):
				Meta.hints = []
				main.toast(T.t("hints_done")), func(): return 0)
			opt.call("big_help", "big_help", tf, onoff)
			opt.call("reduced", "reduced", tf, onoff)
		"syn":
			opt.call("syn", "syn", [0, 1, 2], [T.t("as_off"), T.t("as_soft"), T.t("as_full")])
			opt.call("syn_power", "syn_power", [0.5, 1.0, 1.6], [T.t("weak"), T.t("mid"), T.t("strong")])
			opt.call("syn_pulse", "syn_pulse", tf, onoff)
			opt.call("syn_static", "syn_static", tf, onoff)
			opt.call("syn_neg", "syn_neg", tf, onoff)
			opt.call("syn_move", "syn_move", tf, onoff)
			opt.call("syn_count", "syn_count", tf, onoff)
			opt.call("syn_fuse", "syn_fuse", tf, onoff)
		"image":
			var ids := ["auto"] + Backdrop.SCENES.filter(func(x): return Unlocks.has_bg(x))
			opt.call("bg_pick", "bg_pick", ids, ids.map(func(x): return T.t("bg_" + x)))
			opt.call("bg_anim", "bg_anim", [2, 1, 0], [T.t("bg_full"), T.t("bg_still"), T.t("off")])
			opt.call("fps", "fps", [30, 60, 90, 120], ["30", "60", "90", "120"])
			opt.call("quality", "quality", [0, 1], [T.t("q_low"), T.t("q_high")])
			opt.call("eco", "eco", tf, onoff)
		"effects":
			opt.call("profile", "profile", PROFILES.keys(), PROFILES.values().map(func(x): return x[0]))
			for k in FX:
				opt.call(k, "fx_" + k, [0.0, 0.3, 0.6, 1.0], [T.t("off"), T.t("weak"), T.t("mid"), T.t("strong")], func(x):
					if Meta.settings.profile != "custom":
						var d := {}
						for q in FX: d[q] = fx_value(q)
						Meta.settings.fx = d
						Meta.settings.profile = "custom"
					Meta.settings.fx[k] = x, func():
						var x := fx_value(k)
						return 0.0 if x < 0.1 else (0.3 if x < 0.45 else (0.6 if x < 0.8 else 1.0)))
		"audio":
			opt.call("master", "master", pv, pct)
			opt.call("music", "music", [0.0, 0.2, 0.4, 0.55, 0.7, 0.85, 1.0], ["0", "20", "40", "55", "70", "85", "100"])
			opt.call("sfx", "sfx", pv, pct)
			opt.call("ambient", "ambient", pv, pct)
			opt.call("soundtrack", "soundtrack", Sound.PROFILES.keys(), Sound.PROFILES.values(), func(x):
				Meta.settings.soundtrack = x
				Sound.forget_picks())
			opt.call("dynamic", "dynamic", tf, onoff)
			opt.call("shuffle", "shuffle_opt", tf, onoff)
			opt.call("repeat_track", "repeat_opt", tf, onoff)
			opt.call("audio_filter", "audio_filter", tf, onoff)
			opt.call("show_title", "show_title", tf, onoff)
			var side := 0 if Meta.settings.soundtrack == "retro" else 1
			if Meta.settings.soundtrack != "random" and (side == 1 or Unlocks.has("track:memories")):
				opt.call("menu_track", "menu_track", ["power_on", "memories"], [Sound.ROLES.menu[side], Sound.ROLES.menu2[side]].map(func(x): return Sound.TRACKS[x].title))
	return g
