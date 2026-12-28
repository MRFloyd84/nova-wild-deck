class_name MenuScreen
extends Control

var main: Main
var cards := []
var title: Control
var box: VBoxContainer


func _ready() -> void:
	title = Ui.vbox(-6)
	title.add_child(Ui.label("NOVA", 132, Ui.AMBER, Ui.pixel))
	title.add_child(Ui.label("W I L D   D E C K", 40, Ui.CYAN, Ui.pixel))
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
	box = Ui.vbox(12)
	add_child(box)
	var active: bool = main.run != null and main.run.phase != "lost"
	if active:
		_btn("continue", Ui.AMBER, func(): main.go("game"))
	_btn("new", Ui.MINT if active else Ui.AMBER, func(): main.go("deck"))
	_btn("codex", Ui.CYAN, func(): main.go("codex"))
	_btn("stats", Ui.CYAN, func(): main.go("stats"))
	_btn("settings", Ui.CYAN, func(): main.go("settings"))
	_btn("quit", Ui.LINE.lightened(0.3), func(): main._notification(NOTIFICATION_WM_CLOSE_REQUEST); get_tree().quit())
	var v := Ui.label("0.3.0", 16, Ui.DIM)
	v.name = "Ver"
	add_child(v)
	layout()


func _btn(k: String, col: Color, cb: Callable) -> void:
	var b := Ui.button(T.t(k), col, 26, Vector2(350, 70))
	b.pressed.connect(cb)
	box.add_child(b)


func layout() -> void:
	var cx := (size.x - 400) / 2
	title.reset_size()
	title.position = Vector2(cx - title.size.x / 2, size.y * 0.09)
	box.reset_size()
	box.position = Vector2(size.x - 390, (size.y - box.get_combined_minimum_size().y) / 2)
	for i in 5:
		cards[i].home = Vector2(cx - 60 + (i - 2) * 100, size.y * 0.55 + absf(i - 2) * absf(i - 2) * 9)
		cards[i].home_rot = (i - 2) * 0.11
		cards[i].home_scale = 1.12
	get_node("Ver").position = Vector2(4, size.y - 26)
