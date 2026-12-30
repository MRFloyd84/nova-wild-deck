class_name JukeboxScreen
extends Control

var main: Main
var title: Label
var time: Label
var bar: ProgressBar
var reels: Control
var rows := {}


func _ready() -> void:
	Sound.me.jukebox = true
	var v := Ui.vbox(12)
	v.set_anchors_preset(PRESET_FULL_RECT)
	add_child(v)
	v.add_child(Screens.header(main, "Jukebox"))
	var h := Ui.hbox(18)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(h)
	var list := Ui.vbox(6)
	for id in Sound.ORDER:
		if id in ["dead_frequency", "power_on"]:
			list.add_child(Ui.label(Sound.PROFILES.dark if Sound.TRACKS[id].has("dark") else Sound.PROFILES.retro, 19, Ui.CORAL, Ui.bold))
		var open: bool = Sound.is_open(id)
		var b := Ui.button("%02d   %s" % [Sound.ORDER.find(id) + 1 if Sound.TRACKS[id].has("dark") else Sound.ORDER.find(id) - Sound.ORDER.find("power_on") + 1, Sound.TRACKS[id].title if open else T.t("locked")], Ui.CYAN, 21, Vector2(430, 54))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.disabled = not open
		b.pressed.connect(func(): Sound.me._start(id, true))
		b.mouse_filter = MOUSE_FILTER_PASS
		list.add_child(b)
		rows[id] = b
	var sc := Ui.scroll(list)
	h.add_child(sc)
	var p := Ui.panel(Ui.CORAL)
	p.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(p)
	var r := Ui.vbox(16)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(r)
	reels = Control.new()
	reels.custom_minimum_size = Vector2(300, 190)
	reels.draw.connect(_draw_tape)
	r.add_child(reels)
	title = Ui.label("", 30, Ui.BONE, Ui.pixel)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r.add_child(title)
	bar = ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = 14
	bar.add_theme_stylebox_override("background", Ui.box(Color("241345"), Color.TRANSPARENT, 0, 0, 0))
	bar.add_theme_stylebox_override("fill", Ui.box(Ui.CORAL, Color.TRANSPARENT, 0, 0, 0))
	r.add_child(bar)
	time = Ui.label("", 20, Ui.DIM, Ui.pixel)
	time.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r.add_child(time)
	var br := Ui.hbox(14)
	br.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_child(br)
	for k in [["prev", -1], ["next_t", 1]]:
		var b := Ui.button(T.t(k[0]), Ui.AMBER, 20, Vector2(130, 58))
		b.pressed.connect(func(): Sound.me.step_track(k[1]))
		br.add_child(b)
	for k in ["shuffle", "repeat_track"]:
		var b := Ui.button(T.t(k), Ui.MINT if Meta.settings[k] else Ui.LINE.lightened(0.3), 20, Vector2(140, 58))
		b.pressed.connect(func():
			Meta.settings[k] = not Meta.settings[k]
			Meta.save()
			Ui.paint(b, Ui.MINT if Meta.settings[k] else Ui.LINE.lightened(0.3)))
		br.add_child(b)


func _exit_tree() -> void:
	Sound.me.jukebox = false


func _process(_dt: float) -> void:
	var s := Sound.me
	var q := s.position()
	title.text = Sound.TRACKS[s.track].title if s.track != "" else ""
	time.text = "%d:%02d / %d:%02d" % [int(q.x) / 60, int(q.x) % 60, int(q.y) / 60, int(q.y) % 60]
	bar.max_value = maxf(1.0, q.y)
	bar.value = q.x
	reels.queue_redraw()


## Kassette mit drehenden Spulen; die Wickel wandern mit der Spielzeit.
func _draw_tape() -> void:
	var c := Vector2(reels.size.x / 2, 95)
	var r := Rect2(c - Vector2(140, 90), Vector2(280, 180))
	reels.draw_style_box(Ui.box(Color("2a1450"), Ui.CORAL, 3, 10, 0), r)
	reels.draw_rect(Rect2(c + Vector2(-116, -72), Vector2(232, 92)), Ui.BONE)
	reels.draw_rect(Rect2(c + Vector2(-116, -72), Vector2(232, 20)), Ui.CORAL)
	reels.draw_rect(Rect2(c + Vector2(-116, -48), Vector2(232, 5)), Ui.AMBER)
	reels.draw_rect(Rect2(c + Vector2(-82, -34), Vector2(164, 46)), Ui.BG)
	var q := Sound.me.position()
	var k := q.x / maxf(1.0, q.y)
	for i in 2:
		var o := c + Vector2(-46 + i * 92, -11)
		reels.draw_circle(o, lerpf(21, 10, k) if i == 0 else lerpf(10, 21, k), Color("5a3322"))
		reels.draw_circle(o, 9, Ui.BONE)
		for j in 3: reels.draw_line(o, o + Vector2.from_angle(-q.x * 2.4 + j * TAU / 3) * 9, Ui.BG, 3)
	reels.draw_colored_polygon(PackedVector2Array([c + Vector2(-84, 90), c + Vector2(-68, 36), c + Vector2(68, 36), c + Vector2(84, 90)]), Color("170a30"))
