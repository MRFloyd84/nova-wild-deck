class_name MenuScreen
extends Control

var main: Main
var cards := []
var title: Control
var box: VBoxContainer


func _ready() -> void:
	title = Ui.icon("logo", Vector2(640, 273))
	title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title.size = Vector2(640, 273)
	add_child(title)
	for i in 5:
		var c := CardView.make({"id": i, "r": [14, 13, 12, 11, 10][i], "s": [1, 0, 2, 3, 1][i], "mat": ["", "crystal", "", "gold", "plasma"][i], "trait": "", "seal": ["", "", "time", "", ""][i], "bonus": 0, "wear": 0, "guard": 0})
		c.position = Vector2(-200, 700)
		c.delay = i * 0.09
		c.float_amp = 5.0
		c.tapped.connect(func(v):
			v.punch()
			Sound.play("select", randf_range(0.8, 1.3)))
		add_child(c)
		cards.append(c)
	box = Ui.vbox(9)
	add_child(box)
	var active: bool = main.run != null and main.run.phase != "lost"
	if active:
		_btn("continue", Ui.AMBER, func(): main.go("game"))
	_btn("new", Ui.CORAL if active else Ui.AMBER, func(): main.go("deck"))
	_btn("challenges", Ui.CORAL, func(): main.go("challenges"))
	_btn("training", Color("b06bff"), func(): main.go("learn"))
	_btn("codex", Ui.CYAN, func(): main.go("codex"))
	_btn("stats", Ui.CYAN, func(): main.go("stats"))
	_btn("jukebox", Ui.CYAN, func():
		if Unlocks.jukebox(): main.go("jukebox")
		else:
			Sound.play("error")
			main.toast(T.t("jukebox_locked")))
	_btn("settings", Ui.MINT, func(): main.go("settings"))
	_btn("quit", Ui.LINE.lightened(0.35), func():
		main._notification(NOTIFICATION_WM_CLOSE_REQUEST)
		get_tree().quit())
	var v := Ui.label(ProjectSettings.get_setting("application/config/version"), 16, Ui.DIM)
	v.name = "Ver"
	add_child(v)
	layout()
	if Meta.settings.assist < 0: _ask_assist.call_deferred()


## Einmalige Frage an Spieler, die schon vor 0.5.0 dabei waren.
func _ask_assist() -> void:
	if not is_inside_tree() or not main.popups.is_empty(): return
	var p := Ui.panel(Color("b06bff"))
	var v := Ui.vbox(16)
	p.add_child(v)
	v.add_child(Ui.label(T.t("as_ask"), 32, Color("c9a2ff"), Ui.pixel))
	v.add_child(Ui.rich(T.t("as_ask_d"), 22, 700))
	var h := Ui.hbox(12)
	v.add_child(h)
	var pop := main.popup(p, false)
	for k in [[1, "as_soft", Color("b06bff")], [2, "as_full", Color("b06bff")], [0, "as_off", Ui.LINE.lightened(0.35)]]:
		var b := Ui.button(T.t(k[1]), k[2], 23, Vector2(200, 66))
		b.pressed.connect(func():
			Meta.settings.assist = k[0]
			Meta.save()
			main.close(pop))
		h.add_child(b)


func _btn(k: String, col: Color, cb: Callable) -> void:
	var b := Ui.button(T.t(k), col, 23, Vector2(330, 62 if main.run == null else 58))
	b.pressed.connect(cb)
	box.add_child(b)


func layout() -> void:
	var cx := (size.x - 400) / 2
	title.size = Vector2(640, 273)
	title.position = Vector2(cx - 320, size.y * 0.05)
	box.reset_size()
	box.position = Vector2(size.x - 366, (size.y - box.get_combined_minimum_size().y) / 2)
	for i in 5:
		cards[i].home = Vector2(cx - 60 + (i - 2) * 100, size.y * 0.55 + absf(i - 2) * absf(i - 2) * 9)
		cards[i].home_rot = (i - 2) * 0.11
		cards[i].home_scale = 1.12
	get_node("Ver").position = Vector2(4, size.y - 26)
