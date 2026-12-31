class_name SynMark
extends Control
## Sanfte Umrandung für Karten, die mit der ausgewählten zusammenwirken. Farbe, Linienart und Symbol sagen dasselbe,
## damit nichts allein an der Farbe hängt. Liegt außerhalb des Kartenrahmens und verändert die Karte nicht.

var on := false
var tone := "green"
var kind := "boost"
var st := "on"
## Richtung aus Sicht der ausgewählten Karte, "" = nicht zeigen
var way := ""
## Gerade erklärte Karte
var lit := false
## Gültiges Ziel einer Verbrauchskarte: eckige Klammern statt Umrandung
var aim := false
var _a := 0.0


func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	modulate.a = 0.0
	name = "SynMark"


static func pulse() -> bool:
	return Meta.settings.syn_pulse and not Meta.settings.syn_static and not Meta.settings.reduced


static func of(v: Control) -> SynMark:
	for c in v.get_children(): if c is SynMark and not c.is_queued_for_deletion(): return c
	return null


## Setzt die Markierung aus der bestimmenden Beziehung; {} nimmt sie weg.
static func put(v: Control, r: Dictionary, direction := "", now := false) -> void:
	var m := of(v)
	if r.is_empty():
		if m: m.on = false
		return
	if m == null:
		m = SynMark.new()
		v.add_child(m)
	m.on = true
	m.aim = false
	m.tone = Interplay.tone(r)
	m.kind = r.k if r.s > 0 else "bad"
	m.st = r.st
	m.way = direction
	if now: m._show_now()
	m.queue_redraw()


static func target(v: Control, yes: bool, now := false) -> void:
	if not yes:
		var old := of(v)
		if old: old.on = false
		return
	put(v, {"k": "aim", "s": 1, "st": "on"}, "", now)
	of(v).aim = true


static func clear(v: Control) -> void:
	put(v, {})


func _show_now() -> void:
	_a = 1.0
	modulate.a = 1.0


func _process(dt: float) -> void:
	_a = move_toward(_a, 1.0 if on else 0.0, dt * 3.5)
	if _a <= 0.0 and not on:
		queue_free()
		return
	# Ein Zyklus dauert gut drei Sekunden
	modulate.a = _a * (0.80 + 0.20 * sin(Time.get_ticks_msec() * 0.0019) if pulse() and not lit else 1.0)


static func path(o: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(10, -o), Vector2(110, -o), Vector2(120 + o, 10), Vector2(120 + o, 158), Vector2(110, 168 + o), Vector2(10, 168 + o), Vector2(-o, 158), Vector2(-o, 10), Vector2(10, -o)])


func _draw() -> void:
	var c := SynText.color(tone)
	var p: float = Meta.settings.syn_power
	if aim:
		c = Ui.MINT
		for q in [[Vector2(-7, -7), 1, 1], [Vector2(127, -7), -1, 1], [Vector2(-7, 175), 1, -1], [Vector2(127, 175), -1, -1]]:
			var l := PackedVector2Array([q[0] + Vector2(0, q[2] * 34), q[0], q[0] + Vector2(q[1] * 34, 0)])
			draw_polyline(l, Color(c, 0.25 * p), 12)
			draw_polyline(l, c.lightened(0.2), 5)
		return
	draw_polyline(path(8.0), Color(c, 0.15 * p), 16)
	draw_polyline(path(7.0), Color(c, 0.30 * p), 8)
	var line := Color(c.lightened(0.2), minf(1.0, 0.9 * p))
	var w := 4.5 if lit or Meta.settings.syn_static else 3.0
	if st == "on" or lit: draw_polyline(path(6.0), line, w)
	else:
		# Möglich: lange Striche, bedingt: kurze, blockiert: weit auseinander
		var s: Array = {"can": [20.0, 9.0], "if": [8.0, 8.0], "no": [6.0, 18.0]}[st]
		var pts := path(6.0)
		for i in pts.size() - 1:
			var len := pts[i].distance_to(pts[i + 1])
			var at := 0.0
			while at < len:
				draw_line(pts[i].move_toward(pts[i + 1], at), pts[i].move_toward(pts[i + 1], minf(len, at + s[0])), line, w)
				at += s[0] + s[1]
	symbol(self, "no" if st == "no" else kind, Vector2(106, 12), c)
	if way != "" and way != "same": arrow(self, way, Vector2(60, 170), c)


## Symbol auf dunklem Grund: Dreieck verstärkt, = gemeinsam, Kreis Wiederholung, Doppelkarte Kopie, Raute Resonanz, Ringe Fusion, Winkel Entwicklung, Kreuz Konflikt
static func symbol(n: CanvasItem, k: String, at: Vector2, c: Color, r := 17.0) -> void:
	n.draw_circle(at, r, Color("0a0314"))
	n.draw_arc(at, r - 1.0, 0, TAU, 24, c, 2.5)
	var u := r / 17.0
	var w := c.lightened(0.4)
	match k:
		"shared":
			n.draw_rect(Rect2(at + Vector2(-7, -6) * u, Vector2(14, 4) * u), w)
			n.draw_rect(Rect2(at + Vector2(-7, 2) * u, Vector2(14, 4) * u), w)
		"again":
			n.draw_arc(at, 7 * u, 0.4, TAU - 0.9, 14, w, 3)
			n.draw_colored_polygon(PackedVector2Array([at + Vector2(1, -9) * u, at + Vector2(10, -6) * u, at + Vector2(4, 1) * u]), w)
		"copy":
			n.draw_rect(Rect2(at + Vector2(-8, -8) * u, Vector2(10, 12) * u), w, false, 2.5)
			n.draw_rect(Rect2(at + Vector2(-2, -4) * u, Vector2(10, 12) * u), w)
		"reso":
			n.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -9) * u, at + Vector2(9, 0) * u, at + Vector2(0, 9) * u, at + Vector2(-9, 0) * u]), w)
		"fusion":
			n.draw_arc(at + Vector2(-4, 0) * u, 6 * u, 0, TAU, 16, w, 2.5)
			n.draw_arc(at + Vector2(4, 0) * u, 6 * u, 0, TAU, 16, w, 2.5)
		"evo":
			for y in [-1.0, 6.0]: n.draw_polyline(PackedVector2Array([at + Vector2(-7, y) * u, at + Vector2(0, y - 7) * u, at + Vector2(7, y) * u]), w, 3)
		"bad":
			n.draw_line(at + Vector2(-6, -6) * u, at + Vector2(6, 6) * u, w, 4)
			n.draw_line(at + Vector2(6, -6) * u, at + Vector2(-6, 6) * u, w, 4)
		"no": n.draw_rect(Rect2(at + Vector2(-8, -2) * u, Vector2(16, 5) * u), w)
		_: n.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -8) * u, at + Vector2(8, 6) * u, at + Vector2(-8, 6) * u]), w)


## Richtung: hinein = wird beeinflusst, hinaus = beeinflusst die Auswahl
static func arrow(n: CanvasItem, dir: String, at: Vector2, c: Color) -> void:
	n.draw_rect(Rect2(at - Vector2(24, 14), Vector2(48, 28)), Color("0a0314"))
	n.draw_rect(Rect2(at - Vector2(24, 14), Vector2(48, 28)), c, false, 2)
	var tri := func(x: float, up: bool) -> void:
		var s := -1.0 if up else 1.0
		n.draw_colored_polygon(PackedVector2Array([at + Vector2(x - 8, -6 * s), at + Vector2(x + 8, -6 * s), at + Vector2(x, 7 * s)]), c.lightened(0.4))
	if dir == "both":
		tri.call(-10.0, true)
		tri.call(10.0, false)
	else: tri.call(0.0, dir == "out")
