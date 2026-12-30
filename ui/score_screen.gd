class_name ScoreScreen
extends Control
## Lokale Rangliste, je Modus und Schwierigkeitsgrad getrennt.

static var mode := "classic"
static var diff := ""
var main: Main
var body: Control


func _ready() -> void:
	if not Content.difficulties.has(diff): diff = Meta.settings.difficulty
	_build()


func _build() -> void:
	for c in get_children(): c.queue_free()
	var v := Ui.vbox(10)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(v)
	var hd := Ui.hbox(20)
	var b0 := Ui.button(T.t("back"), Ui.MINT, 22, Vector2(130, 56))
	b0.pressed.connect(func(): main.go("stats"))
	hd.add_child(b0)
	hd.add_child(Ui.label(T.t("scores"), 38, Color("ffe04d"), Ui.pixel))
	v.add_child(hd)
	var m := Ui.hbox(8)
	v.add_child(m)
	for k in Scores.MODES:
		var b := Ui.button(T.t("m_" + k), Ui.AMBER if k == mode else Ui.LINE.lightened(0.2), 19, Vector2(120, 50))
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.pressed.connect(func():
			mode = k
			_build())
		m.add_child(b)
	var d := Ui.hbox(6)
	v.add_child(d)
	for k in Content.difficulties:
		var c := Color(Content.difficulties[k].color)
		var b := Ui.button(T.n(Content.difficulties[k]), c if k == diff else c.lerp(Ui.BG, 0.5), 15, Vector2(60, 48))
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.pressed.connect(func():
			diff = k
			_build())
		d.add_child(b)
	var l := Scores.list(mode, diff)
	if l.is_empty():
		v.add_child(Ui.label(T.t("sc_none"), 24, Ui.DIM))
		return
	v.add_child(Ui.scroll(table(l)))


static func table(l: Array) -> Control:
	var g := GridContainer.new()
	g.columns = 10
	g.add_theme_constant_override("h_separation", 26)
	g.add_theme_constant_override("v_separation", 10)
	for h in ["#", "", T.t("sc_points"), "Multiplikator" if T.de() else "Multiplier", T.t("sector"), T.t("deck"), "Seed", T.t("s_time"), T.t("sc_help"), ""]: g.add_child(Ui.label(h, 16, Ui.DIM))
	for i in l.size():
		var e: Dictionary = l[i]
		var c: Color = [Color("ffe04d"), Ui.CYAN, Ui.CORAL][i] if i < 3 else Ui.BONE
		var dt := Time.get_datetime_dict_from_unix_time(e.date)
		for x in [[str(i + 1), c], [e.name, c], [T.big_a(e.points), c], [T.big_a(e.mult, 1), Ui.ORANGE], [str(e.sector) + (" *" if e.won else ""), Ui.BONE], [T.n(Content.decks[e.deck]) if Content.decks.has(e.deck) else e.deck, Ui.TEXT],
				[e.seed, Ui.DIM], ["%d:%02d" % [e.time / 60, e.time % 60], Ui.TEXT], [T.t(["as_off", "as_soft", "as_full"][clampi(e.assist, 0, 2)]), Color("c9a2ff")], ["%02d.%02d.%d" % [dt.day, dt.month, dt.year], Ui.DIM]]:
			g.add_child(Ui.label(x[0], 21, x[1], Ui.pixel if x[1] == c else Ui.bold))
	return g


## Drei Buchstaben wie am Automaten.
static func ask_name(main: Main, run: RunState, cb: Callable) -> void:
	var name := Scores.clean(Meta.settings.initials)
	var p := Ui.panel(Color("ffe04d"))
	var v := Ui.vbox(14)
	p.add_child(v)
	v.add_child(Ui.label(T.t("sc_name"), 32, Color("ffe04d"), Ui.pixel))
	var h := Ui.hbox(22)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(h)
	var ch := [name[0], name[1], name[2]]
	var abc := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	for i in 3:
		var q := Ui.vbox(6)
		h.add_child(q)
		var l := Ui.label(ch[i], 74, Ui.BONE, Ui.pixel)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		for d in [1, 0, -1]:
			if d == 0:
				q.add_child(l)
				continue
			var b := Ui.button("+" if d == 1 else "-", Ui.CYAN, 28, Vector2(110, 58))
			b.pressed.connect(func():
				ch[i] = abc[posmod(abc.find(ch[i]) + d, abc.length())]
				l.text = ch[i])
			q.add_child(b)
	var s := Ui.button(T.t("sc_save"), Color("ffe04d"), 26, Vector2(260, 70))
	v.add_child(s)
	var pop := main.popup(p)
	s.pressed.connect(func():
		var at := Scores.enter(run, "".join(ch))
		mode = Scores.mode(run)
		diff = run.difficulty
		main.save_run()
		main.close(pop)
		Sound.play("rare" if at == 0 else "unlock")
		cb.call()
		var q := Ui.panel(Color("ffe04d"))
		var sc := Ui.scroll(table(Scores.list(Scores.mode(run), run.difficulty)))
		sc.custom_minimum_size = Vector2(minf(1160, main.layer.size.x - 60), 420)
		q.add_child(sc)
		main.popup(q))
