class_name HintFrame
extends Control
## Sanftes Leuchten um empfohlene Karten. Liegt außerhalb des gelben Auswahlrahmens und trägt auf Wunsch
## zusätzlich ein Symbol und einen Balken, damit die Empfehlung nicht nur an der Farbe hängt.

const COLORS := {"violet": "b06bff", "cyan": "2fe6ff", "green": "7dff9b", "white": "ffffff"}

static var clock := 0.0
var on := false
var _a := 0.0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	modulate.a = 0.0


static func pulse() -> bool:
	return Meta.settings.hint_pulse and not Meta.settings.reduced and not Meta.settings.hint_mark


func _process(dt: float) -> void:
	_a = move_toward(_a, 1.0 if on else 0.0, dt * 3.0)
	if _a <= 0.0 and not on:
		queue_free()
		return
	# Ein Zyklus dauert rund drei Sekunden: ruhiges Atmen, kein Blinken
	var k := 0.78 + 0.22 * sin(Time.get_ticks_msec() * 0.0021) if pulse() else 1.0
	modulate.a = _a * k


func _draw() -> void:
	var c := Color(COLORS.get(Meta.settings.hint_color, "b06bff"))
	var p: float = Meta.settings.hint_power
	var e := func(o: float) -> PackedVector2Array:
		var w := CardView.SIZE.x + o
		var h := CardView.SIZE.y + o
		return PackedVector2Array([Vector2(10, -o), Vector2(w - o - 10, -o), Vector2(w, 10), Vector2(w, h - o - 10), Vector2(w - o - 10, h), Vector2(10, h), Vector2(-o, h - o - 10), Vector2(-o, 10), Vector2(10, -o)])
	draw_polyline(e.call(7.0), Color(c, 0.16 * p), 16)
	draw_polyline(e.call(6.0), Color(c, 0.30 * p), 8)
	draw_polyline(e.call(5.0), Color(c.lightened(0.25), minf(1.0, 0.85 * p)), 2.5)
	if Meta.settings.hint_symbol:
		var m := Vector2(CardView.SIZE.x / 2, -14)
		draw_colored_polygon(PackedVector2Array([m + Vector2(-11, -9), m + Vector2(11, -9), m + Vector2(0, 6)]), Color("0a0314"))
		draw_colored_polygon(PackedVector2Array([m + Vector2(-8, -7), m + Vector2(8, -7), m + Vector2(0, 4)]), c.lightened(0.3))
	if Meta.settings.hint_mark:
		draw_rect(Rect2(22, CardView.SIZE.y + 8, CardView.SIZE.x - 44, 5), c.lightened(0.3))
