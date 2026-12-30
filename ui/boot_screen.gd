class_name BootScreen
extends Control
## Startsequenz des Automaten. Ein Tipp überspringt sie jederzeit.

const LINES := ["NOVA ENTERTAINMENT SYSTEM   (C) 1984", "", "INITIALIZING...", "MEMORY CHECK ........ OK", "AUDIO PROCESSOR ..... OK", "CARD ENGINE ......... OK", "RESONANCE CORE ...... ONLINE", "", "SYSTEM READY"]

var main: Main
var text: Label
var logo: TextureRect
var _t := 0.0
var _shown := 0
var _phase := 0
var _done := false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	var black := ColorRect.new()
	black.name = "Black"
	black.color = Color(0.008, 0.004, 0.02)
	black.position = -main.root.position
	black.size = main.size
	black.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(black)
	text = Ui.label("", 34, Color("7dff9b"), load("res://assets/fonts/term.ttf"))
	text.position = Vector2(size.x * 0.24, size.y * 0.2)
	add_child(text)
	logo = Ui.icon("logo", Vector2(770, 329))
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	logo.size = Vector2(770, 329)
	logo.pivot_offset = logo.size / 2
	logo.position = (size - logo.size) / 2
	logo.modulate.a = 0.0
	add_child(logo)


func layout() -> void:
	logo.position = (size - logo.size) / 2


func _process(dt: float) -> void:
	_t += dt
	if _phase == 0:
		var want := int(_t / 0.013)
		var s := ""
		var n := 0
		for l in LINES:
			if n >= want: break
			s += l.left(want - n) + "\n"
			n += l.length() + 4
		if s.length() > _shown + 4:
			_shown = s.length()
			Sound.play("type", randf_range(0.9, 1.2), 0.8)
		text.text = s + ("_" if fmod(_t, 0.3) < 0.15 else "")
		if n < want - 14: _logo()
	elif _phase == 1 and _t > 2.0: _leave()


func _logo() -> void:
	_phase = 1
	_t = 0.0
	text.visible = false
	Sound.play("logo")
	var tw := create_tween()
	logo.scale = Vector2(1.5, 0.02)
	tw.tween_property(logo, "modulate:a", 1.0, 0.08)
	tw.parallel().tween_property(logo, "scale", Vector2(1.04, 1.04), 0.30).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.parallel().tween_property(get_node("Black"), "modulate:a", 0.25, 0.9)
	tw.tween_property(logo, "scale", Vector2.ONE, 0.8)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed: _leave()


func _leave() -> void:
	if _done: return
	_done = true
	main.go("menu")
