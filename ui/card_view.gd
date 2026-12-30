class_name CardView
extends Touch
## Spielkarte. Zahlenkarten zeigen ihre Symbole als Sternbild, Bildkarten eine eigene Figur.

const SIZE := Vector2(120, 168)
const PIPS := {2: [[.5, .1], [.5, .9]], 3: [[.5, .08], [.5, .5], [.5, .92]], 4: [[.12, .1], [.88, .1], [.88, .9], [.12, .9]],
	5: [[.12, .1], [.88, .1], [.5, .5], [.12, .9], [.88, .9]], 6: [[.12, .08], [.12, .5], [.12, .92], [.88, .92], [.88, .5], [.88, .08]],
	7: [[.12, .08], [.5, .28], [.88, .08], [.88, .5], [.88, .92], [.12, .92], [.12, .5]],
	8: [[.12, .06], [.5, .26], [.88, .06], [.88, .5], [.88, .94], [.5, .74], [.12, .94], [.12, .5]],
	9: [[.12, .04], [.88, .04], [.88, .35], [.5, .5], [.12, .35], [.12, .66], [.12, .96], [.88, .96], [.88, .66]],
	10: [[.12, .02], [.5, .18], [.88, .02], [.88, .34], [.12, .34], [.12, .66], [.88, .66], [.88, .98], [.5, .82], [.12, .98]]}
const SUIT := [Color("4fe4ff"), Color("ff5a9d"), Color("ffab57"), Color("8dffa6")]
const SUIT_DARK := [Color("0b5f8f"), Color("b0104f"), Color("9a4a00"), Color("0f6b34")]

static var sheen := {}

var card := {}
var id := -1
var selected := false:
	set(v):
		selected = v
		queue_redraw()
## Empfehlung des Poker-Assistenten
var hint := false:
	set(v):
		if v == hint: return
		hint = v
		if v and not is_instance_valid(_hint):
			_hint = HintFrame.new()
			add_child(_hint)
		if is_instance_valid(_hint): _hint.on = v
var _hint: HintFrame
var debuffed := false
var dim := false
var face_down := false
## Glitchdeck: angekündigte Verwandlung [Wert, Farbe]
var becoming := []:
	set(v):
		if v == becoming: return
		becoming = v
		queue_redraw()
## Black Screen: nur die Farbe ist zu sehen
var veiled := false


static func make(c: Dictionary) -> CardView:
	var v := CardView.new()
	v.size = SIZE
	v.pivot_offset = SIZE / 2
	v.set_card(c)
	return v


func set_card(c: Dictionary) -> void:
	if card == c:
		return
	card = c.duplicate()
	id = c.id
	material = _sheen(c.mat)
	queue_redraw()


## Kurzer Versatz, wenn sich die Karte verwandelt.
func jolt() -> void:
	if Meta.settings.reduced: return
	var tw := create_tween()
	for d in [-7.0, 6.0, -4.0, 0.0]: tw.tween_property(self, "skew", d * 0.012, 0.045)


static func _sheen(mat: String) -> ShaderMaterial:
	var tint: Array = {"gold": [1.0, .85, .5, .5], "crystal": [.8, .95, 1.0, .5], "holo": [.7, 1.0, .9, .55], "titanium": [1., 1., 1., .4], "plasma": [1.0, .4, .8, .6], "obsidian": [.6, .5, .9, .45]}.get(mat, [])
	if tint.is_empty():
		return null
	if not sheen.has(mat):
		var m := ShaderMaterial.new()
		m.shader = preload("res://assets/shaders/sheen.gdshader")
		m.set_shader_parameter("tint", Vector3(tint[0], tint[1], tint[2]))
		m.set_shader_parameter("power", tint[3])
		sheen[mat] = m
	return sheen[mat]


func _draw() -> void:
	var full := Rect2(Vector2.ZERO, SIZE)
	draw_rect(Rect2(5, 9, 116, 164), Color(0, 0, 0, 0.35))
	if face_down:
		draw_texture_rect(Ui.tex("back_" + (Meta.settings.back if Unlocks.has_back(Meta.settings.back) else "std")), full, false)
		return
	draw_texture_rect(Ui.tex("card_" + (card.mat if card.mat != "" and not veiled else "plain_%d" % card.s)), full, false)
	var light: bool = card.mat == "antimatter"
	var none: bool = card.mat == "obsidian"
	var col: Color = (SUIT_DARK if light else SUIT)[card.s]
	if none:
		col = Color("b9b0cc")
	var ink := Color("fff8e6") if light else Color("050c0f")
	var wild: bool = card.trait == "wild"
	var r := "?" if wild else T.rank(card.r)
	if veiled:
		draw_texture_rect(Ui.tex("suitw_%d" % card.s), Rect2(33, 57, 54, 54), false, col)
		for y in range(10, 160, 6): draw_rect(Rect2(6, y, 108, 2), Color(0, 0, 0, 0.35))
		draw_string(Ui.ranks, Vector2(9, 41), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, col)
		if selected: _frame()
		return
	# Mittelteil
	if card.mat in ["gold", "crystal", "holo", "plasma", "titanium"]:
		draw_rect(Rect2(33, 26, 78, 116), Color(0.02, 0.05, 0.06, 0.55))
	var suit_tex := Ui.tex("suitw_%d" % card.s)
	if wild:
		draw_texture_rect(Ui.tex("trait_wild"), Rect2(44, 56, 55, 55), false)
	elif card.r >= 11 and card.r <= 13:
		draw_texture_rect(Ui.tex("court_%d_%d" % [card.r, card.s]), Rect2(36, 48, 72, 88), false, Color(.8, .78, .9) if none else Color.WHITE)
	elif card.r == 14:
		var c := Vector2(72, 86)
		for i in 8:
			var a := i * PI / 4 + PI / 8
			draw_line(c + Vector2.from_angle(a) * 34, c + Vector2.from_angle(a) * (46 if i % 2 else 40), col.darkened(0.25), 2)
		if not none:
			draw_texture_rect(suit_tex, Rect2(c - Vector2(27, 27), Vector2(54, 54)), false, col)
	else:
		var area := Rect2(44, 34, 56, 100)
		var pts := PackedVector2Array()
		for p in PIPS[int(card.r)]:
			pts.append(area.position + Vector2(p[0], p[1]) * area.size)
		if pts.size() > 1:
			draw_polyline(pts, Color(col, 0.38), 1.5)
		for p in pts:
			if none:
				draw_circle(p, 5, col)
			else:
				draw_texture_rect(suit_tex, Rect2(p - Vector2(9, 9), Vector2(18, 18)), false, col)
	# Eckwert
	var f := Ui.ranks
	var fs := 40 if r.length() == 1 else 34
	draw_string_outline(f, Vector2(9, 41), r, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 8, ink)
	draw_string(f, Vector2(9, 41), r, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	if not none:
		for o in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, 2), Vector2(0, -2)]:
			draw_texture_rect(suit_tex, Rect2(Vector2(10, 47) + o, Vector2(18, 18)), false, ink)
		draw_texture_rect(suit_tex, Rect2(10, 47, 18, 18), false, col)
	if card.seal != "":
		draw_texture_rect(Ui.tex("seal_" + card.seal), Rect2(5, 70, 30, 30), false)
	if card.trait != "" and not wild:
		draw_texture_rect(Ui.tex("trait_" + card.trait), Rect2(7, 104, 26, 26), false)
	if card.bonus > 0:
		var t := "+%d" % card.bonus
		var w := Ui.pixel.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		draw_rect(Rect2(110 - w - 8, 140, w + 8, 20), Color(0.02, 0.05, 0.06, 0.85))
		draw_string(Ui.pixel, Vector2(106 - w, 156), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Ui.CYAN)
	if card.mat == "crystal":
		for i in 4:
			draw_rect(Rect2(9 + i * 9, 152, 6, 6), Color.WHITE if i < 4 - int(card.wear) else Color(0, 0, 0, 0.5))
	if not becoming.is_empty():
		# Versetzte Ränder und ein Schild mit dem neuen Wert; Pfeil und Text machen es auch ohne Farbe klar
		draw_line(Vector2(-2, 30), Vector2(-2, 138), Color("ff2e97"), 3)
		draw_line(Vector2(122, 30), Vector2(122, 138), Color("2fe6ff"), 3)
		draw_rect(Rect2(6, 108, 88, 32), Color(0.03, 0.01, 0.08, 0.95))
		draw_rect(Rect2(6, 108, 88, 32), Color("2fe6ff"), false, 2)
		draw_string(Ui.bold, Vector2(11, 132), ">", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("ff2e97"))
		draw_string(Ui.ranks, Vector2(26, 134), T.rank(becoming[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 26 if becoming[0] != 10 else 22, SUIT[becoming[1]])
		draw_texture_rect(Ui.tex("suitw_%d" % becoming[1]), Rect2(64, 113, 22, 22), false, SUIT[becoming[1]])
	if debuffed:
		draw_rect(Rect2(6, 6, 108, 156), Color(0.03, 0.03, 0.04, 0.66))
		draw_line(Vector2(22, 34), Vector2(98, 134), Ui.CORAL, 5)
		draw_line(Vector2(98, 34), Vector2(22, 134), Ui.CORAL, 5)
	if dim:
		draw_rect(full, Color(0.03, 0.016, 0.06, 0.74))
	if selected: _frame()


func _frame() -> void:
	var p := PackedVector2Array([Vector2(8, -3), Vector2(112, -3), Vector2(123, 8), Vector2(123, 160), Vector2(112, 171), Vector2(8, 171), Vector2(-3, 160), Vector2(-3, 8), Vector2(8, -3)])
	draw_polyline(p, Color(1.0, 0.88, 0.35, 0.28), 11)
	draw_polyline(p, Color("ffe04d"), 4)
