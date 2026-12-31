class_name SignalBanner
extends Control
## Kurze Terminalmeldung für seltene Ereignisse. Läuft neben dem Spiel, nimmt keine Eingaben an und wartet
## in einer Schlange. Mit reduzierten Animationen erscheint sie ohne Aufbau, sonst baut sich die Zeile auf.

const HOLD := 1.7
var queue := []
var line := ""
var note := ""
var col := Color.WHITE
var t := -1.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	set_process(false)


func tell(title: String, sub: String, c: Color, snd := "") -> void:
	if queue.any(func(q): return q[0] == title and q[1] == sub) or (t >= 0.0 and line == title and note == sub): return
	queue.append([title, sub, c, snd])
	if queue.size() > 3: queue.pop_front()
	set_process(true)


func clear() -> void:
	queue = []
	t = -1.0
	queue_redraw()


func _process(dt: float) -> void:
	if t < 0.0:
		if queue.is_empty():
			set_process(false)
			return
		var q: Array = queue.pop_front()
		line = q[0]
		note = q[1]
		col = q[2]
		t = 0.0
		if q[3] != "": Sound.play(q[3], 1.0, 0.8)
	t += dt
	if t > HOLD + 0.9: t = -1.0
	queue_redraw()


func _draw() -> void:
	if t < 0.0: return
	var calm: bool = Meta.settings.reduced
	var a := clampf(t / 0.2, 0.0, 1.0) * clampf((HOLD + 0.9 - t) / 0.45, 0.0, 1.0)
	var f := WorkshopPanel.term
	var s := line if calm else line.left(ceili(line.length() * clampf(t / 0.45, 0.0, 1.0)))
	var w := maxf(f.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x, Ui.bold.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x) + 70
	var h := 78.0 if note != "" else 52.0
	# Unter der Anomalienreihe, über den Karten
	var r := Rect2((size.x - w) / 2, 226, w, h)
	draw_rect(r, Color(0.03, 0.01, 0.07, 0.93 * a))
	for y in [r.position.y, r.end.y - 2]:
		var k := 1.0 if calm else clampf(t / 0.35, 0.0, 1.0)
		draw_rect(Rect2(r.position.x + w * (1 - k) / 2, y, w * k, 2), Color(col, a))
	draw_string(f, Vector2(r.position.x, r.position.y + 36), s, HORIZONTAL_ALIGNMENT_CENTER, w, 30, Color(col.lightened(0.25), a))
	if note != "": draw_string(Ui.bold, Vector2(r.position.x, r.position.y + 64), note, HORIZONTAL_ALIGNMENT_CENTER, w, 19, Color(Ui.BONE, a))
