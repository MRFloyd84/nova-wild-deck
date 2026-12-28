class_name Beam
extends Control
## Fortschrittsstrahl zum Punkteziel, logarithmisch gedehnt ab Zielüberschreitung.

var value := 0.0
var goal := 0.0
var hot := 0.0


func _process(dt: float) -> void:
	value = lerpf(value, goal, 1.0 - exp(-dt * 7.0))
	hot = move_toward(hot, 0.0, dt)
	queue_redraw()


func _draw() -> void:
	var n := 40
	var w := size.x / n
	for i in n:
		var on := float(i) / n < value
		var c := Ui.CYAN.lerp(Ui.AMBER, float(i) / n)
		if value >= 0.999: c = Ui.MINT
		draw_rect(Rect2(i * w, 0, w - 3, size.y), c.lightened(hot * 0.5) if on else Color("17303a"))
