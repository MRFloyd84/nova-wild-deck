class_name LinkView
extends Control
## Verbindung zwischen zwei benachbarten Anomalien. Leuchtet, wenn eine Resonanz aktiv ist.

signal tapped(view)

var reso := ""
var index := 0
## Beim Verschieben: "new" entsteht, "lost" geht verloren
var mark := ""
var flash := 0.0
var _t := 0.0


func _process(dt: float) -> void:
	_t += dt
	flash = move_toward(flash, 0.0, dt * 2.0)
	if reso != "":
		queue_redraw()


func _draw() -> void:
	var c := size / 2
	if mark == "lost":
		draw_line(Vector2(0, c.y), Vector2(size.x, c.y), Color("ff4a5c"), 4)
		SynMark.symbol(self, "bad", c, Color("ff4a5c"), 14.0)
		return
	if reso == "":
		draw_line(Vector2(0, c.y), Vector2(size.x, c.y), Color(Ui.LINE, 0.6), 2)
		return
	var p: Array = Content.resonance[reso].pair
	var a := Color(Content.shop.classes[p[0]].color)
	var b := Color(Content.shop.classes[p[1]].color)
	for k in 3:
		var pts := PackedVector2Array()
		for i in 9:
			var x := size.x * i / 8.0
			pts.append(Vector2(x, c.y + sin(i * 1.3 + _t * (3.0 + k) + k * 2.0) * (3.0 + k * 2.0 + flash * 9.0) * sin(PI * i / 8.0)))
		draw_polyline(pts, a.lerp(b, k / 2.0).lightened(flash * 0.6), 2.0 + flash * 2.0)
	var r := 11.0 + sin(_t * 3.0) * 1.2 + flash * 9.0
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)]), a)
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r)]), b)
	draw_polyline(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0), c + Vector2(0, -r)]), Color.WHITE, 2)
	if mark == "new": draw_arc(c, 22, 0, TAU, 28, Color("2fe6ff"), 4)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and not e.pressed and reso != "":
		tapped.emit(self)
