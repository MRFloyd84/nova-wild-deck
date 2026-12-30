class_name ItemView
extends Touch
## Anomalie, Verbrauchskarte, Kapsel, Modul, Boss oder Startdeck als Karte.

const SIZE := Vector2(120, 168)

var kind := ""
var id := ""
var uid := -1
var price := -1
var sold := false
var off := false
var picked := false
var note := ""
var note_col := Ui.ORANGE
var _lines := []


static func make(k: String, item_id: String) -> ItemView:
	var v := ItemView.new()
	v.kind = k
	v.id = item_id
	v.size = SIZE
	v.pivot_offset = SIZE / 2
	var lv: int = Content.anomalies[item_id].r - 2 if k == "anomaly" else (1 if k == "consumable" and Content.consumables[item_id].kind == "paradox" else 0)
	if lv > 0: v._shine(lv)
	return v


static var _rare := {}


## Animierter Rahmen ab "Episch".
func _shine(lv: int) -> void:
	var g := TextureRect.new()
	g.texture = Ui.tex("frame_glow")
	g.size = SIZE
	g.stretch_mode = TextureRect.STRETCH_SCALE
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.mouse_filter = MOUSE_FILTER_IGNORE
	if not _rare.has(lv):
		var m := ShaderMaterial.new()
		m.shader = preload("res://assets/shaders/rare.gdshader")
		m.set_shader_parameter("level", float(lv))
		m.set_shader_parameter("a", Color(["c77dff", "ffb347", "ff3f8e"][mini(lv, 3) - 1]))
		m.set_shader_parameter("b", Color(["2fe6ff", "ff2e97", "2fe6ff"][mini(lv, 3) - 1]))
		_rare[lv] = m
	g.material = _rare[lv]
	add_child(g)


static func data(k: String, i: String) -> Dictionary:
	match k:
		"anomaly": return Content.anomalies[i]
		"consumable": return Content.consumables[i]
		"pack": return Content.packs[i]
		"module": return Content.modules[i]
		"boss": return Content.bosses[i]
		"deck": return Content.decks[i]
		"invest": return Content.invest[i]
	return {}


static func color(k: String, i: String) -> Color:
	match k:
		"anomaly": return Color(Content.shop.rarities[Content.anomalies[i].r].color)
		"consumable": return Color(Content.shop.kinds[Content.consumables[i].kind].color)
		"boss", "invest": return Ui.RED
	return Ui.AMBER


static func subtitle(k: String, i: String) -> String:
	match k:
		"anomaly":
			var c: String = Content.anomalies[i].get("cat", "")
			return T.n(Content.shop.rarities[Content.anomalies[i].r]) + ("" if c == "" else "  ·  " + T.t("cat_" + c))
		"consumable": return T.n(Content.shop.kinds[Content.consumables[i].kind])
		"module": return T.t("module")
		"invest": return T.t("invest")
	return ""


var _ring := 0.0


## Aktivierung einer Legendären: ein Ring in ihrer Farbe läuft einmal nach außen.
func activate() -> void:
	if Meta.settings.reduced: return
	_ring = 1.0
	var tw := create_tween()
	tw.tween_method(func(x):
		_ring = x
		queue_redraw(), 1.0, 0.0, 0.5)


func _draw() -> void:
	draw_rect(Rect2(5, 9, 116, 164), Color(0, 0, 0, 0.35))
	var full := Rect2(Vector2.ZERO, SIZE)
	var d := data(kind, id)
	match kind:
		"anomaly":
			draw_texture_rect(Ui.tex("frame_%d" % d.r), full, false)
			draw_texture_rect(Ui.tex("an_" + id), Rect2(12, 18, 96, 96), false)
		"consumable":
			draw_texture_rect(Ui.tex("kind_" + d.kind), full, false)
			draw_texture_rect(Ui.tex("co_" + id), Rect2(12, 18, 96, 96), false)
		"invest":
			draw_texture_rect(Ui.tex("frame_5"), full, false)
			draw_texture_rect(Ui.tex("inv_" + id), Rect2(12, 18, 96, 96), false)
		"module": draw_texture_rect(Ui.tex("mod_" + id), full, false)
		"pack": draw_texture_rect(Ui.tex("pack_" + id), full, false)
		"deck": draw_texture_rect(Ui.tex("deck_" + id), full, false)
		"boss":
			draw_texture_rect(Ui.tex("frame_5"), full, false)
			draw_texture_rect(Ui.tex("boss_" + id), Rect2(12, 18, 96, 96), false)
	if kind == "anomaly":
		var n: int = d.cls.size()
		for i in n:
			draw_rect(Rect2(60 - n * 23 + i * 46 + 2, 155, 42, 5), Color(Content.shop.classes[d.cls[i]].color))
	if kind == "anomaly" and d.has("cat"): _draw_cat(d.cat)
	if not kind in ["pack", "deck"]:
		_draw_name(T.n(d))
	if off:
		draw_rect(Rect2(6, 6, 108, 156), Color(0.03, 0.03, 0.04, 0.7))
		draw_line(Vector2(22, 34), Vector2(98, 134), Ui.CORAL, 5)
		draw_line(Vector2(98, 34), Vector2(22, 134), Ui.CORAL, 5)
	if picked:
		draw_polyline(PackedVector2Array([Vector2(8, -3), Vector2(112, -3), Vector2(123, 8), Vector2(123, 160), Vector2(112, 171), Vector2(8, 171), Vector2(-3, 160), Vector2(-3, 8), Vector2(8, -3)]), Ui.AMBER, 4)
	if note != "":
		var w := Ui.pixel.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 14
		draw_rect(Rect2(60 - w / 2, 92, w, 26), Color(0.03, 0.07, 0.09, 0.92))
		draw_string(Ui.pixel, Vector2(67 - w / 2, 112), note, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, note_col.lightened(0.2))
	if sold:
		draw_rect(full, Color(0.03, 0.016, 0.06, 0.84))


## Eigener Rahmen je Sonderform: Schweißnähte, Aufstiegswinkel oder Risse.
func _draw_cat(cat: String) -> void:
	match cat:
		"fused":
			for i in 2:
				var c := Color("ff3f8e") if i == 0 else Color("2fe6ff")
				var x := 3.0 if i == 0 else 117.0
				draw_polyline(PackedVector2Array([Vector2(60, 3), Vector2(x + (8 if i == 0 else -8), 3), Vector2(x, 11), Vector2(x, 157), Vector2(x + (8 if i == 0 else -8), 165), Vector2(60, 165)]), c, 4)
			for y in [3, 165]: draw_colored_polygon(PackedVector2Array([Vector2(60, y - 6), Vector2(66, y), Vector2(60, y + 6), Vector2(54, y)]), Color.WHITE)
		"legend":
			# Doppelte Goldlinie mit Eckrauten in der Farbe der Karte
			var k := Color(data(kind, id).col)
			draw_polyline(PackedVector2Array([Vector2(9, 2), Vector2(111, 2), Vector2(118, 9), Vector2(118, 159), Vector2(111, 166), Vector2(9, 166), Vector2(2, 159), Vector2(2, 9), Vector2(9, 2)]), Color("ffe7a0"), 3)
			draw_rect(Rect2(10, 16, 100, 100), k.lightened(0.15), false, 2)
			for q in [Vector2(10, 16), Vector2(110, 16), Vector2(10, 116), Vector2(110, 116)]: draw_colored_polygon(PackedVector2Array([q + Vector2(0, -6), q + Vector2(6, 0), q + Vector2(0, 6), q + Vector2(-6, 0)]), Color("fff3d0"))
			if _ring > 0.0:
				var g := 1.0 - _ring
				var e := 4.0 + g * 26.0
				draw_rect(Rect2(-e, -e, 120 + 2 * e, 168 + 2 * e), Color(k.lightened(0.3), _ring * 0.8), false, 3.0 + 4.0 * _ring)
				draw_rect(Rect2(12, 18, 96, 96), Color(k.lightened(0.4), _ring * 0.35))
		"evolved":
			for o in [0.0, 6.0]:
				for q in [[Vector2(0, 0), 1, 1], [Vector2(120, 0), -1, 1], [Vector2(0, 168), 1, -1], [Vector2(120, 168), -1, -1]]:
					var p: Vector2 = q[0] + Vector2(q[1], q[2]) * (3.0 + o)
					draw_polyline(PackedVector2Array([p + Vector2(0, q[2] * 24), p, p + Vector2(q[1] * 24, 0)]), Color("5cf5c0") if o == 0.0 else Color("ffe04d"), 3)
		"cursed":
			var r := Color("ff3b4e")
			for x in [4.0, 116.0]:
				var pts := PackedVector2Array()
				for i in 12: pts.append(Vector2(x + (4 if i % 2 else -2), 6 + i * 14.2))
				draw_polyline(pts, r, 3)
			draw_line(Vector2(6, 4), Vector2(114, 4), r, 3)
			draw_line(Vector2(6, 164), Vector2(114, 164), r, 3)


func _draw_name(t: String) -> void:
	var f := Ui.bold
	if _lines.is_empty() or _lines[0] != t:
		var size_ := 19
		var parts := [t]
		while size_ > 12:
			parts = _split(t, f, size_)
			var ok := parts.size() <= 2
			for p in parts:
				ok = ok and f.get_string_size(p, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x <= 106
			if ok: break
			size_ -= 1
		_lines = [t, size_, parts]
	var fs: int = _lines[1]
	var ps: Array = _lines[2]
	var y := 141.0 if ps.size() == 1 else 133.0
	for p in ps:
		draw_string(f, Vector2(4, y), p, HORIZONTAL_ALIGNMENT_CENTER, 112, fs, Ui.BONE)
		y += 17


static func _split(t: String, f: Font, fs: int) -> Array:
	if f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= 106:
		return [t]
	var w := t.split(" ")
	if w.size() > 1:
		var best := [t]
		var bw := 1e9
		for i in range(1, w.size()):
			var a := " ".join(w.slice(0, i))
			var b := " ".join(w.slice(i))
			var m := maxf(f.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, f.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
			if m < bw:
				bw = m
				best = [a, b]
		return best
	if t.length() > 10:
		for cut in ["rauschen", "kiste", "bevölkerung", "materie", "ansammlung", "wahrscheinlich", "keitsfeld", "organismus", "strahlung", "aufnahme", "teilung", "stamm", "pigment", "sprung", "kristallisation", "verschiebung", "beobachter", "universum", "problem", "vertrag", "fresser", "gänger", "teleskop", "scanner", "speicher", "schiene", "paradoxon", "schicht", "reaktion", "kammer", "position", "sturm"]:
			var i := t.to_lower().find(cut)
			if i > 3:
				return [t.left(i) + "-", t.substr(i)]
	return [t]
