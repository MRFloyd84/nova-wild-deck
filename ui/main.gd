class_name Main
extends Control
## Rahmen der App: Hintergrund, sichere Ränder, Bildschirmwechsel, Dialoge, Speichern.

var run: RunState
var bg: ColorRect
var root: Control
var layer: Control
var crt: ColorRect
var toast_box: PanelContainer
var toast_label: Label
var screen: Control
var popups := []
var _toast_t := 0.0
var _energy := 0.0
var energy_goal := 0.0
var _shake := 0.0
var _play_t := 0.0


func _ready() -> void:
	Content.load_all()
	Meta.load_all()
	add_child(Sound.new())
	bg = _full(ColorRect.new())
	bg.material = _shader("background")
	root = Control.new()
	add_child(root)
	layer = Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layer)
	toast_box = Ui.panel(Ui.AMBER, Color("0b1a20"), 12)
	toast_label = Ui.label("", 22, Ui.BONE)
	toast_box.add_child(toast_label)
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_box.visible = false
	add_child(toast_box)
	crt = _full(ColorRect.new())
	crt.material = _shader("crt")
	crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply_settings()
	resized.connect(_relayout)
	_relayout()
	run = Meta.load_run()
	if run and run.phase == "lost":
		Meta.record_end(run)
		run = null
		SaveStore.remove(Meta.RUN_FILE)
	go("menu")


func _full(c: Control) -> Control:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(c)
	return c


func _shader(name: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/%s.gdshader" % name)
	return m


func apply_settings() -> void:
	crt.visible = Meta.settings.crt > 0.01
	crt.material.set_shader_parameter("strength", Meta.settings.crt)


## Hält Bedienelemente aus Kamera-Aussparungen heraus.
func _relayout() -> void:
	var l := 14.0
	var r := 14.0
	var t := 6.0
	var b := 6.0
	if OS.has_feature("mobile"):
		var win := Vector2(DisplayServer.window_get_size())
		var safe := Rect2(DisplayServer.get_display_safe_area())
		if win.x > 0 and safe.size.x > 0:
			var k := size.x / win.x
			l = maxf(l, safe.position.x * k + 6)
			r = maxf(r, (win.x - safe.end.x) * k + 6)
			t = maxf(t, safe.position.y * k)
			b = maxf(b, (win.y - safe.end.y) * k)
	for c in [root, layer]:
		c.position = Vector2(l, t)
		c.size = size - Vector2(l + r, t + b)
	bg.material.set_shader_parameter("res", size)
	if screen:
		screen.size = root.size
		if screen.has_method("layout"):
			screen.layout()
	for p in popups:
		p.size = layer.size


func _process(dt: float) -> void:
	_play_t += dt
	_energy = lerpf(_energy, energy_goal, dt * 1.5)
	bg.material.set_shader_parameter("energy", _energy)
	if _shake > 0.0:
		_shake = move_toward(_shake, 0.0, dt * 22.0)
		var o := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake
		if screen: screen.position = o
	if _toast_t > 0.0:
		_toast_t -= dt
		toast_box.modulate.a = clampf(_toast_t * 3.0, 0.0, 1.0)
		if _toast_t <= 0.0:
			toast_box.visible = false


func shake(v: float) -> void:
	if Meta.settings.shake:
		_shake = maxf(_shake, v)


func toast(t: String) -> void:
	toast_label.text = t
	toast_box.visible = true
	toast_box.reset_size()
	toast_box.position = Vector2((size.x - toast_box.size.x) / 2, 84)
	_toast_t = 2.4


func error(k: String) -> void:
	Sound.play("error")
	toast(T.t("err_" + k))


func save_run() -> void:
	if run and not Meta.save_run(run):
		toast(T.t("save_bad"))


func go(name: String) -> void:
	close_all()
	if screen:
		screen.queue_free()
	match name:
		"menu": screen = MenuScreen.new()
		"game": screen = GameScreen.new()
		"deck": screen = DeckScreen.new()
		"codex": screen = CodexScreen.new()
		"stats": screen = StatsScreen.new()
		"settings": screen = SettingsScreen.new()
	screen.set("main", self)
	screen.size = root.size
	root.add_child(screen)
	screen.modulate.a = 0.0
	create_tween().tween_property(screen, "modulate:a", 1.0, 0.22)
	if name != "game":
		Sound.set_mood("calm")
		energy_goal = 0.0


func new_run(deck: String, seed_text: String) -> void:
	if run and not run.recorded and not run.phase in ["won", "lost"]:
		run.give_up()
		Meta.record_end(run)
	run = RunState.create(deck, seed_text)
	Meta.stats.started += 1
	Meta.save()
	save_run()
	go("game")


# ---------------------------------------------------------------- Dialoge

func popup(content: Control, closable := true, on_close := Callable()) -> Control:
	var h := Control.new()
	h.size = layer.size
	var shade := ColorRect.new()
	shade.color = Color(0.012, 0.03, 0.038, 0.82)
	shade.position = -layer.position
	shade.size = size
	h.add_child(shade)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(c)
	c.add_child(content)
	content.mouse_filter = Control.MOUSE_FILTER_STOP
	h.set_meta("closable", closable)
	h.set_meta("on_close", on_close)
	if closable:
		shade.gui_input.connect(func(e):
			if e is InputEventMouseButton and not e.pressed and popups.has(h):
				close(h))
	layer.add_child(h)
	popups.append(h)
	h.modulate.a = 0.0
	create_tween().tween_property(h, "modulate:a", 1.0, 0.12)
	return h


func close(h: Control) -> void:
	if not popups.has(h):
		return
	popups.erase(h)
	h.visible = false
	var cb: Callable = h.get_meta("on_close")
	h.queue_free()
	if cb.is_valid():
		cb.call()


func close_all() -> void:
	for h in popups.duplicate():
		popups.erase(h)
		h.queue_free()


func confirm(text: String, yes: Callable) -> void:
	var p := Ui.panel(Ui.AMBER)
	var v := Ui.vbox(20)
	p.add_child(v)
	var l := Ui.label(text, 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 460
	v.add_child(l)
	var h := Ui.hbox(16)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(h)
	var n := Ui.button(T.t("no"), Ui.MINT)
	var y := Ui.button(T.t("yes"), Ui.CORAL)
	h.add_child(n)
	h.add_child(y)
	var pop := popup(p)
	n.pressed.connect(func(): close(pop))
	y.pressed.connect(func():
		close(pop)
		yes.call())


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST: _back()
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST:
			if run and not run.phase in ["lost"]:
				save_run()
			Meta.stats.playtime += int(_play_t)
			_play_t = 0.0
			Meta.save()


func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel"):
		_back()


func _back() -> void:
	if not popups.is_empty():
		if popups[-1].get_meta("closable"):
			close(popups[-1])
		return
	if screen is GameScreen:
		screen.pause()
	elif screen is MenuScreen:
		get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
		get_tree().quit()
	else:
		go("menu")
