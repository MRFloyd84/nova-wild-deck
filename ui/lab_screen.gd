class_name LabScreen
extends Control
## Anomalie-Labor: Fähigkeiten an vorbereiteten Händen ausprobieren. Rechnet mit den echten Regeln auf einem
## Sandkasten-Durchlauf. Nichts davon erreicht Spielstand, Statistik, Freischaltungen oder Rangliste.

const SLOTS := 5
static var anoms := ["binary_star"]
static var hand := "pair"
static var when := 0
static var destroyed := 0
static var mat := ""

var main: Main
var run: RunState
var ids := []
var picked := 0
var slots: HBoxContainer
var table: Control
var out: RichTextLabel
var info: RichTextLabel
var log := {}


## Wählbar sind die offen im Kodex stehenden Anomalien und alle bereits entdeckten Sonderformen.
static func known() -> Array:
	return Content.anomaly_order + Content.special.fused.filter(func(x): return x in Meta.found.fusions) + Content.special.evolved.filter(func(x): return x in Meta.found.evolved) + Content.special.cursed.filter(func(x): return x in Meta.found.cursed)


func _ready() -> void:
	anoms = anoms.filter(func(x): return x in known())
	_fresh()
	_build()


func layout() -> void: _build()


## Neuer Sandkasten. Unentdeckte geheime Synergien bleiben abgeschaltet, damit das Labor nichts verrät.
func _fresh() -> void:
	run = Sandbox.make(anoms)
	run.destroyed = destroyed
	if Synergy.active(run).any(func(s): return not s.id in Meta.found.synergies): run.era = 0
	log = {}
	_deal()


func _deal() -> void:
	run.phase = "round"
	run.hands_used = [0, 1, 3][when]
	run.turn = run.hands_used
	run.hands_left = [4, 3, 1][when]
	run.round_scored = 0
	run.round_types = []
	ids = Sandbox.deal(run, hand, mat)


func _build() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var v := Ui.vbox(8)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(v)
	var hd := Ui.hbox(18)
	v.add_child(hd)
	var b0 := Ui.button(T.t("back"), Ui.MINT, 22, Vector2(130, 52))
	b0.pressed.connect(func(): main.go("learn"))
	hd.add_child(b0)
	hd.add_child(Ui.label(T.t("lab"), 30, Ui.CYAN, Ui.pixel))
	var sb := Ui.label(T.t("lab_sub"), 17, Ui.DIM)
	sb.size_flags_horizontal = SIZE_EXPAND_FILL
	sb.clip_text = true
	hd.add_child(sb)
	var main_row := Ui.hbox(16)
	main_row.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(main_row)
	var left := Ui.vbox(8)
	left.size_flags_horizontal = SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.35
	main_row.add_child(left)
	slots = Ui.hbox(8)
	left.add_child(slots)
	_slots()
	info = Ui.rich("", 18)
	info.fit_content = false
	info.scroll_active = true
	info.mouse_filter = MOUSE_FILTER_PASS
	info.custom_minimum_size.y = 74
	left.add_child(info)
	_info()
	var hf := HFlowContainer.new()
	hf.add_theme_constant_override("h_separation", 5)
	hf.add_theme_constant_override("v_separation", 5)
	left.add_child(hf)
	for h in Sandbox.HANDS:
		var b := Ui.button(T.n(Content.hand[h]), Ui.AMBER if h == hand else Ui.LINE.lightened(0.2), 15, Vector2(84, 40))
		b.pressed.connect(func():
			hand = h
			_changed())
		hf.add_child(b)
	var op := Ui.hbox(6)
	left.add_child(op)
	_option(op, "lab_hand", [0, 1, 2], [T.t("lab_first"), T.t("lab_mid"), T.t("lab_last")], when, func(x): when = x)
	_option(op, "lab_destroyed", [0, 5, 15], ["0", "5", "15"], destroyed, func(x):
		destroyed = x
		run.destroyed = x)
	_option(op, "lab_mat", ["", "holo", "plasma"], [T.t("lab_none")] + ["holo", "plasma"].map(func(m): return T.n(Content.mods.material[m]).left(4 if m == "holo" else 9)), mat, func(x): mat = x)
	table = Control.new()
	table.size_flags_vertical = SIZE_EXPAND_FILL
	table.custom_minimum_size.y = 130
	left.add_child(table)
	var right := Ui.panel(Ui.CYAN.lerp(Ui.BG, 0.5), Ui.PANEL, 14)
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	main_row.add_child(right)
	var rv := Ui.vbox(10)
	right.add_child(rv)
	out = Ui.rich("", 19)
	rv.add_child(Ui.scroll(out))
	var br := Ui.hbox(10)
	rv.add_child(br)
	var pb := Ui.button(T.t("play"), Ui.AMBER, 23, Vector2(190, 62))
	pb.pressed.connect(_play)
	br.add_child(pb)
	var rb := Ui.button(T.t("lab_reset"), Ui.LINE.lightened(0.3), 19, Vector2(160, 62))
	rb.pressed.connect(func():
		_fresh()
		_refresh())
	br.add_child(rb)
	_refresh.call_deferred()


func _option(row: Control, title: String, vals: Array, names: Array, cur, setter: Callable) -> void:
	var v := Ui.vbox(2)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(Ui.label(T.t(title), 15, Ui.DIM))
	var h := Ui.hbox(3)
	v.add_child(h)
	for i in vals.size():
		var b := Ui.button(names[i], Ui.CYAN if typeof(vals[i]) == typeof(cur) and vals[i] == cur else Ui.LINE.lightened(0.2), 14, Vector2(40, 40))
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.pressed.connect(func():
			setter.call(vals[i])
			_changed())
		h.add_child(b)
	row.add_child(v)


func _changed() -> void:
	_deal()
	log = {}
	_build()


func _slots() -> void:
	for c in slots.get_children():
		slots.remove_child(c)
		c.queue_free()
	picked = clampi(picked, 0, maxi(0, anoms.size() - 1))
	for i in anoms.size():
		var o := Control.new()
		o.custom_minimum_size = ItemView.SIZE * 0.72
		var x := ItemView.make("anomaly", anoms[i])
		x.pivot_offset = Vector2.ZERO
		x.home_scale = 0.72
		x.snap()
		x.picked = i == picked
		x.off = run.is_disabled(run.anomalies[i])
		x.tapped.connect(func(_v):
			picked = i
			Sound.play("select")
			_slots()
			_info())
		x.held.connect(func(_v): Screens.item_popup(main, "anomaly", anoms[i], [], run, run.anomalies[i]))
		o.add_child(x)
		slots.add_child(o)
	var side := Ui.vbox(4)
	slots.add_child(side)
	if Meta.settings.syn > 0 and not anoms.is_empty():
		var rel := _rel()
		for i in anoms.size():
			var u: int = run.anomalies[i].uid
			if rel.has(u): SynMark.put(slots.get_child(i).get_child(0), Interplay.lead(rel[u]), Interplay.way(rel[u]) if Dock.full() else "", true)
	if anoms.size() < SLOTS:
		var ab := Ui.button("+ " + T.t("lab_add"), Ui.CYAN, 16, Vector2(150, 40))
		ab.pressed.connect(_pick)
		side.add_child(ab)
	if not anoms.is_empty():
		var mv := Ui.hbox(4)
		side.add_child(mv)
		for d in [-1, 1]:
			var b := Ui.button("<" if d < 0 else ">", Ui.LINE.lightened(0.35), 18, Vector2(72, 38))
			b.disabled = picked + d < 0 or picked + d >= anoms.size()
			b.pressed.connect(func():
				var t = anoms[picked]
				anoms[picked] = anoms[picked + d]
				anoms[picked + d] = t
				run.move_anomaly(picked, picked + d)
				picked += d
				log = {}
				_slots()
				_info()
				_refresh())
			mv.add_child(b)
		var rm := Ui.button(T.t("remove"), Ui.CORAL, 16, Vector2(150, 38))
		rm.pressed.connect(func():
			anoms.remove_at(picked)
			_fresh()
			_build())
		side.add_child(rm)


func _rel() -> Dictionary:
	return Dock.wanted(Interplay.scan(run, anoms[picked], run.anomalies[picked].uid))


func _info() -> void:
	if anoms.is_empty():
		info.text = "[color=#a294c8]%s[/color]" % T.t("lab_empty")
		return
	var a: Dictionary = run.anomalies[picked]
	var d: Dictionary = Content.anomalies[a.id]
	var st := CardInfo.state(run, a)
	info.text = "[b]%s[/b]  %s%s" % [T.n(d), T.icons(T.full(d), 15), "\n[color=#a294c8]%s[/color]" % "   ".join(st) if not st.is_empty() else ""]
	if Meta.settings.syn <= 0: return
	var rel := _rel()
	for b in run.anomalies: if rel.has(b.uid): info.text += "\n[b]%s:[/b] %s" % [T.n(Content.anomalies[b.id]), SynText.full(Interplay.lead(rel[b.uid]), a, b).replace("\n", "  ")]


func _pick() -> void:
	var p := Ui.panel(Ui.CYAN)
	var v := Ui.vbox(10)
	p.add_child(v)
	v.add_child(Ui.label(T.t("lab_pick"), 26, Ui.CYAN, Ui.pixel))
	var g := HFlowContainer.new()
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	var pop := [null]
	for id in known():
		if id in anoms: continue
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.custom_minimum_size = ItemView.SIZE
		var i := ItemView.make("anomaly", id)
		i.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(i)
		b.pressed.connect(func():
			Sound.play("select")
			anoms.append(id)
			picked = anoms.size() - 1
			main.close(pop[0])
			_fresh()
			_build())
		g.add_child(b)
	var sc := Ui.scroll(g)
	sc.custom_minimum_size = Vector2(minf(1060, size.x - 80), minf(520, size.y - 130))
	v.add_child(sc)
	pop[0] = main.popup(p)


## Karten auslegen und Ergebnis zeigen: nach dem Ausspielen echt, davor als Vorschau.
func _refresh() -> void:
	if not is_inside_tree() or not is_instance_valid(table): return
	for c in table.get_children(): c.queue_free()
	var k := clampf((table.size.y - 26) / CardView.SIZE.y, 0.5, 1.0)
	var gap := minf(CardView.SIZE.x * k + 8, (table.size.x - CardView.SIZE.x * k) / maxf(1, run.hand.size() - 1))
	for i in run.hand.size():
		var c := CardView.make(run.cards[run.hand[i]])
		c.pivot_offset = Vector2.ZERO
		c.home_scale = k
		c.home = Vector2(i * gap, 2 if run.hand[i] in ids else 22)
		c.debuffed = run.card_debuffed(c.card)
		c.dim = not run.hand[i] in ids
		c.mouse_filter = MOUSE_FILTER_IGNORE
		c.snap()
		table.add_child(c)
	var keep := run.anomalies
	run.anomalies = []
	var bare := Scoring.preview(run, ids)
	run.anomalies = keep
	var s := "[color=#a294c8]%s:[/color]  [b]%s[/b]\n" % [T.t("lab_without"), T.big(bare.total)]
	if log.is_empty():
		var r := Scoring.preview(run, ids)
		s += "[color=#a294c8]%s:[/color]  [b][color=#ffffff]%s%s[/color][/b]  [color=#a294c8](%s)[/color]" % [T.t("lab_with"), T.t("atleast") + " " if r.uncertain else "", T.big(r.total), T.t("preview")]
	else:
		s += "[color=#a294c8]%s:[/color]  [b][color=#ffffff]%s[/color][/b]\n\n%s\n%s\n\n%s\n\n%s" % [T.t("lab_with"), T.big_a(log.final[2]), AnalysisPanel.head(log), AnalysisPanel.overview(log), AnalysisPanel.foot(log), AnalysisPanel.sequence(log)]
	out.text = s


func _play() -> void:
	var ctx := Analysis.context(run)
	var res := run.play(ids)
	if not res.ok: return
	log = Analysis.build(res, ctx)
	Sound.play("play")
	# Zustand der Anomalien bleibt erhalten, damit Wachstum über mehrere Hände sichtbar wird
	destroyed = run.destroyed
	anoms = run.anomalies.map(func(a): return a.id)
	_deal()
	_slots()
	_info()
	_refresh()
