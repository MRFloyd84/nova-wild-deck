class_name DockShade
extends Control
## Abdunklung mit freien Bereichen: dort gehen Berührungen an die Spielansicht darunter.

signal out

var holes := []
## Nur hell, nicht antippbar
var bright := []


func _has_point(p: Vector2) -> bool:
	return not holes.any(func(r): return r.has_point(p))


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and not e.pressed: out.emit()


func _draw() -> void:
	# Waagerechte Streifen um die freien Bereiche herum
	var ys := [-60.0, size.y + 60.0]
	var free := holes + bright
	for r in free: ys.append_array([r.position.y, r.end.y])
	ys.sort()
	for i in ys.size() - 1:
		var x := -80.0
		var mid: float = (ys[i] + ys[i + 1]) / 2
		for r in free:
			if r.position.y <= mid and r.end.y >= mid:
				draw_rect(Rect2(x, ys[i], r.position.x - x, ys[i + 1] - ys[i]), Color(0.02, 0.008, 0.045, 0.6))
				x = r.end.x if r.end.x < size.x - 1 else size.x + 80
				if r.position.x < 1: x = size.x + 80
		if x < size.x + 80: draw_rect(Rect2(x, ys[i], size.x + 80 - x, ys[i + 1] - ys[i]), Color(0.02, 0.008, 0.045, 0.6))
